# 🧪 Lab 02: OO-ABAP İndirim Motoru (Strategy Pattern & ABAP Unit)

> **Zorluk:** 🟡 Orta | **Tahmini Süre:** 75–90 dk | **Odak:** OO-ABAP, Strategy Design Pattern, Open/Closed Principle, Custom Exceptions, ABAP Unit

---

## 🎯 Senaryo ve İş Problemi

Şirketin B2B satış portalı için yeni bir **Fiyatlandırma ve İndirim Motoru** geliştiriyorsunuz. Eski sistemde tüm indirim kuralları tek bir devasa `IF / ELSEIF` bloğu içinde yazıldığı için her yeni kampanyada mevcut kod bozuluyordu.

Sizden **Strategy Design Pattern** kullanarak aşağıdaki gereksinimleri karşılayan, **ABAP Cloud (Clean Core)** uyumlu ve **ABAP Unit** testleriyle güvence altına alınmış bir OO-ABAP mimarisi kurmanız isteniyor:

1. **Müşteri Segmenti İndirimi:** `VIP` → %15, `GOLD` → %10, `STANDARD` → %0.
2. **Miktar (Hacim) İndirimi:** `>= 100` adet → %12, `>= 50` adet → %7, `< 50` adet → %0.
3. **Sezonluk Kampanya İndirimi:** Belirli bir tarih aralığında (ör. Black Friday: `20251120`–`20251130`) sabit %20 indirim.
4. **Üst Limit (Cap) Kuralı:** Birden fazla strateji birlikte uygulanabilir; ancak toplam indirim oranı hiçbir koşulda **%35'i geçemez**.
5. **Doğrulama:** Sipariş tutarı `<= 0` veya miktar `<= 0` ise özel exception sınıfı (`ZCX_PRICING_ERROR`) fırlatılmalıdır.

### Hedef Sınıf Diyagramı

```mermaid
classDiagram
    class ZIF_DISCOUNT_STRATEGY {
        <<interface>>
        +get_name() string
        +calculate_rate(is_context ty_order_context) decfloat16
    }

    class ZCL_DISC_CUSTOMER_SEGMENT {
        +get_name() string
        +calculate_rate(is_context ty_order_context) decfloat16
    }

    class ZCL_DISC_VOLUME {
        +get_name() string
        +calculate_rate(is_context ty_order_context) decfloat16
    }

    class ZCL_DISC_SEASONAL {
        -mv_start_date d
        -mv_end_date d
        -mv_rate decfloat16
        +constructor(iv_start, iv_end, iv_rate)
        +get_name() string
        +calculate_rate(is_context ty_order_context) decfloat16
    }

    class ZCL_PRICING_ENGINE {
        -mt_strategies tt_strategies
        -mv_max_cap decfloat16
        +constructor(iv_max_cap)
        +add_strategy(io_strategy ZIF_DISCOUNT_STRATEGY)
        +calculate_price(is_context ty_order_context) ty_pricing_result
    }

    class ZCX_PRICING_ERROR {
        <<exception>>
        +mv_reason string
    }

    ZIF_DISCOUNT_STRATEGY <|.. ZCL_DISC_CUSTOMER_SEGMENT
    ZIF_DISCOUNT_STRATEGY <|.. ZCL_DISC_VOLUME
    ZIF_DISCOUNT_STRATEGY <|.. ZCL_DISC_SEASONAL
    ZCL_PRICING_ENGINE o-- ZIF_DISCOUNT_STRATEGY : uses
    ZCL_PRICING_ENGINE ..> ZCX_PRICING_ERROR : raises
```

---

## 📝 Görev 1: Strateji Arayüzü (`ZIF_DISCOUNT_STRATEGY`) ve Exception Sınıfı (`ZCX_PRICING_ERROR`)

### Gereksinimler
- `ZIF_DISCOUNT_STRATEGY` arayüzünde:
  - `ty_order_context` yapısı: `customer_segment TYPE string`, `quantity TYPE i`, `base_amount TYPE decfloat16`, `order_date TYPE d`.
  - `get_name` metodu: Stratejinin okunabilir adını (`RETURNING VALUE(rv_name) TYPE string`) döndürür.
  - `calculate_rate` metodu: Verilen sipariş bağlamına göre indirim oranını yüzde olarak (`0` ile `100` arası `decfloat16`) döndürür.
