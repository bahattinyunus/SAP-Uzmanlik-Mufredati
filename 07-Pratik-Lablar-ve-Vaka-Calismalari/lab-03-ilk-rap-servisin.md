# 🧪 Lab 03: İlk RAP Servisin — Sipariş Onay Uygulaması (ABAP RAP & OData V4)

> **Zorluk:** 🟠 Orta – İleri | **Tahmini Süre:** 90–120 dk | **Odak:** ABAP Cloud, Managed RAP, CDS View Entity, BDEF, EML, OData V4, Fiori Elements Preview

---

## 🎯 Senaryo ve Mimari Hedef

Bu laboratuvarda **Eclipse ADT** ve **SAP BTP ABAP Environment (Trial)** üzerinde sıfırdan bir **"Sipariş Onay Uygulaması (Sales Order Approval App)"** geliştireceksiniz. Kullanıcılar Fiori Elements arayüzünden yeni sipariş onay talebi oluşturabilecek, tutar doğrulamalarından geçecek ve **Onayla (`approveOrder`) / Reddet (`rejectOrder`)** butonlarıyla sipariş durumunu güncelleyebilecektir.

### RAP Katman Mimarisi

```mermaid
flowchart LR
    DB["Database Table<br/>ZSO_APPROVAL"] --> IV["Interface View<br/>ZI_SO_APPROVAL"]
    IV --> CV["Consumption View<br/>ZC_SO_APPROVAL"]
    MDE["Metadata Extension<br/>ZC_SO_APPROVAL"] -.-> CV
    IV --> BDEF["Behavior Def + Impl<br/>ZI_SO_APPROVAL / ZBP_I_SO_APPROVAL"]
    CV --> PBDEF["Projection BDEF<br/>ZC_SO_APPROVAL"]
    BDEF --> PBDEF
    CV --> SRVD["Service Definition<br/>ZUI_SO_APPROVAL_O4"]
    SRVD --> SRVB["Service Binding<br/>OData V4 - UI"]
    SRVB --> FIORI["Fiori Elements<br/>Preview App"]
```

> [!IMPORTANT]
> BTP Trial sisteminde ortak bir geliştirme alanı kullanıyorsanız tüm nesne isimlerinin sonuna kendi benzersiz **3 haneli grup/kişi kodunuzu** ekleyin (ör. `ZSO_APPROVAL_001`). Aşağıdaki kodlarda okunabilirlik için standart `Z...` isimleri kullanılmıştır.

---

## 📝 Adım 1: Veritabanı Tablosu (`ZSO_APPROVAL`) ve Örnek Veri Üretici

### Görev
1. Eclipse ADT'de paketinizin üzerine sağ tıklayıp **New → Other ABAP Repository Object → Dictionary → Database Table** seçerek `ZSO_APPROVAL` tablosunu oluşturun.
2. Alanlar: `client`, `order_uuid` (PK, `sysuuid_x16`), `order_id` (`abap.char(10)`), `customer_name` (`abap.char(60)`), `total_amount` (`abap.curr(15,2)`), `currency_code` (`abap.cuky`), `status` (`abap.char(1)` — `O`: Open, `A`: Approved, `R`: Rejected), `approval_note` (`abap.char(120)`), ve RAP ETag/Admin alanları (`created_by`, `created_at`, `last_changed_by`, `last_changed_at`, `local_last_changed_at`).
3. `if_oo_adt_classrun` implement eden `ZCL_SO_DATA_GEN` sınıfı ile tabloya 3 adet örnek kayıt basın.

<details>
<summary>💡 İpuçları (Adım 1)</summary>

- `abap.curr` tipindeki `total_amount` alanı için `@Semantics.amount.currencyCode : 'zso_approval.currency_code'` anotasyonu zorunludur.
- Draft desteği kullanacağımız için `local_last_changed_at` (`abp_locinst_lastchange_tstmpl`) alanı kritik öneme sahiptir; RAP bu alanı iyimser kilitleme (ETag) için kullanır.
- `ZCL_SO_DATA_GEN` sınıfını ADT'de `F9` tuşuyla konsol uygulaması olarak çalıştırabilirsiniz.

