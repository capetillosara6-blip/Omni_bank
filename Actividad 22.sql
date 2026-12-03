Actividad 22-CREATE OR REPLACE FUNCTION core.fn_customer_gross(p_customer_id UUID)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(t.amount), 0)
    INTO total
    FROM core.accounts a
    JOIN core.transactions t ON a.account_id = t.account_id
    WHERE a.customer_id = p_customer_id;

    RETURN total;
END;
$$;


-- Probar con John y Humberto
SELECT core.fn_customer_gross(customer_id)
FROM core.customers
WHERE first_name IN ('John', 'Humberto');


-- Comprobar con una consulta directa
SELECT
    c.first_name,
    COALESCE(SUM(t.amount), 0) AS volumen
FROM core.customers c
LEFT JOIN core.accounts a ON c.customer_id = a.customer_id
LEFT JOIN core.transactions t ON a.account_id = t.account_id
WHERE c.first_name IN ('John', 'Humberto')
GROUP BY c.customer_id, c.first_name;