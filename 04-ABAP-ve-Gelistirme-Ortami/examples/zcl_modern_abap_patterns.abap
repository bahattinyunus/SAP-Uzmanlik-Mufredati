"! <p class="shorttext synchronized">Modern ABAP 7.50+ / ABAP Cloud Söz Dizimi ve Kalıpları</p>
"! <p>VALUE, REDUCE, FILTER, CORRESPONDING, FOR ... GROUP BY, String Templates
"! ve Modern ABAP SQL kullanımlarını tek bir çalıştırılabilir (F9) konsol sınıfında gösterir.</p>
CLASS zcl_modern_abap_patterns DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    TYPES:
      BEGIN OF ty_s_order_raw,
        vbeln TYPE c LENGTH 10,
        kunnr TYPE c LENGTH 10,
        vkorg TYPE c LENGTH 4,
        netwr TYPE p LENGTH 13 DECIMALS 2,
        waerk TYPE c LENGTH 5,
        statu TYPE c LENGTH 1,
      END OF ty_s_order_raw,
      ty_t_orders_raw TYPE STANDARD TABLE OF ty_s_order_raw WITH EMPTY KEY,

      BEGIN OF ty_s_order_dto,
        order_id       TYPE c LENGTH 10,
        customer_id    TYPE c LENGTH 10,
        sales_org      TYPE c LENGTH 4,
        net_amount     TYPE p LENGTH 13 DECIMALS 2,
        currency       TYPE c LENGTH 5,
        status_text    TYPE string,
      END OF ty_s_order_dto,
      ty_t_orders_sorted TYPE SORTED TABLE OF ty_s_order_dto
        WITH NON-UNIQUE KEY sales_org customer_id,

      BEGIN OF ty_s_sales_org_kpi,
        sales_org   TYPE c LENGTH 4,
        order_count TYPE i,
        total_net   TYPE p LENGTH 13 DECIMALS 2,
      END OF ty_s_sales_org_kpi,
      ty_t_sales_org_kpi TYPE STANDARD TABLE OF ty_s_sales_org_kpi WITH EMPTY KEY.

    "! 1. VALUE + CORRESPONDING (MAPPING) + SWITCH örneği
    METHODS map_raw_to_dto
      IMPORTING
        it_raw        TYPE ty_t_orders_raw
      RETURNING
        VALUE(rt_dto) TYPE ty_t_orders_sorted.

    "! 2. FILTER operatörü ile yüksek performanslı filtreleme (SORTED table)
    METHODS filter_by_sales_org
      IMPORTING
        it_orders        TYPE ty_t_orders_sorted
        iv_sales_org     TYPE c
      RETURNING
        VALUE(rt_result) TYPE ty_t_orders_sorted.

    "! 3. REDUCE operatörü ile toplam net tutar hesaplama
    METHODS sum_net_amount
      IMPORTING
        it_orders       TYPE ty_t_orders_sorted
      RETURNING
        VALUE(rv_total) TYPE p.

    "! 4. FOR ... GROUP BY ile satış organizasyonu bazında KPI gruplama
    METHODS aggregate_by_sales_org
      IMPORTING
        it_orders     TYPE ty_t_orders_sorted
      RETURNING
        VALUE(rt_kpi) TYPE ty_t_sales_org_kpi.

    "! 5. Modern ABAP SQL örneği (Host değişkenleri @, CASE, CAST, GROUP BY)
    METHODS demo_modern_abap_sql
      IMPORTING
        iv_sales_org TYPE c
        io_out       TYPE REF TO if_oo_adt_classrun_out.
ENDCLASS.


