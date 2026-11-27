# 🌐 OData (V2 & V4) Protokolü ve SAP S/4HANA API Ekosistemi

**OData (Open Data Protocol)**, REST mimarisi üzerine inşa edilmiş, OASIS ve ISO/IEC tarafından standartlaştırılmış bir veri erişim protokolüdür. Standart REST API'lerde her ekip filtreleme, sayfalama veya sıralama için kendi query parametrelerini (`?page=2&sortBy=date` vs `?offset=20&order=desc`) icat ederken, **OData tüm bu kuralları standartlaştırır** ve servisin veri şemasını makine tarafından okunabilir (`$metadata`) hale getirir.

SAP ekosisteminde hem **Fiori arayüzleri** hem de **S/4HANA dış entegrasyonları (BTP, CRM, E-Ticaret, Mobil)** için birincil iletişim standardı OData'dır.

---

## 1. OData V2 vs OData V4 Karşılaştırması

SAP S/4HANA'da hem eski nesil V2 servisleri hem de modern RAP tabanlı V4 servisleri bir arada bulunur. Yeni geliştirmelerde SAP'nin stratejik standardı **OData V4**'tür.

| Özellik | OData V2 | OData V4 (Modern Standart) |
| :--- | :--- | :--- |
| **Varsayılan Payload Formatı** | XML (AtomPub) — JSON için `$format=json` gerekir | **JSON** (çok daha hafif, gereksiz sarmalayıcılar yok) |
| **JSON Sarmalama (`d.results`)** | `{ "d": { "results": [ ... ] } }` | `{ "value": [ ... ] }` |
| **Tarih Formatı** | `/Date(1735689600000)/` (Epoch ms string) | **ISO 8601** (`"2026-11-27"`, `"2026-11-27T10:30:00Z"`) |
| **İç İçe `$expand` Filtreleme** | Desteklemez | Destekler: `$expand=_Booking($filter=Status eq 'B';$select=BookingID)` |
| **Analitik / Aggregation (`$apply`)** | Yok | Yerleşik (`$apply=groupby((CurrencyCode),aggregate(TotalPrice with sum as Total))`) |
| **Batch Formatı** | Yalnızca `multipart/mixed` | `multipart/mixed` **ve JSON Batch** (`application/json`) |
| **HTTP PATCH / MERGE** | `MERGE` veya `PUT` | Standart **`PATCH`** (kısmi güncelleme) |
| **RAP / Fiori Elements Desteği** | Kısıtlı (Side Effects sınırlı) | **Tam Destek** (Draft, Side Effects, Analytical Table, Deep Create) |
| **Klasik Araç / Framework** | `SEGW` (SAP Gateway) | **SAP RAP** & **SAP CAP** |

---

## 2. RESTful Kaynak Yapısı ve HTTP Metotları

Bir OData V4 servisinde her CDS Entity bir **EntitySet** (koleksiyon) olarak URL'de yer alır:

| İşlem | HTTP Metodu | Örnek URL (OData V4) | Açıklama |
| :--- | :--- | :--- | :--- |
| **Şema Okuma** | `GET` | `.../Travel/$metadata` | Servisin tüm Entity, alan tipleri, aksiyon ve anotasyonlarını CSDL (XML) olarak döner. |
| **Liste Okuma** | `GET` | `.../Travel` | Tüm seyahat kayıtlarını listeler. |
| **Tek Kayıt Okuma** | `GET` | `.../Travel(TravelUUID=guid'...',IsActiveEntity=true)` | Primary key ile tek bir kaydı getirir. |
| **Oluşturma** | `POST` | `.../Travel` | Request body'deki JSON ile yeni kayıt oluşturur (`201 Created`). |
| **Kısmi Güncelleme** | `PATCH` | `.../Travel(TravelUUID=...,IsActiveEntity=true)` | Sadece body'de gönderilen alanları günceller (`200 OK` / `204 No Content`). |
| **Silme** | `DELETE` | `.../Travel(TravelUUID=...,IsActiveEntity=true)` | İlgili kaydı siler (`204 No Content`). |
| **Bound Action** | `POST` | `.../Travel(...)/com.sap.gateway.srvd.zui_travel_demo_o4.v0001.acceptTravel` | RAP BDEF'te tanımlanan `acceptTravel` aksiyonunu tetikler. |

---

## 3. Temel OData Query Parametreleri

OData'nın en güçlü yanı, veritabanına gönderilecek sorgunun (Code Pushdown) istemci tarafından standart URL parametreleriyle şekillendirilebilmesidir.

### 3.1. `$select` — Sadece İhtiyaç Duyulan Alanları Çekme
HANA Columnar veritabanında gereksiz sütunları okumamak için her zaman kullanılmalıdır:
```http
GET /sap/opu/odata4/sap/zui_travel_demo_o4/srvd/sap/zui_travel_demo_o4/0001/Travel?$select=TravelID,CustomerID,TotalPrice,CurrencyCode
```

