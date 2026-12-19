# ChiquiDetalles — requisitos del sistema web

**Versión:** 1.0 · **Estado:** propuesta inicial para validar con el negocio

## 1. Propósito y alcance

Sistema web para administrar ChiquiDetalles, un negocio de detalles y regalos personalizados. La propuesta cubre catálogo, pedidos, personalización, producción, inventario, pagos, entregas y atención al cliente. Se plantea una tienda pública responsive y un panel interno. Como no se encontró información previa del negocio durante esta revisión, los supuestos comerciales se deben validar antes de construir.

### Objetivos

- Permitir que el cliente encuentre productos, configure opciones y solicite una cotización o realice un pedido.
- Mantener un único registro del pedido desde la recepción hasta la entrega.
- Dar seguimiento a pagos, fechas prometidas, materiales y tareas de producción.
- Consultar ventas, pedidos pendientes y productos con existencias bajas.

### Fuera del primer alcance

Contabilidad fiscal, nómina, aplicación móvil nativa, marketplace, logística propia con rastreo GPS e integración automática con todos los medios de pago. Pueden evaluarse en fases posteriores.

## 2. Actores y roles

| Rol | Acceso y responsabilidades |
|---|---|
| Visitante | Consultar catálogo, personalizar y solicitar información; crear cuenta opcionalmente. |
| Cliente | Gestionar sus datos y direcciones, crear pedidos, adjuntar referencias, consultar pagos y estado, solicitar cambios dentro de las reglas. |
| Ventas / atención | Crear pedidos asistidos, cotizar, confirmar requisitos, registrar anticipos y comunicarse con clientes. |
| Producción | Ver órdenes asignadas, instrucciones y fechas; actualizar avance y reportar consumo o incidencias. |
| Inventario | Administrar materiales/productos, entradas, ajustes y alertas de stock. |
| Reparto | Ver entregas asignadas, dirección e instrucciones; marcar salida, entrega o intento fallido. |
| Administrador | Configurar usuarios, permisos, catálogo, precios, estados, reglas y reportes; consultar bitácora. |

Los permisos deben aplicarse en servidor y limitar los datos por función. El cliente solo puede acceder a sus propios pedidos. El acceso administrativo requiere inicio de sesión seguro.

## 3. Módulos

1. **Tienda y catálogo:** categorías, productos, fotografías, descripción, precio base, opciones, disponibilidad y buscador.
2. **Personalización:** texto, colores, tamaños, fecha requerida, dedicatoria y archivos de referencia, según las opciones habilitadas para cada producto.
3. **Carrito y cotizaciones:** artículos, cantidades, descuentos autorizados, subtotal, envío y total; cotización con vigencia cuando se requiera revisar el diseño o precio.
4. **Pedidos:** datos del cliente, dirección o recogida, fecha objetivo, notas, estado, historial y comprobantes.
5. **Diseño y aprobación:** evidencia/versión de diseño, observaciones y aprobación explícita del cliente cuando aplique.
6. **Producción:** órdenes de trabajo, responsables, fechas, materiales requeridos y seguimiento de etapas.
7. **Inventario:** productos terminados y materiales, movimientos, reservas, mínimos y ajustes auditables.
8. **Pagos:** registro de anticipos, pagos parciales, saldo, método, referencia y estado de verificación. No almacenar números completos de tarjeta ni códigos de seguridad.
9. **Entregas y recogidas:** modalidad, fecha y franja, domicilio, tarifa, persona responsable, evidencia y resultado.
10. **Clientes y comunicación:** ficha, direcciones, historial y notificaciones de cambios importantes.
11. **Administración y reportes:** usuarios, roles, parámetros, ventas y cargas de trabajo.

## 4. Flujos principales

### A. Compra directa

1. Cliente explora el catálogo y elige producto, opciones y cantidad.
2. Sistema calcula el precio visible y valida disponibilidad/configuración.
3. Cliente proporciona contacto, fecha deseada y modalidad de entrega.
4. Sistema muestra resumen, costos y condiciones; cliente confirma.
5. Se crea pedido `pendiente_pago` o `pendiente_confirmacion` según configuración y se notifica al equipo.
6. Tras validar el anticipo, el pedido pasa a `confirmado` y se reserva capacidad/material.
7. Si necesita personalización, sigue el flujo de diseño; si no, entra a producción.
8. Producción termina y control interno marca `listo`.
9. Se coordina recogida o envío; se registra entrega y el pedido pasa a `entregado`.
10. Se conserva historial y se solicita opinión de forma opcional.

