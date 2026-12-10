-- 07_DEMO_SEGURIDAD_analista.sql — se ejecuta conectado COMO analista_drogueria
--   PGPASSWORD="$ANALISTA_DB_PASSWORD" psql -h localhost -U analista_drogueria -d drogueria -f tests/07_Demo_Seguridad_analista.sql
\echo '--- tabla base con datos personales (debe fallar) ---'
SELECT * FROM personas LIMIT 1;
\echo '--- ventas base (debe fallar) ---'
SELECT * FROM ventas LIMIT 1;
\echo '--- escribir en una tabla (debe fallar) ---'
INSERT INTO productos (referencia, nombre_comercial, precio) VALUES ('X-1', 'Intruso', 1);
\echo '--- bitácora de auditoría (debe fallar) ---'
SELECT * FROM auditoria_precios;
\echo '--- vista de ventas (OK, sin nombres, correos, teléfonos ni EPS) ---'
SELECT id_venta, cargo_vendedor, cliente_anonimo, nombre_comercial, tipo_producto, subtotal, con_receta
  FROM v_ventas_analisis ORDER BY id_venta, nombre_comercial LIMIT 5;
\echo '--- vista de inventario (OK) ---'
SELECT referencia, stock_vendible, lotes_vencen_en_60_dias, proximo_vencimiento
  FROM v_inventario_estado WHERE stock_total > 0 ORDER BY referencia LIMIT 5;
