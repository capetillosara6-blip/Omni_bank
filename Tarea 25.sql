Tarea 25--- 1. ÍNDICE PARCIAL DE RETIROS
CREATE INDEX idx_withdrawals
ON core.transactions (customer_id)
WHERE tx_type = 'WITHDRAWAL' AND amount >= 50;

-- Consultar retiros de John
SELECT *
FROM core.transactions
WHERE customer_id = 'John'
  AND tx_type = 'WITHDRAWAL'
  AND amount >= 50;

-- Plan de ejecución
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM core.transactions
WHERE customer_id = 'John'
  AND tx_type = 'WITHDRAWAL'
  AND amount >= 50;


-- 2. ÍNDICE PARCIAL DE CUENTAS ACTIVAS
CREATE INDEX idx_active_accounts
ON core.accounts (customer_id, account_id)
WHERE is_active = true;

-- Consultar ACCT-1001
SELECT *
FROM core.accounts
WHERE account_id = 'ACCT-1001'
  AND is_active = true;

-- Plan de ejecución
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM core.accounts
WHERE account_id = 'ACCT-1001'
  AND is_active = true;

-- 3. ACTUALIZAR ESTADÍSTICAS
ANALYZE core.transactions;
ANALYZE core.accounts;