</details>

<details>
<summary>✅ Tam Çözüm (Adım 1)</summary>

**1. `ZSO_APPROVAL` (Database Table)**
```abap
@EndUserText.label : 'Sipariş Onay Tablosu'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zso_approval {
  key client            : abap.clnt not null;
  key order_uuid        : sysuuid_x16 not null;
  order_id              : abap.char(10);
  customer_name         : abap.char(60);
  @Semantics.amount.currencyCode : 'zso_approval.currency_code'
  total_amount          : abap.curr(15,2);
  currency_code         : abap.cuky;
  status                : abap.char(1);
  approval_note         : abap.char(120);
  created_by            : abp_creation_user;
  created_at            : abp_creation_tstmpl;
  last_changed_by       : abp_lastchange_user;
  last_changed_at       : abp_lastchange_tstmpl;
  local_last_changed_at : abp_locinst_lastchange_tstmpl;
}
```

**2. `ZCL_SO_DATA_GEN` (Örnek Veri Üretici — F9 ile çalıştırın)**
```abap
CLASS zcl_so_data_gen DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_so_data_gen IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_orders TYPE STANDARD TABLE OF zso_approval WITH EMPTY KEY.
    GET TIME STAMP FIELD DATA(lv_ts).

    TRY.
        lt_orders = VALUE #(
          ( order_uuid = cl_system_uuid=>create_uuid_x16_static( )
            order_id = 'SO-10001' customer_name = 'Anadolu Makina A.Ş.'
            total_amount = '125000.00' currency_code = 'TRY' status = 'O'
            approval_note = 'Acil sevkiyat bekliyor'
            created_at = lv_ts last_changed_at = lv_ts local_last_changed_at = lv_ts )
          ( order_uuid = cl_system_uuid=>create_uuid_x16_static( )
            order_id = 'SO-10002' customer_name = 'Ege Lojistik Ltd.'
            total_amount = '42500.00' currency_code = 'EUR' status = 'A'
            approval_note = 'Kredi limiti onaylandı'
            created_at = lv_ts last_changed_at = lv_ts local_last_changed_at = lv_ts )
          ( order_uuid = cl_system_uuid=>create_uuid_x16_static( )
            order_id = 'SO-10003' customer_name = 'Marmara Otomotiv'
            total_amount = '89000.00' currency_code = 'USD' status = 'O'
            approval_note = 'Genel müdür onayı gerekli'
            created_at = lv_ts last_changed_at = lv_ts local_last_changed_at = lv_ts ) ).

        DELETE FROM zso_approval.
        INSERT zso_approval FROM TABLE @lt_orders.
        out->write( |{ sy-dbcnt } adet örnek sipariş kaydı eklendi.| ).
      CATCH cx_uuid_error INTO DATA(lx_err).
        out->write( lx_err->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
```

</details>

---

## 📝 Adım 2: Interface View (`ZI_SO_APPROVAL`), Consumption View (`ZC_SO_APPROVAL`) ve Metadata Extension

### Görev
1. `ZSO_APPROVAL` üzerine **Root View Entity** olarak `ZI_SO_APPROVAL` oluşturun. Admin alanlarına uygun `@Semantics.*` anotasyonlarını ekleyin ve `Status` için okunabilir metin (`StatusText`) + Fiori renk kodu (`StatusCriticality`: `A` → `3` Yeşil, `R` → `1` Kırmızı, `O` → `2` Sarı) hesaplayın.
2. UI katmanı için `ZC_SO_APPROVAL` projection view'ını oluşturun ve `@Metadata.allowExtensions: true` ekleyin.
3. Fiori List Report & Object Page kolonlarını ve **Onayla / Reddet** aksiyon butonlarını tanımlayan `ZC_SO_APPROVAL` Metadata Extension (MDE) dosyasını oluşturun.

<details>
<summary>💡 İpuçları (Adım 2)</summary>