### 3.2. `$filter` — Veritabanı Seviyesinde Filtreleme
Standart operatörler: `eq` (=), `ne` (!=), `gt` (>), `ge` (>=), `lt` (<), `le` (<=), `and`, `or`, `not`, `contains()`, `startswith()`.
```http
GET .../Travel?$filter=OverallStatus eq 'A' and TotalPrice gt 1500 and CurrencyCode eq 'EUR'
```

### 3.3. `$expand` — İlişkili Varlıkları (Associations) Tek İstekle Getirme
N+1 sorgu problemini ortadan kaldırır. OData V4'te expand içinde alt `$select` ve `$filter` yazılabilir:
```http
GET .../Travel?$select=TravelID,TotalPrice&$expand=_Customer($select=FirstName,LastName),_Agency($select=Name)
```

### 3.4. `$top`, `$skip`, `$orderby` ve `$count` — Sayfalama ve Sıralama
```http
GET .../Travel?$orderby=TotalPrice desc&$top=20&$skip=40&$count=true
```
- `$top=20`: İlk 20 kaydı getir (SQL `LIMIT 20`).
- `$skip=40`: İlk 40 kaydı atla (SQL `OFFSET 40`).
- `$count=true`: Response içine `@odata.count` ile toplam kayıt sayısını ekler (UI pagination bar için).

### 3.5. `$batch` — Toplu İstek (Batch Processing)
Birden fazla okuma (`GET`) veya yazma (`POST`/`PATCH`/`DELETE`) işlemini tek bir HTTP `POST .../$batch` isteğinde birleştirir. Ağ gecikmesini (network round-trip) ciddi ölçüde düşürür ve **Changeset** blokları ile birden fazla yazma işlemini tek bir **atomik veritabanı transaction'ı** (ya hep ya hiç) içinde çalıştırır.

**OData V4 JSON Batch Örneği:**
```http
POST /sap/opu/odata4/.../0001/$batch HTTP/1.1
Content-Type: application/json
X-CSRF-Token: <token>

{
  "requests": [
    {
      "id": "1",
      "atomicityGroup": "g1",
      "method": "POST",
      "url": "Travel",
      "headers": { "Content-Type": "application/json" },
      "body": { "AgencyID": "070001", "CustomerID": "000001", "BookingFee": 250, "CurrencyCode": "EUR" }
    },
    {
      "id": "2",
      "atomicityGroup": "g1",
      "method": "PATCH",
      "url": "Travel(TravelUUID=11111111-2222-3333-4444-555555555555,IsActiveEntity=true)",
      "headers": { "Content-Type": "application/json", "If-Match": "*" },
      "body": { "Description": "Güncellenmiş seyahat" }
    }
  ]
}
```
> Aynı `atomicityGroup` içindeki isteklerden biri hata verirse, gruptaki diğer tüm işlemler otomatik olarak **rollback** edilir.

---

## 4. Eşzamanlılık ve Güvenlik Mekanizmaları

### 4.1. ETag ve Optimistic Locking (İyimser Kilitleme)
İki kullanıcı aynı anda aynı seyahat kaydını okuyup farklı değişiklikler yapmaya çalışırsa, son kaydedenin ilk kaydedenin verisini farkında olmadan ezmesine **Lost Update (Kayıp Güncelleme)** problemi denir. OData bunu HTTP **ETag** mekanizmasıyla çözer.

```mermaid
sequenceDiagram
    participant U1 as Kullanıcı A
    participant SAP as SAP RAP / OData V4
    participant U2 as Kullanıcı B

    U1->>SAP: GET /Travel(id)
    SAP-->>U1: 200 OK (ETag: W/"20261127100000")
    U2->>SAP: GET /Travel(id)
    SAP-->>U2: 200 OK (ETag: W/"20261127100000")

    U1->>SAP: PATCH /Travel(id) [If-Match: W/"20261127100000"]
    SAP-->>U1: 200 OK (Yeni ETag: W/"20261127100500")

    U2->>SAP: PATCH /Travel(id) [If-Match: W/"20261127100000"]
    Note over SAP: Beklenen ETag uyuşmuyor!
    SAP-->>U2: 412 Precondition Failed
```

- RAP BDEF'te tanımladığımız `etag master LocalLastChangedAt` satırı, bu ETag header'ının otomatik üretilmesini ve her `PATCH`/`DELETE`/Action çağrısında kontrol edilmesini sağlar.
- `If-Match: *` gönderilirse ETag kontrolü atlanır (yalnızca bilinçli entegrasyon senaryolarında kullanılmalıdır).