- `ZCX_PRICING_ERROR` sınıfı: `cx_static_check` sınıfından türemeli ve hata nedenini (`mv_reason`) taşımalıdır.

<details>
<summary>💡 İpuçları (Görev 1)</summary>

- ABAP Cloud'da para/oran hesaplarında yuvarlama hatalarını minimize etmek için `decfloat16` veya `p LENGTH 8 DECIMALS 2` tercih edilir.
- Exception sınıfında `super->constructor( previous = previous )` çağrısını unutmayın ve `if_message~get_text` metodunu yeniden tanımlayarak anlamlı hata mesajı döndürün.

</details>

<details>
<summary>✅ Tam Çözüm (Görev 1)</summary>

**1. `ZIF_DISCOUNT_STRATEGY` (Global Interface)**
```abap
INTERFACE zif_discount_strategy PUBLIC.

  TYPES: BEGIN OF ty_order_context,
           customer_segment TYPE string,
           quantity         TYPE i,
           base_amount      TYPE decfloat16,
           order_date       TYPE d,
         END OF ty_order_context.

  TYPES ty_rate TYPE decfloat16.

  METHODS get_name
    RETURNING VALUE(rv_name) TYPE string.

  METHODS calculate_rate
    IMPORTING is_context     TYPE ty_order_context
    RETURNING VALUE(rv_rate) TYPE ty_rate.

ENDINTERFACE.
```

**2. `ZCX_PRICING_ERROR` (Exception Class)**
```abap
CLASS zcx_pricing_error DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    DATA mv_reason TYPE string READ-ONLY.

    METHODS constructor
      IMPORTING iv_reason TYPE string
                previous  LIKE previous OPTIONAL.

    METHODS if_message~get_text REDEFINITION.
ENDCLASS.

CLASS zcx_pricing_error IMPLEMENTATION.
  METHOD constructor.
    super->constructor( previous = previous ).
    mv_reason = iv_reason.
  ENDMETHOD.

  METHOD if_message~get_text.
    result = COND #( WHEN mv_reason IS NOT INITIAL
                     THEN mv_reason
                     ELSE super->get_text( ) ).
  ENDMETHOD.
ENDCLASS.
```

</details>

---

## 📝 Görev 2: Somut İndirim Stratejilerinin Kodlanması

### Gereksinimler
`ZIF_DISCOUNT_STRATEGY` arayüzünü implement eden 3 sınıf oluşturun:
1. `ZCL_DISC_CUSTOMER_SEGMENT`: `VIP` → `15`, `GOLD` → `10`, diğerleri → `0`.
2. `ZCL_DISC_VOLUME`: `>= 100` → `12`, `>= 50` → `7`, diğerleri → `0`.
3. `ZCL_DISC_SEASONAL`: Constructor ile `iv_start_date`, `iv_end_date`, `iv_rate` alır; `is_context-order_date` bu aralıktaysa (sınırlar dahil) `mv_rate`, değilse `0` döndürür.

<details>
<summary>💡 İpuçları (Görev 2)</summary>

- Modern ABAP'ta `SWITCH #( ... )` ve `COND #( ... )` ifadeleriyle tek satırda temiz, yan etkisiz (functional) metotlar yazabilirsiniz.
- Müşteri segmenti karşılaştırmasında büyük/küçük harf duyarsızlığı için `to_upper( is_context-customer_segment )` kullanın.

</details>

<details>
<summary>✅ Tam Çözüm (Görev 2)</summary>

**1. `ZCL_DISC_CUSTOMER_SEGMENT`**
```abap
CLASS zcl_disc_customer_segment DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_discount_strategy.
ENDCLASS.

CLASS zcl_disc_customer_segment IMPLEMENTATION.
  METHOD zif_discount_strategy~get_name.
    rv_name = 'Customer Segment Discount'.
  ENDMETHOD.

  METHOD zif_discount_strategy~calculate_rate.
    rv_rate = SWITCH #( to_upper( is_context-customer_segment )
                        WHEN 'VIP'  THEN 15
                        WHEN 'GOLD' THEN 10
                        ELSE 0 ).
  ENDMETHOD.
ENDCLASS.
```