- Fiori Elements criticality değerleri: `1` = Kırmızı (Negative), `2` = Sarı (Critical), `3` = Yeşil (Positive), `0` = Gri (Neutral).
- Projection view'da `define root view entity ZC_SO_APPROVAL provider contract transactional_query as projection on ZI_SO_APPROVAL` söz dizimini kullanın.
- Aksiyon butonlarını Fiori araç çubuğuna eklemek için MDE içinde `{ type: #FOR_ACTION, dataAction: 'approveOrder', label: 'Onayla' }` tanımlayın.

</details>

<details>
<summary>✅ Tam Çözüm (Adım 2)</summary>

**1. `ZI_SO_APPROVAL` (Interface Root View Entity)**
```sql
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sipariş Onay Interface View'
define root view entity ZI_SO_APPROVAL
  as select from zso_approval
{
  key order_uuid            as OrderUuid,
      order_id              as OrderId,
      customer_name         as CustomerName,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      total_amount          as TotalAmount,
      currency_code         as CurrencyCode,
      status                as Status,
      case status
        when 'A' then 'Onaylandı'
        when 'R' then 'Reddedildi'
        else 'Onay Bekliyor'
      end                   as StatusText,
      case status
        when 'A' then 3
        when 'R' then 1
        else 2
      end                   as StatusCriticality,
      approval_note         as ApprovalNote,

      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
```

**2. `ZC_SO_APPROVAL` (Consumption Projection View)**
```sql
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sipariş Onay Consumption View'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_SO_APPROVAL
  provider contract transactional_query
  as projection on ZI_SO_APPROVAL
{
  key OrderUuid,
      @Search.defaultSearchElement: true
      OrderId,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      CustomerName,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      TotalAmount,
      CurrencyCode,
      Status,
      StatusText,
      StatusCriticality,
      ApprovalNote,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt
}
```

**3. `ZC_SO_APPROVAL` (Metadata Extension — MDE)**
```sql
@Metadata.layer: #CORE
@UI: {
  headerInfo: {
    typeName: 'Sipariş Onayı',
    typeNamePlural: 'Sipariş Onayları',
    title: { type: #STANDARD, value: 'OrderId' },
    description: { type: #STANDARD, value: 'CustomerName' }
  }
}
annotate entity ZC_SO_APPROVAL with
{
  @UI.facet: [
    { id: 'GeneralInfo', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE,
      label: 'Sipariş Bilgileri', position: 10 }
  ]

  @UI.hidden: true
  OrderUuid;

  @UI: {
    lineItem:       [ { position: 10, label: 'Sipariş No' },
                      { type: #FOR_ACTION, dataAction: 'approveOrder', label: 'Onayla' },
                      { type: #FOR_ACTION, dataAction: 'rejectOrder',  label: 'Reddet' } ],
    identification: [ { position: 10, label: 'Sipariş No' },
                      { type: #FOR_ACTION, dataAction: 'approveOrder', label: 'Onayla' },
                      { type: #FOR_ACTION, dataAction: 'rejectOrder',  label: 'Reddet' } ],
    selectionField: [ { position: 10 } ]
  }
  OrderId;

  @UI: {
    lineItem:       [ { position: 20, label: 'Müşteri Adı' } ],
    identification: [ { position: 20, label: 'Müşteri Adı' } ],
    selectionField: [ { position: 20 } ]
  }
  CustomerName;

  @UI: {
    lineItem:       [ { position: 30, label: 'Toplam Tutar' } ],
    identification: [ { position: 30, label: 'Toplam Tutar' } ]
  }
  TotalAmount;

  @UI: {
    lineItem:       [ { position: 40, label: 'Durum', criticality: 'StatusCriticality' } ],
    identification: [ { position: 40, label: 'Durum', criticality: 'StatusCriticality' } ],
    selectionField: [ { position: 30 } ]
  }
  StatusText;

  @UI: {
    lineItem:       [ { position: 50, label: 'Onay Notu' } ],
    identification: [ { position: 50, label: 'Onay Notu' } ]
  }
  ApprovalNote;

  @UI.hidden: true
  Status;

  @UI.hidden: true
  StatusCriticality;
}
```

