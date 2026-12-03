Actividad 19
CREATE TABLE IF NOT EXISTS core.review_units (
    unit_id INTEGER PRIMARY KEY,
    parent_unit_id INTEGER REFERENCES core.review_units(unit_id),
    unit_name TEXT NOT NULL
);

INSERT INTO core.review_units VALUES
(1, NULL, 'Central'),
(2, 1, 'Revisión norte'),
(3, 1, 'Revisión sur'),
(4, 2, 'Equipo de cuentas')
ON CONFLICT (unit_id) DO NOTHING;

WITH RECURSIVE hierarchy AS (
    SELECT unit_id, parent_unit_id, unit_name, 0 AS depth,
           ARRAY[unit_id] AS path
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT u.unit_id, u.parent_unit_id, u.unit_name,
           h.depth + 1, h.path || u.unit_id
    FROM core.review_units u
    JOIN hierarchy h ON u.parent_unit_id = h.unit_id
)
SELECT unit_id, unit_name, parent_unit_id, depth, path
FROM hierarchy
ORDER BY depth, unit_id;