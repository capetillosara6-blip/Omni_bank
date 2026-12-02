actividad 15 -- 1. Promedio y volumen acumulado por cuenta

SELECT
    a.account_number,
    t.transaction_id,
    t.tx_timestamp,
    t.amount AS importe,

    AVG(t.amount) OVER (
        PARTITION BY t.account_id
    ) AS promedio_por_cuenta,

    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS volumen_acumulado

FROM core.transactions AS t
JOIN core.accounts AS a
    ON a.account_id = t.account_id

ORDER BY
    a.account_number,
    t.tx_timestamp,
    t.transaction_id;


-- 2. Control de movimientos por cuenta

SELECT
    a.account_number,
    COUNT(t.transaction_id) AS cantidad_eventos,
    SUM(t.amount) AS volumen_bruto

FROM core.accounts AS a
LEFT JOIN core.transactions AS t
    ON t.account_id = a.account_id

GROUP BY
    a.account_id,
    a.account_number

ORDER BY a.account_number;


-- 3. Comprobar la cuenta ACCT-1001

SELECT
    a.account_number,
    t.transaction_id,
    t.tx_timestamp,
    t.amount AS importe,

    AVG(t.amount) OVER (
        PARTITION BY t.account_id
    ) AS promedio_por_cuenta,

    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS volumen_acumulado

FROM core.transactions AS t
JOIN core.accounts AS a
    ON a.account_id = t.account_id

WHERE a.account_number = 'ACCT-1001'

ORDER BY t.tx_timestamp, t.transaction_id;


-- 4. Comprobar el total de movimientos

SELECT
    COUNT(*) AS total_eventos
FROM core.transactions;