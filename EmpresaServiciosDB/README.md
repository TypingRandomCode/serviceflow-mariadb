# Empresa Servicios — Relational Database Design (MariaDB / SQL)

A relational database project modeling a **B2B Services Company** that provides both **staffing (`Personal`)** and **project delivery (`Proyectos`)** to client companies. Built with **MariaDB**, featuring normalized tables, entity specialization, transactional stored procedures, custom functions, integrity triggers, and analytical views.

## Entity-Relationship Diagram

```mermaid
erDiagram
    EMPRESA ||--o{ SERVICIO : contracts
    PERSONAL ||--o{ SERVICIO : assigned_to
    PROYECTO ||--o{ SERVICIO : delivered_for
    PERSONAL ||--o{ DIRECTIVO : manages
    PERSONAL ||--o{ DIRECTIVO : reports_to
    PERSONAL ||--o{ PARTICIPA : works_on
    PROYECTO ||--o{ PARTICIPA : includes
    PROYECTO ||--o| PRO_DESARROLLO : specializes_as
    PROYECTO ||--o| PRO_ESTRATEGICO : specializes_as
    DIRECTIVO ||--o{ PRO_ESTRATEGICO : oversees

    EMPRESA {
        varchar NIF PK
        varchar Nombre
        varchar Telefono
    }
    PERSONAL {
        int cod_Asignacion PK
        varchar Nombre
        varchar Apellido
        varchar Actividad
        varchar Especialidad
    }
    PROYECTO {
        int Cod_Proyecto PK
        varchar Nombre
        decimal Esfuerzo
    }
    SERVICIO {
        int Codigo_servicio PK
        varchar NIF_empresa FK
        decimal Precio_mes
        enum Tipo_servicio
        int cod_Asignacion FK
        int Cod_Proyecto FK
    }
```

## Database Objects

- **8 Normalized Tables (`sql/01_schema.sql`):**
  - Core entities: `empresa`, `personal`, `proyecto`, `servicio`.
  - Specialization & M:N relationships: `directivo`, `pro_desarrollo`, `pro_estrategico`, `participa`.
  - Secondary indexes on frequently queried columns (`Nombre`, `Apellido`, `Especialidad`, `Presupuesto`, `Tipo_servicio`, `Precio_mes`).
- **Seed Dataset (`sql/02_seed_data.sql`):** Realistic sample data (~100 records per main entity).
- **10 Views (`sql/03_views.sql`):** Business metrics such as `vista_resumen_general`, `vista_empresas_alto_valor`, `vista_jerarquia_directivos`, `vista_precio_medio_servicios`, and `vista_participacion_proyectos`.
- **10 Stored Procedures (`sql/04_routines_and_triggers.sql`):** Transactional CRUD and reporting procedures (`START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SQLEXCEPTION` handlers, and `SIGNAL SQLSTATE '45000'`).
- **10 Stored Functions (`sql/04_routines_and_triggers.sql`):** Reusable aggregations and lookups (e.g., `fn_coste_mensual_empresa`, `fn_dedicacion_total_empleado`).
- **2 Integrity Triggers (`sql/04_routines_and_triggers.sql`):** `TR_SERVICIO_INSERT_INTEGRITY` and `TR_SERVICIO_UPDATE_INTEGRITY` enforce exclusive-arc integrity between `'Personal'` and `'Proyectos'` service types.

## Quick Start with Docker

```bash
# Start MariaDB and automatically initialize schema, seed data, views, and routines
docker compose up -d
```

Once running, connect on `localhost:3306` (user `root`, password `rootpassword`, database `empresa_servicios`) using DBeaver, HeidiSQL, or the MariaDB CLI.

Alternatively, you can execute the scripts manually in order (`01_schema.sql` → `02_seed_data.sql` → `03_views.sql` → `04_routines_and_triggers.sql`) on any MariaDB/MySQL server.
