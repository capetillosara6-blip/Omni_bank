Actividad 23--- 1.
CREATE OR REPLACE FUNCTION core.fn_signed_amount(
    p_type core.tipo_transaccion,
    p_amount numeric
)
RETURNS numeric
LANGUAGE sql
IMMUTABLE STRICT
AS $$
    SELECT CASE
        WHEN p_type = 'DEPOSIT' THEN p_amount
        WHEN p_type IN ('WITHDRAWAL', 'TRANSFER') THEN -p_amount
    END;
$$;

SELECT
    core.fn_signed_amount('DEPOSIT', 25) AS deposito,
    core.fn_signed_amount('WITHDRAWAL', 5) AS retiro;


-- 2. Procedimiento de depósito
CREATE OR REPLACE PROCEDURE core.prc_record_deposit(
    p_account_id uuid,
    p_amount numeric
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'El importe debe ser positivo';
    END IF;

    UPDATE core.accounts
    SET balance = balance + p_amount
    WHERE account_id = p_account_id
      AND status = 'ACTIVE';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Cuenta inexistente o inactiva';
    END IF;

    INSERT INTO core.transactions(account_id, tx_type, amount)
    VALUES (p_account_id, 'DEPOSIT', p_amount);
END;
$$;


-- 3. Prueba reversible
SELECT balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';

BEGIN;

CALL core.prc_record_deposit(
    (SELECT account_id FROM core.accounts
     WHERE account_number = 'ACCT-1001'),
    25
);

-- Verificar depósito
SELECT balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';

SELECT tx_type, amount
FROM core.transactions t
JOIN core.accounts a USING (account_id)
WHERE a.account_number = 'ACCT-1001'
ORDER BY transaction_id DESC
LIMIT 1;

ROLLBACK;

SELECT balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';

SELECT COUNT(*) AS total_eventos
FROM core.transactions t
JOIN core.accounts a USING (account_id)
WHERE a.account_number = 'ACCT-1001';