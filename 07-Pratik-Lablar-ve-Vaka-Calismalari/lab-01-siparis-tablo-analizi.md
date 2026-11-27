# 🧪 Lab 01: Sipariş Tablo Analizi (Modern ABAP SQL & CDS View)

> **Zorluk:** 🟢 Başlangıç – Orta | **Tahmini Süre:** 60–90 dk | **Odak:** O2C Veri Modeli, Modern ABAP SQL, CDS View Entity, Window Functions

---

## 🎯 Senaryo ve İş Problemi

Bir üretim şirketinin **Order-to-Cash (O2C)** operasyonlarını analiz eden bir ABAP geliştiricisi olarak görevlendirildiniz. Satış ve Finans ekipleri, SAP S/4HANA üzerindeki standart sipariş, müşteri, fatura ve muhasebe tablolarından aşağıdaki 5 analitik raporun performanslı ve **Code-to-Data** (veritabanına itme) prensibine uygun şekilde hazırlanmasını istiyor.

### Kullanılacak Standart S/4HANA Tabloları ve İlişkileri

```mermaid
erDiagram
    KNA1 ||--o{ VBAK : "KUNNR (Musteri)"
    VBAK ||--|{ VBAP : "VBELN (Siparis No)"
    VBAK ||--o{ VBRK : "Fatura Referansi"
    VBAP ||--o{ VBRP : "AUBEL / AUPOS"
    VBRK ||--|{ VBRP : "VBELN (Fatura No)"
    VBRK ||--o{ ACDOCA : "AWREF = VBELN (Muhasebe)"

    KNA1 {
        char KUNNR PK "Musteri No"
        char NAME1 "Musteri Adi"
        char LAND1 "Ulke"
        char KTOKD "Hesap Grubu"
    }
    VBAK {
        char VBELN PK "Satis Siparis No"
        char ERDAT "Olusturma Tarihi"
        char KUNNR FK "Siparis Veren"
        char VKORG "Satis Organizasyonu"
        curr NETWR "Net Deger"
        cuky WAERK "Para Birimi"
        char AUART "Siparis Turu"
    }
    VBAP {
        char VBELN PK "Satis Siparis No"
        numc POSNR PK "Kalem No"
        char MATNR "Malzeme No"
        quan KWMENG "Siparis Miktari"
        curr NETWR "Kalem Net Degeri"
        char ABGRU "Ret Nedeni"
    }
    VBRK {
        char VBELN PK "Fatura No"
        char FKDAT "Fatura Tarihi"
        char KUNAG FK "Fatura Musterisi"
        curr NETWR "Fatura Net Tutari"
        cuky WAERK "Para Birimi"
        char FKSTO "Iptal Gostergesi"
    }
    VBRP {
        char VBELN PK "Fatura No"
        numc POSNR PK "Fatura Kalemi"
        char AUBEL FK "Satis Siparis No"
        numc AUPOS FK "Siparis Kalemi"
        curr NETWR "Faturalanan Net Tutar"
    }
    ACDOCA {
        char RLDNR PK "Defter (0L)"
        char RBUKRS PK "Sirket Kodu"
        numc GJAHR PK "Mali Yil"
        char BELNR PK "Muhasebe Belge No"
        char DOCLN PK "Kalem"
        char AWREF "Referans Belge (VBRK-VBELN)"
        char KUNNR "Musteri"
        char KOART "Hesap Turu (D=Musteri)"
        curr HSL "Ulusal Para Tutari"
        cuky RHCUR "Ulusal Para Birimi"
    }
```

---

## 📝 Görev 1: Aktif Satış Siparişlerinin Müşteri Bazlı Ciro Özeti

### İş Gereksinimi
`VKORG = '1000'` satış organizasyonuna ait, **iptal/ret edilmemiş** (`VBAP-ABGRU = ''`) ve `2025-01-01` tarihinden itibaren oluşturulmuş satış siparişlerini müşteri bazında özetleyen bir **Modern ABAP SQL** sorgusu yazın.

**Beklenen Çıktı Kolonları:**
- `kunnr` (Müşteri No)
- `customer_name` (`KNA1-NAME1`)
- `country` (`KNA1-LAND1`)
- `order_count` (Tekil sipariş adedi — `COUNT( DISTINCT ... )`)
- `total_net_value` (Toplam kalem net tutarı — `SUM( vbap~netwr )`)
- `currency` (`VBAK-WAERK`)

