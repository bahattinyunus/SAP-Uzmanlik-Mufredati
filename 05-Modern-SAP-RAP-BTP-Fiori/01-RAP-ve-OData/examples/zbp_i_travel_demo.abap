"! <p class="shorttext synchronized">RAP Behavior Pool for ZI_TRAVEL_DEMO</p>
"! Managed RAP Business Object için EML (Entity Manipulation Language)
"! kullanan örnek Behavior Implementation (ABAP Cloud uyumlu).
CLASS zbp_i_travel_demo DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF zi_travel_demo.
ENDCLASS.

CLASS zbp_i_travel_demo IMPLEMENTATION.
ENDCLASS.

*----------------------------------------------------------------------*
* Local Handler Class (Interaction Phase: Actions, Validations, etc.)
*----------------------------------------------------------------------*
CLASS lhc_travel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS:
      BEGIN OF c_travel_status,
        open     TYPE c LENGTH 1 VALUE 'O', " Açık / Beklemede
        accepted TYPE c LENGTH 1 VALUE 'A', " Onaylandı
        rejected TYPE c LENGTH 1 VALUE 'X', " Reddedildi
      END OF c_travel_status.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Travel RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Travel RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Travel RESULT result.

    METHODS acceptTravel FOR MODIFY
      IMPORTING keys FOR ACTION Travel~acceptTravel RESULT result.

    METHODS rejectTravel FOR MODIFY
      IMPORTING keys FOR ACTION Travel~rejectTravel RESULT result.

    METHODS deductDiscount FOR MODIFY
      IMPORTING keys FOR ACTION Travel~deductDiscount RESULT result.

    METHODS recalcTotalPrice FOR MODIFY
      IMPORTING keys FOR ACTION Travel~recalcTotalPrice.

    METHODS setInitialStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Travel~setInitialStatus.

    METHODS calculateTotalPrice FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Travel~calculateTotalPrice.

    METHODS setTravelNumber FOR DETERMINE ON SAVE
      IMPORTING keys FOR Travel~setTravelNumber.

    METHODS validateCustomer FOR VALIDATE ON SAVE
      IMPORTING keys FOR Travel~validateCustomer.

    METHODS validateDates FOR VALIDATE ON SAVE
      IMPORTING keys FOR Travel~validateDates.
ENDCLASS.

