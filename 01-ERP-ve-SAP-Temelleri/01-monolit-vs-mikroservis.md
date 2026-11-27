# 01 — Monolitik ERP vs. Mikroservis Mimarisi: "Single Source of Truth" Felsefesi

Yazılım mühendisliği literatüründe son on yılda mikroservisler, dağıtık sistemler ve olay güdümlü (event-driven) mimariler standart hâline geldi. Bu geçmişten gelen bir mühendis SAP ekosistemine adım attığında ilk sorduğu soru genellikle şudur:

> *"Neden finans, stok yönetimi, üretim, satınalma ve satış gibi devasa alanların tamamı tek bir çekirdek sistem ve tek bir veritabanı üzerinde çalışıyor?"*

Bu doküman, bu soruyu kurumsal yazılım mühendisliği, **ACID garantisi**, **veri tutarlılığı** ve **finansal denetim (auditability)** perspektifinden yanıtlar.

---

## 1. Mimari Karşılaştırma: Dağıtık Mikroservisler vs. Entegre ERP Çekirdeği

Mikroservis mimarisinde her iş alanı (Bounded Context) kendi bağımsız veritabanına sahiptir (**Database-per-Service**). Servisler arası iletişim REST/gRPC veya mesaj kuyrukları (Kafka, RabbitMQ) üzerinden yürür. Bu yapı yüksek bağımsız dağıtım (independent deployment) ve yatay ölçekleme sağlar; ancak **servisler arası atomik işlem (cross-service transaction)** maliyeti çok yüksektir.

SAP ERP (özellikle S/4HANA) ise **Modüler Monolit / Entegre Çekirdek (Integrated Core)** yaklaşımını benimser. Tüm temel iş süreçleri tek bir mantıksal veritabanı şeması üzerinde, paylaşılan ana veriler (Master Data) ve ortak işlem motoruyla çalışır.

```mermaid
flowchart TB
    subgraph MS["Mikroservis Mimarisi (Eventual Consistency)"]
        direction TB
        S1["Sipariş Servisi"] --> DB1[("Sipariş DB")]
        S2["Stok Servisi"] --> DB2[("Stok DB")]
        S3["Muhasebe Servisi"] --> DB3[("Muhasebe DB")]
        S1 -. "OrderCreated Event" .-> BUS["Message Broker (Kafka / RabbitMQ)"]
        BUS -. "Consume" .-> S2
        BUS -. "Consume" .-> S3
        S2 -. "Compensating Tx (Saga)" .-> BUS
    end

    subgraph SAP["SAP S/4HANA Entegre Çekirdek (Single Source of Truth)"]
        direction TB
        APP["SAP Uygulama Katmanı (ABAP AS: SD, MM, PP, FI, CO)"]
        LUW["Tek Atomik SAP LUW (Strong ACID Guarantee)"]
        HANA[("SAP HANA DB (ACDOCA + MATDOC + Ana Veriler)")]
        APP --> LUW --> HANA
    end
```

### Mühendislik Kriterlerine Göre Karşılaştırma

| Kriter | Dağıtık Mikroservis Mimarisi | SAP Entegre ERP (Modüler Monolit) |
| :--- | :--- | :--- |
| **Veri Tutarlılığı** | Eventual Consistency (Nihai Tutarlılık) | **Strong Consistency (ACID)** |
| **Dağıtık İşlem Yönetimi** | Saga Pattern, Outbox Pattern, 2PC (yüksek karmaşıklık) | **Tek Veritabanı Transaction'ı (SAP LUW / DB LUW)** |
| **Veri Tekilliği** | Her serviste veri kopyalanır (Data Duplication) | **Single Source of Truth** (Tek gerçek veri kaynağı) |
| **Ağ Gecikmesi (Latency)** | Servisler arası ağ çağrıları (RPC/HTTP) | Bellek içi (In-Process) fonksiyon / sınıf çağrıları |
| **Gerçek Zamanlı Raporlama** | ETL / CDC ile Data Warehouse'a aktarım gerekir | **Embedded Analytics** (OLTP + OLAP aynı tabloda, örn. `ACDOCA`) |
| **Ölçekleme Modeli** | Bağımsız servis bazlı yatay ölçekleme | Uygulama sunucusu yatay (Dialog Instances), DB dikey/scale-out (HANA) |
| **Bağımsız Dağıtım** | Çok yüksek (her servis ayrı deploy edilir) | Düşük-Orta (Transport / Release bazlı koordineli dağıtım) |
| **Hukuki & Finansal Denetim** | Dağıtık log korelasyonu ve mutabakat gerekir | **Yerleşik (Built-in) Belge Zinciri ve Değişmezlik (Immutability)** |

