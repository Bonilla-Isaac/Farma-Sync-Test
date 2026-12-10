# Droguería — Proyecto Integrador (Base de Datos I)

Sistema de base de datos para una droguería: inventario por lotes con vencimiento, ventas con control de medicamentos de control especial (recetas), pedidos a proveedores y pérdidas.

**Grupo:** `[COMPLETAR: integrantes]` · **Motor:** PostgreSQL 16+ · **Entrega vigente:** `entrega-final`

## Estructura

```
sql/        Migraciones numeradas (ejecutar en orden sobre base vacía)
  01_Esquema.sql    tablas, claves, restricciones, índices
  02_Datos.sql      datos semilla ficticios
  03_Procedimientos.sql  3 procedimientos (CALL) + 2 funciones auxiliares
  04_Triggers.sql   trigger de validación + trigger de auditoría
  05_Seguridad.sql  roles, privilegios mínimos, vistas de análisis
consultas/  consultas_join.sql (JOIN con su pregunta de negocio)
scripts/    reconstruir.sh · respaldo.sh · restaurar_prueba.sh
tests/      06 funcionalidad · 07/08 seguridad · 09 transacciones · 10/11 concurrencia
docs/       DOCUMENTACION_FINAL.md · NORMALIZACION.md · DICCIONARIO_DATOS.md · GUIA_SUSTENTACION.md · evidencias/
```

## Reconstruir y probar

```bash
cp .env.example .env     # completar contraseñas; .env NO se sube a Git
./scripts/reconstruir.sh
psql -d drogueria -f tests/06_Demo_Funcionalidad.sql
```

Respaldo y prueba de restauración: ver `docs/DOCUMENTACION_FINAL.md` §11.

## Reglas del repositorio

- Una migración aplicada no se edita: se corrige con la siguiente.
- Sin credenciales ni datos personales reales en el repositorio.
