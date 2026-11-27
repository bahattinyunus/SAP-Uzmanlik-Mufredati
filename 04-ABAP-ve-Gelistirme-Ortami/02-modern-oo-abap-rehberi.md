# 02 — Modern OO-ABAP Rehberi (ABAP 7.50+ / ABAP Cloud)

ABAP dili, **7.40 ve 7.50** sürümleriyle birlikte köklü bir dönüşüm geçirmiş; prosedürel, uzun ve tekrarlı söz diziminden **ifade odaklı (expression-oriented)**, fonksiyonel özelliklere sahip ve **Clean ABAP** ilkeleriyle uyumlu modern bir nesne yönelimli dile evrilmiştir.

Bu rehber, güncel SAP S/4HANA ve ABAP Cloud projelerinde her gün kullanacağınız temel yapı taşlarını pratik örneklerle açıklar.

---

## 1. Inline Declarations (`DATA(...)` ve `FINAL(...)`)

Değişkenleri kodun tepesinde topluca tanımlamak yerine, ilk kez değer atandıkları noktada tanımlayarak okunabilirliği artırır ve tip uyumsuzluklarını azaltır.

```abap
" Değişken tanımı (sonradan değeri değiştirilebilir)
DATA(lv_total) = CONV decfloat34( '1500.50' ).

" Sabit / Immutable değişken (ABAP 7.57+ / ABAP Cloud)
" Bir kez atanır, blok içinde tekrar değiştirilemez -> Yan etkileri önler
FINAL(lv_tax_rate) = CONV decfloat34( '0.20' ).

" LOOP ve SELECT içinde inline kullanım
LOOP AT lt_items INTO FINAL(ls_item).
  " ls_item bu döngü adımında salt okunurdur
ENDLOOP.

SELECT matnr, maktx
  FROM makt
  WHERE spras = @sy-langu
  INTO TABLE @DATA(lt_materials).
```

> **Clean ABAP İpucu:** Değeri sonradan değişmeyecek her yerel değişken için mümkünse `FINAL(...)` kullanın.

---

## 2. Constructor Expressions (Yapıcı İfadeler)

Modern ABAP'ta ara değişkenler oluşturmadan doğrudan değer, nesne, yapı veya tablo üretmek için `#` (tip çıkarımı) veya açık tip adıyla kullanılan operatörlerdir.

### `VALUE` — Yapı ve Internal Table Oluşturma
```abap
DATA(lt_rates) = VALUE ty_t_tax_rates(
  ( country = 'TR' category = 'STD' rate = '0.20' )
  ( country = 'TR' category = 'RED' rate = '0.10' )
  ( country = 'DE' category = 'STD' rate = '0.19' )
).
```

### `NEW` — Nesne Örnekleme (`CREATE OBJECT` yerine)
```abap
DATA(lo_calculator) = NEW zcl_invoice_calculator( iv_currency = 'TRY' ).
```

### `CORRESPONDING` — Akıllı Alan Eşleme (`MOVE-CORRESPONDING` yerine)
`MAPPING` ve `EXCEPT` ekleriyle farklı isimli alanları bile tek ifadede eşleyebilirsiniz:
```abap
DATA(ls_dto) = CORRESPONDING ty_s_order_dto(
  ls_db_row
  MAPPING order_id     = vbeln
          customer_id  = kunnr
  EXCEPT  created_by
).
```

### `CONV` — Açık Tip Dönüşümü
```abap
DATA(lv_amount_text) = CONV string( lv_net_amount ).
```

### `COND` ve `SWITCH` — Koşullu İfadeler (`IF`/`CASE` yerine)
```abap
DATA(lv_discount) = COND decfloat34(
  WHEN lv_net_amount >= 10000 THEN '0.15'
  WHEN lv_net_amount >= 5000  THEN '0.10'
  ELSE                             '0.00'
).

DATA(lv_status_text) = SWITCH string(
  lv_status
  WHEN 'O' THEN 'Açık'
  WHEN 'P' THEN 'Kısmi İşlendi'
  WHEN 'C' THEN 'Tamamlandı'
  ELSE          THROW cx_sy_itab_line_not_found( )
).
```

---

