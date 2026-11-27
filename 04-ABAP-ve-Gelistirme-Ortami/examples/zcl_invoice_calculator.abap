"! <p class="shorttext synchronized">Modern OO-ABAP Fatura, Kademeli İskonto ve KDV Hesaplama Sınıfı</p>
"! <p>ABAP 7.50+ / ABAP Cloud standartlarına uygun olarak tasarlanmıştır.
"! Sınıf bazlı hata yönetimi (cx_static_check) ve ABAP Unit (TDD) testlerini içerir.</p>
CLASS zcl_invoice_calculator DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      ty_amount   TYPE p LENGTH 13 DECIMALS 2,
      ty_rate     TYPE p LENGTH 5  DECIMALS 4,
      ty_quantity TYPE p LENGTH 10 DECIMALS 3,

      BEGIN OF ty_s_invoice_item,
        item_no     TYPE n LENGTH 6,
        material    TYPE c LENGTH 18,
        quantity    TYPE ty_quantity,
        unit_price  TYPE ty_amount,
        vat_rate    TYPE ty_rate, " Örn: 0.2000 (%20), 0.1000 (%10)
      END OF ty_s_invoice_item,
      ty_t_invoice_items TYPE STANDARD TABLE OF ty_s_invoice_item WITH EMPTY KEY,

      BEGIN OF ty_s_invoice_summary,
        currency        TYPE c LENGTH 5,
        gross_subtotal  TYPE ty_amount,
        discount_rate   TYPE ty_rate,
        discount_amount TYPE ty_amount,
        net_subtotal    TYPE ty_amount,
        total_vat       TYPE ty_amount,
        grand_total     TYPE ty_amount,
      END OF ty_s_invoice_summary.

    "! Kurucu metot: Para birimi ve isteğe bağlı kademeli iskonto eşiklerini belirler
    METHODS constructor
      IMPORTING
        iv_currency          TYPE c DEFAULT 'TRY'
        iv_tier1_threshold   TYPE ty_amount DEFAULT '5000.00'
        iv_tier1_discount    TYPE ty_rate   DEFAULT '0.0500'
        iv_tier2_threshold   TYPE ty_amount DEFAULT '15000.00'
        iv_tier2_discount    TYPE ty_rate   DEFAULT '0.1200'
      RAISING
        cx_abap_invalid_value.

    "! Verilen fatura kalemleri için iskonto, KDV ve genel toplamı hesaplar
    METHODS calculate
      IMPORTING
        it_items          TYPE ty_t_invoice_items
      RETURNING
        VALUE(rs_summary) TYPE ty_s_invoice_summary
      RAISING
        cx_abap_invalid_value.

  PRIVATE SECTION.
    DATA mv_currency        TYPE c LENGTH 5.
    DATA mv_tier1_threshold TYPE ty_amount.
    DATA mv_tier1_discount  TYPE ty_rate.
    DATA mv_tier2_threshold TYPE ty_amount.
    DATA mv_tier2_discount  TYPE ty_rate.

    METHODS validate_items
      IMPORTING
        it_items TYPE ty_t_invoice_items
      RAISING
        cx_abap_invalid_value.

    METHODS determine_discount_rate
      IMPORTING
        iv_gross_subtotal TYPE ty_amount
      RETURNING
        VALUE(rv_rate)    TYPE ty_rate.
ENDCLASS.


