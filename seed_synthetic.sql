-- Kura #19: 15 sensör, 120 alarm ve 500 LLM çağrısı üretir.
-- TAMAMI SENTETİK TEST VERİSİDİR; gerçek depo ölçümü değildir.
-- schema.sql dosyasından sonra çalıştırın.

INSERT INTO sensors (region, sensor_type, installed_at, is_active)
SELECT
    (ARRAY['Depo A', 'Depo B', 'Soğuk Oda', 'Yükleme Alanı'])[((g - 1) % 4) + 1],
    (ARRAY['temperature', 'humidity', 'vibration'])[((g - 1) % 3) + 1],
    TIMESTAMPTZ '2025-01-01 08:00:00+03' + (g * INTERVAL '3 days'),
    (g % 13 <> 0)
FROM generate_series(1, 15) AS g;

INSERT INTO alarms (sensor_id, alarm_type, severity, alarm_time, description)
SELECT
    ((g - 1) % 15) + 1,
    (ARRAY['temperature_high', 'humidity_deviation', 'vibration_spike', 'connectivity_loss'])[((g - 1) % 4) + 1],
    ((g - 1) % 5) + 1,
    TIMESTAMPTZ '2026-01-01 00:00:00+03' + (g * INTERVAL '5 hours'),
    'Sentetik test alarmı #' || g
FROM generate_series(1, 120) AS g;

INSERT INTO summary_calls
    (alarm_id, model_name, input_tokens, output_tokens, latency_ms, cost_usd, call_status, called_at)
SELECT
    CASE WHEN g % 37 = 0 THEN NULL ELSE ((g - 1) % 120) + 1 END,
    CASE WHEN g % 2 = 0 THEN 'model-small' ELSE 'model-standard' END,
    150 + ((g * 73) % 2200),
    CASE WHEN g % 23 = 0 THEN 0 ELSE 40 + ((g * 29) % 700) END,
    250 + ((g * 97) % 4800),
    ROUND((
        (150 + ((g * 73) % 2200)) * 0.0000005
        + (CASE WHEN g % 23 = 0 THEN 0 ELSE 40 + ((g * 29) % 700) END) * 0.0000015
    )::numeric, 6),
    CASE WHEN g % 23 = 0 THEN 'error'
         WHEN g % 41 = 0 THEN 'timeout'
         ELSE 'success' END,
    TIMESTAMPTZ '2026-01-01 00:10:00+03' + (g * INTERVAL '2 hours')
FROM generate_series(1, 500) AS g;
