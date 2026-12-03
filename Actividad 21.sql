Actividad 21- -- 1. Crear esquema
CREATE SCHEMA IF NOT EXISTS analytics;

-- 2. Vista de actividad por cuenta
CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT
    a.account_id,
    a.account_number,
    COALESCE(COUNT(t.transaction_id), 0) AS tx_count,
    COALESCE(SUM(t.amount), 0) AS gross_volume
FROM core.accounts a
LEFT JOIN core.transactions t
    ON a.account_id = t.account_id
GROUP BY a.account_id, a.account_number;


-- 3. Vista materializada mensual
CREATE MATERIALIZED VIEW analytics.mv_monthly_account_volume AS
SELECT
    account_id,
    DATE_TRUNC('month', tx_timestamp) AS month,
    COUNT(*) AS tx_count,
    SUM(amount) AS gross_volume
FROM core.transactions
GROUP BY account_id, DATE_TRUNC('month', tx_timestamp);


-- 4. Índice único
CREATE UNIQUE INDEX idx_monthly_account
ON analytics.mv_monthly_account_volume (account_id, month);


-- 5. Comprobar resultados
SELECT * FROM analytics.vw_customer_activity;

SELECT * FROM analytics.mv_monthly_account_volume;

SELECT SUM(tx_count), SUM(gross_volume)
FROM analytics.mv_monthly_account_volume;


-- 6. Actualizar vista materializada
REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_monthly_account_volume;