# 02 - Kritik SAP Tabloları Haritası (ECC → S/4HANA)

Bu rehber, ABAP geliştiricilerinin, CDS/RAP uzmanlarının ve fonksiyonel danışmanların her gün kullandığı **en kritik SAP tablolarını**, birincil anahtar (Primary Key) alanlarını, **SAP S/4HANA ile değişen veri modelini** ve **O2C / P2P uçtan uca tablo ilişkilerini** tek bir kaynakta toplar.

---

## 1. Modüllere Göre Kritik SAP Tabloları

### A. Ana Veriler (Master Data — BP & Malzeme)

| Tablo | Açıklama | Primary Key Alanları | S/4HANA Notu |
| :--- | :--- | :--- | :--- |
| `BUT000` | Business Partner (İş Ortağı) Genel Verisi | `CLIENT`, `PARTNER` | S/4HANA'da Müşteri & Satıcı'nın ana giriş noktası |
| `BUT100` | Business Partner Rolleri | `CLIENT`, `PARTNER`, `RLTYP` | `FLCU00/01` (Müşteri), `FLVN00/01` (Satıcı) |
| `CVI_CUST_LINK` | BP ↔ Müşteri (`KNA1`) Bağlantı Tablosu | `CLIENT`, `PARTNER_GUID` | `PARTNER_GUID` ↔ `KUNNR` eşleşmesi |
| `CVI_VEND_LINK` | BP ↔ Satıcı (`LFA1`) Bağlantı Tablosu | `CLIENT`, `PARTNER_GUID` | `PARTNER_GUID` ↔ `LIFNR` eşleşmesi |
| `KNA1` / `KNVV` | Müşteri Genel / Satış Alanı Verisi | `MANDT`, `KUNNR` (+ `VKORG`, `VTWEG`, `SPART`) | CVI ile `BUT000` üzerinden senkronize olur |
| `LFA1` / `LFM1` | Satıcı Genel / Satınalma Org. Verisi | `MANDT`, `LIFNR` (+ `EKORG`) | CVI ile `BUT000` üzerinden senkronize olur |
| `MARA` | Malzeme Genel Ana Verisi | `MANDT`, `MATNR` | `MATNR` 18 → 40 karaktere genişletildi |
| `MAKT` | Malzeme Kısa Metinleri (Dil Bazlı) | `MANDT`, `MATNR`, `SPRAS` | `SPRAS = sy-langu` filtresi unutulmamalı |
| `MARC` | Üretim Yeri (Plant) Bazlı Malzeme Verisi | `MANDT`, `MATNR`, `WERKS` | MRP ve üretim parametreleri |
| `MARD` | Depo Yeri Bazlı Malzeme Verisi | `MANDT`, `MATNR`, `WERKS`, `LGORT` | Stok alanları S/4HANA'da `MATDOC`'tan türetilir |
| `MBEW` | Malzeme Değerleme Verisi | `MANDT`, `MATNR`, `BWKEY`, `BWTAR` | Standart fiyat (`STPRS`), hareketli ort. (`VERPR`) |

### B. FI / CO (Finans ve Maliyet Muhasebesi)

| Tablo | Açıklama | Primary Key Alanları | S/4HANA Notu |
| :--- | :--- | :--- | :--- |
| `BKPF` | Muhasebe Belgesi Başlığı | `MANDT`, `BUKRS`, `BELNR`, `GJAHR` | Belge tarihi, kayıt tarihi, kur ve referans |
| `ACDOCA` | **Universal Journal (Evrensel Yevmiye)** | `RCLNT`, `RLDNR`, `RBUKRS`, `GJAHR`, `BELNR`, `DOCLN` | **S/4HANA'nın kalbi:** FI, CO, AA, ML, CO-PA tek tabloda! |
| `BSEG` | Muhasebe Belgesi Kalemi (Cluster → Transparent) | `MANDT`, `BUKRS`, `BELNR`, `GJAHR`, `BUZEI` | Açık kalem yönetimi için hala mevcut, analitikte `ACDOCA` kullanılır |
| `SKA1` / `SKB1` | Ana Hesap (G/L) Hesap Planı / Şirket Kodu | `MANDT`, `KTOPL`, `SAKNR` (+ `BUKRS`) | Maliyet öğeleri de artık `SKA1/SKB1`'de tutulur |
| `CSKS` | Masraf Yeri (Cost Center) Ana Verisi | `MANDT`, `KOKRS`, `KOSTL`, `DATBI` | Geçerlilik tarihi (`DATBI`) bazlı ana veri |
| `CEPC` | Kâr Merkezi (Profit Center) Ana Verisi | `MANDT`, `PRCTR`, `DATBI`, `KOKRS` | Kâr merkezi hiyerarşi ve şirket ilişkisi |
| `ANLA` | Duran Varlık (Asset) Ana Verisi | `MANDT`, `BUKRS`, `ANLN1`, `ANLN2` | Değerleme hareketleri artık `ACDOCA`'da |

