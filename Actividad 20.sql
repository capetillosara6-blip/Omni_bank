Actividad 20 
WITH RECURSIVE hierarchy AS (
    SELECT unit_id, parent_unit_id, unit_name, 0 AS depth
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT u.unit_id, u.parent_unit_id, u.unit_name, h.depth + 1
    FROM core.review_units u
    JOIN hierarchy h ON u.parent_unit_id = h.unit_id
)
CYCLE unit_id SET is_cycle USING route
SELECT unit_id, unit_name, depth, route, is_cycle,
       COUNT(*) OVER () AS total_units,
       MAX(depth) OVER () AS max_depth
FROM hierarchy
ORDER BY depth, unit_id;
WITH RECURSIVE
edges(from_node, to_node) AS (
    VALUES (1, 2), (2, 3), (3, 1), (1, 4)
),
walk(node, depth) AS (
    SELECT 1, 0

    UNION ALL

    SELECT e.to_node, w.depth + 1
    FROM walk w
    JOIN edges e ON e.from_node = w.node
)
CYCLE node SET is_cycle USING route
SELECT node, depth, route, is_cycle
FROM walk
ORDER BY depth, node;