CLASS zcl_modern_abap_patterns IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    " Örnek veri setini VALUE ile tek ifadede oluşturma
    FINAL(lt_raw_orders) = VALUE ty_t_orders_raw(
      ( vbeln = '0000001001' kunnr = 'CUST01' vkorg = '1000' netwr = '12500.00' waerk = 'TRY' statu = 'O' )
      ( vbeln = '0000001002' kunnr = 'CUST02' vkorg = '1000' netwr = '8400.50'  waerk = 'TRY' statu = 'C' )
      ( vbeln = '0000001003' kunnr = 'CUST03' vkorg = '2000' netwr = '3100.00'  waerk = 'EUR' statu = 'P' )
      ( vbeln = '0000001004' kunnr = 'CUST01' vkorg = '2000' netwr = '6900.00'  waerk = 'EUR' statu = 'C' ) ).

    " 1. Mapping (CORRESPONDING + SWITCH)
    FINAL(lt_dto) = map_raw_to_dto( lt_raw_orders ).

    " 2. FILTER
    FINAL(lt_org_1000) = filter_by_sales_org(
      it_orders    = lt_dto
      iv_sales_org = '1000' ).

    " 3. REDUCE
    FINAL(lv_org_1000_sum) = sum_net_amount( lt_org_1000 ).
    out->write( |Satış Org 1000 Toplam Net: { lv_org_1000_sum } TRY| ).

    " 4. GROUP BY ile KPI özeti
    FINAL(lt_kpi) = aggregate_by_sales_org( lt_dto ).
    out->write( name = 'Satış Organizasyonu KPI Özeti' data = lt_kpi ).
  ENDMETHOD.


  METHOD map_raw_to_dto.
    " VALUE + FOR + CORRESPONDING MAPPING + SWITCH birleşimi
    rt_dto = VALUE #(
      FOR ls_raw IN it_raw
      ( CORRESPONDING ty_s_order_dto(
          ls_raw
          MAPPING order_id    = vbeln
                  customer_id = kunnr
                  sales_org   = vkorg
                  net_amount  = netwr
                  currency    = waerk ) ) ).

    " Status metnini SWITCH ile doldurma (ASSIGNING FIELD-SYMBOL kopyalamayı önler)
    LOOP AT rt_dto ASSIGNING FIELD-SYMBOL(<ls_dto>).
      FINAL(lv_code) = VALUE #( it_raw[ vbeln = <ls_dto>-order_id ]-statu OPTIONAL ).
      <ls_dto>-status_text = SWITCH #(
        lv_code
        WHEN 'O' THEN 'Açık'
        WHEN 'P' THEN 'Kısmi Teslim'
        WHEN 'C' THEN 'Tamamlandı'
        ELSE          'Bilinmiyor' ).
    ENDLOOP.
  ENDMETHOD.


  METHOD filter_by_sales_org.
    " SORTED tablo anahtarı (sales_org) üzerinde O(log n) hızında filtreleme
    rt_result = FILTER #( it_orders WHERE sales_org = iv_sales_org ).
  ENDMETHOD.


  METHOD sum_net_amount.
    rv_total = REDUCE #(
      INIT total = CONV decfloat34( 0 )
      FOR ls_order IN it_orders
      NEXT total += ls_order-net_amount ).
  ENDMETHOD.


  METHOD aggregate_by_sales_org.
    " FOR GROUPS ... GROUP BY ile ara tablo oluşturmadan gruplama
    rt_kpi = VALUE #(
      FOR GROUPS <ls_group> OF ls_order IN it_orders
      GROUP BY ( sales_org = ls_order-sales_org
                 size      = GROUP SIZE )
      ( sales_org   = <ls_group>-sales_org
        order_count = <ls_group>-size
        total_net   = REDUCE #(
          INIT sum = CONV decfloat34( 0 )
          FOR ls_member IN GROUP <ls_group>
          NEXT sum += ls_member-net_amount ) ) ).
  ENDMETHOD.


  METHOD demo_modern_abap_sql.
    " Modern ABAP SQL:
    " - Virgülle ayrılmış alan listesi
    " - @ ile kaçırılmış host değişkenleri ve inline hedef tablo (@DATA(...))
    " - Veritabanı tarafında CASE, SUM ve GROUP BY (Code Pushdown)
    SELECT FROM vbak
      FIELDS kunnr,
             waerk,
             COUNT( * )           AS order_count,
             SUM( netwr )         AS total_net_amount,
             CASE
               WHEN SUM( netwr ) >= 100000 THEN 'VIP'
               WHEN SUM( netwr ) >= 25000  THEN 'GOLD'
               ELSE                             'STANDARD'
             END                  AS customer_segment
      WHERE vkorg = @iv_sales_org
      GROUP BY kunnr, waerk
      HAVING SUM( netwr ) > 0
      ORDER BY total_net_amount DESCENDING
      INTO TABLE @DATA(lt_customer_summary)
      UP TO 50 ROWS.

    io_out->write( name = 'Modern ABAP SQL Müşteri Özeti' data = lt_customer_summary ).
  ENDMETHOD.

ENDCLASS.
