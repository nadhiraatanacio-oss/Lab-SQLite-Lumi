# Lumi · Finanzas personales con SQLite

App de Flutter que guarda todo de forma **local con SQLite** (`sqflite`), sin APIs ni internet.

- Registro e inicio de sesión (contraseñas con SHA-256, sesión guardada en SQLite)
- Movimientos (ingresos/gastos): crear, editar, eliminar (deslizar + deshacer), filtrar y buscar
- Análisis: barras de 6 meses y dona por categoría (`SUM` + `GROUP BY`)
- Metas de ahorro con abonos/retiros
- CRUD de categorías y perfil (nombre, contraseña, moneda, cerrar sesión, eliminar cuenta)

## Ejecutar

```bash
flutter pub get
flutter run              # celular o emulador Android
flutter run -d chrome    # navegador (SQLite en WebAssembly)
```

Cuenta demo: `demo@lumi.pe` / `1234`

Las capturas están en `docs/capturas/`.