## 3. Table Expressions (Tablo İfadeleri)

`READ TABLE ... INTO ...` yerine köşeli parantez `[ ... ]` ile doğrudan satır veya alan erişimi sağlar.

```abap
" Anahtar ile doğrudan alan okuma (bulunamazsa cx_sy_itab_line_not_found fırlatır)
DATA(lv_rate) = lt_rates[ country = 'TR' category = 'STD' ]-rate.

" Güvenli okuma: VALUE #( ... OPTIONAL ) veya DEFAULT
DATA(lv_safe_rate) = VALUE #( lt_rates[ country = 'US' category = 'STD' ]-rate DEFAULT '0.00' ).

" Varlık kontrolü (READ TABLE ... TRANSPORTING NO FIELDS yerine)
IF line_exists( lt_rates[ country = 'TR' ] ).
  " Kayıt mevcut
ENDIF.
```

---

## 4. Fonksiyonel Tablo İşlemleri: `FOR`, `FILTER`, `REDUCE`

### `FOR` — Tablo Dönüştürme (Comprehension)
```abap
DATA(lt_net_lines) = VALUE ty_t_summary(
  FOR ls_line IN lt_items WHERE ( quantity > 0 )
  ( item_no   = ls_line-item_no
    net_total = ls_line-quantity * ls_line-unit_price )
).
```

### `FILTER` — Yüksek Performanslı Filtreleme
`FILTER` operatörü **SORTED** veya **HASHED** tablo (ya da ikincil anahtar — `USING KEY`) gerektirir; bu sayede `O(log n)` veya `O(1)` hızında çalışır.
```abap
DATA(lt_tr_rates) = FILTER #( lt_rates_sorted WHERE country = 'TR' ).
```

### `REDUCE` — İndirgeme / Toplama (Aggregation)
Bir tablodan tek bir skaler değer (toplam, adet, birleştirilmiş metin vb.) üretir:
```abap
DATA(lv_grand_total) = REDUCE decfloat34(
  INIT sum = CONV decfloat34( 0 )
  FOR ls_item IN lt_items
  NEXT sum += ls_item-quantity * ls_item-unit_price
).
```

---

## 5. String Templates (`| ... |`)

`CONCATENATE` ve `WRITE ... TO` yerine okunabilir, formatlamalı metin şablonları:
```abap
DATA(lv_msg) = |Fatura #{ lv_doc_no ALPHA = OUT } için toplam tutar: { lv_total CURRENCY = lv_waers NUMBER = USER } { lv_waers }|.
```
Sık kullanılan formatlayıcılar: `ALPHA = OUT/IN`, `DATE = ISO/USER`, `TIME = ISO`, `DECIMALS = 2`, `CURRENCY = ...`, `CASE = UPPER/LOWER`.

---

## 6. Nesne Yönelimli ABAP (OO-ABAP) Temelleri

Modern ABAP geliştirmesinde rapor (`REPORT`) ve fonksiyon grubu (`SE37`) yerine **Global Class** ve **Interface** mimarisi esastır.

| Kavram | ABAP Söz Dizimi | Amaç ve İyi Uygulama |
| :--- | :--- | :--- |
| **Encapsulation** | `PUBLIC`, `PROTECTED`, `PRIVATE SECTION` | Durumu (`mv_*`, `mt_*`) `PRIVATE` tutun, dışa yalnızca gerekli metotları açın |
| **Interface** | `INTERFACE zif_...` / `INTERFACES zif_...` | Sözleşme (contract) tanımlar; gevşek bağlılık ve ABAP Unit testlerinde Mock kullanımını sağlar |
| **Inheritance** | `INHERITING FROM zcl_...` / `REDEFINITION` | Ortak davranışı üst sınıfta toplayın; gereksiz derin hiyerarşiler yerine **Composition over Inheritance** tercih edin |
| **Polymorphism** | Interface referansı üzerinden çağrı (`lo_strategy->calculate( )`) | `CASE`/`IF` zincirleri yerine strateji sınıflarıyla genişletilebilir kod yazın |
| **Class-Based Exceptions** | `cx_static_check`, `cx_dynamic_check`, `cx_no_check` | Eski `EXCEPTIONS ... sy-subrc` yerine `RAISE EXCEPTION NEW zcx_...( )` ve `TRY ... CATCH` kullanın |

