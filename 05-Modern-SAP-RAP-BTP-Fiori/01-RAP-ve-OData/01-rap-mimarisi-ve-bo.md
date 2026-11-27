# 🏛️ SAP RAP Mimarisi ve Business Object (BO) Geliştirme

**SAP RAP (ABAP RESTful Application Programming Model)**, SAP S/4HANA (On-Premise 1909+, Private Cloud, Public Cloud) ve SAP BTP ABAP Environment üzerinde **bulut uyumlu (Cloud-Ready / Clean Core)** kurumsal uygulamalar ve Web API'ler geliştirmek için kullanılan resmi ABAP programlama modelidir.

Klasik web geliştirme geçmişinden gelen mühendisler için RAP; **JPA/Hibernate (ORM) + Spring Data REST + Domain-Driven Design (DDD) Aggregate Root** konseptlerinin doğrudan SAP HANA ve ABAP çekirdeğine gömülmüş, yüksek performanslı kurumsal karşılığı olarak düşünülebilir.

---

## 1. RAP'in Evrimi: Klasik ABAP'tan ABAP Cloud'a

| Dönem | Teknoloji / Model | Karakteristik Özellik |
| :--- | :--- | :--- |
| **Klasik ERP (R/3)** | Dynpro, ALV, SEGW (Manuel OData V2) | İş mantığı, UI ve SQL iç içe; yüksek bakım maliyeti, Cloud uyumsuz. |
| **Geçiş Dönemi (S/4HANA 1511–1809)** | ABAP Programming Model for SAP Fiori (BOPF + `@OData.publish: true`) | CDS + BOPF tabanlı; sadece OData V2 destekli, artık yeni geliştirmeler için önerilmiyor. |
| **Modern Dönem (S/4HANA 1909+ & BTP)** | **SAP RAP (ABAP Cloud)** | CDS View Entities + BDEF + EML + OData V2/V4 + Draft + Strict Mode. SAP'nin tek stratejik ABAP modeli. |

---

## 2. RAP Business Object (BO) ve Veri Modelleme

RAP'te her iş varlığı (örneğin *Satış Siparişi*, *Seyahat Talebi* veya *Fatura*), bir **Business Object (BO)** olarak modellenir. Bir BO tek bir Root Entity'den oluşabileceği gibi, Parent–Child kompozisyon ağacı (örn. `Travel` → `Booking` → `BookingSupplement`) şeklinde de hiyerarşik olabilir.

### 2.1. Veri Modelleme Katmanları (VDM — Virtual Data Model)

1. **Veritabanı Tablosu (`ztravel_demo`):** Fiziksel kalıcılık (Persistence) katmanı. Modern RAP uygulamalarında UUID (`sysuuid_x16`) teknik anahtar olarak tercih edilir.
2. **Interface / Root View Entity (`ZI_TRAVEL_DEMO`):**
   - `define root view entity` ifadesi ile BO ağacının kökünü (Aggregate Root) tanımlar.
   - Teknik sütun adlarını (`booking_fee`) anlamlı CamelCase alan adlarına (`BookingFee`) dönüştürür.
   - Semantik anotasyonları (`@Semantics.amount.currencyCode`, `@Semantics.systemDateTime.lastChangedAt`) ve diğer varlıklara ilişkileri (`association`, `composition`) içerir.
   - 📄 Örnek: [zi_travel_demo.asddls](./examples/zi_travel_demo.asddls)
3. **Projection View (`ZC_TRAVEL_DEMO`):**
   - `provider contract transactional_query as projection on ZI_TRAVEL_DEMO` ile tanımlanır.
   - Aynı temel BO'yu farklı uygulamalara (örn. Yönetici Fiori App, Çalışan Self-Servis App veya Harici Partner API) farklı alanlar, filtreler ve UI anotasyonlarıyla sunar.
   - `@UI.lineItem`, `@UI.selectionField`, `@UI.facet`, `@Consumption.valueHelpDefinition` gibi Fiori Elements anotasyonları bu katmanda (veya ayrı bir **Metadata Extension - `.ddlx`** dosyasında) tutulur.
   - 📄 Örnek: [zc_travel_demo.asddls](./examples/zc_travel_demo.asddls)

> **Best Practice:** Gerçek kurumsal projelerde `@UI` anotasyonlarını Projection View içine gömmek yerine `@Metadata.allowExtensions: true` ekleyip ayrı bir **Metadata Extension (MDE)** nesnesinde tutmak, veri modeli ile UI sunumunu temiz biçimde ayrıştırır.

