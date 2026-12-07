# EscuelaBelleza — API de gestión escolar (AX)

API REST para una escuela de belleza y formación técnica: especialidades, materias, inscripciones, calificaciones, horarios, asistencias, justificantes y pagos, con permisos distintos para administrador, maestro y estudiante.

## Características

- Autenticación por tokens con **Laravel Sanctum** (`/login`, `/logout`, `/user`).
- 8 recursos REST completos (`apiResource`): `specialties`, `subjects`, `enrollments`, `grades`, `payments`, `excuses`, `attendances`, `schedules`.
- **Control de acceso por rol**: un maestro solo puede pasar lista o calificar en las materias que tiene asignadas; un estudiante solo consulta lo suyo.
- Respuestas uniformes con **API Resources** de Laravel.
- Estado de cuenta e historial de pagos del estudiante.
- *Seeders* con datos de prueba (usuarios por rol, especialidades, materias y alumnos).

## Tecnologías

PHP 8.2 · Laravel 12 · Sanctum · Eloquent · MySQL / SQLite

## Ejecutar en local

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
