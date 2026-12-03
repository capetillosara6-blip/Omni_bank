Actividad 16 -- 1. Contar eventos antes de cargar
SELECT COUNT(*) FROM core.transactions;

-- 2. Cargar los dos eventos de octubre
INSERT INTO core.transactions
(transaction_id, account_id, tx_type, amount, tx_timestamp, description)
VALUES
('10000000-0000-0000-0000-000000000005',
 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
 'WITHDRAWAL', 75, '2026-10-01 10:00:00+00',
 'Retiro histórico de octubre'),
('10000000-0000-0000-0000-000000000006',
 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
 'DEPOSIT', 125, '2026-10-02 10:00:00+00',
 'Depósito histórico de octubre')
ON CONFLICT (transaction_id) DO NOTHING;

-- 3. Contar eventos después de cargar
SELECT COUNT(*) FROM core.transactions;

-- 4. Ranking por cuenta activa
WITH volumen AS (
    SELECT a.account_id, a.account_number, a.currency_type,
           COALESCE(SUM(t.amount), 0) AS total
    FROM core.accounts a
    LEFT JOIN core.transactions t ON a.account_id = t.account_id
    WHERE a.is_active = TRUE
    GROUP BY a.account_id, a.account_number, a.currency_type
)
SELECT account_number, currency_type, total,
       DENSE_RANK() OVER (
           PARTITION BY currency_type ORDER BY total DESC
       ) AS ranking,
       NTILE(4) OVER (
           PARTITION BY currency_type ORDER BY total DESC, account_number
       ) AS grupo
FROM volumen;