### Class-Based Exception Hiyerarşisi
- **`cx_static_check`:** Çağıran metodun `RAISING` ile bildirmesi veya `TRY ... CATCH` ile yakalaması derleyici tarafından zorunlu tutulur. İş kuralları hataları için **en çok önerilen** türdür.
- **`cx_dynamic_check`:** Derleyici zorlamaz, çalışma zamanında yakalanabilir (ör. `cx_sy_zerodivide`).
- **`cx_no_check`:** Sistem/altyapı hataları; metod imzasında beyan edilmez.

---

## 7. Eski vs Yeni ABAP Karşılaştırma Tablosu

| İşlem | Klasik ABAP (Kaçınılmalı) | Modern ABAP 7.50+ / Clean ABAP (Önerilen) |
| :--- | :--- | :--- |
| Değişken tanımı | `DATA lv_sum TYPE p DECIMALS 2.` (kod başında) | `DATA(lv_sum) = ...` veya `FINAL(lv_sum) = ...` |
| Nesne oluşturma | `CREATE OBJECT lo_obj EXPORTING iv_id = '1'.` | `DATA(lo_obj) = NEW zcl_obj( iv_id = '1' ).` |
| Metot çağrısı | `CALL METHOD lo_obj->calc EXPORTING ... RECEIVING ...` | `DATA(lv_res) = lo_obj->calc( ... ).` |
| Metin birleştirme | `CONCATENATE 'No:' lv_id INTO lv_str SEPARATED BY space.` | `DATA(lv_str) = \|No: { lv_id }\|.` |
| Tablo satırı okuma | `READ TABLE lt_tab INTO ls_row WITH KEY id = 1.` | `DATA(ls_row) = lt_tab[ id = 1 ].` |
| Varlık kontrolü | `READ TABLE lt_tab TRANSPORTING NO FIELDS WITH KEY id = 1. IF sy-subrc = 0.` | `IF line_exists( lt_tab[ id = 1 ] ).` |
| Yapı eşleme | `MOVE-CORRESPONDING ls_a TO ls_b.` | `ls_b = CORRESPONDING #( ls_a ).` |
| Koşullu atama | `IF lv_x > 0. lv_y = 'A'. ELSE. lv_y = 'B'. ENDIF.` | `DATA(lv_y) = COND #( WHEN lv_x > 0 THEN 'A' ELSE 'B' ).` |
| Tablo toplama | `LOOP AT lt_t INTO ls_r. lv_sum = lv_sum + ls_r-amt. ENDLOOP.` | `DATA(lv_sum) = REDUCE #( INIT s = 0 FOR r IN lt_t NEXT s += r-amt ).` |
| Hata yönetimi | `RAISE invalid_input.` + `IF sy-subrc <> 0.` | `RAISE EXCEPTION NEW zcx_invalid_input( ).` + `TRY ... CATCH` |
| Open SQL | `SELECT vbeln kunnr FROM vbak INTO TABLE lt_vbak WHERE vkorg = lv_vkorg.` | `SELECT vbeln, kunnr FROM vbak WHERE vkorg = @lv_vkorg INTO TABLE @DATA(lt_vbak).` |

---

## Uygulamalı Kod Örnekleri

Bu rehberdeki tüm yapıları çalışan kod üzerinde görmek için:
- [`examples/zcl_invoice_calculator.abap`](./examples/zcl_invoice_calculator.abap) — Modern OO-ABAP, custom exception ve ABAP Unit örneği
- [`examples/zcl_modern_abap_patterns.abap`](./examples/zcl_modern_abap_patterns.abap) — `VALUE`, `REDUCE`, `FILTER`, `CORRESPONDING`, `GROUP BY` ve Modern ABAP SQL örneği

---

**Önceki Konu:** [← 01 — Eclipse ADT, abapGit, ATC ve ABAP Unit](./01-adt-eclipse-ve-abapgit.md) | **Sonraki Konu:** [03 — CDS View Entity ve AMDP Derinlemesine →](./03-cds-ve-amdp-derinlemesine.md)
