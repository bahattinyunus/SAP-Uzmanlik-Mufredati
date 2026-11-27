# 01. SAP HANA In-Memory ve Columnar Mimarisi

> **Temel Mühendislik Sorusu:** Klasik ilişkisel veritabanları (Oracle, SQL Server, DB2) 1970'lerin pahalı RAM / yavaş disk varsayımlarıyla tasarlandı. RAM maliyetlerinin dramatik biçimde düştüğü ve çok çekirdekli (multi-core) işlemcilerin standart hale geldiği modern donanım çağında, bir kurumsal veritabanı sıfırdan nasıl tasarlanır?

---

## 1. SAP R/3 & ECC (AnyDB) vs SAP S/4HANA (SAP HANA DB)

SAP R/3 ve ECC dönemlerinde uygulama katmanı veritabanından bağımsız (**AnyDB**) çalışacak şekilde tasarlanmıştı. Bu esneklik, beraberinde en düşük ortak payda kısıtını getirdi: Uygulama kodu, alttaki veritabanının disk I/O darboğazını aşmak için onlarca **toplam (aggregate)** ve **ikincil indeks (index)** tablosunu uygulama düzeyinde senkronize etmek zorundaydı.

SAP S/4HANA ile birlikte bu kısıt kaldırıldı ve sistem yalnızca **SAP HANA** bellek içi veritabanı üzerinde çalışacak şekilde yeniden mimari edildi.

| Mimari Kriter | SAP R/3 & ECC (AnyDB) | SAP S/4HANA (SAP HANA DB) |
| :--- | :--- | :--- |
| **Veritabanı Bağımlılığı** | Oracle, IBM DB2, MS SQL Server, MaxDB, SAP ASE | Yalnızca **SAP HANA** (donanım-yazılım ko-dizaynı) |
| **Birincil Depolama Ortamı** | Sabit disk (HDD/SSD) + sınırlı Buffer Pool (RAM) | Birincil çalışma alanı **RAM (In-Memory)** + disk kalıcılığı |
| **Varsayılan Tablo Organizasyonu** | Satır bazlı (Row Store) | Sütun bazlı (**Columnar Store**) |
| **Performans Darboğazı** | Disk I/O gecikmesi ve ağ aktarımı | CPU cache erişimi (L1/L2/L3) ve bellek bant genişliği |
| **Toplam & İndeks Tabloları** | Çok sayıda önceden hesaplanmış aggregate/index tablosu | Kaldırıldı; agregasyonlar anlık (**on-the-fly**) hesaplanır |
| **İş Yükü Modeli** | OLTP (ECC) ve OLAP (BW) ayrı sistemler, gece ETL | **HTAP** (OLTP + OLAP tek sistemde gerçek zamanlı) |
| **Veri Ayak İzi (Footprint)** | Yüksek (ham veri + çoklu indeksler + toplam tabloları) | %70-%90'a varan sıkıştırma ve tablo sadeleşmesi |

---

## 2. In-Memory Computing ve Modern Donanım Optimizasyonu

SAP HANA'yı hızlı yapan tek faktör verinin RAM'de tutulması değildir. Geleneksel bir disk tabanlı veritabanını tamamen RAM'e (örneğin bir RAM disk üzerine) koysanız bile SAP HANA performansına ulaşamazsınız; çünkü klasik veritabanı motorları **sayfa (page) tabanlı disk I/O** algoritmalarına ve ağır kilit (locking) yapılarına göre yazılmıştır.

SAP HANA motoru modern CPU mimarisiyle uyumlu çalışır:

1. **CPU Cache-Line Optimizasyonu:** RAM'den CPU'ya veri aktarımı bile CPU içindeki L1/L2/L3 önbelleklerine kıyasla yavaştır (~100 ns vs ~1-10 ns). Sütun bazlı ve sıkıştırılmış veri, CPU cache satırlarına (cache lines) maksimum düzeyde sığar.
2. **SIMD (Single Instruction, Multiple Data):** Sıkıştırılmış tamsayı dizileri (attribute vectors) tek bir CPU komutuyla paralel olarak taranabilir (vektörel işlemleme).
3. **Çok Çekirdekli Paralellik (Multi-Core Parallelism):** Büyük bir sütun tablosu mantıksal bölümlere (partitions) ayrılarak onlarca CPU çekirdeği tarafından eşzamanlı olarak taranır ve birleştirilir.

---

## 3. Row Store vs Columnar Store (Satır vs Sütun Depolama)

İlişkisel veritabanlarında mantıksal olarak 2 boyutlu gördüğümüz bir tablo, fiziksel bellekte (1 boyutlu doğrusal adres uzayında) iki farklı biçimde serilebilir:

