"! <p class="shorttext synchronized">AMDP (SQLScript) Tabanlı Kritik Stok ve Değer Analizi</p>
"! <p>IF_AMDP_MARKER_HDB arayüzünü implemente ederek veritabanı seviyesinde
"! (SAP HANA) pencere fonksiyonları (WINDOW FUNCTIONS) ile stok yoğunluğu,
"! kritik eşik kontrolü ve üretim yeri bazlı pay analizi yapar.</p>
CLASS zcl_amdp_stock_analysis DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    " AMDP sınıfı olabilmesi için zorunlu işaretçi arayüzü
    INTERFACES if_amdp_marker_hdb.

    TYPES:
      BEGIN OF ty_s_stock_analysis,
        plant             TYPE werks_d,
        storage_location  TYPE lgort_d,
        material          TYPE matnr,
        material_group    TYPE matkl,
        base_unit         TYPE meins,
        unrestricted_qty  TYPE labst,
        blocked_qty       TYPE speme,
        total_plant_qty   TYPE labst,
        plant_share_pct   TYPE p LENGTH 5 DECIMALS 2,
        stock_status      TYPE c LENGTH 12,
        stock_rank        TYPE i,
      END OF ty_s_stock_analysis,
      ty_t_stock_analysis TYPE STANDARD TABLE OF ty_s_stock_analysis WITH EMPTY KEY.

    "! Belirtilen üretim yeri ve malzeme grubu için HANA üzerinde stok analizi yapar.
    "! Not: AMDP parametreleri yalnızca VALUE(...) olabilir ve RETURNING desteklenmez.
    CLASS-METHODS get_critical_stock_analysis
      IMPORTING
        VALUE(iv_client)         TYPE mandt DEFAULT sy-mandt
        VALUE(iv_plant)          TYPE werks_d
        VALUE(iv_min_threshold)  TYPE labst DEFAULT 100
      EXPORTING
        VALUE(et_analysis)       TYPE ty_t_stock_analysis
      RAISING
        cx_amdp_execution_failed.

ENDCLASS.


CLASS zcl_amdp_stock_analysis IMPLEMENTATION.

  METHOD get_critical_stock_analysis BY DATABASE PROCEDURE
                                     FOR HDB
                                     LANGUAGE SQLSCRIPT
                                     OPTIONS READ-ONLY
                                     USING mard mara.

    /* 1. Adım: İlgili mandant ve üretim yeri için temel stok verisini birleştir */
    lt_base_stock =
      SELECT
        mard.werks                                      AS plant,
        mard.lgort                                      AS storage_location,
        mard.matnr                                      AS material,
        mara.matkl                                      AS material_group,
        mara.meins                                      AS base_unit,
        mard.labst                                      AS unrestricted_qty,
        mard.speme                                      AS blocked_qty,
        /* Window Function: Aynı malzemenin üretim yerindeki toplam kullanılabilir stoğu */
        SUM( mard.labst ) OVER (
          PARTITION BY mard.werks, mard.matnr
        )                                               AS total_plant_qty
      FROM mard AS mard
      INNER JOIN mara AS mara
        ON  mara.mandt = mard.mandt
        AND mara.matnr = mard.matnr
      WHERE mard.mandt = :iv_client
        AND mard.werks = :iv_plant
        AND ( mard.labst > 0 OR mard.speme > 0 );

    /* 2. Adım: Pay yüzdesi, kritik stok durumu ve malzeme grubu içi sıralama (DENSE_RANK) */
    et_analysis =
      SELECT
        plant,
        storage_location,
        material,
        material_group,
        base_unit,
        unrestricted_qty,
        blocked_qty,
        total_plant_qty,
        CASE
          WHEN total_plant_qty > 0
            THEN ROUND( ( unrestricted_qty / total_plant_qty ) * 100, 2 )
          ELSE 0
        END                                             AS plant_share_pct,
        CASE
          WHEN unrestricted_qty = 0 AND blocked_qty > 0 THEN 'BLOCKED_ONLY'
          WHEN unrestricted_qty < :iv_min_threshold     THEN 'CRITICAL_LOW'
          ELSE                                               'HEALTHY'
        END                                             AS stock_status,
        DENSE_RANK( ) OVER (
          PARTITION BY material_group
          ORDER BY unrestricted_qty DESC
        )                                               AS stock_rank
      FROM :lt_base_stock
      ORDER BY
        stock_status ASC,
        unrestricted_qty DESC;

  ENDMETHOD.

ENDCLASS.
