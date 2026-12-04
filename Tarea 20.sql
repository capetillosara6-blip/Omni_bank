Tarea 20--- 1. Control del catálogo real
WITH RECURSIVE recorrido AS (
    SELECT unit_id, parent_unit_id, 0 AS depth
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT u.unit_id, u.parent_unit_id, r.depth + 1
    FROM core.review_units u
    JOIN recorrido r ON u.parent_unit_id = r.unit_id
)
CYCLE unit_id SET is_cycle USING ruta
SELECT
    COUNT(*) AS visited_rows,
    MAX(depth) AS max_depth,
    COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM recorrido;


-- 2. Control con datos de prueba
WITH RECURSIVE enlaces(origen, destino) AS (
    VALUES (1,2), (2,3), (3,1), (1,4)
),
recorrido(nodo, depth) AS (
    SELECT 1, 0

    UNION ALL

    SELECT destino, depth + 1
    FROM recorrido
    JOIN enlaces ON origen = nodo
)
CYCLE nodo SET is_cycle USING ruta
SELECT
    COUNT(*) AS visited_rows,
    MAX(depth) AS max_depth,
    COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM recorrido;