```mermaid
flowchart LR
    subgraph Logic["Mantıksal Tablo (Örn: Sipariş Kalemleri)"]
        T["Satır 1: 1001 | TR01 | TRY | 5000<br/>Satır 2: 1002 | TR01 | TRY | 7500<br/>Satır 3: 1003 | DE01 | EUR | 3200"]
    end

    subgraph Row["Row Store (Fiziksel Bellek Yerleşimi)"]
        R["[1001, TR01, TRY, 5000] [1002, TR01, TRY, 7500] [1003, DE01, EUR, 3200]"]
    end

    subgraph Col["Columnar Store (Fiziksel Bellek Yerleşimi)"]
        C1["Sipariş No: [1001, 1002, 1003]"]
        C2["Şirket Kodu: [TR01, TR01, DE01]"]
        C3["Para Birimi: [TRY, TRY, EUR]"]
        C4["Tutar: [5000, 7500, 3200]"]
    end

    T --> R
    T --> C1
    T --> C2
    T --> C3
    T --> C4
```

### Karşılaştırma

| Özellik | Row Store (Satır Bazlı) | Columnar Store (Sütun Bazlı) |
| :--- | :--- | :--- |
| **Analitik / Agregasyon Sorguları** | Yavaş: `SUM(Tutar)` için tüm satırın tüm sütunları okunur. | Çok Hızlı: Yalnızca `Tutar` (ve filtrelenen sütun) bellekte ardışık taranır. |
| **Tekil Tam Satır Okuma (`SELECT *`)** | Çok Hızlı: Tüm sütunlar bellekte yan yanadır. | Orta: Satırı yeniden oluşturmak (materialization) için farklı sütun dizilerine gidilir. |
| **Sıkıştırma Potansiyeli** | Düşük: Yan yana duran veriler farklı tiptedir (tarih, metin, sayı). | Çok Yüksek: Aynı sütundaki değerler benzer ve tekrarlıdır. |
| **İkincil İndeks İhtiyacı** | Yüksek: Sütun taramasını hızlandırmak için B-Tree indeksler gerekir. | Çok Düşük: Her sütun sıkıştırılmış yapısı sayesinde kendi başına bir indeks gibi davranır. |
| **SAP S/4HANA'da Kullanım** | Küçük teknik/konfigürasyon tabloları, kilitleme/sistem tabloları. | Neredeyse tüm iş/uygulama tabloları (`ACDOCA`, `MATDOC`, `VBAK`, `VBAP`, `EKKO` vb.). |

---

## 4. Dictionary Encoding ve Sıkıştırma (Compression)

Kurumsal ERP tablolarında verinin büyük çoğunluğu **düşük kardinaliteye** (az sayıda benzersiz değere) sahiptir. Örneğin 100 milyon satırlık `ACDOCA` tablosunda `BUKRS` (Şirket Kodu) sütununda belki sadece 15 farklı şirket kodu, `WAERS` (Para Birimi) sütununda 5 farklı para birimi bulunur.

SAP HANA bu gerçeği **Dictionary Encoding** ile muazzam bir bellek ve hız avantajına çevirir:

### Nasıl Çalışır?

1. **Sözlük (Dictionary):** Sütundaki benzersiz (distinct) değerler alfabetik/sıralı olarak listelenir ve her birine 0'dan başlayan bir tamsayı **Value ID** atanır.
2. **Öznitelik Vektörü (Attribute Vector):** Asıl tablo sütunu, ham string değerler yerine yalnızca bu küçük tamsayı ID'lerini (bit-packed) saklar.

**Örnek (`BUKRS` - Şirket Kodu Sütunu):**

- **Ham Sütun (4 byte × 6 satır = 24 byte):** `["TR01", "TR01", "TR01", "DE01", "DE01", "US01"]`
- **Dictionary:** `0 → "DE01"`, `1 → "TR01"`, `2 → "US01"` (3 benzersiz değer → her ID sadece **2 bit** ile ifade edilir!)
- **Attribute Vector:** `[1, 1, 1, 0, 0, 2]` (Toplam 12 bit ≈ **1.5 byte**)

### İkincil Sıkıştırma Algoritmaları

HANA, Attribute Vector üzerinde veri dağılımına göre otomatik olarak ikincil sıkıştırma algoritmaları da uygular:

- **Run-Length Encoding (RLE):** Ardışık tekrar eden değerleri `(değer, tekrar_sayısı)` şeklinde sıkıştırır (ör. `[1, 1, 1, 0, 0]` → `(1,3), (0,2)`).
- **Prefix Encoding:** En sık tekrar eden başlangıç değerini tek bir önek olarak tutar.
- **Cluster Encoding:** Diziyi sabit boyutlu bloklara böler; tüm elemanları aynı olan blokları tek değerle temsil eder.
- **Sparse Encoding:** Sütunun %90'ı aynı varsayılan değer (ör. `0` veya boşluk) ise yalnızca istisnai değerlerin pozisyonlarını saklar.

