# Vendora - Documentación de Flujos

## Flujo 1: Registro de usuario

```
Pantalla: /register
```

1. El usuario ingresa: nombre del negocio, teléfono (WhatsApp), email y contraseña
2. Confirma la contraseña
3. Toca "Crear cuenta"
4. **Backend**: `POST /api/auth/register` → crea el usuario y retorna tokens JWT
5. Se almacenan los tokens en `flutter_secure_storage`
6. Se redirige al Dashboard (`/dashboard`) reemplazando la ruta de registro

---

## Flujo 2: Inicio de sesión

```
Pantalla: /login
```

1. El usuario ingresa email y contraseña
2. Toca "Iniciar sesión"
3. **Backend**: `POST /api/auth/login` → retorna tokens JWT
4. Se almacenan los tokens en `flutter_secure_storage`
5. Se redirige al Dashboard (`/dashboard`) reemplazando la ruta de login
6. **Auto-login**: Si la app se reinicia y hay un token válido, se omite el login y se va directo al Dashboard

---

## Flujo 3: Cierre de sesión

```
Pantalla: Dashboard (AppBar)
```

1. El usuario toca el ícono de logout (🚪) en la barra superior
2. Se eliminan los tokens de `flutter_secure_storage`
3. Se redirige al Login (`/login`) reemplazando la ruta actual
4. El usuario no puede volver atrás con el botón de retroceso del sistema

---

## Flujo 4: Dashboard

```
Pantalla: /dashboard
```

El dashboard muestra 4 tarjetas de resumen:

| Tarjeta | Descripción |
|---------|-------------|
| **Vendido hoy** | Total de ventas del día actual |
| **Por cobrar** | Suma de saldos pendientes de ventas a crédito |
| **Productos bajos** | Cantidad de productos por debajo del umbral de stock bajo |
| **Clientes** | Total de clientes registrados |

Acciones rápidas:
- **Nueva venta** → `/sales/new`
- **Productos** → `/products`
- **Clientes** → `/clients`
- **Ver ventas** → `/sales`

Pull-to-refresh para actualizar los datos.

---

## Flujo 5: Gestión de productos

### 5.1 Lista de productos (`/products`)

```
Pantalla: /products
```

- Lista de todos los productos activos
- Barra de búsqueda por nombre o SKU
- Filtro por tipo (Inventario / Encargo/Comisión)
- Cada producto muestra: nombre, SKU, precio de venta, stock
- Productos con stock bajo se muestran en rojo

Acciones:
- **+** (FAB) → `/products/new`
- Tocar producto → `/products/edit`

### 5.2 Crear producto (`/products/new`)

1. Completar: nombre, tipo (inventario/comisión), precio compra, precio venta
2. Si es inventario: stock inicial y alerta de bajo inventario
3. **Backend**: El SKU se genera automáticamente (`VND-0001`, `VND-0002`, ...)
4. **Backend**: `POST /api/products`

### 5.3 Editar producto (`/products/edit`)

1. Modificar campos disponibles
2. **Backend**: `PUT /api/products/{id}`

---

## Flujo 6: Gestión de clientes

### 6.1 Lista de clientes (`/clients`)

```
Pantalla: /clients
```

- Lista de todos los clientes
- Búsqueda por nombre o teléfono
- Cada cliente muestra: nombre, teléfono, saldo pendiente (si tiene deuda)

Acciones:
- **+** (FAB) → `/clients/new`
- Tocar cliente → `/clients/detail`

### 6.2 Crear cliente (`/clients/new`)

1. Completar: nombre, teléfono (WhatsApp), email (opcional), notas (opcional)
2. **Backend**: `POST /api/clients`

### 6.3 Detalle de cliente (`/clients/detail`)

- Información del cliente
- Historial de ventas del cliente
- Saldo total pendiente
- Opción de editar → `/clients/edit`

---

## Flujo 7: Nueva venta (flujo principal)

```
Pantalla: /sales/new
```

### 7.1 Seleccionar cliente

1. Buscar cliente existente por nombre o teléfono (Autocomplete)
2. **O crear nuevo cliente on-the-fly**: tocar "Nuevo" → dialog con nombre, teléfono, email
3. Se crea el cliente y se selecciona automáticamente