**2. `ZCL_DISC_VOLUME`**
```abap
CLASS zcl_disc_volume DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_discount_strategy.
ENDCLASS.

CLASS zcl_disc_volume IMPLEMENTATION.
  METHOD zif_discount_strategy~get_name.
    rv_name = 'Volume Discount'.
  ENDMETHOD.

  METHOD zif_discount_strategy~calculate_rate.
    rv_rate = COND #( WHEN is_context-quantity >= 100 THEN 12
                      WHEN is_context-quantity >= 50  THEN 7
                      ELSE 0 ).
  ENDMETHOD.
ENDCLASS.
```

**3. `ZCL_DISC_SEASONAL`**
```abap
CLASS zcl_disc_seasonal DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_discount_strategy.

    METHODS constructor
      IMPORTING iv_start_date TYPE d
                iv_end_date   TYPE d
                iv_rate       TYPE zif_discount_strategy=>ty_rate.
  PRIVATE SECTION.
    DATA mv_start_date TYPE d.
    DATA mv_end_date   TYPE d.
    DATA mv_rate       TYPE zif_discount_strategy=>ty_rate.
ENDCLASS.

CLASS zcl_disc_seasonal IMPLEMENTATION.
  METHOD constructor.
    mv_start_date = iv_start_date.
    mv_end_date   = iv_end_date.
    mv_rate       = iv_rate.
  ENDMETHOD.

  METHOD zif_discount_strategy~get_name.
    rv_name = 'Seasonal Campaign Discount'.
  ENDMETHOD.

  METHOD zif_discount_strategy~calculate_rate.
    rv_rate = COND #( WHEN is_context-order_date BETWEEN mv_start_date AND mv_end_date
                      THEN mv_rate
                      ELSE 0 ).
  ENDMETHOD.
ENDCLASS.
```

</details>

---

## 📝 Görev 3: Fiyatlandırma Motoru (`ZCL_PRICING_ENGINE`)

### Gereksinimler
Stratejileri yöneten ve nihai fiyatı hesaplayan `ZCL_PRICING_ENGINE` sınıfını geliştirin:
- `constructor`: Opsiyonel `iv_max_cap TYPE zif_discount_strategy=>ty_rate DEFAULT 35` parametresi alır.
- `add_strategy`: Yeni bir `zif_discount_strategy` örneğini motor listesine ekler (fluent interface için `RETURNING VALUE(ro_engine) TYPE REF TO zcl_pricing_engine` döndürebilir).
- `calculate_price`:
  1. `base_amount <= 0` veya `quantity <= 0` ise `RAISE EXCEPTION NEW zcx_pricing_error( ... )`.
  2. Kayıtlı tüm stratejilerin oranlarını toplar ve hangi stratejilerin uygulandığını (`applied_rules`) loglar.
  3. Toplam oran `mv_max_cap` değerini aşarsa `mv_max_cap` ile sınırlar (`is_capped = abap_true`).
  4. `discount_amount = round( val = base_amount * effective_rate / 100 dec = 2 )` ve `final_amount = base_amount - discount_amount` değerlerini döndürür.

<details>
<summary>💡 İpuçları (Görev 3)</summary>

- Fluent API (`lo_engine->add_strategy( ... )->add_strategy( ... )`) için `add_strategy` sonunda `ro_engine = me.` döndürün.
- `nmin( val1 = lv_total_rate val2 = mv_max_cap )` fonksiyonu ile üst limiti tek satırda uygulayabilirsiniz.

</details>

<details>
<summary>✅ Tam Çözüm (Görev 3)</summary>

