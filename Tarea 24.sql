Tarea 24--- 1. FUNCIÓN PARA PROTEGER EL HISTORIAL

CREATE OR REPLACE FUNCTION audit.prevent_transaction_changes()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'HISTORIAL INMUTABLE: no se permite UPDATE ni DELETE de movimientos históricos';
END;
$$ LANGUAGE plpgsql;

-- 2. CREAR TRIGGER

CREATE TRIGGER trg_immutable_transactions
BEFORE UPDATE OR DELETE ON core.transactions
FOR EACH ROW
EXECUTE FUNCTION audit.prevent_transaction_changes();

-- 3. CONSULTAR MOVIMIENTO ORIGINAL

SELECT transaction_id, amount, tx_type, account_id
FROM core.transactions
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

-- 4. INTENTAR MODIFICAR IMPORTE (ERROR ESPERADO)

DO $$
BEGIN
    UPDATE core.transactions
    SET amount = 200
    WHERE transaction_id = '10000000-0000-0000-0000-000000000001';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'UPDATE rechazado: %', SQLERRM;
END;
$$;

-- Comprobar que sigue en 150

SELECT transaction_id, amount, tx_type, account_id
FROM core.transactions
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

-- 5. INTENTAR ELIMINAR (ERROR ESPERADO)

DO $$
BEGIN
    DELETE FROM core.transactions
    WHERE transaction_id = '10000000-0000-0000-0000-000000000001';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'DELETE rechazado: %', SQLERRM;
END;
$$;

-- Comprobar nuevamente que la fila permanece

SELECT transaction_id, amount, tx_type, account_id
FROM core.transactions
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

-- 6. VERIFICAR LEDGER DE AUDITORÍA

SELECT event_id, source_table, event_type,
       record_id, payload, recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED';