---

## 3. Behavior Definition (BDEF) ve Behavior Pool

CDS View'lar yalnızca **okuma (Read / Query)** yapısını tanımlar. Bir BO'nun **yazma, güncelleme, silme ve iş aksiyonu (Transactional Behavior)** yetenekleri **Behavior Definition (BDEF)** ile tanımlanır ve **Behavior Pool (ABAP Class)** içinde kodlanır.

### 3.1. `strict ( 2 );` Modu Nedir?
Modern ABAP Cloud / RAP projelerinde BDEF başına `strict ( 2 );` eklenir. Bu direktif derleyiciyi en güncel RAP kurallarına zorlar:
- Eksik mapping, tanımsız draft aksiyonları, yetki tanımı eksiklikleri veya eski sözdizimleri derleme zamanında (syntax error) engellenir.
- SAP'nin gelecekteki S/4HANA yükseltmeleriyle (Clean Core) tam uyumluluk garanti edilir.

### 3.2. Uygulama Türleri (Implementation Types)

RAP, mevcut SAP sistemlerinin gerçekliklerine uyum sağlamak için 3 farklı uygulama senaryosu sunar:

| Özellik | Managed | Unmanaged | Managed with Unmanaged Save |
| :--- | :--- | :--- | :--- |
| **CRUD (Create/Update/Delete)** | RAP Framework otomatik yönetir | Geliştirici ABAP ile manuel yazar | RAP Framework yönetir |
| **Transactional Buffer** | RAP Framework yönetir | Geliştirici manuel yazar | RAP Framework yönetir |
| **Veritabanına Kaydetme (Save)** | Framework `persistent table`'a yazar | Geliştirici `save()` içinde yazar | Geliştirici `save_modified()` içinde yazar |
| **Ne Zaman Kullanılır?** | Sıfırdan (Greenfield) geliştirilen modern bulut uygulamaları | Mevcut Legacy BAPI / Function Module (`BAPI_SALESORDER_CREATEFROMDAT2` vb.) sarmalanırken | CRUD'u RAP yönetsin ama kayıt anında özel BAPI, Update Task veya harici API tetiklensin istendiğinde |
| **Kod Maliyeti** | Çok Düşük | Yüksek | Orta |

---

## 4. RAP Runtime Yaşam Döngüsü (LUW — Logical Unit of Work)

RAP runtime, veritabanı bütünlüğünü (ACID) korumak için her işlemi iki kesin faza ayırır: **Interaction Phase** ve **Save Sequence**.

```mermaid
sequenceDiagram
    autonumber
    participant Client as Fiori / OData Client
    participant RT as RAP Runtime
    participant Handler as Local Handler (lhc_*)
    participant Saver as Local Saver (lsc_*)
    participant DB as SAP HANA DB

    rect rgb(235, 245, 255)
        Note over Client,Handler: 1. INTERACTION PHASE (Bellekte / Transactional Buffer)
        Client->>RT: POST / PATCH / Action (OData V4)
        RT->>Handler: Authorization & Lock Check
        RT->>Handler: Modify / Action Execution (EML)
        Handler->>RT: Determinations (on modify)
        RT-->>Client: Response (Buffer / Draft Güncellendi)
    end

    rect rgb(235, 255, 240)
        Note over Client,DB: 2. SAVE SEQUENCE (Commit & Persistence)
        Client->>RT: Activate / Save
        RT->>Handler: finalize() & Determinations (on save)
        RT->>Handler: check_before_save() & Validations (on save)
        alt Doğrulama Hatası Var (failed dolu)
            RT-->>Client: HTTP 400 + State Messages (Rollback)
        else Tüm Doğrulamalar Başarılı
            RT->>Saver: adjust_numbers() (Late Numbering)
            RT->>Saver: save() / save_modified()
            Saver->>DB: COMMIT WORK (Tek Atomik İşlem)
            RT-->>Client: HTTP 200 / 201 (Kaydedildi)
        end
    end
```

> **Kritik Kural:** Behavior Pool içinde **asla** doğrudan `COMMIT WORK` veya `ROLLBACK WORK` çağrılmaz. Transactional bütünlüğü RAP Framework yönetir; manuel `COMMIT WORK` runtime dump (`BEHAVIOR_ILLEGAL_STATEMENT`) üretir.