### C. MM (Malzeme Yönetimi ve Satınalma)

| Tablo | Açıklama | Primary Key Alanları | S/4HANA Notu |
| :--- | :--- | :--- | :--- |
| `EBAN` | Satınalma Talebi (Purchase Requisition) | `MANDT`, `BANFN`, `BNFPO` | Talep başlık ve kalemi tek tabloda |
| `EKKO` | Satınalma Belgesi (SAS / Sözleşme) Başlığı | `MANDT`, `EBELN` | Satıcı (`LIFNR`), Satınalma Org. (`EKORG`) |
| `EKPO` | Satınalma Belgesi Kalemi | `MANDT`, `EBELN`, `EBELP` | Malzeme, miktar, net fiyat, üretim yeri |
| `EKBE` | Satınalma Belgesi Tarihçesi (PO History) | `MANDT`, `EBELN`, `EBELP`, `ZEKKN`, `VGABE`, `GJAHR`, `BELNR`, `BUZEI` | Mal girişi (`VGABE='1'`) ve Fatura (`VGABE='2'`) takibi |
| `MATDOC` | **Malzeme Belgeleri (S/4HANA Tek Tablo)** | `MANDT`, `MBLNR`, `MJAHR`, `ZEILE` (+ teknik key) | `MKPF` + `MSEG` birleştirildi; tüm stok hareketleri burada |
| `RBKP` | Lojistik Fatura Belgesi Başlığı (`MIRO`) | `MANDT`, `BELNR`, `GJAHR` | Satıcı faturası başlık verisi |
| `RSEG` | Lojistik Fatura Belgesi Kalemi | `MANDT`, `BELNR`, `GJAHR`, `BUZEI` | `EBELN`/`EBELP` ile SAS kalemine bağlanır |

### D. SD (Satış ve Dağıtım)

| Tablo | Açıklama | Primary Key Alanları | S/4HANA Notu |
| :--- | :--- | :--- | :--- |
| `VBAK` | Satış Belgesi Başlığı | `MANDT`, `VBELN` | Durum alanları (`VBUK`) artık `VBAK` içine taşındı |
| `VBAP` | Satış Belgesi Kalemi | `MANDT`, `VBELN`, `POSNR` | Kalem durum alanları (`VBUP`) artık `VBAP` içinde |
| `VBEP` | Satış Belgesi Termin Satırları | `MANDT`, `VBELN`, `POSNR`, `ETENR` | Teyit edilen miktar ve teslimat tarihleri |
| `VBPA` | Satış Belgesi İş Ortakları (Partner) | `MANDT`, `VBELN`, `POSNR`, `PARVW` | Sipariş veren (`AG`), Malı teslim alan (`WE`), Fatura (`RE`) |
| `VBFA` | Satış Belgesi Akışı (Document Flow) | `MANDT`, `RUUID` (S/4HANA) | Sipariş → Teslimat → Fatura zinciri |
| `LIKP` / `LIPS` | Teslimat Başlığı / Kalemi | `MANDT`, `VBELN` (+ `POSNR`) | `LIPS-VGBEL/VGPOS` ile `VBAP`'a bağlanır |
| `VBRK` / `VBRP` | Faturalama Belgesi Başlığı / Kalemi | `MANDT`, `VBELN` (+ `POSNR`) | `VBRP-VGBEL/VGPOS` ile `LIPS`'e, `AUBEL/AUPOS` ile `VBAP`'a bağlanır |
| `PRCD_ELEMENTS` | Fiyatlandırma Koşulları (Pricing) | `CLIENT`, `KNUMV`, `KPOSN`, `STUNR`, `ZAEHK` | **[S/4HANA]** Klasik `KONV` tablosunun yerini aldı |

