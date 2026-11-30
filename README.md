# Coliseo Fitness Club

App móvil **nativa en Flutter** + API REST en **Spring Boot** + base de datos **MySQL** para un gimnasio.
Membresía mensual de 30 días ($600). Roles: CLIENTE y ADMIN (el admin da de alta a los clientes; contraseña inicial 123456).

```
backend/    API REST (Spring Boot 3, JPA, Spring Security + JWT, Swagger)
mobile/     App Flutter (cliente y administrador)
database/   Script SQL del esquema
docs/       Figma, diagrama ER, capturas
```

## Cómo correrlo
1. **Backend**: `cd backend` y
   `mvn spring-boot:run "-Dspring-boot.run.profiles=h2"` (base en memoria, sin instalar MySQL).
   Con MySQL define antes las variables de entorno `DB_USER`, `DB_PASSWORD` y `JWT_SECRET`. Nunca subas contraseñas al repositorio.
   Swagger: http://localhost:8080/swagger-ui.html
2. **App**: sigue `mobile/README.md` (flutter pub get y flutter run).

## Usuarios de prueba (solo desarrollo)
| Rol | Correo | Contraseña |
|---|---|---|
| Admin | admin@coliseo.com | admin123 |
| Cliente | carlos@coliseo.com | 123456 |

Son datos semilla para demostración; en una versión final no deben mostrarse en la app (ver "Mejoras pendientes").

## Flujo de trabajo en Git
- Ramas: `main` (estable) ← `develop` ← `feature/*`.
- Cada tarea tiene un Issue; se trabaja en una rama, con un commit por pieza (`tipo(área): descripción (#N)`), y se abre un Pull Request hacia `develop`.
- El PR lo revisa y aprueba el compañero; nadie aprueba su propio PR. Los merges se hacen con merge commit (sin squash).
- De `develop` a `main` solo cuando algo funciona completo (release `v1.0.0`).

## Mejoras pendientes
- Mostrar los botones de usuarios de prueba del login solo en modo debug (`kDebugMode`).
- Pruebas de integración de la API y más pruebas de widgets en la app.

## Equipo
- Mario (MarioSlopez) y Diego (DiegoLV117).