</details>

---

## 📝 Adım 3: Managed Behavior Definition (`ZI_SO_APPROVAL` & `ZC_SO_APPROVAL`)

### Görev
1. `ZI_SO_APPROVAL` üzerine sağ tıklayıp **New Behavior Definition** seçin (`Managed` tipinde).
2. Aşağıdaki özellikleri tanımlayın:
   - `strict ( 2 );` ve `with draft;` (ADT Quick Fix `Ctrl + 1` ile `zso_approval_d` draft tablosunu otomatik oluşturabilirsiniz).
   - `numbering : managed` (`OrderUuid` otomatik üretilsin).
   - `field ( readonly ) Status, CreatedBy, CreatedAt, LastChangedBy, LastChangedAt, LocalLastChangedAt;`
   - `field ( mandatory ) OrderId, CustomerName, TotalAmount, CurrencyCode;`
   - Determination: `setInitialStatus on modify { create; }`
   - Validation: `validateAmount on save { create; field TotalAmount; }`
   - Actions (dinamik aktif/pasif kontrolü ile): `action ( features : instance ) approveOrder result [1] $self;` ve `rejectOrder`.
3. `ZC_SO_APPROVAL` için Projection Behavior Definition oluşturun ve `approveOrder`, `rejectOrder` aksiyonları ile draft aksiyonlarını dışa açın.

<details>
<summary>💡 İpuçları (Adım 3)</summary>

- `draft table zso_approval_d;` satırının üzerinde kırmızı hata çıkacaktır; imleci üzerine getirip `Ctrl + 1` (Quick Fix) → *Create draft table* seçeneğini tıklayın.
- `mapping for zso_approval` bloğunda CDS alan isimleri ile veritabanı kolon isimlerini eşleştirmeyi unutmayın.

</details>

<details>
<summary>✅ Tam Çözüm (Adım 3)</summary>

**1. `ZI_SO_APPROVAL` (Managed Behavior Definition)**
```abap
managed implementation in class zbp_i_so_approval unique;
strict ( 2 );
with draft;

define behavior for ZI_SO_APPROVAL alias SalesOrder
persistent table zso_approval
draft table zso_approval_d
lock master total etag LastChangedAt
authorization master ( instance )
etag master LocalLastChangedAt
{
  create;
  update;
  delete;

  field ( numbering : managed, readonly ) OrderUuid;
  field ( readonly ) Status, CreatedBy, CreatedAt, LastChangedBy, LastChangedAt, LocalLastChangedAt;
  field ( mandatory ) OrderId, CustomerName, TotalAmount, CurrencyCode;

  determination setInitialStatus on modify { create; }
  validation validateAmount on save { create; field TotalAmount; }

  action ( features : instance ) approveOrder result [1] $self;
  action ( features : instance ) rejectOrder  result [1] $self;

  draft action Edit;
  draft action Activate optimized;
  draft action Discard;
  draft action Resume;
  draft determine action Prepare
  {
    validation validateAmount;
  }

  mapping for zso_approval
  {
    OrderUuid          = order_uuid;
    OrderId            = order_id;
    CustomerName       = customer_name;
    TotalAmount        = total_amount;
    CurrencyCode       = currency_code;
    Status             = status;
    ApprovalNote       = approval_note;
    CreatedBy          = created_by;
    CreatedAt          = created_at;
    LastChangedBy      = last_changed_by;
    LastChangedAt      = last_changed_at;
    LocalLastChangedAt = local_last_changed_at;
  }
}
```

**2. `ZC_SO_APPROVAL` (Projection Behavior Definition)**
```abap
projection;
strict ( 2 );
use draft;

define behavior for ZC_SO_APPROVAL alias SalesOrder
{
  use create;
  use update;
  use delete;

  use action approveOrder;
  use action rejectOrder;

  use action Edit;
  use action Activate;
  use action Discard;
  use action Resume;
  use action Prepare;
}
```

