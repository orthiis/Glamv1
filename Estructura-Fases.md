# Estructura por Fases — Web PHP "Beauty & Spa Manager"

> Orden recomendado para crear los archivos de la web en PHP.
> Trabajamos **una fase a la vez**: al terminar cada fase me detengo, te muestro el
> resultado y espero tu confirmación antes de pasar a la siguiente.
> Cada `.php` debe quedar **idéntico** a su `.html` modelo (mismos colores, menú,
> tarjetas, tablas y modales).

**Cómo lo usamos:** cuando quieras avanzar, escríbeme algo como *"hagamos la Fase 3"*
y creo todos los archivos de esa fase. Marca con `[x]` lo que ya esté hecho.

---

## Resumen de fases

| Fase | Nombre | Archivos | Estado |
|------|--------|----------|--------|
| 0 | Cimientos (base compartida) | 11 | [ ] |
| 1 | Dashboard (plantilla base) | 1 | [ ] |
| 2 | Agenda y Citas | 1 | [ ] |
| 3 | POS / Punto de Venta | 1 | [ ] |
| 4 | Inventario | 6 | [ ] |
| 5 | Ventas | 4 | [ ] |
| 6 | Finanzas | 4 | [ ] |
| 7 | Personal | 3 | [ ] |
| 8 | CRM y Marketing | 4 | [ ] |
| 9 | Reportes | 2 | [ ] |
| 10 | Configuración | 3 | [ ] |
| 11 | Acceso / Autenticación | 5 | [ ] |
| 12 | Portal del Cliente | 1 | [ ] |

---

## Fase 0 — Cimientos (base compartida)

**Objetivo:** crear la base que usarán TODAS las páginas. Sin esto no se puede avanzar.
Aquí vive el menú, el topbar, el tema claro/oscuro y los datos de ejemplo.

- [ ] `config/config.php` — constantes del sistema (nombre, rutas, datos del negocio, sucursales).
- [ ] `includes/functions.php` — helpers: `money_rd()`, `e()`, `is_active()`, `badge()`.
- [ ] `includes/datos_demo.php` — arreglos PHP con datos mock (luego se cambian por la BD).
- [ ] `includes/head.php` — `<head>`: meta, fuente Plus Jakarta Sans, Bootstrap Icons, ApexCharts, CSS.
- [ ] `includes/sidebar.php` — menú lateral (modelo: `Sidebar.dc.html` / el `<aside>` de dashboard.html).
- [ ] `includes/topbar.php` — barra superior (modelo: `Topbar.dc.html` / el `<header>` de dashboard.html).
- [ ] `includes/layout_top.php` — abre `<html>` + head + sidebar + topbar + `<main>`.
- [ ] `includes/layout_bottom.php` — cierra `<main>`, footer y carga `app.js`.
- [ ] `assets/css/style.css` — variables de tema claro/oscuro y estilos comunes.
- [ ] `assets/js/app.js` — tema (localStorage), menú móvil, fullscreen, modales, tabs, gráficas base.
- [ ] `assets/img/` — carpeta para logo/placeholders.

**Verificar antes de seguir:** que una página de prueba muestre sidebar + topbar, que
funcione el modo claro/oscuro y que el ítem activo del menú se marque solo.

---

## Fase 1 — Dashboard (plantilla base)

**Objetivo:** primera página real y plantilla de referencia para el resto.

- [ ] `dashboard.php` ← `dashboard.html`  *(activo: dashboard)*

**Depende de:** Fase 0.
**Verificar:** KPIs, gráfico "Ventas y Servicios", donut, listas y banner de stock se ven
igual que el HTML; el menú y el tema funcionan. **Este es el punto de control clave.**

---

## Fase 2 — Agenda y Citas  *(sección PRINCIPAL)*

- [ ] `agenda.php` ← `agenda.html`  *(activo: agenda)*

**Depende de:** Fase 0–1.
**Verificar:** vistas Día/Semana/Mes/Lista, modales de cita y botón "Iniciar Servicio"
(enlaza a `pos.php`).

---

## Fase 3 — POS / Punto de Venta  *(sección PRINCIPAL, layout propio)*

> Es la página **más compleja**: pantalla completa, sin el sidebar normal.

- [ ] `pos.php` ← `pos.html`  *(layout propio)*

**Depende de:** Fase 0.
**Verificar:** reloj en vivo, catálogo por categorías, ticket con Subtotal/ITBIS 18%/Total,
métodos de pago, cálculo de vuelto y modales (Cobrar, Nuevo Cliente, Factura).

---

## Fase 4 — Inventario

- [ ] `inventario.php` ← `inventario.html`  *(activo: productos)*
- [ ] `categorias.php` ← `categorias.html`  *(activo: categorias)*
- [ ] `kardex.php` ← `kardex.html`  *(activo: productos)*
- [ ] `consumo-interno.php` ← `consumo-interno.html`  *(activo: consumo)*
- [ ] `compras.php` ← `compras.html`  *(activo: compras)*
- [ ] `proveedores.php` ← `proveedores.html`  *(activo: proveedores)*

