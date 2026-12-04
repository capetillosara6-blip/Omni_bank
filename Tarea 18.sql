Tarea 18.

-- 1. Subtotales con CUBE
SELECT
    currency,
    account_type,
    SUM(balance) AS total_balance,
    GROUPING(currency) AS grupo_moneda,
    GROUPING(account_type) AS grupo_tipo
FROM core.accounts
WHERE is_active = TRUE
GROUP BY CUBE(currency, account_type)
ORDER BY grupo_moneda, grupo_tipo;


-- 2. Comprobar el total de balances
SELECT SUM(balance) AS total_balance
FROM core.accounts
WHERE is_active = TRUE;