</details>

---

## 📝 Adım 4: Behavior Implementation (`ZBP_I_SO_APPROVAL`) — EML ile İş Mantığı

### Görev
`ZI_SO_APPROVAL` BDEF'inde `zbp_i_so_approval` üzerine `Ctrl + 1` yaparak Behavior Pool sınıfını oluşturun ve Local Types sekmesinde şu 5 metodu kodlayın:
1. `setInitialStatus`: Yeni oluşturulan kayıtların `Status` değerini `'O'` (Open) yapar.
2. `validateAmount`: `TotalAmount <= 0` ise `failed` ve `reported` tablolarına hata mesajı ekleyerek kaydetmeyi engeller.
3. `approveOrder` / `rejectOrder`: `Status` alanını `'A'` veya `'R'` olarak günceller ve güncel satırı `result` olarak döndürür.
4. `get_instance_features`: Zaten onaylanmış (`A`) bir kayıtta `approveOrder` butonunu, reddedilmiş (`R`) bir kayıtta `rejectOrder` butonunu Fiori ekranında otomatik olarak **pasif (disabled)** yapar.

<details>
<summary>💡 İpuçları (Adım 4)</summary>

- RAP handler içinde her zaman `READ ENTITIES OF zi_so_approval IN LOCAL MODE` ve `MODIFY ENTITIES OF zi_so_approval IN LOCAL MODE` kullanın.
- `new_message_with_text( severity = if_abap_behv_message=>severity-error text = '...' )` ile özel mesaj sınıfı oluşturmadan hızlıca Fiori toast/popover hata mesajı üretebilirsiniz.

</details>

<details>
<summary>✅ Tam Çözüm (Adım 4)</summary>

```abap
CLASS lhc_salesorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR SalesOrder RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR SalesOrder RESULT result.

    METHODS setInitialStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR SalesOrder~setInitialStatus.

    METHODS validateAmount FOR VALIDATE ON SAVE
      IMPORTING keys FOR SalesOrder~validateAmount.

    METHODS approveOrder FOR MODIFY
      IMPORTING keys FOR ACTION SalesOrder~approveOrder RESULT result.

    METHODS rejectOrder FOR MODIFY
      IMPORTING keys FOR ACTION SalesOrder~rejectOrder RESULT result.
ENDCLASS.

CLASS lhc_salesorder IMPLEMENTATION.

  METHOD get_instance_authorizations.
    " Demo ortamı için tüm işlemlere izin verilir
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zi_so_approval IN LOCAL MODE
      ENTITY SalesOrder
        FIELDS ( Status ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_orders).

    result = VALUE #( FOR ls_order IN lt_orders (
      %tky = ls_order-%tky
      %action-approveOrder = COND #( WHEN ls_order-Status = 'A'
                                     THEN if_abap_behv=>fc-o-disabled
                                     ELSE if_abap_behv=>fc-o-enabled )
      %action-rejectOrder  = COND #( WHEN ls_order-Status = 'R'
                                     THEN if_abap_behv=>fc-o-disabled
                                     ELSE if_abap_behv=>fc-o-enabled ) ) ).
  ENDMETHOD.

  METHOD setInitialStatus.
    READ ENTITIES OF zi_so_approval IN LOCAL MODE
      ENTITY SalesOrder
        FIELDS ( Status ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_orders).

    DELETE lt_orders WHERE Status IS NOT INITIAL.
    CHECK lt_orders IS NOT INITIAL.

    MODIFY ENTITIES OF zi_so_approval IN LOCAL MODE
      ENTITY SalesOrder
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR ls_order IN lt_orders (
          %tky   = ls_order-%tky
          Status = 'O' ) ).
  ENDMETHOD.

  METHOD validateAmount.
    READ ENTITIES OF zi_so_approval IN LOCAL MODE
      ENTITY SalesOrder
        FIELDS ( OrderId TotalAmount ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_orders).

    LOOP AT lt_orders INTO DATA(ls_order).
      IF ls_order-TotalAmount <= 0.
        APPEND VALUE #( %tky = ls_order-%tky ) TO failed-salesorder.
        APPEND VALUE #(
          %tky = ls_order-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = |Sipariş { ls_order-OrderId }: Tutar 0'dan büyük olmalıdır.| )
          %element-TotalAmount = if_abap_behv=>mk-on ) TO reported-salesorder.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD approveOrder.
    MODIFY ENTITIES OF zi_so_approval IN LOCAL MODE
      ENTITY SalesOrder
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR ls_key IN keys (
          %tky   = ls_key-%tky
          Status = 'A' ) ).

    READ ENTITIES OF zi_so_approval IN LOCAL MODE
      ENTITY SalesOrder
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_updated).

    result = VALUE #( FOR ls_order IN lt_updated (
      %tky   = ls_order-%tky
      %param = ls_order ) ).
  ENDMETHOD.

  METHOD rejectOrder.
    MODIFY ENTITIES OF zi_so_approval IN LOCAL MODE
      ENTITY SalesOrder
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR ls_key IN keys (
          %tky   = ls_key-%tky
          Status = 'R' ) ).

    READ ENTITIES OF zi_so_approval IN LOCAL MODE
      ENTITY SalesOrder
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_updated).

    result = VALUE #( FOR ls_order IN lt_updated (
      %tky   = ls_order-%tky
      %param = ls_order ) ).
  ENDMETHOD.

ENDCLASS.
```