**Filtre ve Sıralama:**
- Sadece toplam cirosu **50.000** ve üzeri olan müşteriler listelensin.
- En yüksek cirodan en düşüğe doğru sıralansın ve yalnızca **ilk 20 müşteri** getirilsin.

<details>
<summary>💡 İpuçları (Görev 1)</summary>

- Modern ABAP SQL'de virgül ayracı (`,`), host değişken kaçış karakteri (`@`) ve `INTO TABLE @DATA(...)` inline declaration kullanın.
- `VBAK`, `VBAP` ve `KNA1` tablolarını `INNER JOIN` ile birleştirin.
- Agregasyon filtresi için `WHERE` değil `HAVING` kullanın.
- İlk 20 kayıt için `UP TO 20 ROWS` ekleyin.

</details>

<details>
<summary>✅ Tam Çözüm ve Teknik Açıklama (Görev 1)</summary>

```abap
DATA(lv_vkorg)      = CONV vkorg( '1000' ).
DATA(lv_start_date) = CONV erdat( '20250101' ).
DATA(lv_min_rev)    = CONV netwr_ap( '50000.00' ).

SELECT vbak~kunnr,
       kna1~name1                         AS customer_name,
       kna1~land1                         AS country,
       COUNT( DISTINCT vbak~vbeln )       AS order_count,
       SUM( vbap~netwr )                  AS total_net_value,
       vbak~waerk                         AS currency
  FROM vbak
       INNER JOIN vbap ON vbap~vbeln = vbak~vbeln
       INNER JOIN kna1 ON kna1~kunnr = vbak~kunnr
  WHERE vbak~vkorg = @lv_vkorg
    AND vbak~erdat >= @lv_start_date
    AND vbap~abgru = @space
  GROUP BY vbak~kunnr,
           kna1~name1,
           kna1~land1,
           vbak~waerk
  HAVING SUM( vbap~netwr ) >= @lv_min_rev
  ORDER BY total_net_value DESCENDING
  INTO TABLE @DATA(lt_customer_revenue)
  UP TO 20 ROWS.
```

**Teknik Açıklama:**
- **Code-to-Data:** Tüm `JOIN`, `GROUP BY`, `HAVING` ve `ORDER BY` işlemleri doğrudan SAP HANA veritabanında çalışır; uygulama sunucusuna sadece en fazla 20 satır taşınır.
- `COUNT( DISTINCT vbak~vbeln )`: Bir siparişin birden fazla kalemi (`VBAP`) olabileceği için sipariş adedinin şişmesini engeller.
- `vbak~waerk` `GROUP BY` içine alınmıştır; farklı para birimlerindeki tutarların yanlışlıkla toplanmasını önler.

</details>

---

## 📝 Görev 2: Faturalanmamış Sipariş Tespiti ve Öncelik Sınıflandırması

### İş Gereksinimi
Satış operasyon ekibi, **henüz hiç faturalanmamış** (veya iptal edilmiş faturası olan) satış siparişi kalemlerini bulmak ve tutarına göre aciliyet etiketi atamak istiyor.

**Kurallar:**
- `VBAK` ve `VBAP` tablolarını, fatura kalemi tablosu `VBRP` (`vbrp~aubel = vbap~vbeln AND vbrp~aupos = vbap~posnr`) ve `VBRK` (`vbrk~vbeln = vbrp~vbeln AND vbrk~fksto = ''`) ile **`LEFT OUTER JOIN`** kullanarak bağlayın.
- Aktif faturası **olmayan** (`vbrk~vbeln IS NULL`) ve ret nedeni boş (`vbap~abgru = ''`) kalemleri seçin.
- SQL `CASE` ifadesi ile `priority` alanı üretin:
  - `vbap~netwr >= 100000` → `'CRITICAL'`
  - `vbap~netwr >= 25000`  → `'HIGH'`
  - Diğerleri              → `'NORMAL'`

<details>
<summary>💡 İpuçları (Görev 2)</summary>

- `LEFT OUTER JOIN` sonrası eşleşmeyen kayıtları yakalamak için `WHERE` koşulunda sağ tablonun primary key'inin `IS NULL` olduğunu kontrol edin.
- İptal edilmiş faturaları dışlamak için `vbrk~fksto = @space` koşulunu `WHERE` içine değil `ON` koşuluna koyun (aksi halde `LEFT OUTER JOIN`, `INNER JOIN` gibi davranır!).

</details>

<details>
<summary>✅ Tam Çözüm ve Teknik Açıklama (Görev 2)</summary>

