# EscuelaBelleza — sistema de gestión escolar (AX)

Sistema completo para una escuela de belleza y formación técnica: una **API REST en Laravel** (raíz del repositorio) y una **app móvil en Flutter** (carpeta [`app_movil/`](app_movil/)) para gestionar especialidades, materias, inscripciones, calificaciones, horarios, asistencias, justificantes y pagos, con permisos distintos para administrador, maestro y estudiante.

## Características

- Autenticación por tokens con **Laravel Sanctum** (`/login`, `/logout`, `/user`).
- 8 recursos REST completos (`apiResource`): `specialties`, `subjects`, `enrollments`, `grades`, `payments`, `excuses`, `attendances`, `schedules`.
- **Control de acceso por rol**: un maestro solo puede pasar lista o calificar en las materias que tiene asignadas; un estudiante solo consulta lo suyo.
- Respuestas uniformes con **API Resources** de Laravel.
- Estado de cuenta e historial de pagos del estudiante.
- *Seeders* con datos de prueba (usuarios por rol, especialidades, materias y alumnos).

## Tecnologías

| Parte | Herramientas |
| --- | --- |
| API | PHP 8.2, Laravel 12, Sanctum, Eloquent, MySQL / SQLite |
| App móvil | Flutter, Dart, Provider, Dio, Hive, flutter_secure_storage, fl_chart |

## App móvil (Flutter)

La app inicia sesión contra la API, guarda el token de forma segura y abre un panel distinto según el rol:

- **Administrador:** usuarios, especialidades y materias, supervisión académica, calificaciones, asistencias, justificantes, pagos y finanzas.
- **Maestro:** sus clases, horario, pase de lista, calificaciones y revisión de justificantes.
- **Estudiante:** inicio, situación académica, calificaciones, justificantes, estado de cuenta y perfil.

Para correrla, levanta la API y ajusta `baseUrl` en `app_movil/lib/core/api_constants.dart` (`10.0.2.2` apunta a tu computadora desde el emulador de Android):

```bash
cd app_movil
flutter pub get
flutter run
```

## Ejecutar la API en local

```bash
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan serve
```

Usuarios de prueba creados por el seeder:

| Rol | Correo | Contraseña |
| --- | --- | --- |
| Administrador | `admin@ax.com` | `admin123` |
| Maestro | `maestro@ax.com` | `maestro123` |
| Estudiante | `alumno@ax.com` | `password123` |

## Endpoints principales

| Método | Ruta | Descripción |
| --- | --- | --- |
| POST | `/api/login` | Devuelve un token de acceso |
| GET | `/api/user` | Usuario autenticado |
| GET/POST/PUT/DELETE | `/api/{recurso}` | CRUD de cada recurso (requiere token) |
