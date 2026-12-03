Actividad 24--- 1. CREAR LEDGER DE AUDITORÍA

CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
    event_id BIGSERIAL PRIMARY KEY,
    source_table TEXT NOT NULL,
    event_type TEXT NOT NULL,
    record_id UUID NOT NULL,
    payload JSONB NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Metadatos: event_id, source_table, event_type,
-- record_id y recorded_at.
-- payload: almacena old_balance y new_balance.


-- 2. COMPROBAR SALDO Y LEDGER

SELECT account_id, balance
FROM core.accounts
WHERE account_id = 'ACCT-3001';

SELECT *
FROM audit.universal_cdc_ledger
WHERE record_id = 'ACCT-3001'
  AND event_type = 'BALANCE_UPDATED';


-- 3. FUNCIÓN DE AUDITORÍA

CREATE OR REPLACE FUNCTION audit.log_balance_change()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.balance IS DISTINCT FROM NEW.balance THEN
        INSERT INTO audit.universal_cdc_ledger
        (source_table, event_type, record_id, payload)
        VALUES (
            'core.accounts',
            'BALANCE_UPDATED',
            NEW.account_id,
            jsonb_build_object(
                'old_balance', OLD.balance,
                'new_balance', NEW.balance
            )
        );
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- 4. CREAR TRIGGER

CREATE TRIGGER trg_balance_audit
AFTER UPDATE ON core.accounts
FOR EACH ROW
EXECUTE FUNCTION audit.log_balance_change();


-- 5. ACTUALIZAR ACCT-3001 UNA SOLA VEZ

UPDATE core.accounts
SET balance = 1
WHERE account_id = 'ACCT-3001'
  AND balance = 0;


-- 6. VERIFICAR EVENTO GENERADO

SELECT event_id, source_table, event_type,
       record_id, payload, recorded_at
FROM audit.universal_cdc_ledger
WHERE record_id = 'ACCT-3001'
  AND event_type = 'BALANCE_UPDATED';