---

## 2. ACID Garantisi ve Gerçek Bir SAP İşleminin Anatomisi

ERP sistemlerinde **neden Eventual Consistency çoğu zaman kabul edilemez?** Bunu somut bir lojistik-finans işlemi üzerinden inceleyelim.

### Senaryo: Müşteriye Mal Çıkışı (`MIGO` / Hareket Türü `601`)

Bir üretim veya dağıtım şirketinde depodan müşteriye 100 adet ürün sevk edildiğinde (Post Goods Issue — PGI) sistemde **aynı anda** şu işlemlerin gerçekleşmesi zorunludur:

1. **MM (Malzeme Yönetimi):** Depo stoğu 100 adet azaltılır ve bir **Malzeme Belgesi** (`MATDOC`) oluşturulur.
2. **FI (Finansal Muhasebe):** Stok hesabı (Alacak) ve Satılan Malın Maliyeti - SMM hesabı (Borç) otomatik olarak eşit tutarda kaydedilir (**Universal Journal** — `ACDOCA`).
3. **CO (Maliyet Muhasebesi):** İlgili kârlılık segmenti (CO-PA) ve masraf yeri güncellenir.
4. **SD (Satış ve Dağıtım):** Teslimat belgesinin (`LIKP`/`LIPS`) statüsü "Mal Çıkışı Yapıldı" olarak güncellenir ve faturalama kuyruğuna (Billing Due List) düşer.

```mermaid
sequenceDiagram
    autonumber
    participant User as Depo Kullanıcısı (MIGO / VL02N)
    participant App as SAP Application Server (ABAP)
    participant Lock as Enqueue Server (SM12)
    participant DB as SAP HANA (ACID DB)

    User->>App: Mal Çıkışı Kaydet (PGI)
    App->>Lock: Malzeme & Teslimat Kilidi İste (Enqueue)
    Lock-->>App: Kilit Onaylandı
    App->>App: İş Kuralları, Stok Yeterliliği & Hesap Belirleme (OBYC)
    App->>DB: BEGIN TRANSACTION (DB LUW)
    App->>DB: INSERT MATDOC (Stok Hareketi)
    App->>DB: INSERT ACDOCA / BKPF (FI & CO Kaydı)
    App->>DB: UPDATE LIKP / LIPS (Teslimat Statüsü)
    alt Tüm Adımlar Başarılı
        App->>DB: COMMIT WORK
        DB-->>App: Onaylandı
        App->>Lock: Kilitleri Bırak (Dequeue)
        App-->>User: Belge No: 4900012345 Oluşturuldu
    else Herhangi Bir Adımda Hata (örn. Muhasebe Dönemi Kapalı)
        App->>DB: ROLLBACK WORK
        DB-->>App: Tüm Değişiklikler Geri Alındı
        App->>Lock: Kilitleri Bırak (Dequeue)
        App-->>User: Hata: Dönem 2026/04 kapalı — Stok düşülmedi!
    end
```

### Mühendislik Çıkarımı

Eğer bu süreç 4 ayrı mikroservis ve Kafka ile kurgulansaydı:
- Stok servisi stoğu düşüp event yayınladığında, Muhasebe servisi *"mali dönem kapalı"* hatası verseydi **compensating transaction (telafi işlemi)** yazmak gerekirdi.
- O telafi işlemi çalışana kadar geçen sürede depo stoğu ile mali bilanço (Genel Mizan) **birbirini tutmazdı**.
- Yasal denetimde (VUK, IFRS, SOX) herhangi bir `t` anında stok değerlemesi ile büyük defter (General Ledger) arasında **sıfır sapma** olması zorunludur.

SAP bunu **SAP LUW (Logical Unit of Work)** mekanizmasıyla çözer:
- **Enqueue/Dequeue Mekanizması (`SM12`):** Uygulama seviyesinde mantıksal kilitler (Logical Locks) tutarak eşzamanlı güncellemeleri engeller.
- **V1 / V2 Update Work Processes:** Kritik veritabanı yazımları (`V1` — stok ve muhasebe) senkron/atomik olarak tek DB LUW içinde işlenir; istatistiksel/ikincil güncellemeler (`V2`) ardından çalıştırılır.

