Tarea 19
WITH RECURSIVE linaje AS (
    SELECT unit_id, parent_unit_id, unit_name, 0 AS profundidad
    FROM core.review_units
    WHERE unit_id = 4

    UNION ALL

    SELECT u.unit_id, u.parent_unit_id, u.unit_name,
           l.profundidad + 1
    FROM core.review_units u
    JOIN linaje l ON u.unit_id = l.parent_unit_id
)
SELECT unit_id, unit_name, profundidad
FROM linaje
ORDER BY profundidad;