```abap
SELECT vbap~vbeln                         AS sales_order,
       vbap~posnr                         AS item_no,
       vbak~kunnr                         AS customer,
       vbap~matnr                         AS material,
       vbap~netwr                         AS item_net_value,
       vbak~waerk                         AS currency,
       CASE
         WHEN vbap~netwr >= 100000 THEN 'CRITICAL'
         WHEN vbap~netwr >= 25000  THEN 'HIGH'
         ELSE 'NORMAL'
       END                                AS priority
  FROM vbak
       INNER JOIN vbap
         ON vbap~vbeln = vbak~vbeln
       LEFT OUTER JOIN vbrp
         ON  vbrp~aubel = vbap~vbeln
         AND vbrp~aupos = vbap~posnr
       LEFT OUTER JOIN vbrk
         ON  vbrk~vbeln = vbrp~vbeln
         AND vbrk~fksto = @space
  WHERE vbap~abgru = @space
    AND vbrk~vbeln IS NULL
  ORDER BY vbap~netwr DESCENDING
  INTO TABLE @DATA(lt_unbilled_items).
```

**Teknik Açıklama:**
- `AND vbrk~fksto = @space` ifadesinin `ON` bloğunda yer alması kritiktir: Eğer bir kalemin yalnızca iptal edilmiş (`FKSTO = 'X'`) faturası varsa, `VBRK` eşleşmesi başarısız olur (`vbrk~vbeln IS NULL`) ve bu kalem doğru şekilde "faturalanmamış" listesinde görünür.
- `CASE` ifadesi doğrudan HANA motorunda değerlendirildiği için ABAP tarafında ek bir `LOOP` maliyeti oluşmaz.

</details>

---

## 📝 Görev 3: SD Fatura – FI Muhasebe (`ACDOCA`) Mutabakat Sorgusu

### İş Gereksinimi
Finans ekibi, `2025` mali yılında şirket kodu `'1000'` ve ana defter `'0L'` (`RLDNR = '0L'`) altında muhasebeleşmiş müşteri faturalarının (`VBRK`), Universal Journal (`ACDOCA`) müşteri satırlarıyla (`KOART = 'D'`) tutar bazında karşılaştırılmasını istiyor.

**Beklenen Çıktı:**
- `billing_doc` (`VBRK-VBELN`)
- `customer` (`VBRK-KUNAG`)
- `sd_net_amount` (`VBRK-NETWR`)
- `fi_posted_amount` (`SUM( acdoca~hsl )` — ulusal para birimi tutarı)
- `fi_currency` (`ACDOCA-RHCUR`)
- `diff_amount` (`SUM( acdoca~hsl ) - vbrk~netwr` — KDV veya kur farkı kaynaklı sapma)

<details>
<summary>💡 İpuçları (Görev 3)</summary>

- SD fatura numarası (`VBRK-VBELN`) ile `ACDOCA` bağlantısı `acdoca~awref = vbrk~vbeln` (ve referans işlem `acdoca~awtyp = 'VBRK'`) üzerinden kurulur.
- `ACDOCA` tablosu milyonlarca satır içerebilir; mutlaka `rldnr`, `rbukrs`, `gjahr`, `koart` filtrelerini `WHERE` bloğuna ekleyin.
- `VBRK-NETWR` vergisiz net tutarken, `ACDOCA`'daki müşteri (`KOART = 'D'`) satırı vergi dahil (brüt) tutarı taşır; dolayısıyla `diff_amount` pozitif çıkabilir (beklenen muhasebe davranışı).

</details>

<details>
<summary>✅ Tam Çözüm ve Teknik Açıklama (Görev 3)</summary>

```abap
DATA(lv_bukrs) = CONV bukrs( '1000' ).
DATA(lv_gjahr) = CONV gjahr( '2025' ).

SELECT vbrk~vbeln                                         AS billing_doc,
       vbrk~kunag                                         AS customer,
       vbrk~netwr                                         AS sd_net_amount,
       SUM( acdoca~hsl )                                  AS fi_posted_amount,
       acdoca~rhcur                                       AS fi_currency,
       CAST( SUM( acdoca~hsl ) AS DEC( 15, 2 ) )
         - CAST( vbrk~netwr AS DEC( 15, 2 ) )             AS diff_amount
  FROM vbrk
       INNER JOIN acdoca
         ON  acdoca~awtyp = 'VBRK'
         AND acdoca~awref = vbrk~vbeln
  WHERE acdoca~rldnr  = '0L'
    AND acdoca~rbukrs = @lv_bukrs
    AND acdoca~gjahr  = @lv_gjahr
    AND acdoca~koart  = 'D'
    AND vbrk~fksto    = @space
  GROUP BY vbrk~vbeln,
           vbrk~kunag,
           vbrk~netwr,
           acdoca~rhcur
  ORDER BY billing_doc
  INTO TABLE @DATA(lt_sd_fi_reconciliation).
```

