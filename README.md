# Beyza Polat – BLP105 Ödev 2

- **Ad Soyad:** Beyza Polat
- **Öğrenci No:** 202607131018
- **Program:** YZO
- **Kura:** #19
- **Senaryo:** Lojistik ve teslimat × IoT sensör ağı × LLM çağrı kayıtları ve maliyet

## Proje hikâyesi ve problem

Bir depo yönetim şirketi, depo içindeki IoT sensörlerinden gelen alarmları bir büyük dil modeli (LLM) ile özetleyerek operatörlere açıklama sunmaktadır. Şirket her alarmın türünü ve önem derecesini, alarmı üreten sensörü, kullanılan modeli, girdi/çıktı token sayılarını, üretim süresini ve çağrı maliyetini kaydetmek ister.

**Ana soru:** Alarm türüne göre özet maliyeti ve gecikme nasıl değişiyor; maliyet artışı girdi/çıktı uzunluğu ile açıklanabiliyor mu?

Bu tasarım, kura metnindeki `alarms`, `summary_calls` ve `sensors` tablo adaylarını temel alır. Ödev senaryosundaki veri hacmi hedefi en az 500 çağrı satırıdır. Gerçek veri kullanılacaksa kaynağı ve lisansı ayrıca doğrulanmalı; sentetik test verisi gerçek ölçüm gibi sunulmamalıdır.

## Veri Modeli

### Güncel ERD

```mermaid
erDiagram
    SENSORS ||--o{ ALARMS : produces
    ALARMS ||--o{ SUMMARY_CALLS : summarized_by

    SENSORS {
        BIGINT sensor_id PK
        VARCHAR region
        VARCHAR sensor_type
        TIMESTAMPTZ installed_at
        BOOLEAN is_active
    }
    ALARMS {
        BIGINT alarm_id PK
        BIGINT sensor_id FK
        VARCHAR alarm_type
        SMALLINT severity
        TIMESTAMPTZ alarm_time
        TEXT description
    }
    SUMMARY_CALLS {
        BIGINT call_id PK
        BIGINT alarm_id FK
        VARCHAR model_name
        INTEGER input_tokens
        INTEGER output_tokens
        INTEGER latency_ms
        NUMERIC cost_usd
        VARCHAR call_status
        TIMESTAMPTZ called_at
    }
```

### İlişkiler ve kardinalite

- **SENSORS – ALARMS (1-N):** Bir sensör sıfır veya çok alarm üretebilir; her alarm tam olarak bir sensöre aittir. Sensör tarafındaki katılım isteğe bağlı, alarm tarafındaki katılım zorunludur.
- **ALARMS – SUMMARY_CALLS (1-N):** Bir alarm için sıfır veya çok özet çağrısı yapılabilir; her özet çağrısı bir alarma bağlanabilir. Alarm tarafındaki katılım isteğe bağlıdır. `alarm_id` alanı, ilişkilendirilemeyen çağrıları kaydetmek için NULL kabul eder; bu çağrılar ayrıca raporlanır.

### Normalizasyon notu

| Tablo | Ayrı tutulma nedeni / belirleyici | Normal form |
|---|---|---|
| `sensors` | `sensor_id`, bölge, sensör türü ve kurulum bilgisini belirler. Sensör bilgileri her alarm satırında tekrarlanmaz. | 3NF |
| `alarms` | `alarm_id`, `sensor_id`, alarm türü, önem derecesi ve zaman bilgisini belirler. Sensörün bölgesi burada tutulmaz; `sensor_id` üzerinden bulunur. | 3NF |
| `summary_calls` | `call_id`, tek bir model çağrısının token, gecikme, maliyet ve durum bilgilerini belirler. Aynı alarmın tekrar denenmesi ayrı çağrı satırı olur. | 3NF |

- **1NF örneği:** `summary_calls` tablosunda her satır tek bir çağrıyı temsil eder; token ve maliyet alanları tekil değer tutar, çoklu çağrı listesi tek hücreye yazılmaz.
- **2NF örneği:** Tabloların her birinde tek sütunlu birincil anahtar vardır. Çağrıya ait `latency_ms` ve `cost_usd`, yalnızca `call_id` tarafından belirlenir; anahtarın bir parçasına bağlı kısmi bağımlılık yoktur.
- **3NF örneği:** Sensörün `region` bilgisi `summary_calls` veya `alarms` içine kopyalanmaz. `sensor_id → region` bağımlılığı yalnızca `sensors` tablosunda tutulur; böylece geçişli bağımlılık ve güncelleme anomalisi önlenir.

### İki JOIN sorusu

1. **Soru:** Her alarmın türünü, önem derecesini, sensör bölgesini ve sensör tipini listeleyin.  
   **Birleşme:** `alarms.sensor_id = sensors.sensor_id`  
   **JOIN:** `INNER JOIN`; yalnızca kayıtlı bir sensöre bağlı alarmları listelemek istediğimiz için.

2. **Soru:** Henüz hiçbir alarm üretmemiş sensörleri, bölge ve sensör tipiyle birlikte bulun.  
   **Birleşme:** `sensors.sensor_id = alarms.sensor_id`  
   **JOIN:** `LEFT JOIN`; tüm sensörleri koruyup `alarms.alarm_id IS NULL` koşuluyla eşleşmeyenleri bulmak için.

## Tasarım kararları ve sınırlar

`summary_calls.alarm_id` alanını NULL kabul ettim. Çünkü kura metni, alarm_id'si boş çağrıları beklenen veri sorunu olarak özellikle belirtiyor. Bu satırları silmek yerine ilişkilendirilemeyen çağrı olarak saklamak, maliyet ve hata analizinde görünür kılar. Ayrıca `output_tokens = 0` olan başarısız çağrılarda da girdi işlendiği için maliyet sıfırlanmamalıdır.

Maliyet alanı `NUMERIC(12, 6)` gibi sabit hassasiyetli bir türle tutulmalıdır; kayan nokta yuvarlama farkları finansal toplamları etkileyebilir. Token ve gecikme alanlarında negatif değerleri engelleyen CHECK kısıtları; çıktı token sayısının sıfır olmasına ise izin verilmesi düşünülmelidir.