---

## 5. EML (Entity Manipulation Language)

**EML**, ABAP dilinin doğrudan RAP Business Object'leriyle konuşmak için tasarlanmış tip güvenli (type-safe) alt dilidir. SQL'in veritabanı tablolarıyla konuşması gibi, EML de RAP BO'larının transactional buffer'ı ile konuşur.

### Temel EML Komutları

1. **`READ ENTITIES`:** Buffer'dan veya DB'den kayıtları okur.
   ```abap
   READ ENTITIES OF zi_travel_demo IN LOCAL MODE
     ENTITY Travel
       FIELDS ( CustomerID BeginDate EndDate OverallStatus )
       WITH CORRESPONDING #( keys )
     RESULT DATA(lt_travels)
     FAILED failed.
   ```
2. **`MODIFY ENTITIES`:** Create, Update, Delete veya Action çağrısı yapar.
   ```abap
   MODIFY ENTITIES OF zi_travel_demo IN LOCAL MODE
     ENTITY Travel
       UPDATE FIELDS ( OverallStatus )
       WITH VALUE #( FOR ls_key IN keys
                     ( %tky          = ls_key-%tky
                       OverallStatus = 'A' ) )
     FAILED failed
     REPORTED reported.
   ```
3. **`COMMIT ENTITIES`:** Sadece RAP dışı tüketicilerde (örn. bir konsol testi, arka plan job'ı veya ABAP Unit testinde) Save Sequence'ı tetiklemek için kullanılır. Behavior Pool içinde kullanılmaz!

### Önemli EML Yapıları
- **`IN LOCAL MODE`:** Behavior Pool içinde kendi BO'nuza erişirken yetki kontrolünü ve `readonly` kısıtlarını atlayarak dahili güncelleme yapmanızı sağlar.
- **`%tky` (Transactional Key):** Hem Active hem de Draft kayıtlarını tek bir anahtar yapısında (`TravelUUID` + `%is_draft`) taşır. Draft aktif sistemlerde `%key` yerine her zaman **`%tky`** kullanılmalıdır.
- **`%cid` (Content ID):** `CREATE` işleminde henüz veritabanı anahtarı oluşmamış kayıtları aynı istek içinde referanslamak için kullanılan geçici kimliktir.
- **`failed` & `reported`:** Hata alan kayıtların anahtarları `failed` tablosuna, kullanıcıya gösterilecek hata/uyarı mesajları (`%msg`, `%element`, `%state_area`) `reported` tablosuna yazılır.

📄 Tüm EML kullanımlarının çalışan örneği: [zbp_i_travel_demo.abap](./examples/zbp_i_travel_demo.abap)

---

## 6. İş Mantığı Yapı Taşları: Determinations, Validations, Actions

### 6.1. Determinations (Otomatik Hesaplamalar)
Belirli alanlar değiştiğinde veya kayıt oluşturulduğunda framework tarafından **otomatik** tetiklenen yan etkisiz iş mantığıdır.
- **`on modify`:** Değişiklik anında (Interaction Phase) çalışır. Örn: Yeni kayıtta başlangıç durumunu `'O'` atamak (`setInitialStatus`), `BookingFee` değiştiğinde `TotalPrice`'ı yeniden hesaplamak (`calculateTotalPrice`).
- **`on save`:** Kaydetme anında (Save Sequence) çalışır. Örn: Sıralı belge numarası atamak (`setTravelNumber`).

### 6.2. Validations (Veri Doğrulamaları)
Her zaman **`on save`** fazında çalışır (Draft aktifse `Prepare` aksiyonu ile de tetiklenir). Veriyi **değiştirmez**, sadece doğrular. Hata varsa `failed` ve `reported` tablolarını doldurarak kaydı engeller.
- Örn: `validateCustomer` (Müşteri DB'de var mı?), `validateDates` (Bitiş tarihi başlangıçtan önce mi?).
- **`%element-<AlanAdı> = if_abap_behv=>mk-on`**: Fiori ekranında hatalı olan input alanının kırmızı çerçeveyle vurgulanmasını sağlar.

### 6.3. Actions (Kullanıcı / Sistem Aksiyonları)
Standart CRUD dışındaki özel iş operasyonlarıdır (HTTP `POST` ile tetiklenir).
- **Instance Action:** Seçili kayıt(lar) üzerinde çalışır. Örn: `acceptTravel`, `rejectTravel`, `deductDiscount`.
- **Static / Factory Action:** Yeni bir kayıt üretir veya varlık bağımsız çalışır.
- **Internal Action:** Dış dünyaya (OData'ya) kapalıdır; sadece Behavior Pool içinden EML ile çağrılır (`internal action recalcTotalPrice;`).
- **Dynamic Feature Control (`features : instance`):** `get_instance_features` metodu ile kaydın durumuna göre butonları aktif/pasif yapabilirsiniz (örn. zaten onaylanmış bir seyahatte *"Onayla"* butonunu pasifleştirme).

---

## 7. Draft Handling (Taslak Yönetimi)

Kurumsal uygulamalarda kullanıcılar uzun formları doldururken tarayıcıyı kapatabilir, cihaz değiştirebilir veya yarıda bırakabilir. **RAP Draft Mekanizması**, tamamlanmamış verileri ana tabloyu (`ztravel_demo`) kirletmeden paralel bir **Draft Tablosunda** (`ztravel_demo_d`) güvenle saklar.

### Draft Nasıl Çalışır?
1. BDEF'e `with draft;` ve `draft table ztravel_demo_d` eklenir.
2. Kullanıcı Fiori'de *"Düzenle (Edit)"* dediğinde RAP, aktif kaydın bir kopyasını draft tablosuna alır ve kaydı kilitler (**Durable Lock**).
3. Kullanıcı her alan değişikliğinde OData `PATCH` ile draft tablosu güncellenir; **`side effects`** tanımı sayesinde örneğin `BookingFee` değiştiğinde UI otomatik olarak `TotalPrice` alanını yeniler.
4. Kullanıcı *"Kaydet (Save)"* dediğinde `draft determine action Prepare` (tüm validation'lar) ve ardından `draft action Activate` çalışır; veri ana tabloya yazılır ve draft silinir.
5. **State Messages (`%state_area`):** Draft kayıtlarda doğrulama hatalarının ekran yenilense bile kaybolmaması için mesajlar `%state_area` etiketiyle ilişkilendirilir ve her doğrulama başında temizlenir.

📄 Tam BDEF örneği: [zi_travel_demo.bdef](./examples/zi_travel_demo.bdef)

---

## 8. Service Definition ve Service Binding

Veri modeli ve iş mantığı hazır olduğunda, bunları dış dünyaya açmak için iki hafif (kodsuz) katman tanımlanır:

### 8.1. Service Definition (`ZUI_TRAVEL_DEMO_O4`)
Hangi CDS Projection View'larının bu servis kapsamında dışarıya açılacağını (expose) belirler. Protokolden bağımsızdır.

```abap
@EndUserText.label: 'Service Definition for Travel Demo'
define service ZUI_TRAVEL_DEMO_O4 {
  expose ZC_TRAVEL_DEMO          as Travel;
  expose /DMO/I_Agency           as Agency;
  expose /DMO/I_Customer         as Customer;
  expose I_Currency              as Currency;
  expose /DMO/I_Overall_Status_VH as OverallStatus;
}
```

### 8.2. Service Binding (`ZUI_TRAVEL_DEMO_O4`)
Service Definition'ı somut bir iletişim protokolüne ve tüketim senaryosuna bağlar:

| Binding Type | Kullanım Senaryosu |
| :--- | :--- |
| **OData V4 - UI** | SAP Fiori Elements uygulamaları için önerilen standart (Draft, Side Effects, Value Help destekli). |
| **OData V4 - Web API** | Harici sistemlerin (BTP, Python, Node.js, Middleware) tüketeceği UI'sız REST API'ler. |
| **OData V2 - UI / Web API** | Eski Fiori sürümleri veya sadece V2 destekleyen legacy entegrasyonlar için. |
| **InA - UI** | SAP Analytics Cloud (SAC) analitik sorguları için. |

Eclipse ADT'de Service Binding'i **Publish** ettiğiniz anda OData servisi canlıya alınır ve tek tıkla **"Preview"** diyerek çalışan Fiori Elements List Report & Object Page uygulamasını tarayıcıda test edebilirsiniz.

---

## 🧭 Navigasyon

- ⬅️ **Alt Modül Giriş:** [01 — RAP ve OData README](./README.md)
- ➡️ **Sonraki Konu:** [02 — OData V2/V4 Protokolü ve S/4HANA API'leri](./02-odata-v2-v4-ve-api.md)