```abap
CLASS zcl_pricing_engine DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_applied_rule,
             rule_name TYPE string,
             rate      TYPE zif_discount_strategy=>ty_rate,
           END OF ty_applied_rule,
           tt_applied_rules TYPE STANDARD TABLE OF ty_applied_rule WITH EMPTY KEY.

    TYPES: BEGIN OF ty_pricing_result,
             base_amount     TYPE decfloat16,
             raw_rate        TYPE zif_discount_strategy=>ty_rate,
             effective_rate  TYPE zif_discount_strategy=>ty_rate,
             is_capped       TYPE abap_bool,
             discount_amount TYPE decfloat16,
             final_amount    TYPE decfloat16,
             applied_rules   TYPE tt_applied_rules,
           END OF ty_pricing_result.

    METHODS constructor
      IMPORTING iv_max_cap TYPE zif_discount_strategy=>ty_rate DEFAULT 35.

    METHODS add_strategy
      IMPORTING io_strategy      TYPE REF TO zif_discount_strategy
      RETURNING VALUE(ro_engine) TYPE REF TO zcl_pricing_engine.

    METHODS calculate_price
      IMPORTING is_context       TYPE zif_discount_strategy=>ty_order_context
      RETURNING VALUE(rs_result) TYPE ty_pricing_result
      RAISING   zcx_pricing_error.

  PRIVATE SECTION.
    DATA mt_strategies TYPE STANDARD TABLE OF REF TO zif_discount_strategy WITH EMPTY KEY.
    DATA mv_max_cap    TYPE zif_discount_strategy=>ty_rate.
ENDCLASS.

CLASS zcl_pricing_engine IMPLEMENTATION.
  METHOD constructor.
    mv_max_cap = iv_max_cap.
  ENDMETHOD.

  METHOD add_strategy.
    IF io_strategy IS BOUND.
      APPEND io_strategy TO mt_strategies.
    ENDIF.
    ro_engine = me.
  ENDMETHOD.

  METHOD calculate_price.
    IF is_context-base_amount <= 0.
      RAISE EXCEPTION NEW zcx_pricing_error( iv_reason = 'Base amount must be greater than zero.' ).
    ENDIF.

    IF is_context-quantity <= 0.
      RAISE EXCEPTION NEW zcx_pricing_error( iv_reason = 'Quantity must be greater than zero.' ).
    ENDIF.

    DATA(lv_raw_rate) = CONV zif_discount_strategy=>ty_rate( 0 ).

    LOOP AT mt_strategies INTO DATA(lo_strategy).
      DATA(lv_rate) = lo_strategy->calculate_rate( is_context ).
      IF lv_rate > 0.
        lv_raw_rate += lv_rate.
        APPEND VALUE #( rule_name = lo_strategy->get_name( )
                        rate      = lv_rate ) TO rs_result-applied_rules.
      ENDIF.
    ENDLOOP.

    rs_result-base_amount    = is_context-base_amount.
    rs_result-raw_rate       = lv_raw_rate.
    rs_result-is_capped      = xsdbool( lv_raw_rate > mv_max_cap ).
    rs_result-effective_rate = nmin( val1 = lv_raw_rate val2 = mv_max_cap ).

    rs_result-discount_amount = round( val = ( is_context-base_amount * rs_result-effective_rate ) / 100
                                       dec = 2 ).
    rs_result-final_amount    = is_context-base_amount - rs_result-discount_amount.
  ENDMETHOD.
ENDCLASS.
```

</details>

---

## 📝 Görev 4: ABAP Unit Test Sınıfı (`LTC_PRICING_ENGINE`)

### Gereksinimler
`ZCL_PRICING_ENGINE` sınıfının **Test Classes** sekmesine aşağıdaki 4 senaryoyu doğrulayan ABAP Unit testlerini yazın:
1. `test_single_vip_discount`: VIP müşteri, 10 adet, sezon dışı, 1.000 TL → %15 indirim, final tutar `850`.
2. `test_combined_below_cap`: GOLD müşteri (%10) + 60 adet (%7), sezon dışı, 2.000 TL → %17 indirim, `is_capped = abap_false`, final tutar `1660`.
3. `test_combined_hits_cap`: VIP (%15) + 120 adet (%12) + Black Friday (%20) = %47 → **%35 tavanına** takılmalı (`is_capped = abap_true`), 1.000 TL → final tutar `650`.
4. `test_negative_amount_raises`: `base_amount = -50` gönderildiğinde `zcx_pricing_error` fırlatılmalı; fırlatılmazsa test `fail( )` ile kırılmalı.

<details>
<summary>💡 İpuçları (Görev 4)</summary>

- Test sınıfı tanımı: `CLASS ltc_pricing_engine DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.`
- Ortak başlangıç verisini `setup( )` metodunda hazırlayın (`mo_cut` — Class Under Test).
- Eclipse ADT'de `Ctrl + Shift + F10` kısayoluyla ABAP Unit testlerini anında koşturabilirsiniz.