### B. Cotización de producto especial

1. Cliente envía descripción, fecha, cantidad y referencias.
2. Ventas revisa factibilidad, materiales y tiempos; solicita datos faltantes si hace falta.
3. Ventas emite cotización con partidas, total, anticipo requerido y vencimiento.
4. Cliente acepta o rechaza. La aceptación crea el pedido con una copia de los importes acordados.
5. Se recibe anticipo y, si corresponde, se prepara diseño para aprobación.

### C. Diseño personalizado

1. Se carga una versión identificada del diseño y se notifica al cliente.
2. El cliente aprueba o solicita cambios con comentarios.
3. Cada cambio crea una nueva versión y queda en historial.
4. Solo la versión aprobada permite iniciar producción si el producto requiere aprobación.
5. Cambios posteriores a la aprobación pueden cambiar precio y fecha; requieren autorización registrada.

### D. Producción y entrega

1. Pedido confirmado genera una o más órdenes de trabajo.
2. Responsable actualiza etapas y reporta incidencias/consumo.
3. Al completar controles, el artículo queda listo.
4. Reparto recibe tareas asignadas o se prepara la recogida.
5. Entrega registra fecha, resultado y evidencia permitida; fallos se reprograman y notifican.

## 5. Estados sugeridos

**Pedido:** `borrador`, `pendiente_confirmacion`, `pendiente_pago`, `confirmado`, `en_diseno`, `pendiente_aprobacion`, `en_produccion`, `listo`, `en_entrega`, `entregado`, `cancelado`, `reembolsado`.

**Cotización:** `borrador`, `enviada`, `aceptada`, `rechazada`, `vencida`.

**Pago:** `pendiente`, `reportado`, `verificado`, `rechazado`, `reembolsado`, `parcialmente_reembolsado`.

**Orden de trabajo:** `pendiente`, `en_proceso`, `pausada`, `completada`, `cancelada`.

Los cambios de estado deben registrar actor, fecha, estado anterior/nuevo y motivo cuando aplique. Evitar borrado físico de pedidos con actividad financiera.

## 6. Modelo de datos: tablas propuestas

Convención: claves primarias `id` (UUID o entero), claves foráneas con sufijo `_id`, fechas en UTC y campos de auditoría `created_at`, `updated_at`. Importes en decimal con moneda explícita. Los nombres pueden adaptarse a la tecnología elegida.

### Identidad y clientes

- `usuarios`: correo único, contraseña cifrada/hash gestionado por proveedor seguro, nombre, teléfono, estado, último acceso.
- `roles`: nombre, descripción.
- `permisos`: código, descripción.
- `usuario_roles`: `usuario_id`, `rol_id`.
- `rol_permisos`: `rol_id`, `permiso_id`.
- `clientes`: `usuario_id` nullable para compras asistidas, nombre, teléfono, correo, notas internas.
- `direcciones_cliente`: `cliente_id`, destinatario, dirección, ciudad, código postal, referencias, activa.

### Catálogo y precios

- `categorias`: nombre, slug, descripción, activa, `categoria_padre_id` opcional.
- `productos`: SKU, `categoria_id`, nombre, descripción, precio base, moneda, activo, requiere_personalizacion, requiere_aprobacion.
- `producto_imagenes`: `producto_id`, URL/clave de archivo, texto alternativo, orden.
- `opciones_producto`: `producto_id`, nombre, tipo, requerida, configuración JSON validada (por ejemplo valores permitidos).
- `opciones_valores`: `opcion_producto_id`, etiqueta, ajuste de precio, activa.
- `materiales`: SKU, nombre, unidad, stock actual derivado de movimientos, stock mínimo, costo de referencia, activo.
- `recetas_producto`: `producto_id`, `material_id`, cantidad estimada por unidad.

### Ventas y pedidos

