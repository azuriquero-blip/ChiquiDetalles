# ChiquiDetalles en Flutter

Esta carpeta contiene la tienda Flutter Web adaptable, con la línea gráfica, textos, fotografías y secciones del sitio existente. Los botones de consulta abren WhatsApp con el producto elegido. El catálogo opcionalmente carga nombres y descripciones de Supabase; sin credenciales conserva el catálogo publicado del sitio.

## Ejecutar localmente

Con Flutter instalado, desde esta carpeta:

```sh
flutter pub get
flutter run -d chrome
```

Para conectarlo a un proyecto Supabase:

```sh
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_TU_CLAVE_PUBLICA
```

Aplicar primero `../database/001_initial_schema.sql` en una instancia PostgreSQL/Supabase. Aún se debe configurar autenticación, políticas RLS, almacenamiento de imágenes, número de WhatsApp, pasarela de pago y proveedor de despliegue. No publicar una clave de servicio en la aplicación Flutter; solo la clave pública del cliente, con políticas RLS activas.

La aplicación conserva las fotografías originales del catálogo en `assets/`. El esquema SQL está en `../database/001_initial_schema.sql`. Para operar pedidos, pagos e inventario con datos persistentes aún hay que crear y configurar la instancia Supabase, habilitar políticas RLS de cliente y personal y desarrollar el panel interno.

## Conectar Supabase y crear la primera cuenta administradora

1. En un proyecto Supabase, ejecuta `../database/001_initial_schema.sql` y después `../database/002_supabase_admin_security.sql` desde SQL Editor.
2. En Authentication → Users, invita al correo que será administrador. La persona debe aceptar la invitación y confirmar el correo.
3. En SQL Editor, ejecuta `select public.bootstrap_first_admin('CORREO_CONFIRMADO', 'Nombre administrador');` sustituyendo el correo y nombre. La función solo concede el primer rol `admin` y no es ejecutable desde la app pública.
4. En el repositorio GitHub abre Settings → Secrets and variables → Actions y agrega `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` con los valores del proyecto. Para proyectos antiguos, también se admite `SUPABASE_ANON_KEY`. No agregues `service_role` ni una clave `sb_secret_...`.
5. Envía un commit a `main`. GitHub Actions recompila la app. Después ingresa en `https://azuriquero-blip.github.io/ChiquiDetalles/#/admin` con el correo y contraseña del usuario invitado.

El acceso al panel administra productos y consulta el catálogo. Las demás tablas ya quedan protegidas por RLS y pueden habilitarse por etapas.

## Publicar en la URL actual de GitHub Pages

El workflow `../.github/workflows/flutter-pages.yml` descarga dependencias, compila Flutter Web con la base `/ChiquiDetalles/` y publica el artefacto al hacer push a `main` o `master`. Los pull requests solo compilan.

En el repositorio de GitHub, habilitar una vez `Settings → Pages → Build and deployment → Source: GitHub Actions`. Después de que el cambio se envíe a la rama principal, revisar `Actions → Build and deploy Flutter Web`; cuando termine correctamente, el sitio estará en `https://azuriquero-blip.github.io/ChiquiDetalles/`.

Antes de usarlo como tienda real, configurar Supabase y los recursos de producto. Sin esas variables, la web funciona en modo de muestra y no persiste pedidos.
