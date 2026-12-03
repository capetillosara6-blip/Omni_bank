Actividad 17 WITH movimientos_ordenados AS (
    SELECT
        account_id,
        transaction_id,
        tx_timestamp,
        importe,

        -- Suma de las dos filas más recientes hasta el evento actual.
        SUM(importe) OVER (
            PARTITION BY account_id
            ORDER BY tx_timestamp, transaction_id
            ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
        ) AS suma_movil,

        -- Promedio de todas las observaciones de la cuenta,
        -- excluyendo la fila actual.
        AVG(importe) OVER (
            PARTITION BY account_id
            ORDER BY tx_timestamp, transaction_id
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND UNBOUNDED FOLLOWING
            EXCLUDE CURRENT ROW
        ) AS promedio_otras_observaciones

    FROM core.movimientos
)

SELECT
    account_id,
    transaction_id,
    tx_timestamp,
    importe,
    suma_movil,
    promedio_otras_observaciones
FROM movimientos_ordenados
ORDER BY
    account_id,
    tx_timestamp,
    transaction_id;