- `cotizaciones`: folio único, `cliente_id`, estado, moneda, subtotal, envío, descuento, total, válido_hasta, notas.
- `cotizacion_detalles`: `cotizacion_id`, `producto_id` nullable, descripción congelada, cantidad, precio unitario, personalización JSON, total línea.
- `pedidos`: folio único, `cliente_id`, `cotizacion_id` nullable, estado, moneda, subtotal, envío, descuento, total, anticipo_requerido, fecha_objetivo, modalidad_entrega, notas.
- `pedido_detalles`: `pedido_id`, `producto_id` nullable, SKU/nombre/precio congelados, cantidad, opciones y personalización JSON, total línea.
- `historial_estados_pedido`: `pedido_id`, estado anterior/nuevo, `usuario_id`, comentario, fecha.
- `archivos_pedido`: `pedido_id`, nombre, clave/URL protegida, tipo, tamaño, autor, uso y fecha de expiración opcional.
- `disenos`: `pedido_detalle_id`, versión, archivo, estado, comentarios, creado_por, aprobado_por, fecha de aprobación.
- `mensajes_pedido`: `pedido_id`, autor, canal, contenido, visibilidad_cliente, fecha.

### Pagos, producción e inventario

- `pagos`: `pedido_id`, importe, moneda, método, referencia externa, estado, registrado_por, verificado_por, fecha.
- `reembolsos`: `pago_id`, importe, motivo, estado, autorizado_por, fecha.
- `ordenes_trabajo`: folio, `pedido_id`, responsable, estado, prioridad, inicio/fin planificados y reales.
- `orden_trabajo_detalles`: `orden_trabajo_id`, `pedido_detalle_id`, cantidad, instrucciones.
- `movimientos_inventario`: `material_id`, tipo (entrada, consumo, ajuste, devolución), cantidad con signo, referencia_tipo/id, usuario, fecha, motivo.
- `reservas_inventario`: `pedido_id`, `material_id`, cantidad, estado, fecha de liberación.
- `entregas`: `pedido_id`, modalidad, dirección_snapshot, fecha/franja, responsable, estado, evidencia, fecha de entrega.
- `notificaciones`: `usuario_id`, `pedido_id` nullable, canal, plantilla, estado, fecha de envío y error.
- `bitacora_auditoria`: usuario, acción, entidad, entidad_id, fecha, cambios permitidos (sin contraseñas ni datos de pago sensibles).
- `configuracion_negocio`: clave, valor, tipo, fecha de actualización, usuario actualizador. Restringir edición a administradores.

### Relaciones centrales

`clientes 1—N pedidos`; `pedidos 1—N pedido_detalles`; `pedidos 1—N pagos`; `pedido_detalles 1—N disenos`; `pedidos 1—N ordenes_trabajo`; `materiales 1—N movimientos_inventario`; `pedidos 0—N entregas`.

## 7. Reglas de negocio

1. Todo pedido confirmado conserva una copia inmutable del nombre, SKU, opciones, precio y condiciones aceptadas; cambios futuros del catálogo no alteran pedidos existentes.
2. El total se calcula en el servidor: suma de líneas más envío, menos descuentos válidos. No confiar en totales enviados por el navegador.
3. Una cotización solo se acepta antes de `válido_hasta`; aceptación registra la versión y crea el pedido con esos precios.
4. El anticipo mínimo, la política de saldo y el tiempo estimado se configuran por negocio/producto. Un pago reportado por el cliente no cuenta como verificado hasta que un empleado autorizado lo confirme.
5. Para productos que requieren diseño, no iniciar producción sin aprobación registrada de una versión. La falta de respuesta no equivale a aprobación.
6. Una fecha solicitada es preferencia hasta que el negocio confirma disponibilidad y la registra como prometida.
7. Cancelaciones, cambios después de aprobación, descuentos, ajustes de inventario y reembolsos requieren motivo y actor. Límites de autorización configurables.
8. El stock no puede quedar negativo salvo ajuste autorizado. Las reservas reducen la disponibilidad; cancelación libera reservas y consumo real se registra como movimiento.
9. Los movimientos de inventario son anexables/auditables; corregir mediante movimiento compensatorio, no reescribiendo historia.
10. Solo se marca `entregado` cuando se registra recogida/entrega realizada. Un intento fallido conserva el pedido abierto y permite reprogramar.
11. No permitir transiciones inválidas, por ejemplo producción antes de confirmación o entrega antes de estar listo, excepto con permiso especial y motivo.
12. El cliente solo consulta y modifica información propia; los archivos privados usan acceso protegido y límites de tipo/tamaño.
13. Precios, promociones, moneda, impuestos y tarifas deben ser configurables para la jurisdicción; no asumir tasa fiscal ni obligación concreta hasta confirmarlas con el negocio.
14. Se deben definir retención y eliminación de datos personales, consentimiento para comunicaciones y proceso de solicitud de actualización/eliminación conforme a la normativa local aplicable.