---

## 3. Event-Driven Mimari vs. Entegre ERP: Ne Zaman Hangisi?

Modern kurumsal mimaride bu iki yaklaşım birbirinin düşmanı değil, **tamamlayıcısıdır**. SAP'nin modern **Clean Core (Temiz Çekirdek)** stratejisi tam olarak bu iki dünyayı birleştirir:

- **Core ERP (S/4HANA):** Finans, stok, tedarik, üretim ve yasal uyumluluk gibi **yüksek veri tutarlılığı (ACID)** gerektiren kayıt sistemi (*System of Record*) entegre çekirdekte kalır.
- **Side-by-Side Extensions (SAP BTP / Cloud):** Müşteri portalları, mobil uygulamalar, yapay zekâ destekli talep tahmini, e-ticaret vitrinleri gibi **hızlı değişen ve yüksek trafik alan** uygulamalar mikroservis olarak çekirdeğin dışında geliştirilir.
- **Köprü (Event-Driven Integration):** S/4HANA içinde kritik bir iş olayı gerçekleştiğinde (örneğin `BusinessPartner.Changed` veya `SalesOrder.Created`), **SAP Event Mesh** üzerinden asenkron olay yayınlanır ve mikroservisler bunu tüketir.

```mermaid
flowchart LR
    subgraph CORE["System of Record — SAP S/4HANA (Clean Core)"]
        ERP["Entegre ERP Çekirdeği (FI, CO, MM, SD, PP — Strong ACID)"]
    end

    subgraph EVENT["Olay ve API Katmanı"]
        ODATA["OData v4 / REST APIs"]
        MESH["SAP Event Mesh (Async Business Events)"]
    end

    subgraph EXT["System of Differentiation — Cloud / BTP Mikroservisler"]
        ECOM["E-Ticaret Vitrin Servisi"]
        AI["AI Talep Tahmin Servisi"]
        PORTAL["Tedarikçi Portalı"]
    end

    ERP -- "Business Events" --> MESH
    MESH --> ECOM
    MESH --> AI
    PORTAL -- "Senkron Sorgu / Sipariş" --> ODATA
    ODATA --> ERP
```

### Karar Matrisi: Nerede Hangi Mimari?

| İş İhtiyacı | Önerilen Yaklaşım | Neden? |
| :--- | :--- | :--- |
| Muhasebe kaydı, stok değerleme, vergi hesaplama | **Entegre ERP Çekirdeği** | Sıfır tutarsızlık, atomik ACID, yasal denetim izi |
| Yüksek trafikli B2C e-ticaret kataloğu ve sepet | **Mikroservis (Side-by-Side)** | Bağımsız yatay ölçekleme, hızlı UI iterasyonu |
| Gerçek zamanlı finansal kârlılık analizi | **S/4HANA Embedded Analytics** | ETL gecikmesi olmadan doğrudan `ACDOCA` üzerinde OLAP |
| 3. parti kargo / lojistik bildirim entegrasyonu | **Event-Driven (Event Mesh)** | Gevşek bağlılık (loose coupling), dış sistem kesintilerine dayanıklılık |

---

## 4. Özet: Mühendisler İçin Temel Çıkarımlar

1. **SAP bir "eski moda monolit" değildir;** finansal ve operasyonel tutarlılığı donanım/veritabanı seviyesinde garanti etmek için tasarlanmış **domain-entegre bir çekirdektir**.
2. **Single Source of Truth** sayesinde bir işlem (ör. mal girişi) tek bir atomik birim olarak tüm modüllere yansır; mutabakat (reconciliation) ihtiyacı ortadan kalkar.
3. Modern SAP mimarisi **"Monolit vs. Mikroservis"** ikilemi yerine **"ACID Çekirdek + Event-Driven Bulut Uzantıları (Clean Core)"** hibrit modelini uygular.

---

## 🔗 Navigasyon

- ⬆️ **Modül Ana Sayfası:** [01 — ERP ve SAP Temelleri](./README.md)
- ➡️ **Sonraki Konu:** [02 — SAP Terminolojisi, Veri Türleri ve Sistem Peyzajı](./02-sap-terminoloji-ve-veri-turleri.md)
