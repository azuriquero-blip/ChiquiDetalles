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
  --dart-define=SUPABASE_ANON_KEY=TU_CLAVE_PUBLICA
```

Aplicar primero `../database/001_initial_schema.sql` en una instancia PostgreSQL/Supabase. Aún se debe configurar autenticación, políticas RLS, almacenamiento de imágenes, número de WhatsApp, pasarela de pago y proveedor de despliegue. No publicar una clave de servicio en la aplicación Flutter; solo la clave pública del cliente, con políticas RLS activas.

La aplicación conserva las fotografías originales del catálogo en `assets/`. El esquema SQL está en `../database/001_initial_schema.sql`. Para operar pedidos, pagos e inventario con datos persistentes aún hay que crear y configurar la instancia Supabase, habilitar políticas RLS de cliente y personal y desarrollar el panel interno.

## Publicar en la URL actual de GitHub Pages

El workflow `../.github/workflows/flutter-pages.yml` descarga dependencias, compila Flutter Web con la base `/ChiquiDetalles/` y publica el artefacto al hacer push a `main` o `master`. Los pull requests solo compilan.

En el repositorio de GitHub, habilitar una vez `Settings → Pages → Build and deployment → Source: GitHub Actions`. Después de que el cambio se envíe a la rama principal, revisar `Actions → Build and deploy Flutter Web`; cuando termine correctamente, el sitio estará en `https://azuriquero-blip.github.io/ChiquiDetalles/`.

Antes de usarlo como tienda real, configurar Supabase y los recursos de producto. Sin esas variables, la web funciona en modo de muestra y no persiste pedidos.