## 8. Requisitos funcionales mínimos

- `RF-01` Catálogo público con filtros por categoría, disponibilidad y precio.
- `RF-02` Personalización validada por las opciones activas del producto.
- `RF-03` Cotización y pedido con folio único y resumen imprimible/compartible.
- `RF-04` Panel de pedidos filtrable por estado, fecha prometida, cliente y responsable.
- `RF-05` Historial y notificaciones ante cotización, pago, aprobación, producción, listo y entrega.
- `RF-06` Registro de pagos parciales y saldo pendiente por pedido.
- `RF-07` Versionado de diseños y registro de aprobación del cliente.
- `RF-08` Órdenes de trabajo con responsables, etapas e incidencias.
- `RF-09` Entradas, consumos, ajustes y alertas de inventario bajo.
- `RF-10` Gestión de entregas y registro de intentos.
- `RF-11` Usuarios, roles y permisos con mínimo privilegio.
- `RF-12` Reportes de ventas, saldos, pedidos atrasados, tiempos de producción y productos más vendidos.

## 9. Requisitos no funcionales

- Diseño adaptable a móvil, tableta y escritorio; interfaz y contenido en español.
- Conexión cifrada (HTTPS), contraseñas con hashing robusto, sesiones seguras, protección frente a intentos repetidos y copias de seguridad probadas.
- Autorización en servidor, validación de entradas, protección contra cargas maliciosas y límites de tamaño/tipo para archivos.
- Registro de auditoría para operaciones críticas; evitar registrar secretos o datos financieros sensibles.
- Manejo de errores comprensible, paginación en listas y operaciones críticas consistentes en una transacción.
- Exportaciones protegidas por permiso; política de respaldo, retención, recuperación y disponibilidad acordada antes de producción.
- Accesibilidad básica: etiquetas de formulario, contraste, navegación por teclado y mensajes de validación claros.

## 10. Pantallas iniciales

**Públicas:** Inicio, catálogo, detalle de producto, personalizador, carrito, checkout, acceso/registro, consulta de pedido.

**Internas:** Inicio del panel, pedidos, detalle y línea de tiempo, cotizaciones, diseños, producción, inventario, pagos, entregas, clientes, reportes, usuarios y configuración.

## 11. Fases de construcción

1. **Descubrimiento:** confirmar productos, proceso real, canales, moneda, ubicación, métodos de pago, entrega, temporadas y volumen.
2. **MVP:** catálogo, cotización/pedido, roles básicos, seguimiento de estados, pagos manuales, diseño/aprobación y panel.
3. **Operación:** inventario, órdenes de trabajo, entregas, notificaciones y reportes.
4. **Integraciones:** pasarela de pago, mensajería y transporte solo tras elegir proveedores y validar condiciones.

## 12. Decisiones por confirmar antes de implementar

- ¿ChiquiDetalles vende regalos personalizados, decoración, repostería, papelería u otras líneas?
- ¿El cliente paga en línea, por transferencia, efectivo, contraentrega o combinación? ¿Qué anticipo se exige?
- ¿En qué país/ciudad opera y en qué moneda? ¿Cómo se calculan impuestos y envío?
- ¿Habrá cuentas de cliente o pedidos como invitado? ¿Qué canales de contacto se usan?
- ¿Qué opciones personaliza cada producto y qué archivos aceptan?
- ¿Cuántas personas administran ventas, producción e inventario? ¿Se requiere más de una sucursal?
- ¿Cómo se gestionan cambios, cancelaciones, reembolsos, urgencias y pedidos de temporada?

Estas respuestas permiten convertir la propuesta en historias de usuario, prototipo de pantallas y un esquema SQL concreto para la tecnología elegida.
