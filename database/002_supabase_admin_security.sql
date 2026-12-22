-- Supabase-only migration: authenticated administrators and catalog management.
-- Apply after 001_initial_schema.sql in the Supabase SQL Editor.

ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS auth_user_id uuid UNIQUE;

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.users AS u
    JOIN public.user_roles AS ur ON ur.user_id = u.id
    JOIN public.roles AS r ON r.id = ur.role_id
    WHERE u.auth_user_id = auth.uid()
      AND r.name = 'admin'
      AND u.status = 'active'
  );
$$;

REVOKE ALL ON FUNCTION public.is_admin() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_admin() TO anon, authenticated;

-- Only the database owner (Supabase SQL Editor) can run this bootstrap helper.
-- First create the auth user in Supabase Dashboard > Authentication > Users.
-- Then call bootstrap_first_admin with that account's email and display name.
CREATE OR REPLACE FUNCTION public.bootstrap_first_admin(target_email text, display_name text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  auth_id uuid;
  app_user_id uuid;
  admin_role_id uuid;
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.user_roles AS ur
    JOIN public.roles AS r ON r.id = ur.role_id
    WHERE r.name = 'admin'
  ) THEN
    RAISE EXCEPTION 'An administrator already exists';
  END IF;

  SELECT au.id INTO auth_id
  FROM auth.users AS au
  WHERE lower(au.email) = lower(target_email)
    AND au.email_confirmed_at IS NOT NULL
  LIMIT 1;

  IF auth_id IS NULL THEN
    RAISE EXCEPTION 'Create and confirm this user in Supabase Auth before bootstrapping';
  END IF;

  INSERT INTO public.users (auth_user_id, email, full_name)
  SELECT auth_id, au.email, COALESCE(NULLIF(display_name, ''), au.email)
  FROM auth.users AS au
  WHERE au.id = auth_id
  ON CONFLICT (auth_user_id) DO UPDATE
    SET email = EXCLUDED.email,
        full_name = EXCLUDED.full_name,
        status = 'active'
  RETURNING id INTO app_user_id;

  SELECT id INTO admin_role_id FROM public.roles WHERE name = 'admin';
  IF admin_role_id IS NULL THEN
    RAISE EXCEPTION 'The admin role is missing';
  END IF;

  INSERT INTO public.user_roles (user_id, role_id)
  VALUES (app_user_id, admin_role_id)
  ON CONFLICT DO NOTHING;
END;
$$;

REVOKE ALL ON FUNCTION public.bootstrap_first_admin(text, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.bootstrap_first_admin(text, text) FROM anon, authenticated;

-- Supabase API role grants are bounded by the RLS policies below.
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT ON public.categories, public.products, public.product_images,
  public.product_options, public.product_option_values TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO authenticated;

-- The existing public policies reveal only active catalog records.
-- Admin policies below add catalog editing after is_admin() succeeds.
DO $$
DECLARE
  table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY[
    'roles', 'permissions', 'users', 'user_roles', 'role_permissions',
    'customers', 'customer_addresses', 'categories', 'products',
    'product_images', 'product_options', 'product_option_values', 'materials',
    'product_recipes', 'quotes', 'quote_items', 'orders', 'order_items',
    'order_status_history', 'order_files', 'designs', 'payments', 'refunds',
    'work_orders', 'work_order_items', 'inventory_movements',
    'inventory_reservations', 'deliveries', 'notifications', 'audit_log',
    'business_settings'
  ] LOOP
    EXECUTE format(
      'CREATE POLICY admin_manage ON public.%I FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin())',
      table_name
    );
  END LOOP;
END;
$$;
