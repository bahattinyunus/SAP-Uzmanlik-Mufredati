# 03 — CDS View Entity ve AMDP Derinlemesine

SAP S/4HANA ile birlikte veri işleme paradigması **"Data-to-Code"** (tüm veriyi uygulama sunucusuna çekip ABAP `LOOP` ile işlemek) yaklaşımından **"Code-to-Data / Code Pushdown"** (hesaplama, birleştirme ve gruplama mantığını doğrudan SAP HANA veritabanına itmek) yaklaşımına geçmiştir.

Bu mimarinin iki temel sütunu **Core Data Services (CDS View Entity)** ve **AMDP (ABAP Managed Database Procedures)** teknolojileridir.

---

## 1. Core Data Services (CDS) ve CDS View Entity

Eski **DDIC-based CDS View** (`define view ...` + `@AbapCatalog.sqlViewName`) artık kullanımdan kaldırılma (obsolete) sürecindedir. Modern S/4HANA ve ABAP Cloud standardı **CDS View Entity** (`define view entity ...`) yapısıdır.

### CDS View Entity Neden Daha İyidir?
- **DDIC SQL View üretmez:** Artık `@AbapCatalog.sqlViewName` anotasyonuna ve 16 karakterlik teknik SQL view adına gerek yoktur; aktivasyon süresi ciddi ölçüde kısalır.
- **Sıkı sözdizimi ve performans kontrolleri:** Tip uyumluluğu, miktar/para birimi referansları (`@Semantics.amount.currencyCode`) ve performans kuralları aktivasyon sırasında zorunlu olarak denetlenir.
- **Doğrudan RAP ve ABAP Cloud uyumluluğu:** RAP iş nesneleri (`define root view entity`) yalnızca CDS View Entity üzerine inşa edilir.

---

## 2. Associations (İlişkiler — Lazy Joins)

**Association**, iki CDS varlığı arasında tanımlanan, yalnızca tüketici o ilişkiye ait bir alanı talep ettiğinde SQL `LEFT OUTER JOIN` olarak yürütülen **tembel (on-demand) birleştirme** mekanizmasıdır.

```sql
association [0..1] to I_Customer as _Customer
  on $projection.Customer = _Customer.Customer
```

- **Kardinalite:** `[0..1]`, `[1..1]`, `[0..*]`, `[1..*]` şeklinde belirtilir (HANA optimizer bunu sorgu planında kullanır).
- **Adlandırma Standardı:** Association adları alt çizgi (`_`) ile başlar (ör. `_Customer`, `_SalesOrganization`, `_Item`).
- **Expose Etme:** Association'ı select listesine `_Customer` olarak eklerseniz, üst seviye CDS view'ları veya OData servisleri `_Customer.CustomerName` şeklinde bu ilişkiyi gezebilir (path expression).

---

## 3. Virtual Data Model (VDM) Mimarisi

SAP S/4HANA'nın tüm standart analitik ve Fiori veri modeli **VDM** katmanlı mimarisi üzerine kuruludur. Özel (`Z*`) geliştirmelerde de aynı katmanlama izlenir:

```text
[ Fiziksel HANA Tabloları: VBAK, VBAP, KNA1 ... ]
                       │
                       ▼
┌──────────────────────────────────────────────────────────┐
│ 1. Basic Interface Views (I_ / ZI_)                      │
│    @VDM.viewType: #BASIC                                 │
│    Doğrudan DB tablolarını okur, alan adlarını           │
│    anlamlandırır (vbeln -> SalesOrder).                  │
└──────────────────────────────────────────────────────────┘
                       │
                       ▼
┌──────────────────────────────────────────────────────────┐
│ 2. Composite Interface Views (I_ / ZI_)                  │
│    @VDM.viewType: #COMPOSITE                             │
│    Birden fazla Basic View'ı birleştirir, iş kuralları   │
│    ve hesaplanmış alanlar (NetAmount, Margin) ekler.     │
└──────────────────────────────────────────────────────────┘
                       │
                       ▼
┌──────────────────────────────────────────────────────────┐
│ 3. Consumption Views (C_ / ZC_)                          │
│    @VDM.viewType: #CONSUMPTION                           │
│    Fiori UI (@UI.*), OData veya Analitik sorgular        │
│    (@Analytics.query: true) için özelleştirilir.         │
└──────────────────────────────────────────────────────────┘
```

---

## 4. Temel CDS Anotasyonları

Anotasyonlar CDS modeline teknik, semantik, analitik ve arayüz üst verisi (metadata) kazandırır:

| Kategori | Örnek Anotasyon | İşlevi |
| :--- | :--- | :--- |
| **Erişim Kontrolü** | `@AccessControl.authorizationCheck: #CHECK` | DCL yetkilendirme nesnesinin zorunlu uygulanmasını sağlar |
| **VDM Katmanı** | `@VDM.viewType: #BASIC / #COMPOSITE / #CONSUMPTION` | View'ın VDM mimarisindeki rolünü tanımlar |
| **Semantik** | `@Semantics.amount.currencyCode: 'TransactionCurrency'` | Tutar alanını para birimi alanına bağlar |
| **Semantik** | `@Semantics.quantity.unitOfMeasure: 'BaseUnit'` | Miktar alanını ölçü birimi alanına bağlar |
| **Analitik** | `@Analytics.dataCategory: #CUBE` | View'ı çok boyutlu analitik küp olarak işaretler |
| **Toplama** | `@Aggregation.default: #SUM` | Raporlama araçlarında varsayılan toplama kuralını belirler |
| **UI (Fiori)** | `@UI.lineItem: [{ position: 10 }]` | Fiori Elements tablo sütun sırasını tanımlar |
| **Etiket** | `@EndUserText.label: 'Satış Siparişi'` | Kullanıcı dostu alan/view başlığı |