CLASS zcl_invoice_calculator IMPLEMENTATION.

  METHOD constructor.
    IF iv_currency IS INITIAL.
      RAISE EXCEPTION NEW cx_abap_invalid_value( value = 'CURRENCY_EMPTY' ).
    ENDIF.

    IF iv_tier1_discount < 0 OR iv_tier1_discount >= 1
       OR iv_tier2_discount < 0 OR iv_tier2_discount >= 1.
      RAISE EXCEPTION NEW cx_abap_invalid_value( value = 'INVALID_DISCOUNT_RATE' ).
    ENDIF.

    mv_currency        = iv_currency.
    mv_tier1_threshold = iv_tier1_threshold.
    mv_tier1_discount  = iv_tier1_discount.
    mv_tier2_threshold = iv_tier2_threshold.
    mv_tier2_discount  = iv_tier2_discount.
  ENDMETHOD.


  METHOD calculate.
    validate_items( it_items ).

    " 1. Kalem bazlı brüt ara toplam (REDUCE ile tek ifadede)
    FINAL(lv_gross_subtotal) = REDUCE ty_amount(
      INIT sum = CONV ty_amount( 0 )
      FOR ls_item IN it_items
      NEXT sum += ls_item-quantity * ls_item-unit_price ).

    " 2. Kademeli iskonto oranı ve tutarı
    FINAL(lv_discount_rate)   = determine_discount_rate( lv_gross_subtotal ).
    FINAL(lv_discount_amount) = CONV ty_amount( lv_gross_subtotal * lv_discount_rate ).
    FINAL(lv_net_subtotal)    = lv_gross_subtotal - lv_discount_amount.

    " 3. İskonto sonrası kalem bazlı KDV toplamı
    FINAL(lv_total_vat) = REDUCE ty_amount(
      INIT vat = CONV ty_amount( 0 )
      FOR ls_item IN it_items
      NEXT vat += ( ls_item-quantity * ls_item-unit_price )
                  * ( 1 - lv_discount_rate )
                  * ls_item-vat_rate ).

    rs_summary = VALUE #(
      currency        = mv_currency
      gross_subtotal  = lv_gross_subtotal
      discount_rate   = lv_discount_rate
      discount_amount = lv_discount_amount
      net_subtotal    = lv_net_subtotal
      total_vat       = lv_total_vat
      grand_total     = lv_net_subtotal + lv_total_vat ).
  ENDMETHOD.


  METHOD validate_items.
    IF it_items IS INITIAL.
      RAISE EXCEPTION NEW cx_abap_invalid_value( value = 'EMPTY_ITEMS' ).
    ENDIF.

    LOOP AT it_items INTO FINAL(ls_item).
      IF ls_item-quantity <= 0.
        RAISE EXCEPTION NEW cx_abap_invalid_value(
          value = |INVALID_QUANTITY_ITEM_{ ls_item-item_no }| ).
      ENDIF.

      IF ls_item-unit_price < 0.
        RAISE EXCEPTION NEW cx_abap_invalid_value(
          value = |NEGATIVE_PRICE_ITEM_{ ls_item-item_no }| ).
      ENDIF.

      IF ls_item-vat_rate < 0 OR ls_item-vat_rate > 1.
        RAISE EXCEPTION NEW cx_abap_invalid_value(
          value = |INVALID_VAT_ITEM_{ ls_item-item_no }| ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD determine_discount_rate.
    rv_rate = COND #(
      WHEN iv_gross_subtotal >= mv_tier2_threshold THEN mv_tier2_discount
      WHEN iv_gross_subtotal >= mv_tier1_threshold THEN mv_tier1_discount
      ELSE                                              0 ).
  ENDMETHOD.

ENDCLASS.


**********************************************************************
* ABAP UNIT TEST SINIFI (Eclipse ADT: Local Test Classes sekmesi)
* Çalıştırma kısayolu: Ctrl + Shift + F10
**********************************************************************
CLASS ltcl_invoice_calculator DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA mo_cut TYPE REF TO zcl_invoice_calculator. " Class Under Test

    METHODS setup RAISING cx_abap_invalid_value.

    METHODS test_no_discount_standard_vat  FOR TESTING RAISING cx_abap_invalid_value.
    METHODS test_tier1_discount_mixed_vat  FOR TESTING RAISING cx_abap_invalid_value.
    METHODS test_tier2_discount_applied    FOR TESTING RAISING cx_abap_invalid_value.
    METHODS test_empty_items_raises_error  FOR TESTING.
    METHODS test_negative_qty_raises_error FOR TESTING.
ENDCLASS.