> **Kritik Mühendislik Avantajı:** SAP HANA, sorgu yürütürken veriyi **açmak (decompress)** zorunda değildir! `WHERE BUKRS = 'TR01'` sorgusunda önce küçük Dictionary'de `'TR01'` → `1` dönüşümü yapılır, ardından Attribute Vector üzerinde doğrudan `1` tamsayısı bit düzeyinde SIMD komutlarıyla taranır.

---

## 5. Main Storage + Delta Storage ve Delta Merge Mekanizması

Sütun bazlı, sıralı ve yoğun biçimde sıkıştırılmış bir yapıda **okuma (SELECT)** olağanüstü hızlıdır; ancak **tekil yazma (INSERT / UPDATE)** çok pahalıdır. Çünkü yeni bir değer eklendiğinde sözlüğün yeniden sıralanması ve tüm sıkıştırılmış vektörün yeniden yazılması gerekir.

SAP HANA bu **Okuma vs Yazma** çelişkisini **iki katmanlı bellek mimarisi** ile çözer:

1. **Main Storage (Ana Depolama):** Okuma için optimize edilmiştir. Sıralı Dictionary + yüksek sıkıştırmalı (RLE, Prefix vb.) yapıdadır. Değiştirilemez (read-optimized).
2. **Delta Storage (Delta Depolama):** Yazma için optimize edilmiştir. Yeni gelen tüm `INSERT`, `UPDATE` (eski satırı geçersiz kıl + yeni satır ekle, yani insert-only) ve `DELETE` işaretleri buraya hızla yazılır. Basit, sıralanmamış sözlük kullanır (sıkıştırma minimaldir).

Bir `SELECT` sorgusu geldiğinde HANA her iki alanı (**Main + Delta**) eşzamanlı okuyup sonuçları birleştirir. Ancak Delta Storage büyüdükçe okuma performansı düşmeye ve bellek tüketimi artmaya başlar. Bu noktada **Delta Merge** devreye girer.

### Delta Merge Süreci (Kesintisiz Birleştirme)

Delta Merge işlemi, sistemdeki aktif okuma ve yazma işlemlerini bloklamadan arka planda gerçekleştirilir:

```mermaid
sequenceDiagram
    participant App as Uygulama (Okuma/Yazma)
    participant D1 as Delta 1 (Mevcut)
    participant D2 as Delta 2 (Yeni Yazmalar)
    participant M1 as Main 1 (Mevcut)
    participant M2 as Main 2 (Yeni Birleşik)

    Note over D1,M1: Normal çalışma: Yazmalar D1'e, Okumalar M1 + D1'e gider.
    App->>D2: Merge başlar: Yeni yazmalar anında D2'ye yönlendirilir
    Note over D1,M1: M1 ve D1 artık salt-okunur (read-only) olur.
    D1-->>M2: D1 ve M1 arka planda birleştirilir
    M1-->>M2: Yeni sıralı Dictionary + Sıkıştırma oluşturulur
    App->>M1: Merge sırasında okumalar kesintisiz M1 + D1 + D2 üzerinden sürer
    Note over M2,D2: Atomic Switch: İşaretçiler M2 + D2 olarak değiştirilir
    Note over D1,M1: Eski M1 ve D1 bellekten temizlenir (Free Memory)
```

### Delta Merge Tetikleyicileri ve Bellek Boyutlandırma (Sizing)

- **Auto Merge:** HANA'nın arka plan servisi (`mergedog`), tablonun Delta boyutu, satır sayısı ve sistem yüküne göre karar fonksiyonuyla merge'ü otomatik başlatır.
- **Smart Merge:** Uygulama (ör. büyük bir toplu veri yüklemesi - batch job bittiğinde) HANA'ya `MERGE DELTA OF <table> WITH PARAMETERS ('SMART_MERGE' = 'ON')` ipucu gönderir.
- **Forced / Hard Merge:** Yönetici veya sistem tarafından acil bellek baskısında zorla tetiklenir.
- **2x Bellek Kuralı (Peak Memory):** Yukarıdaki diyagramdan da görülebileceği gibi, Delta Merge sırasında hem eski `Main 1` hem de yeni oluşturulan `Main 2` geçici olarak RAM'de aynı anda bulunur. Bu nedenle HANA sistemleri boyutlandırılırken yalnızca veri boyutu değil, çalışma alanı ve Delta Merge tepe belleği (~2x kuralı) mutlaka hesaba katılır.

---

## 6. Persistence Layer: Veri Kalıcılığı ve ACID Durability

