# Phase IV schema build

Connect as `dejoie_admin` to the project PDB, then run:

```sql
@database/ddl/01_create_tables.sql
@database/ddl/02_add_foreign_keys.sql
@database/ddl/03_create_indexes.sql
@database/ddl/04_create_views.sql
```

All business tables use the project data tablespace. Explicit indexes use the index
tablespace. Constraints are named, enabled, and validated. Oracle has no `ON UPDATE
CASCADE`; keys are stable and updates must be explicit.

The referential actions are intentionally different:

- deleting an invoice cascades to its invoice lines;
- deleting a customer sets the optional invoice customer reference to null;
- country and product parents use Oracle's default no-action behavior.
