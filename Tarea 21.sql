Tarea 21--- 1. Comprobar que está poblada
SELECT ispopulated
FROM pg_matviews
WHERE matviewname = 'mv_monthly_account_volume';

-- 2. Comprobar el índice único
SELECT indexdef
FROM pg_indexes
WHERE indexname = 'idx_monthly_account';

-- 3. Refrescar la vista
REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_monthly_account_volume;

-- 4. Resumen mensual de la vista materializada
SELECT
    month,
    SUM(tx_count) AS eventos,
    SUM(gross_volume) AS volumen
FROM analytics.mv_monthly_account_volume
GROUP BY month
ORDER BY month;

-- 5. Comprobar directamente los movimientos
SELECT
    DATE_TRUNC('month', tx_timestamp) AS month,
    COUNT(*) AS eventos,
    SUM(amount) AS volumen
FROM core.transactions
GROUP BY month
ORDER BY month;

-- 6. Comprobar la vista normal
SELECT COUNT(*) AS total_cuentas
FROM analytics.vw_customer_activity;