CLASS ltcl_invoice_calculator IMPLEMENTATION.

  METHOD setup.
    mo_cut = NEW zcl_invoice_calculator( iv_currency = 'TRY' ).
  ENDMETHOD.


  METHOD test_no_discount_standard_vat.
    " Given: Eşik altı (2.000 TRY) ve %20 KDV'li tek kalem
    FINAL(lt_items) = VALUE zcl_invoice_calculator=>ty_t_invoice_items(
      ( item_no = '000010' material = 'MAT-100' quantity = 2 unit_price = '1000.00' vat_rate = '0.2000' ) ).

    " When
    FINAL(ls_result) = mo_cut->calculate( lt_items ).

    " Then
    cl_abap_unit_assert=>assert_equals( act = ls_result-gross_subtotal  exp = CONV zcl_invoice_calculator=>ty_amount( '2000.00' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-discount_amount exp = CONV zcl_invoice_calculator=>ty_amount( '0.00' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-total_vat       exp = CONV zcl_invoice_calculator=>ty_amount( '400.00' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-grand_total     exp = CONV zcl_invoice_calculator=>ty_amount( '2400.00' ) ).
  ENDMETHOD.


  METHOD test_tier1_discount_mixed_vat.
    " Given: 10.000 TRY brüt (%5 Tier-1 iskonto -> 500 TRY) ve farklı KDV oranları (%20 ve %10)
    FINAL(lt_items) = VALUE zcl_invoice_calculator=>ty_t_invoice_items(
      ( item_no = '000010' material = 'MAT-100' quantity = 4 unit_price = '1500.00' vat_rate = '0.2000' )  " 6000 * 0.95 * 0.20 = 1140
      ( item_no = '000020' material = 'MAT-200' quantity = 4 unit_price = '1000.00' vat_rate = '0.1000' ) ). " 4000 * 0.95 * 0.10 =  380

    " When
    FINAL(ls_result) = mo_cut->calculate( lt_items ).

    " Then
    cl_abap_unit_assert=>assert_equals( act = ls_result-discount_rate   exp = CONV zcl_invoice_calculator=>ty_rate( '0.0500' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-net_subtotal    exp = CONV zcl_invoice_calculator=>ty_amount( '9500.00' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-total_vat       exp = CONV zcl_invoice_calculator=>ty_amount( '1520.00' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-grand_total     exp = CONV zcl_invoice_calculator=>ty_amount( '11020.00' ) ).
  ENDMETHOD.


  METHOD test_tier2_discount_applied.
    " Given: 20.000 TRY brüt (%12 Tier-2 iskonto -> 2.400 TRY)
    FINAL(lt_items) = VALUE zcl_invoice_calculator=>ty_t_invoice_items(
      ( item_no = '000010' material = 'MAT-300' quantity = 10 unit_price = '2000.00' vat_rate = '0.2000' ) ).

    " When
    FINAL(ls_result) = mo_cut->calculate( lt_items ).

    " Then
    cl_abap_unit_assert=>assert_equals( act = ls_result-discount_rate   exp = CONV zcl_invoice_calculator=>ty_rate( '0.1200' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-discount_amount exp = CONV zcl_invoice_calculator=>ty_amount( '2400.00' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-net_subtotal    exp = CONV zcl_invoice_calculator=>ty_amount( '17600.00' ) ).
  ENDMETHOD.


  METHOD test_empty_items_raises_error.
    TRY.
        mo_cut->calculate( VALUE #( ) ).
        cl_abap_unit_assert=>fail( msg = 'Boş fatura listesi için exception fırlatılmalıydı.' ).
      CATCH cx_abap_invalid_value INTO FINAL(lx_err).
        cl_abap_unit_assert=>assert_equals( act = lx_err->value exp = 'EMPTY_ITEMS' ).
    ENDTRY.
  ENDMETHOD.


  METHOD test_negative_qty_raises_error.
    FINAL(lt_items) = VALUE zcl_invoice_calculator=>ty_t_invoice_items(
      ( item_no = '000010' material = 'MAT-ERR' quantity = -1 unit_price = '100.00' vat_rate = '0.2000' ) ).

    TRY.
        mo_cut->calculate( lt_items ).
        cl_abap_unit_assert=>fail( msg = 'Negatif miktar için exception fırlatılmalıydı.' ).
      CATCH cx_abap_invalid_value INTO FINAL(lx_err).
        cl_abap_unit_assert=>assert_char_cp( act = lx_err->value exp = 'INVALID_QUANTITY*' ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
