-- ══════════════════════════════════════════
-- RetailChain — UNION y UNION ALL
-- Autor: Micaela Vincenzetti
-- Fecha: 2026-12-05
-- ══════════════════════════════════════════


-- ── CONSULTA 1: UNION ────────────────────
-- Reporte de Catálogo Unificado
-- Pregunta de negocio: ¿Qué productos únicos comercializa
-- la empresa en toda su red de sucursales?
-- Operador: UNION (elimina filas completamente duplicadas)
-- Se excluye stock a propósito: el catálogo describe QUÉ se vende, no cuánto hay.
-- Si se incluyera stock, las filas de 103, 104 y 106 serían distintas entre
-- sucursales (distinto stock) y UNION no eliminaría ninguna.
-- Esperado: 11 filas.
SELECT id_producto, nombre_producto, categoria
FROM inventario_sucursal_norte
UNION
SELECT id_producto, nombre_producto, categoria
FROM inventario_sucursal_sur
ORDER BY id_producto;


-- ── CONSULTA 2: UNION ALL ────────────────
-- Auditoría de Stock Total
-- Pregunta de negocio: ¿Cuántos registros físicos de stock
-- existen en total entre ambas sucursales?
-- Operador: UNION ALL (mantiene todos los registros incluyendo duplicados)
-- Se agrega la sucursal de origen para poder auditar cada registro.
-- Esperado: 14 filas.
SELECT 'Norte' AS sucursal, id_producto, nombre_producto, categoria, stock
FROM inventario_sucursal_norte
UNION ALL
SELECT 'Sur'   AS sucursal, id_producto, nombre_producto, categoria, stock
FROM inventario_sucursal_sur
ORDER BY id_producto, sucursal;

-- Consulta 2b (complemento): unidades físicas totales de la cadena.
-- Esperado: 200 (100 en Norte + 100 en Sur).
SELECT SUM(stock) AS unidades_totales
FROM (
    SELECT stock FROM inventario_sucursal_norte
    UNION ALL
    SELECT stock FROM inventario_sucursal_sur
) AS todos_los_registros;


-- ── CONSULTA 3: COMPARACIÓN DE RESULTADOS ─
-- Ejecutá estas dos consultas para comparar cuántas filas
-- devuelve cada operador y explicá la diferencia en tu README.
-- Ambas usan las mismas 3 columnas para que la comparación sea justa.
-- Esperado: 11 con UNION y 14 con UNION ALL (UNION elimina 103, 104 y 106 repetidos).
SELECT COUNT(*) AS filas_union
FROM (
    SELECT id_producto, nombre_producto, categoria FROM inventario_sucursal_norte
    UNION
    SELECT id_producto, nombre_producto, categoria FROM inventario_sucursal_sur
) AS resultado_union;

SELECT COUNT(*) AS filas_union_all
FROM (
    SELECT id_producto, nombre_producto, categoria FROM inventario_sucursal_norte
    UNION ALL
    SELECT id_producto, nombre_producto, categoria FROM inventario_sucursal_sur
) AS resultado_union_all;
