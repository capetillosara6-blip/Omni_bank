Tarea 23--- Procedimiento de retiro
CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(
    p_account_id uuid,
    p_amount numeric
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Importe inválido';
    END IF;

    UPDATE core.accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id
      AND status = 'ACTIVE'
      AND balance >= p_amount;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Cuenta inválida o fondos insuficientes';
    END IF;

    INSERT INTO core.transactions(account_id, tx_type, amount)
    VALUES (p_account_id, 'WITHDRAWAL', p_amount);
END;
$$;

-- Prueba válida reversible
BEGIN;

CALL core.prc_record_withdrawal(
    (SELECT account_id FROM core.accounts
     WHERE account_number = 'ACCT-1001'),
    25
);

SELECT balance FROM core.accounts
WHERE account_number = 'ACCT-1001';

ROLLBACK;

-- Verificar saldo restaurado
SELECT balance FROM core.accounts
WHERE account_number = 'ACCT-1001';