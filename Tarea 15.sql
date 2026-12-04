Tarea 15 -- Medias por cuenta y moneda, con volumen acumulado

SELECT
    a.account_number,
    a.currency_type,
    t.transaction_id,
    t.tx_timestamp,
    t.amount,

    AVG(t.amount) OVER (
        PARTITION BY t.account_id
    ) AS promedio_cuenta,

    AVG(t.amount) OVER (
        PARTITION BY a.currency_type
    ) AS promedio_moneda,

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


-- Control 1: promedio de ACCT-1001 (esperado: 100)

SELECT AVG(t.amount) AS promedio_acct_1001
FROM core.transactions AS t
JOIN core.accounts AS a
    ON a.account_id = t.account_id
WHERE a.account_number = 'ACCT-1001';


-- Control 2: promedio de los cuatro eventos USD (esperado: 200)

SELECT AVG(t.amount) AS promedio_eventos_usd
FROM core.transactions AS t
JOIN core.accounts AS a
    ON a.account_id = t.account_id
WHERE a.currency_type = 'USD';