**Depende de:** Fase 0–1.
**Verificar:** tablas de productos, pestañas de categorías, kardex con saldo, recetas de
consumo, flujo de compras y enlaces cruzados entre estas páginas.

---

## Fase 5 — Ventas

- [ ] `facturacion.php` ← `facturacion.html`  *(activo: facturacion)*
- [ ] `facturacion-electronica.php` ← `facturacion-electronica.html`  *(activo: ncf)*
- [ ] `membresias.php` ← `membresias.html`  *(activo: membresias)*
- [ ] `puntos.php` ← `puntos.html`  *(activo: puntos)*

**Depende de:** Fase 0–1.
**Verificar:** comprobantes/NCF, pricing cards de membresías y niveles del programa de puntos.

---

## Fase 6 — Finanzas

- [ ] `caja.php` ← `caja.html`  *(activo: caja)*
- [ ] `gastos.php` ← `gastos.html`  *(activo: gastos)*
- [ ] `cuentas-cobrar.php` ← `cuentas-cobrar.html`  *(activo: cobrar)*
- [ ] `cuentas-pagar.php` ← `cuentas-pagar.html`  *(activo: pagar)*

**Depende de:** Fase 0–1.
**Verificar:** caja con arqueo por denominaciones, gráficos de gastos y aging de cuentas.

---

## Fase 7 — Personal

- [ ] `empleados.php` ← `empleados.html`  *(activo: empleados)*
- [ ] `comisiones.php` ← `comisiones.html`  *(activo: comisiones)*
- [ ] `nomina.php` ← `nomina.html`  *(activo: nomina)*

**Depende de:** Fase 0–1.
**Verificar:** expediente de empleados, reglas de comisión y nómina con deducciones (AFP/SFS/ISR).

---

## Fase 8 — CRM y Marketing

- [ ] `clientes.php` ← `clientes.html`  *(activo: clientes)*
- [ ] `cliente-detalle.php` ← `cliente-detalle.html`  *(activo: clientes)*
- [ ] `marketing.php` ← `marketing.html`  *(activo: marketing)*
- [ ] `galeria.php` ← `galeria.html`  *(activo: galeria)*

**Depende de:** Fase 0–1.
**Verificar:** listado de clientes y filtros, expediente 360° (tabs), campañas y galería
antes/después. `clientes.php` debe enlazar con `cliente-detalle.php`.

---

## Fase 9 — Reportes

- [ ] `reportes.php` ← `reportes.html`  *(activo: reportes)*
- [ ] `asistente-ia.php` ← `asistente-ia.html`  *(activo: ia)*

**Depende de:** Fase 0–1.
**Verificar:** centro de reportes con sus categorías y el chat de IA (Groq) con respuestas
de ejemplo; la llamada real a Groq queda comentada.

---

## Fase 10 — Configuración

- [ ] `sucursales.php` ← `sucursales.html`  *(activo: sucursales)*
- [ ] `roles.php` ← `roles.html`  *(activo: roles)*
- [ ] `configuracion.php` ← `configuracion.html`  *(activo: config)*

**Depende de:** Fase 0–1.
**Verificar:** multi-sucursal, matriz de roles/permisos y pestañas de configuración.

---

## Fase 11 — Acceso / Autenticación  *(layout propio, sin sidebar admin)*

- [ ] `index.php` — redirige a `login.php` (o a `dashboard.php` si hay sesión).
- [ ] `login.php` ← `login.html`
- [ ] `registro.php` ← `registro.html`
- [ ] `recuperar.php` ← `recuperar.html`
- [ ] `logout.php` — cierra la sesión y vuelve a `login.php`.

**Depende de:** Fase 0.
**Verificar:** pantallas de acceso con su diseño propio; al iniciar sesión entra al dashboard.

---

## Fase 12 — Portal del Cliente  *(público, mobile-first, layout propio)*

- [ ] `portal/portal-cliente.php` ← `portal-cliente.html`

**Depende de:** Fase 0.
**Verificar:** portal público sin sidebar admin, con Reservar / Mis Citas / Historial /
Puntos / Tienda / Facturas.

---

## Reglas para todas las fases

- Cada `.php` se copia **al detalle** de su `.html` modelo (colores, menú, tarjetas, tablas, modales).
- Todas las páginas administrativas usan los includes de la Fase 0 (sidebar + topbar compartidos).
- Enlaces siempre a `.php` (nunca `.html`); sin `<x-dc>`, `<dc-import>`, `support.js` ni `{{ }}`.
- Antes de mover, borrar o sobrescribir algo, pido confirmación.
- Al terminar cada fase: detenerse, mostrar resultado y esperar tu "sí".