</details>

<details>
<summary>✅ Tam Çözüm (Görev 4)</summary>

```abap
CLASS ltc_pricing_engine DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA mo_cut TYPE REF TO zcl_pricing_engine.

    METHODS setup.
    METHODS test_single_vip_discount    FOR TESTING RAISING cx_static_check.
    METHODS test_combined_below_cap     FOR TESTING RAISING cx_static_check.
    METHODS test_combined_hits_cap      FOR TESTING RAISING cx_static_check.
    METHODS test_negative_amount_raises FOR TESTING.
ENDCLASS.

CLASS ltc_pricing_engine IMPLEMENTATION.
  METHOD setup.
    mo_cut = NEW zcl_pricing_engine( iv_max_cap = 35 ).
    mo_cut->add_strategy( NEW zcl_disc_customer_segment( )
         )->add_strategy( NEW zcl_disc_volume( )
         )->add_strategy( NEW zcl_disc_seasonal( iv_start_date = '20251120'
                                                 iv_end_date   = '20251130'
                                                 iv_rate       = 20 ) ).
  ENDMETHOD.

  METHOD test_single_vip_discount.
    DATA(ls_res) = mo_cut->calculate_price( VALUE #(
      customer_segment = 'VIP'
      quantity         = 10
      base_amount      = 1000
      order_date       = '20250615' ) ).

    cl_abap_unit_assert=>assert_equals( act = ls_res-effective_rate exp = 15 ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-final_amount   exp = 850 ).
    cl_abap_unit_assert=>assert_false(  act = ls_res-is_capped ).
  ENDMETHOD.

  METHOD test_combined_below_cap.
    DATA(ls_res) = mo_cut->calculate_price( VALUE #(
      customer_segment = 'gold'
      quantity         = 60
      base_amount      = 2000
      order_date       = '20250615' ) ).

    cl_abap_unit_assert=>assert_equals( act = ls_res-effective_rate exp = 17 ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-final_amount   exp = 1660 ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls_res-applied_rules ) exp = 2 ).
  ENDMETHOD.

  METHOD test_combined_hits_cap.
    DATA(ls_res) = mo_cut->calculate_price( VALUE #(
      customer_segment = 'VIP'
      quantity         = 120
      base_amount      = 1000
      order_date       = '20251125' ) ).

    cl_abap_unit_assert=>assert_equals( act = ls_res-raw_rate       exp = 47 ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-effective_rate exp = 35 ).
    cl_abap_unit_assert=>assert_true(   act = ls_res-is_capped ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-final_amount   exp = 650 ).
  ENDMETHOD.

  METHOD test_negative_amount_raises.
    TRY.
        mo_cut->calculate_price( VALUE #(
          customer_segment = 'STANDARD'
          quantity         = 5
          base_amount      = -50
          order_date       = '20250615' ) ).
        cl_abap_unit_assert=>fail( msg = 'Expected ZCX_PRICING_ERROR was not raised.' ).
      CATCH zcx_pricing_error INTO DATA(lx_err).
        cl_abap_unit_assert=>assert_not_initial( act = lx_err->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
```

</details>

---

## 🚀 Bonus Meydan Okuma

Motor koduna (`ZCL_PRICING_ENGINE`) **tek bir satır bile dokunmadan** yeni bir strateji ekleyin:
- `ZCL_DISC_FIRST_ORDER`: İlk sipariş flag'i (`is_first_order = abap_true`) geldiğinde %5 ek indirim versin.
- Bu değişiklikte **Open/Closed Principle** (Gelişime açık, değişime kapalı) prensibinin nasıl korunduğunu gözlemleyin.

---

## 🧭 Navigasyon

| ⬅️ Önceki Lab | 🏠 Modül Ana Sayfası | Sonraki Lab ➡️ |
| :--- | :---: | ---: |
| [Lab 01: Sipariş Tablo Analizi](./lab-01-siparis-tablo-analizi.md) | [07 - Pratik Lablar](./README.md) | [Lab 03: İlk RAP Servisin](./lab-03-ilk-rap-servisin.md) |