### 7.2 Agregar productos

1. Ver productos disponibles en lista horizontal scrollable
2. Tocar un producto para agregarlo a la venta (cantidad = 1)
3. **O crear nuevo producto on-the-fly**: tocar "Nuevo" → dialog con nombre, tipo, precios, stock
4. El producto se crea y se agrega automáticamente a la venta

### 7.3 Configurar pago

**Opción Contado:**
- Se paga el total completo

**Opción Crédito:**
- **Pago inicial**: monto abonado al momento de la venta
- **Número de cuotas**: selector del 1 al 24 (DropdownButtonFormField)
- Se calcula automáticamente: `(total - inicial) / cuotas`

### 7.4 Resumen

Se muestra automáticamente:
- Total de la venta
- Pago inicial (si es crédito)
- Saldo pendiente (si es crédito)
- Valor de cada cuota (si es crédito)

### 7.5 Guardar venta

1. Validación: cliente seleccionado + al menos 1 producto
2. **Backend**: `POST /api/sales`
   - Se descuenta productos del inventario (solo tipo "inventario")
   - Se calculan las cuotas
   - Se crea la venta con items
3. Se muestra confirmación y se vuelve a la pantalla anterior

---

## Flujo 8: Lista de ventas

```
Pantalla: /sales
```

- Lista de todas las ventas, ordenadas por fecha (más reciente primero)
- Filtro: Todas / Contado / Crédito
- Cada venta muestra: cliente, tipo, fecha, total, saldo pendiente (crédito)
- Pull-to-refresh

Tocar venta → `/sales/detail`

---

## Flujo 9: Detalle de venta

```
Pantalla: /sales/detail
```

- Información completa de la venta
- Lista de items (producto, cantidad, precio unitario, subtotal)
- Resumen: total, pago inicial, saldo pendiente, cuotas
- Historial de abonos (si es crédito)
- **Registrar abono** (solo ventas a crédito) → `/sales/payment`

---

## Flujo 10: Registrar abono

```
Pantalla: /sales/payment
```

1. Ingresar monto del abono
2. Agregar nota (opcional)
3. **Backend**: `POST /api/sales/{id}/payments`
4. Se actualiza automáticamente el saldo pendiente de la venta
5. Se muestra confirmación

---

## Diagrama general de navegación

```
                    ┌──────────┐
                    │  Login   │
                    └────┬─────┘
                         │
              ┌──────────┴──────────┐
              │                     │
        ┌─────▼─────┐        ┌─────▼──────┐
        │ Dashboard  │        │  Registro  │
        └─────┬──────┘        └────────────┘
              │
    ┌─────────┼─────────┬──────────┐
    │         │         │          │
┌───▼──┐ ┌───▼──┐ ┌────▼───┐ ┌───▼────┐
│Venta │ │Prod. │ │Clientes│ │Ventas  │
│nueva │ │      │ │        │ │lista   │
└───┬──┘ └───┬──┘ └────┬───┘ └───┬────┘
    │        │         │         │
    │    ┌───▼──┐  ┌───▼───┐  ┌──▼─────┐
    │    │Crear/│  │Crear/ │  │Detalle │
    │    │Editar│  │Detalle│  │venta   │
    │    └──────┘  └───────┘  └───┬────┘
    │                             │
    │                        ┌────▼─────┐
    │                        │Registrar │
    │                        │abono     │
    │                        └──────────┘
    │
    ├── Crear cliente (dialog inline)
    └── Crear producto (dialog inline)
```

---

## Formato monetario

- Moneda: **COP** (pesos colombianos)
- Sin decimales en la UI (`toStringAsFixed(0)`)
- Timezone: `America/Bogota`

---

## Stack técnico

| Componente | Tecnología |
|------------|-----------|
| Frontend | Flutter 3.x + Material Design 3 |
| Backend | Django 6 + Django Ninja |
| Base de datos | SQLite (dev) / PostgreSQL (prod) |
| Auth | JWT (SimpleJWT + django-ninja-jwt) |
| HTTP Client | Dio |
| Almacenamiento seguro | flutter_secure_storage |
| Estado | Provider (ChangeNotifier) |
| Deploy backend | Railway |
| Deploy frontend | Netlify |