**Teknik Açıklama:**
- `ACDOCA` S/4HANA'nın tek doğruluk kaynağıdır (Single Source of Truth). `AWTYP = 'VBRK'` ve `AWREF = VBRK-VBELN` eşleştirmesi, eski `BKPF`/`BSEG` ikilisine gerek kalmadan SD–FI köprüsünü tek tabloda kurar.
- `CAST( ... AS DEC( 15, 2 ) )` ifadesi, `ACDOCA-HSL` (`CURR 23,2`) ile `VBRK-NETWR` (`CURR 15,2`) arasındaki uzunluk farkından kaynaklanabilecek ABAP SQL tip uyuşmazlıklarını engeller.

</details>

---

## 📝 Görev 4: Analitik CDS View Entity Tasarımı (`ZI_O2C_SalesAnalysis`)

### İş Gereksinimi
Yukarıdaki raporlama ihtiyacını yalnızca tek bir ABAP programında bırakmak yerine, hem Fiori/SAC hem de diğer ABAP uygulamaları tarafından yeniden kullanılabilecek **CDS View Entity** (`define view entity`) olarak modelleyin.

**Gereksinimler:**
- Kaynak: `vbak` ile `vbap` (`inner join`).
- Müşteri bilgisi için **Association** (`_Customer` → `kna1`) tanımlayın ve sadece gerekli alanları (`Name1`, `Land1`) dışa açın.
- `NetAmount` alanı için `@Semantics.amount.currencyCode: 'Currency'` anotasyonunu ekleyin.
- `OrderQuantity` alanı için `@Semantics.quantity.unitOfMeasure: 'SalesUnit'` anotasyonunu ekleyin.
- `UnitPrice` (Birim Fiyat) hesaplanan alanını (`division( vbap.netwr, vbap.kwmeng, 2 )` veya `CASE` ile sıfıra bölme korumalı) ekleyin.

<details>
<summary>💡 İpuçları (Görev 4)</summary>

- Modern S/4HANA (2020+) ve ABAP Cloud'da klasik `define view` + `@AbapCatalog.sqlViewName` yerine **`define view entity`** kullanılır.
- Sıfıra bölme hatasını (`DIVIDE_BY_ZERO`) engellemek için `case when vbap.kwmeng > 0 then ... else 0 end` kullanın.
- `@AccessControl.authorizationCheck: #CHECK` anotasyonunu unutmayın.

</details>

<details>
<summary>✅ Tam Çözüm ve Teknik Açıklama (Görev 4)</summary>

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'O2C Satış Siparişi Analitik CDS View'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_O2C_SalesAnalysis
  as select from vbak as Header
    inner join   vbap as Item
      on Item.vbeln = Header.vbeln
  association [0..1] to kna1 as _Customer
    on $projection.Customer = _Customer.kunnr
{
  key Header.vbeln                                       as SalesOrder,
  key Item.posnr                                         as SalesOrderItem,

      Header.erdat                                       as CreationDate,
      Header.vkorg                                       as SalesOrganization,
      Header.auart                                       as SalesOrderType,
      Header.kunnr                                       as Customer,
      _Customer.name1                                    as CustomerName,
      _Customer.land1                                    as Country,

      Item.matnr                                         as Material,
      Item.abgru                                         as RejectionReason,

      @Semantics.quantity.unitOfMeasure: 'SalesUnit'
      Item.kwmeng                                        as OrderQuantity,
      Item.vrkme                                         as SalesUnit,

      @Semantics.amount.currencyCode: 'Currency'
      Item.netwr                                         as NetAmount,
      Header.waerk                                       as Currency,

      case
        when Item.kwmeng > 0
          then division( cast( Item.netwr as abap.dec(15,2) ),
                         cast( Item.kwmeng as abap.dec(15,3) ),
                         2 )
        else cast( 0 as abap.dec(15,2) )
      end                                                as UnitPrice,

      /* Exposed Associations */
      _Customer
}
where
  Item.abgru = ''