CLASS lhc_travel IMPLEMENTATION.

  METHOD get_instance_features.
    " Mevcut kayıtların durumunu (OverallStatus) okuyarak aksiyon butonlarını dinamik kontrol et
    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        FIELDS ( OverallStatus )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels)
      FAILED failed.

    result = VALUE #(
      FOR ls_travel IN lt_travels
      ( %tky = ls_travel-%tky
        %action-acceptTravel   = COND #( WHEN ls_travel-OverallStatus = c_travel_status-accepted
                                         THEN if_abap_behv=>fc-o-disabled
                                         ELSE if_abap_behv=>fc-o-enabled )
        %action-rejectTravel   = COND #( WHEN ls_travel-OverallStatus = c_travel_status-rejected
                                         THEN if_abap_behv=>fc-o-disabled
                                         ELSE if_abap_behv=>fc-o-enabled )
        %action-deductDiscount = COND #( WHEN ls_travel-OverallStatus = c_travel_status-open
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled ) ) ).
  ENDMETHOD.

  METHOD get_instance_authorizations.
    " Gerçek projelerde AUTHORITY-CHECK OBJECT ile satır bazlı yetki kontrolü yapılır
    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        FIELDS ( TravelUUID OverallStatus )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels).

    result = VALUE #(
      FOR ls_travel IN lt_travels
      ( %tky    = ls_travel-%tky
        %update = if_abap_behv=>auth-allowed
        %delete = COND #( WHEN ls_travel-OverallStatus = c_travel_status-accepted
                          THEN if_abap_behv=>auth-unauthorized
                          ELSE if_abap_behv=>auth-allowed ) ) ).
  ENDMETHOD.

  METHOD get_global_authorizations.
    " Global CRUD yetki kontrolü (Demo amaçlı izin veriliyor)
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      result-%create = if_abap_behv=>auth-allowed.
    ENDIF.
    IF requested_authorizations-%update = if_abap_behv=>mk-on.
      result-%update = if_abap_behv=>auth-allowed.
    ENDIF.
    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      result-%delete = if_abap_behv=>auth-allowed.
    ENDIF.
  ENDMETHOD.

  METHOD acceptTravel.
    " 1. EML ile ilgili kayıtların durumunu 'A' (Accepted) olarak güncelle
    MODIFY ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        UPDATE FIELDS ( OverallStatus )
        WITH VALUE #( FOR ls_key IN keys
                      ( %tky          = ls_key-%tky
                        OverallStatus = c_travel_status-accepted ) )
      FAILED failed
      REPORTED reported.

    " 2. Güncellenen kayıtları tekrar okuyup UI'a (result) döndür
    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels).

    result = VALUE #( FOR ls_travel IN lt_travels
                      ( %tky   = ls_travel-%tky
                        %param = ls_travel ) ).
  ENDMETHOD.

  METHOD rejectTravel.
    MODIFY ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        UPDATE FIELDS ( OverallStatus )
        WITH VALUE #( FOR ls_key IN keys
                      ( %tky          = ls_key-%tky
                        OverallStatus = c_travel_status-rejected ) )
      FAILED failed
      REPORTED reported.

    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels).

    result = VALUE #( FOR ls_travel IN lt_travels
                      ( %tky   = ls_travel-%tky
                        %param = ls_travel ) ).
  ENDMETHOD.

  METHOD deductDiscount.
    DATA lt_travels_for_update TYPE TABLE FOR UPDATE zi_travel_demo.
    DATA(lt_keys_valid) = keys.

    " Parametre doğrulama: İndirim oranı 1 ile 100 arasında olmalı
    LOOP AT lt_keys_valid ASSIGNING FIELD-SYMBOL(<ls_key>)
         WHERE %param-discount_percent IS INITIAL
            OR %param-discount_percent > 100
            OR %param-discount_percent <= 0.

      APPEND VALUE #( %tky = <ls_key>-%tky ) TO failed-travel.
      APPEND VALUE #(
        %tky = <ls_key>-%tky
        %msg = new_message_with_text(
                 severity = if_abap_behv_message=>severity-error
                 text     = 'İndirim oranı 1 ile 100 arasında olmalıdır.' )
        %element-BookingFee    = if_abap_behv=>mk-on
        %action-deductDiscount = if_abap_behv=>mk-on
      ) TO reported-travel.

      DELETE lt_keys_valid.
    ENDLOOP.

    CHECK lt_keys_valid IS NOT INITIAL.

    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        FIELDS ( BookingFee )
        WITH CORRESPONDING #( lt_keys_valid )
      RESULT DATA(lt_travels).

    LOOP AT lt_travels ASSIGNING FIELD-SYMBOL(<ls_travel>).
      DATA(lv_percent) = lt_keys_valid[ KEY id %tky = <ls_travel>-%tky ]-%param-discount_percent.
      DATA(lv_factor)  = CONV decfloat16( 100 - lv_percent ) / 100.
      DATA(lv_new_fee) = <ls_travel>-BookingFee * lv_factor.

      APPEND VALUE #(
        %tky       = <ls_travel>-%tky
        BookingFee = lv_new_fee
      ) TO lt_travels_for_update.
    ENDLOOP.

    " Rezervasyon ücretini güncelle (calculateTotalPrice determination'ı otomatik tetiklenir)
    MODIFY ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        UPDATE FIELDS ( BookingFee )
        WITH lt_travels_for_update.

    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        ALL FIELDS
        WITH CORRESPONDING #( lt_travels )
      RESULT DATA(lt_updated_travels).

    result = VALUE #( FOR ls_travel IN lt_updated_travels
                      ( %tky   = ls_travel-%tky
                        %param = ls_travel ) ).
  ENDMETHOD.

  METHOD recalcTotalPrice.
    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        FIELDS ( BookingFee CurrencyCode )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels).

    " Demo: Toplam tutar = Rezervasyon ücreti + %10 servis bedeli
    LOOP AT lt_travels ASSIGNING FIELD-SYMBOL(<ls_travel>).
      <ls_travel>-TotalPrice = <ls_travel>-BookingFee * '1.10'.
    ENDLOOP.

    MODIFY ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        UPDATE FIELDS ( TotalPrice )
        WITH VALUE #( FOR ls_travel IN lt_travels
                      ( %tky       = ls_travel-%tky
                        TotalPrice = ls_travel-TotalPrice ) ).
  ENDMETHOD.

  METHOD setInitialStatus.
    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        FIELDS ( OverallStatus )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels).

    " Sadece durumu boş olan yeni kayıtlara başlangıç durumu ('O') ata
    DELETE lt_travels WHERE OverallStatus IS NOT INITIAL.
    CHECK lt_travels IS NOT INITIAL.

    MODIFY ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        UPDATE FIELDS ( OverallStatus )
        WITH VALUE #( FOR ls_travel IN lt_travels
                      ( %tky          = ls_travel-%tky
                        OverallStatus = c_travel_status-open ) )
      REPORTED DATA(lt_reported).

    reported = CORRESPONDING #( DEEP lt_reported ).
  ENDMETHOD.

  METHOD calculateTotalPrice.
    " Internal action çağrısı ile toplam fiyat hesaplamasını merkezileştir
    MODIFY ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        EXECUTE recalcTotalPrice
        FROM CORRESPONDING #( keys ).
  ENDMETHOD.

  METHOD setTravelNumber.
    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        FIELDS ( TravelID )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels).

    DELETE lt_travels WHERE TravelID IS NOT INITIAL.
    CHECK lt_travels IS NOT INITIAL.

    " Mevcut en yüksek TravelID'yi bul (Üretimde Number Range Object: cl_numberrange_runtime kullanılır)
    SELECT SINGLE FROM ztravel_demo
      FIELDS MAX( travel_id )
      INTO @DATA(lv_max_travelid).

    MODIFY ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        UPDATE FIELDS ( TravelID )
        WITH VALUE #( FOR ls_travel IN lt_travels INDEX INTO lv_idx
                      ( %tky     = ls_travel-%tky
                        TravelID = lv_max_travelid + lv_idx ) ).
  ENDMETHOD.

  METHOD validateCustomer.
    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        FIELDS ( CustomerID )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels).

    DATA lt_customers TYPE SORTED TABLE OF /dmo/customer WITH UNIQUE KEY customer_id.
    lt_customers = CORRESPONDING #( lt_travels DISCARDING DUPLICATES MAPPING customer_id = CustomerID EXCEPT * ).
    DELETE lt_customers WHERE customer_id IS INITIAL.

    IF lt_customers IS NOT INITIAL.
      SELECT FROM /dmo/customer
        FIELDS customer_id
        FOR ALL ENTRIES IN @lt_customers
        WHERE customer_id = @lt_customers-customer_id
        INTO TABLE @DATA(lt_valid_customers).
    ENDIF.

    LOOP AT lt_travels INTO DATA(ls_travel).
      " Draft state messages temizliği (aynı hata tekrar birikmesin)
      APPEND VALUE #( %tky        = ls_travel-%tky
                      %state_area = 'VALIDATE_CUSTOMER' ) TO reported-travel.

      IF ls_travel-CustomerID IS INITIAL
         OR NOT line_exists( lt_valid_customers[ customer_id = ls_travel-CustomerID ] ).

        APPEND VALUE #( %tky = ls_travel-%tky ) TO failed-travel.
        APPEND VALUE #(
          %tky                = ls_travel-%tky
          %state_area         = 'VALIDATE_CUSTOMER'
          %msg                = new_message_with_text(
                                  severity = if_abap_behv_message=>severity-error
                                  text     = |Geçersiz Müşteri ID: { ls_travel-CustomerID }| )
          %element-CustomerID = if_abap_behv=>mk-on
        ) TO reported-travel.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validateDates.
    READ ENTITIES OF zi_travel_demo IN LOCAL MODE
      ENTITY Travel
        FIELDS ( BeginDate EndDate )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels).

    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    LOOP AT lt_travels INTO DATA(ls_travel).
      APPEND VALUE #( %tky        = ls_travel-%tky
                      %state_area = 'VALIDATE_DATES' ) TO reported-travel.

      IF ls_travel-BeginDate IS INITIAL OR ls_travel-EndDate IS INITIAL.
        APPEND VALUE #( %tky = ls_travel-%tky ) TO failed-travel.
        APPEND VALUE #(
          %tky               = ls_travel-%tky
          %state_area        = 'VALIDATE_DATES'
          %msg               = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Başlangıç ve bitiş tarihleri zorunludur.' )
          %element-BeginDate = if_abap_behv=>mk-on
          %element-EndDate   = if_abap_behv=>mk-on
        ) TO reported-travel.

      ELSEIF ls_travel-EndDate < ls_travel-BeginDate.
        APPEND VALUE #( %tky = ls_travel-%tky ) TO failed-travel.
        APPEND VALUE #(
          %tky               = ls_travel-%tky
          %state_area        = 'VALIDATE_DATES'
          %msg               = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Bitiş tarihi, başlangıç tarihinden önce olamaz.' )
          %element-BeginDate = if_abap_behv=>mk-on
          %element-EndDate   = if_abap_behv=>mk-on
        ) TO reported-travel.

      ELSEIF ls_travel-BeginDate < lv_today.
        APPEND VALUE #( %tky = ls_travel-%tky ) TO failed-travel.
        APPEND VALUE #(
          %tky               = ls_travel-%tky
          %state_area        = 'VALIDATE_DATES'
          %msg               = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Başlangıç tarihi geçmiş bir tarih olamaz.' )
          %element-BeginDate = if_abap_behv=>mk-on
        ) TO reported-travel.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
