# Ödev 2 Raporu

**Ödev no:** 2  
**Tarih:** 27 / 11 / 2026  
**Ad Soyad:** Beyza Polat  
**Öğrenci No:** 202607131018  
**Program:** Yapay Zeka Operatörlüğü (YZO)  
**Kura:** #19 – Lojistik ve teslimat / IoT sensör ağı / LLM çağrı kayıtları ve maliyet  
**Veritabanı:** `robot_fleet` (Bölüm 1); depo sensör–alarm–LLM çağrı modeli (Bölüm 2)

## 1. Fan-out: JOIN toplamındaki şişme

Dersin `robot_fleet` örnek verisinde görevli robotların batarya seviyeleri `robots` ile `missions` birleştirilip toplandığında **700** çıkar; görevli robotları bir kez sayan doğru toplam ise **262**'dir. Fark, aynı robotun her görev satırında yeniden sayılmasından kaynaklanır: Atlas-01 (82) üç kez, Atlas-02 (15) bir kez, Kartal-01 (18) üç kez, Mars-01 (47) iki kez, Mars-02 (9) iki kez ve Kartal-03 (91) üç kez sayılır. Gerçek bir operasyon raporunda bu hata batarya kapasitesini olduğundan yüksek göstererek yanlış kapasite ve görev planlama kararlarına yol açabilir.

## 2. En zor ERD kararı

En çok düşündüğüm karar, `summary_calls.alarm_id` alanının zorunlu olup olmamasıydı. Bir seçenek her LLM çağrısının mutlaka bir alarma bağlanmasını istemekti; diğer seçenek ise alarm ilişkisi kurulamayan çağrıları da kaydetmekti. Kura senaryosunda `alarm_id` değeri boş çağrıların beklenen bir veri sorunu olduğu belirtildiği için ikinci seçeneği tercih ettim ve alanı NULL kabul ettim. Böylece ilişkilendirilemeyen çağrıların maliyet ve hata kayıtları kaybolmaz; ayrıca bu kayıtlar ayrı bir kalite kontrol sorgusuyla izlenebilir.

## 3. Yapay zekâ kullanım beyanı

Bu çalışma hazırlanırken OpenAI ChatGPT'den SQL taslakları, ERD ilişkileri ve rapor dilini düzenleme konusunda yardım alınmıştır. Nihai teslimden önce sorgular PostgreSQL'de çalıştırılmalı, sonuçlar kontrol edilmeli, ERD ve normalizasyon kararları öğrenci tarafından anlaşılmalı ve gerekli düzeltmeler yapılmalıdır.
