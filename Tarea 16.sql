Tarea 16 -- 1. Volumen mensual por cuenta y mes
WITH mensual AS (
    SELECT
        account_id,
        DATE_TRUNC('month', tx_timestamp) AS mes,
        SUM(amount) AS volumen
    FROM core.transactions
    GROUP BY account_id, DATE_TRUNC('month', tx_timestamp)
)
SELECT
    account_id,
    mes,
    volumen,
    LAG(mes) OVER (
        PARTITION BY account_id ORDER BY mes
    ) AS mes_anterior,
    LAG(volumen) OVER (
        PARTITION BY account_id ORDER BY mes
    ) AS volumen_anterior
FROM mensual
ORDER BY account_id, mes;


-- 2. Comprobar los grupos por mes
SELECT
    DATE_TRUNC('month', tx_timestamp) AS mes,
    COUNT(DISTINCT account_id) AS cuentas,
    SUM(amount) AS volumen
FROM core.transactions
GROUP BY DATE_TRUNC('month', tx_timestamp)
ORDER BY mes;