### 4.2. CSRF Token Yönetimi (Cross-Site Request Forgery Koruması)
SAP Gateway / ICF, durum değiştiren tüm isteklerde (`POST`, `PATCH`, `PUT`, `DELETE`) geçerli bir **CSRF Token** ve oturum çerezi (`Cookie`) zorunlu kılar. Token olmadan yapılan yazma istekleri **`403 Forbidden (CSRF token validation failed)`** hatası döner.

**Standart 2 Adımlı CSRF Akışı (Postman / Harici İstemci):**
1. **Token Al (`GET` veya `HEAD`):**
   ```http
   HEAD /sap/opu/odata4/.../0001/ HTTP/1.1
   Authorization: Basic <base64> (veya Bearer <JWT>)
   X-CSRF-Token: Fetch
   ```
   **Yanıt Header'ları:**
   ```http
   X-CSRF-Token: a1B2c3D4e5F6g7H8i9J0==
   Set-Cookie: SAP_SESSIONID_S4H_100=...; path=/; HttpOnly
   ```
2. **Yazma İsteğini Gönder (`POST` / `PATCH`):**
   İlk adımdan gelen **`X-CSRF-Token`** ve **`Cookie`** değerleri birlikte gönderilir:
   ```http
   POST /sap/opu/odata4/.../0001/Travel HTTP/1.1
   X-CSRF-Token: a1B2c3D4e5F6g7H8i9J0==
   Cookie: SAP_SESSIONID_S4H_100=...
   Content-Type: application/json
   ```

> **İpucu:** SAP BTP **Destination Service** veya **SAP Cloud SDK** kullandığınızda CSRF token alma ve cookie taşıma işlemi kütüphane tarafından otomatik olarak yönetilir.

---

## 5. SAP Business Accelerator Hub (`api.sap.com`)

**Clean Core** prensibinin altın kuralı şudur: *"SAP'nin zaten standart olarak sunduğu bir API varken özel (Z*) OData servisi yazma!"*

**[SAP Business Accelerator Hub (api.sap.com)](https://api.sap.com)**, SAP S/4HANA Cloud, S/4HANA On-Premise, SuccessFactors, Ariba ve BTP ürünlerinin tüm resmi **OData V2/V4**, **REST**, **SOAP** API'lerini, **Business Event**'lerini ve **CDS View**'larını barındıran merkezi katalogdur.

### En Sık Kullanılan Standart S/4HANA OData API'leri

| Süreç / Alan | Standart API Adı | Teknik Servis Adı | Protokol |
| :--- | :--- | :--- | :--- |
| **Müşteri / Tedarikçi** | Business Partner (A2X) | `API_BUSINESS_PARTNER` | OData V2 |
| **Satış Siparişi (O2C)** | Sales Order (A2X) | `API_SALES_ORDER_SRV` / `CE_SALESORDER_0001` | OData V2 / V4 |
| **Satın Alma Siparişi (P2P)** | Purchase Order (A2X) | `API_PURCHASEORDER_PROCESS_SRV` / `CE_PURCHASEORDER_0001` | OData V2 / V4 |
| **Malzeme Ana Verisi** | Product Master (A2X) | `API_PRODUCT_SRV` / `CE_PRODUCT_0002` | OData V2 / V4 |
| **Finansal Kayıt (FI)** | Journal Entry - Post | `API_OPLACCTGDOCITEMCUBE_SRV` | OData V2 / SOAP |

### `api.sap.com` Nasıl Kullanılır?
1. **Ürün Seçimi:** `SAP S/4HANA Cloud Public Edition` veya `SAP S/4HANA` (On-Premise) seçilir.
2. **Try Out (Sandbox):** API detay sayfasında SAP'nin sunduğu ücretsiz **Sandbox ortamı** üzerinden tarayıcı içinden doğrudan canlı `GET`/`POST` testleri yapılabilir.
3. **EDMX / OpenAPI İndirme:** `API Specification` sekmesinden `.edmx` (OData) veya `.json` (OpenAPI) dosyası indirilip doğrudan **SAP CAP (`cds import`)**, **Postman** veya **RAP Service Consumption Model** içine aktarılabilir.
4. **Communication Scenario:** S/4HANA Cloud'da bir API'yi dışarı açmak için gereken `SAP_COM_xxxx` iletişim senaryosu bilgisi yine bu sayfada yer alır.

---

## 🧭 Navigasyon

- ⬅️ **Önceki Konu:** [01 — RAP Mimarisi ve Business Object](./01-rap-mimarisi-ve-bo.md)
- ⬆️ **Alt Modül Giriş:** [01 — RAP ve OData README](./README.md)
- ➡️ **Sonraki Alt Modül:** [02 — SAP BTP, CAP ve Fiori/UI5](../02-BTP-ve-Fiori/README.md)
