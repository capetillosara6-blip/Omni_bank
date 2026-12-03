Actividad 26--- 1. Revisar ledger
SELECT event_type, payload, recorded_at
FROM audit.universal_cdc_ledger;

-- 2. Crear índices
CREATE INDEX idx_payload ON audit.universal_cdc_ledger USING GIN(payload);
CREATE INDEX idx_fecha ON audit.universal_cdc_ledger USING BRIN(recorded_at);
CREATE INDEX idx_texto ON core.transactions USING GIN(to_tsvector('spanish', description));

-- 3. Tabla de períodos e índice GiST
CREATE TABLE IF NOT EXISTS audit.review_windows (
    window_id BIGSERIAL PRIMARY KEY,
    review_period TSTZRANGE NOT NULL
);

INSERT INTO audit.review_windows(review_period)
SELECT tstzrange('2026-09-01','2026-10-01','[)')
WHERE NOT EXISTS (SELECT 1 FROM audit.review_windows);

CREATE INDEX idx_periodo ON audit.review_windows USING GIST(review_period);

-- 4. Búsquedas
SELECT * FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';

SELECT * FROM audit.universal_cdc_ledger
WHERE recorded_at >= '2026-09-01' AND recorded_at < '2026-10-01';

SELECT * FROM core.transactions
WHERE to_tsvector('spanish',description) @@ plainto_tsquery('spanish','depósito');

SELECT * FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15';