RAM uçucu (volatile) bir bellektir; sunucunun gücü kesildiğinde RAM'deki tüm veri kaybolur. SAP HANA, kurumsal ERP için vazgeçilmez olan **ACID Durability (Kalıcılık)** garantisini **Persistence Layer** ile sağlar. Bu katman iki fiziksel disk alanını yönetir:

1. **Log Volume (Redo Logs):**
   - Her işlemde bir `COMMIT` gerçekleştiğinde, yapılan değişiklikler **senkron** olarak, disk kafasını yormadan ardışık (**sequential write**) biçimde Redo Log dosyasına yazılır (Write-Ahead Logging - WAL prensibi).
   - `COMMIT` sinyali, log kaydı kalıcı depolamaya (SSD/NVMe) güvenle yazılmadan uygulamaya dönmez.
2. **Data Volume (Savepoints):**
   - Varsayılan olarak her **5 dakikada bir** (yapılandırılabilir) HANA, bellekte son savepoint'ten beri değişmiş tüm sayfaları (*dirty pages*) **asenkron** olarak Data Volume üzerine yazar.
   - Bu işlem normal kullanıcı trafiğini etkilemeden arka planda gerçekleşir.

### Sistem Çökmesi Sonrası Kurtarma (Crash Recovery)

```mermaid
flowchart LR
    Crash["Elektrik / Sistem Kesintisi"] --> Start["HANA Yeniden Başlatma"]
    Start --> LoadSP["1. Son Savepoint'i Data Volume'den RAM'e Yükle"]
    LoadSP --> Replay["2. Savepoint Sonrası Redo Logları Tekrar Oynat (Replay)"]
    Replay --> Rollback["3. Commit Edilmemiş İşlemleri Geri Al (Undo/Rollback)"]
    Rollback --> Ready["4. Sistem Tutarlı (ACID) Halde Servise Hazır"]
```

Bu mimari sayesinde çalışma anında disk yalnızca **sıralı log yazımı** ve periyodik **savepoint** için kullanılır; hiçbir `SELECT` sorgusu normal çalışma anında (tablo bellekte yüklüyken) disk I/O beklemez.

---

## 7. HTAP: Tek Sistemde OLTP + OLAP

Geleneksel kurumsal mimarilerde operasyonel sistemler (**OLTP** - Online Transaction Processing, ör. SAP ECC) ile analitik raporlama sistemleri (**OLAP** - Online Analytical Processing, ör. SAP BW) fiziksel olarak ayrılmak zorundaydı:

- **Neden ayrılıyordu?** Büyük bir analitik rapor (ör. son 3 yılın kârlılık analizi) klasik OLTP veritabanında milyonlarca satırı tararken disk I/O ve tablo kilitleri (locks) yaratarak sipariş giren kullanıcıları kilitliyordu.
- **Bedeli neydi?** Gece çalıştırılan ETL (Extract-Transform-Load) süreçleri, saatler süren veri gecikmesi (*data latency*), çift veri depolama maliyeti ve karmaşık mutabakat sorunları.

SAP HANA, **HTAP (Hybrid Transactional/Analytical Processing)** mimarisiyle bu duvarı yıkar:

- **Sütun bazlı tarama ve sıkıştırma** sayesinde milyarlarca satırlık analitik agregasyonlar milisaniyeler içinde tamamlanır.
- **MVCC (Multi-Version Concurrency Control)** mekanizması sayesinde analitik okuyucular (OLAP), eşzamanlı kayıt atan operasyonel yazıcıları (OLTP) bloklamaz; her sorgu kendi tutarlı zaman damgası (snapshot) görüntüsünü okur.
- **SAP S/4HANA Embedded Analytics:** Kullanıcılar Fiori üzerinden doğrudan canlı işlem verisi (`ACDOCA`, `MATDOC` vb.) üzerinde gerçek zamanlı KPI'lar, grafikler ve çok boyutlu raporlar çalıştırabilir.

---

## Özet

- SAP HANA'nın hızı yalnızca RAM kullanımından değil; **Columnar Store + Dictionary Encoding + SIMD + Multi-Core + Main/Delta** tasarımının birleşiminden gelir.
- **Delta Merge**, sütun depolamanın okuma hızını korurken yüksek hacimli yazma performansını sürdürmeyi sağlayan kilit mekanizmadır.
- **Savepoints + Redo Logs**, uçucu RAM üzerinde tam ACID kalıcılığı sağlar.
- **HTAP** yeteneği, operasyonel süreçlerle gerçek zamanlı analitiği tek bir kaynakta (Single Source of Truth) birleştirir.

---

## Navigasyon

| Önceki | Modül Dizini | Sonraki |
| :--- | :---: | ---: |
| [← Modül 02 Ana Sayfa](./README.md) | [02: SAP S/4HANA Mimarisi](./README.md) | [02: Code-to-Data, CDS ve Veri Sadeleştirmesi →](./02-code-to-data-ve-cds.md) |
