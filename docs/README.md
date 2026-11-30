# Documentación · Coliseo Fitness Club

## Prototipo en Figma

Prototipo móvil interactivo (iPhone 390 × 844) con 8 pantallas y 2 ventanas emergentes, para los roles Cliente y Administrador.

- **Archivo de Figma:** https://www.figma.com/design/6VF52x1rpbBA3226f6R042/
- Para navegarlo: abrir el archivo y pulsar **Present (▶)**.

| # | Pantalla | Rol |
|---|---|---|
| 01 | Login | Ambos |
| 02 | Inicio del cliente | Cliente |
| 03 | Mi rutina | Cliente |
| 04 | Registro de entrenamiento | Cliente |
| 05 | Mi progreso | Cliente |
| 06 | Perfil y membresía | Cliente |
| 07 | Lista de clientes | Administrador |
| 08 | Detalle del cliente | Administrador |
| — | Overlays: Registrar pago y Nuevo cliente | Administrador |

### Capturas

| Login | Inicio | Mi rutina | Registro |
|---|---|---|---|
| ![Login](figma/01-login.png) | ![Inicio](figma/02-inicio.png) | ![Mi rutina](figma/03-rutina.png) | ![Registro](figma/04-registro.png) |

| Mi progreso | Perfil | Clientes (admin) | Detalle (admin) |
|---|---|---|---|
| ![Progreso](figma/05-progreso.png) | ![Perfil](figma/06-perfil.png) | ![Clientes](figma/07-admin-clientes.png) | ![Detalle](figma/08-admin-detalle.png) |

## Diagrama entidad-relación

Generado en dbdiagram.io a partir de `database/schema.sql` (9 tablas).

![Diagrama ER](diagrama-er.png)