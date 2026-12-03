Actividad 25--- 1. VERSIÓN
SELECT version();

-- 2. CONSULTA A: TRANSACCIONES DE ACCT-1001
SELECT *
FROM core.transactions
WHERE account_id = 'ACCT-1001'
  AND tx_timestamp >= '2025-09-01'
ORDER BY tx_timestamp DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM core.transactions
WHERE account_id = 'ACCT-1001'
  AND tx_timestamp >= '2025-09-01'
ORDER BY tx_timestamp DESC;

-- 3. CONSULTA B: CUENTAS ACTIVAS DE JOHN
SELECT *
FROM core.accounts
WHERE customer_id = 'John'
  AND is_active = true;

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM core.accounts
WHERE customer_id = 'John'
  AND is_active = true;

-- 4. CREAR ÍNDICES

CREATE INDEX idx_transactions_account_timestamp
ON core.transactions (account_id, tx_timestamp DESC);

CREATE INDEX idx_accounts_active
ON core.accounts (customer_id)
WHERE is_active = true;

ANALYZE core.transactions;
ANALYZE core.accounts;

-- 5. REPETIR CONSULTA A Y SU PLAN

SELECT *
FROM core.transactions
WHERE account_id = 'ACCT-1001'
  AND tx_timestamp >= '2025-09-01'
ORDER BY tx_timestamp DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM core.transactions
WHERE account_id = 'ACCT-1001'
  AND tx_timestamp >= '2025-09-01'
ORDER BY tx_timestamp DESC;

-- 6. REPETIR CONSULTA B Y SU PLAN

SELECT *
FROM core.accounts
WHERE customer_id = 'John'
  AND is_active = true;

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM core.accounts
WHERE customer_id = 'John'
  AND is_active = true;

