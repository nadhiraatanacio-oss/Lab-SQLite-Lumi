# Lumi · Finanzas personales con SQLite

Aplicación móvil en **Flutter** para el control de finanzas personales. Toda la información
se guarda de forma **local con SQLite** (paquete `sqflite`), **sin APIs ni conexión a internet**.

## Funcionalidades (CRUD)

| Módulo | Crear | Leer | Actualizar | Eliminar |
|---|---|---|---|---|
| Usuarios | Registro | Login / Perfil | Nombre, contraseña, moneda | Eliminar cuenta |
| Movimientos | Botón **+** | Lista, búsqueda y filtros | Tocar un movimiento | Deslizar a la izquierda |
| Categorías | Perfil → Mis categorías | Lista por tipo | Tocar una categoría | Ícono de papelera |
| Metas de ahorro | Botón **+** en Metas | Tarjetas con progreso | Abonar / retirar / editar | Menú **···** → Eliminar |

Además: saldo e informes calculados con SQL (`SUM`, `GROUP BY`, `JOIN`, `LIKE`), gráficos por mes
y por categoría, y sesión guardada en la base de datos.

## Requisitos

- Flutter **3.27 o superior** (`flutter --version`)
- Un celular Android con depuración USB, un emulador Android o Google Chrome

## Cómo ejecutar

1. Clonar el repositorio:

   ```bash
   git clone https://github.com/nadhiraatanacio-oss/Lab-SQLite-Lumi.git
   ```

2. Entrar a la carpeta:

   ```bash
   cd Lab-SQLite-Lumi
   ```

3. Descargar las dependencias (**obligatorio**, si no el código aparece con errores en rojo):

   ```bash
   flutter pub get
   ```

4. Ejecutar en el celular o emulador:

   ```bash
   flutter run
   ```

   O en el navegador:

   ```bash
   flutter run -d chrome
   ```

## Cuenta de prueba

| Correo | Contraseña |
|---|---|
| `demo@lumi.pe` | `1234` |

La cuenta demo se crea automáticamente la primera vez que se abre la app e incluye seis meses de
movimientos y metas de ejemplo. También se puede crear una cuenta nueva desde **Regístrate**.

## Base de datos

El archivo `lumi_finanzas.db` se crea en el dispositivo al iniciar la app. Tablas:

| Tabla | Descripción |
|---|---|
| `usuarios` | Cuentas (correo único, contraseña con hash SHA-256) |
| `sesion` | Usuario con la sesión abierta |
| `categorias` | Categorías de ingreso y gasto de cada usuario |
| `movimientos` | Ingresos y gastos (FK a usuarios y categorías) |
| `metas` | Metas de ahorro con su progreso |

Toda la lógica SQL está en `lib/data/db_helper.dart`.

## Estructura

```
lib/
├── main.dart          Rutas y tema global
├── theme/             Colores y estilos
├── data/              SQLite (db_helper), modelos y estado
├── utils/             Formato de dinero, fechas e íconos
├── widgets/           Componentes, gráficos e ilustraciones
└── screens/           Pantallas de la app
```

## Problemas comunes

- **Todo el código aparece en rojo**: falta ejecutar `flutter pub get`.
- **Siguen los errores después de `pub get`**: en VS Code, `Ctrl + Shift + P` → *Developer: Reload Window*.
- **Para empezar con la base de datos vacía**: desinstalar la app del celular y volver a ejecutar `flutter run`.

Las capturas de pantalla de la app están en `docs/capturas/`.