---

## 5. Access Control (DCL — Data Control Language)

CDS View Entity'lerde satır düzeyinde yetkilendirme, klasik `AUTHORITY-CHECK` yerine deklaratif **DCL (`.asdcls`)** dosyaları ile yapılır. Böylece `SELECT` sorgusu veritabanına giderken `WHERE` koşuluna yetki filtresi otomatik eklenir.

```sql
@EndUserText.label: 'Satış Siparişi Analitik Yetki Kontrolü'
@MappingRole: true
define role ZI_Sales_Order_Analytics {
  grant select on ZI_Sales_Order_Analytics
    where ( SalesOrganization ) =
      aspect pfcg_auth( V_VBAK_VKO, VKORG, ACTVT = '03' );
}
```

- **`#CHECK`:** DCL varsa uygula, yoksa uyarı ver (önerilen varsayılan).
- **`#NOT_REQUIRED`:** Yetki kontrolü gerektirmeyen teknik/sabit değer view'ları için.

---

## 6. AMDP (ABAP Managed Database Procedures) ve SQLScript

Standart ABAP SQL veya CDS View Entity ile ifade edilmesi zor olan karmaşık senaryolarda (ör. çok adımlı ara tablolar, pencere fonksiyonları `OVER (PARTITION BY ...)`, özyinelemeli sorgular, karmaşık stok/maliyet simülasyonları) **AMDP** kullanılır.

### AMDP Nedir?
AMDP, **SAP HANA SQLScript** kodunu doğrudan bir **ABAP Global Class metodu** içinde yazmanızı ve yaşam döngüsünü (transport, versiyonlama, yetkilendirme) tamamen ABAP tarafında yönetmenizi sağlayan mekanizmadır.

### Temel Kurallar
1. Sınıf, `PUBLIC SECTION` içinde `INTERFACES if_amdp_marker_hdb.` arayüzünü implemente etmelidir.
2. AMDP metodu parametreleri:
   - Yalnızca **pass-by-value** (`VALUE(...)`) olabilir.
   - `RETURNING` parametresi kullanılamaz (`EXPORTING` veya `CHANGING` kullanılır).
   - İç içe (nested) tablo veya referans tipleri kabul edilmez; yalnızca düz yapılar, düz tablolar veya temel tipler kullanılır.
3. Metot implementasyonunda kullanılan tüm veritabanı tabloları, CDS view'ları veya diğer AMDP metotları `USING` ifadesinde açıkça beyan edilmelidir:

```abap
METHOD get_stock_analysis BY DATABASE PROCEDURE
                          FOR HDB
                          LANGUAGE SQLSCRIPT
                          OPTIONS READ-ONLY
                          USING mard mara.
  " HANA SQLScript kodu burada yer alır
ENDMETHOD.
```

### CDS vs AMDP: Hangisini Ne Zaman Seçmeli?

| Kriter | CDS View Entity | AMDP (SQLScript) |
| :--- | :--- | :--- |
| **Veritabanı Bağımsızlığı** | Yüksek (Open SQL / CDS katmanı) | HANA'ya özgü (`FOR HDB`) |
| **Fiori / OData / RAP Uyumu** | Doğrudan destekler | Doğrudan expose edilmez (CDS Table Function veya RAP Custom Entity ile sarılır) |
| **Karmaşık Prosedürel Mantık** | Sınırlı (tek SQL sorgusu) | Çok yüksek (değişkenler, ara tablo değişkenleri, window functions, `CE_*` / SQLScript) |
| **Performans** | HANA optimizer ile çok yüksek | Çok büyük veri setlerinde çok adımlı dönüşümler için en yüksek |
| **Öncelik Kuralı** | **İlk tercih** (mümkünse her zaman CDS) | Yalnızca CDS / ABAP SQL yetersiz kaldığında |

---

## Uygulamalı Kod Örnekleri

- [`examples/zi_sales_order_analytics.asddls`](./examples/zi_sales_order_analytics.asddls) — Modern `define view entity`, association, semantik anotasyon ve hesaplanmış alan örneği
- [`examples/zcl_amdp_stock_analysis.abap`](./examples/zcl_amdp_stock_analysis.abap) — `IF_AMDP_MARKER_HDB` ve SQLScript `WINDOW FUNCTION` tabanlı stok analizi AMDP sınıfı

---

**Önceki Konu:** [← 02 — Modern OO-ABAP Rehberi](./02-modern-oo-abap-rehberi.md) | **Sonraki Modül:** [05 — Modern SAP: RAP, BTP ve Fiori →](../05-Modern-SAP-RAP-BTP-Fiori/README.md)