</details>

---

## 📝 Adım 5: Service Definition, Service Binding (OData V4) ve Fiori Elements Preview

### Görev
1. `ZC_SO_APPROVAL` üzerinde **New Service Definition** (`ZUI_SO_APPROVAL_O4`) oluşturun ve entity'yi `SalesOrderApproval` adıyla dışa açın.
2. Service Definition üzerinde **New Service Binding** (`ZUI_SO_APPROVAL_O4`) oluşturun; Binding Type olarak **`OData V4 - UI`** seçin.
3. Aktive edin, **Publish** butonuna basın.
4. `SalesOrderApproval` satırını seçip **Preview...** butonuna tıklayarak tarayıcıda canlı Fiori Elements uygulamanızı test edin!

<details>
<summary>✅ Tam Çözüm ve Test Kontrol Listesi (Adım 5)</summary>

**`ZUI_SO_APPROVAL_O4` (Service Definition)**
```abap
@EndUserText.label: 'Sipariş Onay OData V4 Servisi'
define service ZUI_SO_APPROVAL_O4 {
  expose ZC_SO_APPROVAL as SalesOrderApproval;
}
```

**Fiori Elements Preview Test Kontrol Listesi:**
- [ ] **Go** butonuna basıldığında `ZCL_SO_DATA_GEN` ile eklenen 3 kayıt renkli durum rozetleriyle (Sarı/Yeşil) listelendi.
- [ ] **Create** ile yeni kayıt oluştururken `TotalAmount = -100` girildiğinde `validateAmount` hata mesajı ekranda kırmızı popover olarak göründü.
- [ ] Geçerli tutarla kayıt kaydedildiğinde `Status` otomatik olarak **`Onay Bekliyor` (Sarı)** oldu.
- [ ] Satırı seçip **Onayla** butonuna basıldığında durum anında **`Onaylandı` (Yeşil)** oldu ve **Onayla** butonu dinamik olarak pasifleşti (`get_instance_features`).

</details>

---

## 🧭 Navigasyon

| ⬅️ Önceki Lab | 🏠 Modül Ana Sayfası | Sonraki Lab ➡️ |
| :--- | :---: | ---: |
| [Lab 02: OO-ABAP İndirim Motoru](./lab-02-oo-abap-indirim-motoru.md) | [07 - Pratik Lablar](./README.md) | [Lab 04: BTP CAP Entegrasyonu](./lab-04-btp-cap-entegrasyon.md) |
