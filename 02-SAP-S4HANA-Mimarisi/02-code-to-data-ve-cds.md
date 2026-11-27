# 02. Code-to-Data Paradigması, CDS Views ve Veri Modeli Sadeleştirmesi

> **Temel Mühendislik Sorusu:** Veritabanı artık saniyede milyarlarca satırı bellek içinde paralel tarayabilen bir süper hesaplama motoruna dönüştüğüne göre, uygulama kodunu (ABAP) ve veri tablolarını eski alışkanlıklarla yazmaya devam etmek neden en büyük performans hatasıdır?

---

## 1. Data-to-Code vs Code-to-Data (Code Pushdown) Paradigması

Klasik SAP R/3 & ECC geliştirme kültüründe veritabanı, yalnızca ham satırların saklandığı ve mümkün olduğunca az yorulması gereken bir "aptal depolama alanı" gibi görülürdü. Karmaşık `JOIN` işlemlerinden, alt sorgulardan ve hesaplamalardan kaçınılır; veri uygulama sunucusuna (ABAP Application Server) çekilip orada işlenirdi. Bu yaklaşıma **Data-to-Code** denir.

SAP S/4HANA ile paradigma tam tersine dönmüştür: **Code-to-Data (Code Pushdown)**. Amaç, veri yoğun hesaplamaları (filtreleme, birleştirme, toplama, koşullu mantık, sıralama) doğrudan SAP HANA motoruna itmek ve ağ üzerinden uygulama sunucusuna yalnızca **nihai sonuç kümesini** taşımaktır.

```mermaid
flowchart TB
    subgraph Old["Klasik Yaklaşım: Data-to-Code (ECC / AnyDB)"]
        direction LR
        DB1["Veritabanı<br/>(10 Milyon Satır)"] -->|"Ağ Üzerinden Milyonlarca Satır Transferi"| AS1["ABAP App Server<br/>(LOOP / IF / COLLECT)"]
        AS1 -->|"Özet Sonuç (50 Satır)"| UI1["Kullanıcı Ekranı"]
    end

    subgraph New["Modern Yaklaşım: Code-to-Data (S/4HANA)"]
        direction LR
        DB2["SAP HANA Motoru<br/>(JOIN + WHERE + GROUP BY + SUM)"] -->|"Ağ Üzerinden Yalnızca 50 Satır"| AS2["ABAP App Server<br/>(İnce İş Mantığı / OData)"]
        AS2 -->|"Özet Sonuç (50 Satır)"| UI2["Fiori UI"]
    end
```

---

## 2. Code Pushdown Araç Spektrumu

SAP S/4HANA'da Code Pushdown tek bir araçla yapılmaz; ihtiyacın karmaşıklığına ve yeniden kullanılabilirliğine göre 4 aşamalı bir spektrum kullanılır:

| Yaklaşım | Yürütme Yeri | DB Bağımsızlığı | Yeniden Kullanılabilirlik | Temel Kullanım Senaryosu |
| :--- | :--- | :---: | :---: | :--- |
| **Klasik Open SQL** *(Eski)* | App Server ağırlıklı | Yüksek | Düşük | Eski ECC kodları (S/4HANA'da **anti-pattern**) |
| **Modern ABAP SQL** *(7.40+ / 7.5x)* | HANA DB (Pushdown) | Yüksek | Orta (Rapor/Sınıf içi) | Tek seferlik/lokal sorgular, `CTE`, `CASE`, Window Functions |
| **ABAP CDS Views** *(Önerilen)* | HANA DB (Pushdown) | Yüksek | Çok Yüksek (Model bazlı) | Veri modelleme, RAP, OData, Fiori, Embedded Analytics, Yetkilendirme (DCL) |
| **AMDP (SQLScript)** | Doğrudan HANA DB | Düşük (HANA-specific) | Orta | CDS/ABAP SQL ile ifade edilemeyen karmaşık prosedürel/algoritmik işlemler, HANA PAL/Graph |

### 2.1. Klasik Open SQL vs Modern ABAP SQL

**Klasik (Anti-Pattern — Data-to-Code):**
```abap
" KÖTÜ PRATİK: Tüm satırları çekip ABAP tarafında filtreleme ve toplama
SELECT * FROM vbak INTO TABLE lt_vbak WHERE vkorg = '1000'.
LOOP AT lt_vbak INTO ls_vbak.
  IF ls_vbak-netwr > 10000.
    lv_total = lv_total + ls_vbak-netwr.
  ENDIF.
ENDLOOP.
```

**Modern ABAP SQL (Code Pushdown):**
```abap
" İYİ PRATİK: Join, koşullu ifade, agregasyon ve gruplama doğrudan HANA'da yapılır
SELECT a~kunnr,
       b~name1,
       COUNT( DISTINCT a~vbeln ) AS order_count,
       SUM( CASE WHEN a~netwr > 10000 THEN a~netwr ELSE 0 END ) AS high_value_total,
       a~waerk
  FROM vbak AS a
  INNER JOIN kna1 AS b ON a~kunnr = b~kunnr
  WHERE a~vkorg = @lv_vkorg
  GROUP BY a~kunnr, b~name1, a~waerk
  HAVING SUM( a~netwr ) > 50000
  ORDER BY high_value_total DESCENDING
  INTO TABLE @DATA(lt_customer_summary)
  UP TO 100 ROWS.
```

Modern ABAP SQL ayrıca `WITH` (Common Table Expressions - CTE), `COALESCE`, `CAST`, string/tarih fonksiyonları ve `OVER (PARTITION BY ...)` gibi pencere fonksiyonlarını (Window Functions) destekler.

### 2.2. ABAP CDS (Core Data Services) Views

**ABAP CDS**, S/4HANA'nın omurgasıdır. Yalnızca bir SQL view değil; zengin **semantik meta veriler (Annotations)**, ilişkiler (**Associations**) ve yerleşik veri erişim güvenliği (**DCL - Data Control Language**) barındıran kurumsal veri modelleme katmanıdır.

Modern S/4HANA sürümlerinde (ve ABAP Cloud'da) klasik DDIC-tabanlı `DEFINE VIEW` yerine çok daha hızlı aktive olan ve ek DDIC SQL View nesnesi üretmeyen **`DEFINE VIEW ENTITY`** standardı kullanılır:

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Satış Siparişi Analitik Özeti'
define view entity ZI_SalesOrderSummary
  as select from vbak as SalesOrder
  association [1..1] to I_Customer as _Customer
    on $projection.Customer = _Customer.Customer
{
  key SalesOrder.vbeln                     as SalesOrderId,
      SalesOrder.vkorg                     as SalesOrganization,
      SalesOrder.kunnr                     as Customer,
      SalesOrder.waerk                     as Currency,

      @Semantics.amount.currencyCode: 'Currency'
      SalesOrder.netwr                     as NetAmount,

      case
        when SalesOrder.netwr >= 100000 then 'VIP'
        when SalesOrder.netwr >= 25000  then 'STANDARD'
        else 'SMALL'
      end                                  as OrderTier,

      /* Lazy Join: Yalnızca çağıran taraf alan talep ederse JOIN çalışır */
      _Customer
}
```

**CDS View'ların Mühendislik Avantajları:**
- **Associations (Lazy Join):** Klasik `JOIN` her sorguda çalışırken, `association` yalnızca tüketici (ör. Fiori UI veya üst CDS) ilişkili alana eriştiğinde SQL `LEFT OUTER JOIN` olarak derlenir.
- **Annotations:** `@Semantics.amount.currencyCode`, `@UI.lineItem`, `@Analytics.dataCategory` gibi etiketlerle tek modelden hem Fiori arayüzü hem OData servisi hem de analitik küp üretilebilir.
- **Tek Kaynak Yetkilendirme (DCL):** `DEFINE ROLE` ile satır bazlı güvenlik doğrudan SQL `WHERE` koşuluna enjekte edilir.

### 2.3. AMDP (ABAP Managed Database Procedures)

CDS veya Modern ABAP SQL'in yetmediği durumlarda (ör. karmaşık hiyerarşik/özyinelemeli hesaplamalar, ara tablo değişkenleri, HANA Predictive Analysis Library - PAL veya Graph motoru çağrıları) **AMDP** kullanılır. AMDP metotları ABAP sınıfları içinde yazılır ve yaşam döngüsü (Transport/STMS) ABAP tarafından yönetilir, ancak gövdesi doğrudan HANA **SQLScript** ile veritabanında yürütülür.

```abap
CLASS zcl_sales_amdp DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.

    TYPES: BEGIN OF ty_top_customer,
             kunnr     TYPE kunnr,
             total_amt TYPE netwr_ak,
           END OF ty_top_customer,
           tt_top_customer TYPE STANDARD TABLE OF ty_top_customer WITH EMPTY KEY.

    CLASS-METHODS get_top_customers
      IMPORTING VALUE(iv_mandt) TYPE mandt
                VALUE(iv_vkorg) TYPE vkorg
      EXPORTING VALUE(et_result) TYPE tt_top_customer.
ENDCLASS.

CLASS zcl_sales_amdp IMPLEMENTATION.
  METHOD get_top_customers BY DATABASE PROCEDURE
                           FOR HDB
                           LANGUAGE SQLSCRIPT
                           OPTIONS READ-ONLY
                           USING vbak.
    et_result = SELECT kunnr,
                       SUM(netwr) AS total_amt
                  FROM vbak
                 WHERE mandt = :iv_mandt
                   AND vkorg = :iv_vkorg
                 GROUP BY kunnr
                 ORDER BY total_amt DESC
                 LIMIT 10;
  ENDMETHOD.
ENDCLASS.
```

> **Dikkat:** AMDP içinde ABAP'ın otomatik `CLIENT` (`MANDT`) filtrelemesi devre dışıdır; geliştirici `SESSION_CONTEXT('CLIENT')` veya açık `iv_mandt` parametresiyle client izolasyonunu kendisi garanti etmek zorundadır.

### Code Pushdown Karar Ağacı

```mermaid
flowchart TD
    Q1{"Veri modeli birden fazla<br/>uygulama / RAP / Fiori'de<br/>kullanılacak mı?"}
    Q1 -->|"Evet"| CDS["ABAP CDS View Entity kullan"]
    Q1 -->|"Hayır"| Q2{"Standart SQL (JOIN, CTE,<br/>Window Func) yeterli mi?"}
    Q2 -->|"Evet"| ABAPSQL["Modern ABAP SQL kullan"]
    Q2 -->|"Hayır"| Q3{"HANA PAL, Graph, çoklu ara<br/>sonuç veya karmaşık SQLScript<br/>gerekiyor mu?"}
    Q3 -->|"Evet"| AMDP["AMDP (SQLScript) veya<br/>CDS Table Function kullan"]
    Q3 -->|"Hayır"| ABAPSQL
```

---

## 3. S/4HANA Data Model Simplification (Veri Modeli Sadeleştirmesi)

SAP ECC'de veritabanı okuma hızını artırmak için aynı veri defalarca kopyalanarak **indeks tablolarına** (ör. `BSID`, `BSAD`, `BSIK`, `BSAK`, `BSIS`, `BSAS`) ve **toplam (aggregate) tablolarına** (ör. `GLT0`, `FAGLFLEXT`, `COSP`, `COSS`, `MARDH`) yazılıyordu. Bu yapı:

- Veritabanı boyutunu gereksiz büyütüyor,
- Her kayıtta onlarca tablonun kilitlenmesine (locking) yol açıyor,
- Modüller arası (özellikle FI ve CO arası) **mutabakat (reconciliation)** sorunları doğuruyordu.

SAP HANA'nın anlık agregasyon gücüyle bu fazlalıklar kaldırıldı ve üç büyük konsolidasyon gerçekleştirildi:

### 3.1. Finansal Devrim: Universal Journal (`ACDOCA`)

ECC'de Genel Muhasebe (GL), Maliyet Muhasebesi (CO), Duran Varlık (AA) ve Malzeme Defteri (ML) tamamen farklı tablo ailelerinde tutulurdu. Dönem sonlarında FI ile CO'nun tutması için saatlerce mutabakat programları çalıştırılırdı.

S/4HANA'da tüm bu alt modüller **tek bir kalem tablosunda** birleşti: **`ACDOCA` (Universal Journal Entry Line Items)**.

```mermaid
flowchart LR
    subgraph ECC["SAP ECC (Parçalı Finansal Veri Modeli)"]
        FI["FI-GL: BKPF / BSEG<br/>FAGLFLEXA / FAGLFLEXT<br/>BSIS / BSAS / BSID / BSAD"]
        CO["CO: COBK / COEP<br/>COSP / COSS"]
        AA["FI-AA: ANEK / ANEP<br/>ANLC / ANLP"]
        ML["ML: MLHD / MLIT<br/>MLCR"]
    end

    subgraph S4["SAP S/4HANA (Tek Gerçeklik Kaynağı)"]
        BKPF["BKPF (Belge Başlığı)"]
        ACDOCA["ACDOCA<br/>(Universal Journal - 350+ Alan)<br/>FI + CO + AA + ML + COPA Birleşik"]
        BKPF --- ACDOCA
    end

    FI --> ACDOCA
    CO --> ACDOCA
    AA --> ACDOCA
    ML --> ACDOCA
```

**`ACDOCA`'nın Sağladıkları:**
- **Sıfır Mutabakat (Reconciliation by Design):** FI ve CO aynı satırdadır; maliyet merkezi, kâr merkezi, malzeme ve ana hesap tek belgede atomik olarak güncellenir.
- **999 Satır Limitinin Aşılması:** `BSEG` tablosundaki meşhur 999 kalem sınırı `ACDOCA`'da 6 haneli `DOCLN` alanı ile ortadan kalkmıştır.
- **Çoklu Para Birimi & Paralel Değerleme:** Tek kayıtta 10'a kadar paralel para birimi (Company Code, Group, Hard Currency vb.) ve çoklu muhasebe standardı (IFRS, US GAAP, VUK) desteklenir.

### 3.2. Envanter ve Malzeme Hareketleri: `MATDOC`

ECC'de bir mal girişi (ör. `MIGO` 101) yapıldığında sistem `MKPF` (başlık), `MSEG` (kalem) ve bunun yanında 20'den fazla stok toplam/geçmiş tablosunu (`MARD`, `MARC`, `MCHB`, `MBEW`, `MARDH` vb.) kilitleyerek güncelliyordu. Bu kilitler yüksek hacimli depo ve üretim tesislerinde ciddi darboğaz (enqueue lock contention) yaratıyordu.

S/4HANA'da tüm malzeme belgeleri ve stok hareketleri **`MATDOC`** tek tablosunda **insert-only** (yalnızca ekleme) prensibiyle tutulur:

- Güncel stok miktarları artık ayrı bir toplam tablosundan okunmaz; `MATDOC` üzerinden anlık olarak (**on-the-fly**) hesaplanır.
- Yüksek hacimli paralel mal hareketlerinde tablo kilidi çakışmaları dramatik biçimde azalır.

### 3.3. Fiyatlandırma (Pricing): `KONV` → `PRCD_ELEMENTS`

ECC'de satış ve satınalma fiyatlandırma koşulları **`KONV`** adlı bir **Cluster Table** içinde tutulurdu. Cluster tablolar fiziksel olarak sıkıştırılmış ikili (binary) bloklarda saklandığı için doğrudan SQL `JOIN` veya veritabanı düzeyinde analiz yapılamazdı.

S/4HANA'da `KONV` yerini şeffaf (**transparent**) bir tablo olan **`PRCD_ELEMENTS`** tablosuna bıraktı:
- Doğrudan ABAP SQL ve CDS View'lar ile `JOIN` edilebilir.
- Eski alan kısıtları genişletildi (ör. `STUNR` adım sayısı, koşul tipi ve para birimi kapasiteleri artırıldı).

### 3.4. Diğer Kritik Sadeleştirmeler ve Compatibility Views

| Alan | ECC Tablo(ları) | S/4HANA Yeni Yapı | Önemli Değişiklik |
| :--- | :--- | :--- | :--- |
| **İş Ortağı (BP)** | `KNA1`/`KNB1` (Müşteri), `LFA1`/`LFB1` (Tedarikçi) | `BUT000` (Business Partner) + CVI | Tekil İş Ortağı modeli zorunludur; müşteri/tedarikçi rolleri BP altında yönetilir. |
| **Satış Durumu** | `VBUK` (Başlık durumu), `VBUP` (Kalem durumu) | `VBAK`, `VBAP`, `LIKP`, `LIPS` | Ayrı durum tabloları kaldırıldı; durum alanları doğrudan belge tablolarına gömüldü. |
| **Finans Kalemleri** | `BSID`, `BSAD`, `BSIK`, `BSAK`, `BSIS`, `BSAS`, `FAGLFLEXT` | `ACDOCA` | Eski tablolar kaldırıldı; yerlerine **Compatibility Views** konuldu. |
| **Malzeme Stokları** | `MKPF`, `MSEG`, `MARD`, `MCHB` (stok alanları) | `MATDOC` | Eski okuma sorguları `NSDM_E_*` Compatibility Views üzerinden yönlendirilir. |

#### Compatibility Views (Geriye Dönük Uyumluluk Mekanizması)

"Peki ECC'den S/4HANA'ya geçen bir şirketin 15 yıllık Z-raporları içinde `SELECT * FROM mseg` veya `SELECT * FROM bsid` yazıyorsa hepsi çöker mi?"

Hayır. SAP, **Database Proxy Object / Redirect** mekanizmasıyla bu eski tabloların yerine aynı isimle **Compatibility View (CDS View)** nesneleri koymuştur.
- Eski bir ABAP kodu `SELECT ... FROM bsid` çalıştırdığında, SAP HANA bunu şeffaf biçimde arka planda `ACDOCA` üzerinde çalışan uyumluluk görünümüne yönlendirir ve sonucu eski formatta döndürür.
- **Kritik Sınır:** Compatibility Views yalnızca **okuma (`SELECT`)** için çalışır. Bu eski tablolara doğrudan `INSERT / UPDATE / DELETE` yapan eski Z-kodları S/4HANA'da **çalışmaz** ve mutlaka dönüştürülmelidir.

---

## Özet

- **Code Pushdown**, S/4HANA performansının anahtarıdır: Hesaplamayı verinin yanına (HANA'ya) itin.
- Varsayılan modelleme aracı **ABAP CDS View Entity**, lokal sorgular için **Modern ABAP SQL**, yalnızca HANA'ya özgü ileri algoritmalar için **AMDP** kullanılmalıdır.
- **`ACDOCA`**, **`MATDOC`** ve **`PRCD_ELEMENTS`** sadeleştirmeleri veri tekrarı, kilit çakışması ve mutabakat sorunlarını kökten çözer.

---

## Navigasyon

| Önceki | Modül Dizini | Sonraki |
| :--- | :---: | ---: |
| [← 01: HANA In-Memory ve Columnar](./01-hana-in-memory-ve-columnar.md) | [02: SAP S/4HANA Mimarisi](./README.md) | [03: Clean Core Stratejisi ve RISE/GROW →](./03-clean-core-ve-rise.md) |