### E. PP (Üretim Planlama)

| Tablo | Açıklama | Primary Key Alanları | S/4HANA Notu |
| :--- | :--- | :--- | :--- |
| `MAST` | Malzeme → BOM Bağlantısı | `MANDT`, `MATNR`, `WERKS`, `STLAN`, `STLNR`, `STLAL` | Üretim yeri bazlı ürün ağacı eşlemesi |
| `STKO` / `STPO` | Ürün Ağacı (BOM) Başlık / Kalem | `MANDT`, `STLTY`, `STLNR` (+ `STLKN`, `STPOZ`) | Bileşen malzeme (`IDNRK`) ve miktarlar |
| `AFKO` / `AFPO` | Üretim Siparişi Başlık / Kalem | `MANDT`, `AUFNR` (+ `POSNR`) | `AUFK` genel sipariş başlığıyla 1:1 ilişkilidir |
| `RESB` | Malzeme Rezervasyonu / Bağımlı İhtiyaçlar | `MANDT`, `RSNUM`, `RSPOS`, `RSART` | Üretim siparişinin bileşen ihtiyaçları |

---

## 2. ECC (R/3) → S/4HANA Değişen ve Kaldırılan Tablolar

S/4HANA'nın **Simplification List (Basitleştirme Listesi)** kapsamında, veri tekrarını ve toplam/indeks tablolarını (aggregates & indices) ortadan kaldırmak için köklü değişiklikler yapılmıştır. Eski özel ABAP kodlarının bozulmaması için SAP birçok tablo adına **Compatibility View (Uyumluluk Görünümü)** sağlamıştır; ancak yeni geliştirmelerde mutlaka yeni tablolar veya **Released CDS Views** kullanılmalıdır.

| Modül | Klasik ECC (R/3) Tabloları | S/4HANA Karşılığı | Değişiklik Özeti |
| :---: | :--- | :--- | :--- |
| **FI/CO** | `FAGLFLEXT`, `FAGLFLEXA`, `GLT0`, `BSIS`, `BSAS`, `BSIK`, `BSAK`, `BSID`, `BSAD`, `COEP`, `COSP`, `COSS`, `ANLP`, `ANLC`, `MLIT` | **`ACDOCA`** (Universal Journal) | Tüm indeks ve toplam tabloları kalktı; uyumluluk görünümleri `ACDOCA`'dan canlı okur. |
| **FI/CO** | `BSEG` (Cluster Tablo - `RFBLG`) | `BSEG` (Transparent) + `ACDOCA` | `BSEG` artık şeffaf tablodur; raporlama için `ACDOCA` (veya `I_JournalEntryItem`) kullanılır. |
| **MM** | `MKPF`, `MSEG`, `MARDH`, `MARCH`, `MBEWH`, `MSLB`, `MSKA` | **`MATDOC`** | Malzeme belge başlık, kalem ve stok toplamları tek tabloda birleştirildi. |
| **MM / SD** | `KONV` (Cluster Tablo) | **`PRCD_ELEMENTS`** | Fiyatlandırma verileri şeffaf ve genişletilmiş `PRCD_ELEMENTS` tablosuna taşındı. |
| **SD** | `VBUK`, `VBUP` (Belge Durum Tabloları) | `VBAK`, `VBAP`, `LIKP`, `LIPS`, `VBRK` | Durum alanları doğrudan ilgili belge tablolarına gömüldü. |
| **Ana Veri** | `KNA1`/`LFA1` (Bağımsız) | **`BUT000`** + CVI (`CVI_CUST_LINK`, `CVI_VEND_LINK`) | Business Partner zorunlu hale geldi. |
| **FI/CO** | `CSKA`, `CSKB` (Maliyet Öğesi) | `SKA1`, `SKB1` | Maliyet öğeleri (Cost Elements) G/L hesaplarıyla birleştirildi. |
| **SD Kredi** | `KNKK`, `KNKA` | `UKMBP_CMS`, `UKMBP_CMS_SGM` | Klasik SD kredi yönetimi yerine FSCM Credit Management geldi. |

