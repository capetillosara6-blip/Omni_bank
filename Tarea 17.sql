Tarea 17 WITH reporte_omnibank AS (
    SELECT
        account_id,
        transaction_id,
        tx_timestamp,
        amount,

        -- Acumulado por filas: orden total y determinista.
        SUM(amount) OVER (
            PARTITION BY account_id
            ORDER BY tx_timestamp, transaction_id
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS acumulado_rows,

        -- Acumulado por marca temporal: los eventos con la
        -- misma marca comparten el mismo marco RANGE.
        SUM(amount) OVER (
            PARTITION BY account_id
            ORDER BY tx_timestamp
            RANGE BETWEEN UNBOUNDED PRECEDING
                      AND CURRENT ROW
        ) AS acumulado_range

    FROM core.transactions
    WHERE bank_name = 'OmniBank'
),

pares_diagnosticos (
    id,
    tx_timestamp,
    amount
) AS (
    VALUES
        (1, TIMESTAMP '2026-10-16 10:00:00', 10),
        (2, TIMESTAMP '2026-10-16 10:00:00', 20),
        (3, TIMESTAMP '2026-10-16 11:00:00', 30)
),