```

**Teknik Açıklama:**
- **CDS View Entity:** Eski DDIC-tabanlı CDS View'lara göre daha hızlı aktive edilir ve ek bir SE11 SQL View objesi üretmez.
- **Lazy Association:** `_Customer` association'ı yalnızca tüketici sorgu `_Customer` alanlarını istediğinde veritabanında `LEFT OUTER JOIN` olarak yürütülür.
- **Semantik Anotasyonlar:** `@Semantics.amount.currencyCode` sayesinde Fiori Elements ve SAC gibi araçlar para birimi formatlamasını ve toplam satırlarını otomatik yönetir.

</details>

---

## 📝 Görev 5: CTE ve Window Functions ile Kümülatif Ciro & İlk 3 Sipariş

### İş Gereksinimi
ABAP SQL **Common Table Expression (`WITH`)** ve **Window Functions (`OVER`)** kullanarak her müşterinin siparişlerini tarih sırasına göre dizin ve:
1. Müşterinin **kümülatif (running total)** cirosunu (`running_total`),
2. Müşteri içindeki **en yüksek tutarlı sipariş sıralamasını** (`order_rank`) hesaplayın,
3. Sadece her müşterinin **en büyük ilk 3 siparişini** (`order_rank <= 3`) döndürün.

<details>
<summary>💡 İpuçları (Görev 5)</summary>

- ABAP SQL'de CTE isimleri `+` işareti ile başlar: `WITH +ranked_orders AS ( SELECT ... ) SELECT ... FROM +ranked_orders`.
- Window fonksiyonları doğrudan `WHERE` içinde filtrelenemez; bu yüzden CTE içinde `RANK() OVER(...)` hesaplayıp dış sorguda `WHERE order_rank <= 3` filtresi uygulayın.
- Kümülatif toplam için: `SUM( netwr ) OVER( PARTITION BY kunnr ORDER BY erdat, vbeln )`.

</details>

<details>
<summary>✅ Tam Çözüm ve Teknik Açıklama (Görev 5)</summary>

```abap
WITH +ranked_orders AS (
  SELECT kunnr                                               AS customer,
         vbeln                                               AS sales_order,
         erdat                                               AS order_date,
         netwr                                               AS net_value,
         waerk                                               AS currency,
         SUM( netwr ) OVER(
           PARTITION BY kunnr, waerk
           ORDER BY erdat, vbeln
         )                                                   AS running_total,
         RANK( ) OVER(
           PARTITION BY kunnr, waerk
           ORDER BY netwr DESCENDING
         )                                                   AS order_rank
    FROM vbak
    WHERE vkorg = '1000'
      AND erdat >= '20250101'
)
SELECT customer,
       sales_order,
       order_date,
       net_value,
       currency,
       running_total,
       order_rank
  FROM +ranked_orders
  WHERE order_rank <= 3
  ORDER BY customer, order_rank
  INTO TABLE @DATA(lt_top3_per_customer).
```

**Teknik Açıklama:**
- Eski ABAP yaklaşımında bu analiz için tüm `VBAK` kayıtları internal table'a çekilir, `SORT` edilir ve `AT NEW` / `LOOP` içinde manuel sayaçlarla hesaplanırdı.
- **CTE + Window Functions** ile tüm sıralama ve kümülatif hesaplama HANA'da tek geçişte (single pass) tamamlanır ve ağ trafiği minimuma iner.

</details>

---

## ✅ Kendini Kontrol Et

- [ ] Tüm sorgularda Modern ABAP SQL sözdizimi (`,`, `@`, inline declaration) kullandım.
- [ ] `LEFT OUTER JOIN` yaparken sağ tablo filtresini `ON` koşuluna yerleştirmenin nedenini anladım.
- [ ] `ACDOCA` ile `VBRK` arasındaki `AWTYP`/`AWREF` bağını kavradım.
- [ ] `define view entity` ile klasik DDIC CDS arasındaki farkı öğrendim.
- [ ] Window Functions ve CTE ile ABAP döngülerinden kurtulmayı uyguladım.

---

## 🧭 Navigasyon

| ⬅️ Önceki | 🏠 Modül Ana Sayfası | Sonraki Lab ➡️ |
| :--- | :---: | ---: |
| [Lab Kataloğu](./README.md) | [07 - Pratik Lablar](./README.md) | [Lab 02: OO-ABAP İndirim Motoru](./lab-02-oo-abap-indirim-motoru.md) |
