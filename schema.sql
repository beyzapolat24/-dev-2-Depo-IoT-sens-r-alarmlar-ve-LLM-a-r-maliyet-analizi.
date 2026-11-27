-- Beyza Polat | Kura #19
-- Depo IoT alarm ve LLM özet çağrısı modeli
-- Bu dosya proje şemasını kurar. Örnek/sentetik veri eklemez.

DROP TABLE IF EXISTS summary_calls;
DROP TABLE IF EXISTS alarms;
DROP TABLE IF EXISTS sensors;

CREATE TABLE sensors (
    sensor_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    region VARCHAR(80) NOT NULL,
    sensor_type VARCHAR(40) NOT NULL,
    installed_at TIMESTAMPTZ NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE alarms (
    alarm_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sensor_id BIGINT NOT NULL REFERENCES sensors(sensor_id),
    alarm_type VARCHAR(60) NOT NULL,
    severity SMALLINT NOT NULL CHECK (severity BETWEEN 1 AND 5),
    alarm_time TIMESTAMPTZ NOT NULL,
    description TEXT
);

CREATE TABLE summary_calls (
    call_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    alarm_id BIGINT NULL REFERENCES alarms(alarm_id) ON DELETE SET NULL,
    model_name VARCHAR(100) NOT NULL,
    input_tokens INTEGER NOT NULL CHECK (input_tokens >= 0),
    output_tokens INTEGER NOT NULL CHECK (output_tokens >= 0),
    latency_ms INTEGER NOT NULL CHECK (latency_ms >= 0),
    cost_usd NUMERIC(12, 6) NOT NULL CHECK (cost_usd >= 0),
    call_status VARCHAR(20) NOT NULL,
    called_at TIMESTAMPTZ NOT NULL,
    CHECK (call_status IN ('success', 'error', 'timeout'))
);

CREATE INDEX idx_alarms_sensor_time ON alarms(sensor_id, alarm_time);
CREATE INDEX idx_summary_calls_alarm ON summary_calls(alarm_id);
CREATE INDEX idx_summary_calls_called_at ON summary_calls(called_at);