---

## 3. Uçtan Uca Veri Modeli İlişkileri (Mermaid ER Diyagramları)

### A. Order-to-Cash (O2C) — Satıştan Tahsilata Tablo İlişkileri

```mermaid
erDiagram
    BUT000 ||--o| CVI_CUST_LINK : "PARTNER_GUID"
    CVI_CUST_LINK ||--|| KNA1 : "KUNNR"
    KNA1 ||--o{ VBAK : "KUNNR (Siparis Veren)"
    VBAK ||--|{ VBAP : "VBELN"
    VBAK ||--o{ PRCD_ELEMENTS : "KNUMV"
    MARA ||--o{ VBAP : "MATNR"
    VBAP ||--o{ LIPS : "VGBEL / VGPOS"
    LIKP ||--|{ LIPS : "VBELN"
    LIPS ||--o{ VBRP : "VGBEL / VGPOS"
    VBRK ||--|{ VBRP : "VBELN"
    VBRK ||--o| BKPF : "AWKEY = VBELN"
    BKPF ||--|{ ACDOCA : "BUKRS, BELNR, GJAHR"
```

### B. Procure-to-Pay (P2P) — Satınalmadan Ödemeye Tablo İlişkileri

```mermaid
erDiagram
    BUT000 ||--o| CVI_VEND_LINK : "PARTNER_GUID"
    CVI_VEND_LINK ||--|| LFA1 : "LIFNR"
    EBAN ||--o{ EKPO : "BANFN / BNFPO"
    LFA1 ||--o{ EKKO : "LIFNR (Satici)"
    EKKO ||--|{ EKPO : "EBELN"
    MARA ||--o{ EKPO : "MATNR"
    EKPO ||--o{ EKBE : "EBELN, EBELP"
    EKPO ||--o{ MATDOC : "EBELN, EBELP (Mal Girisi)"
    EKPO ||--o{ RSEG : "EBELN, EBELP (Fatura)"
    RBKP ||--|{ RSEG : "BELNR, GJAHR"
    MATDOC ||--o| BKPF : "AWKEY = MBLNR+MJAHR"
    RBKP ||--o| BKPF : "AWKEY = BELNR+GJAHR"
    BKPF ||--|{ ACDOCA : "BUKRS, BELNR, GJAHR"
```

---

## 4. ABAP Cloud & Clean Core Notu: Tablo Yerine Released CDS Views

S/4HANA Cloud ve Clean Core yaklaşımında doğrudan `MARA`, `VBAK`, `ACDOCA` gibi standart tablolara `SELECT` atmak yerine **SAP'nin C1 Release (Use System-Internally) onaylı VDM Interface CDS View'larını** kullanmak zorunludur:

| Standart Tablo | Clean Core / Released CDS View |
| :--- | :--- |
| `MARA` / `MAKT` | `I_Product`, `I_ProductText` |
| `BUT000` | `I_BusinessPartner` |
| `KNA1` / `LFA1` | `I_Customer`, `I_Supplier` |
| `VBAK` / `VBAP` | `I_SalesOrder`, `I_SalesOrderItem` |
| `EKKO` / `EKPO` | `I_PurchaseOrderAPI01`, `I_PurchaseOrderItemAPI01` |
| `ACDOCA` | `I_JournalEntryItem` |
| `MATDOC` | `I_MaterialDocumentItem_2` |

---

## Navigasyon

- ⬅️ **Önceki Rehber:** [01 - T-Code ve Fiori App Sözlüğü](./01-tcode-ve-fiori-app-sozlugu.md)
- ➡️ **Sonraki Rehber:** [03 - Teknik Mülakat Soruları ve Cevapları](./03-mulakat-sorulari-ve-cevaplari.md)
