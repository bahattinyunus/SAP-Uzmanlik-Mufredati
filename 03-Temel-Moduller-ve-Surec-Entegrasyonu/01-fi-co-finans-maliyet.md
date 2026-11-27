# 01 — FI / CO: Finansal Muhasebe ve Maliyet Kontrolü

SAP sisteminde tüm lojistik süreçlerin (satınalma, üretim, satış) nihai durağı **Finans (FI - Financial Accounting)** ve **Maliyet Kontrolü (CO - Controlling)** modülleridir. FI, şirketin dış paydaşlara (devlet, vergi dairesi, yatırımcılar, bankalar) yönelik yasal finansal raporlamasını (Bilanço, Gelir Tablosu) yürütürken; CO, şirket içi yönetime yönelik maliyet analizi, bütçe kontrolü ve kârlılık raporlamasını sağlar.

---

## 1. FI (Financial Accounting) Alt Modülleri

FI modülü, şirketin tüm mali hareketlerini yasal standartlara (IFRS, US GAAP, VUK/TFRS) uygun şekilde kayıt altına alır.

| Alt Modül | Açılımı | Sorumluluk Alanı | Yardımcı Defter → Ana Defter Bağlantısı |
| :--- | :--- | :--- | :--- |
| **FI-GL** | General Ledger (Defter-i Kebir) | Tüm muhasebe hesaplarının toplandığı ana defter; Bilanço ve Kâr/Zarar tablolarının kaynağı | Doğrudan ana defterdir (`ACDOCA`) |
| **FI-AP** | Accounts Payable (Satıcılar) | Tedarikçi faturaları, ödemeler, avanslar, kredi notları (`F110` otomatik ödeme) | Reconciliation Account (Mutabakat Hesabı - örn. `320` Satıcılar) |
| **FI-AR** | Accounts Receivable (Müşteriler) | Müşteri faturaları, tahsilatlar, kredi yönetimi, ihtar (Dunning) süreçleri | Reconciliation Account (Mutabakat Hesabı - örn. `120` Alıcılar) |
| **FI-AA** | Asset Accounting (Duran Varlıklar) | Makine, bina, araç gibi demirbaşların aktifleştirilmesi, amortisman (`AFAB`) ve hurdaya çıkarılması | Asset Reconciliation Accounts (`253`, `254`, `255` vb.) |
| **FI-BL** | Bank Accounting (Banka Muhasebesi) | Banka ana verileri, Elektronik Hesap Özeti (EBS - `FF_5`), nakit akışı ve çek/senet yönetimi | Banka Ana ve Ara (Clearing) Hesapları (`102`) |

> **Mühendislik Notu — Mutabakat Hesabı (Reconciliation Account):** SAP'de bir satıcıya veya müşteriye doğrudan yevmiye kaydı atıldığında (Sub-ledger), sistem arka planda o iş ortağının ana verisinde tanımlı Mutabakat Hesabını (G/L Account) **eşzamanlı ve otomatik** günceller. Bu sayede yardımcı defter ile büyük defter arasında tutarsızlık (out-of-balance) oluşması mimari olarak engellenir.

---

## 2. CO (Controlling) Alt Modülleri

CO modülü, "Bu maliyet neden oluştu, hangi departman harcadı ve hangi ürün ne kadar kâr getirdi?" sorularını yanıtlar.

| Alt Modül | Açılımı | İşlev ve Kullanım Senaryosu |
| :--- | :--- | :--- |
| **CO-OM-CEL** | Cost Element Accounting | Maliyet kalemleri. S/4HANA'da ayrı bir CO nesnesi olmaktan çıkıp **G/L Account** ile birleşmiştir (Primary/Secondary Cost Element). |
| **CO-OM-CCA** | Cost Center Accounting (Masraf Yerleri) | Maliyetlerin oluştuğu organizasyonel birimler (örn. `CC_IT`, `CC_HR`, `CC_URETIM_1`). Bütçe/fiili karşılaştırması yapılır. |
| **CO-OM-OPA** | Internal Orders (İç Siparişler) | Geçici projeler, fuarlar, bakım kampanyaları veya AR-GE giderlerini izlemek için kullanılan maliyet toplayıcıları. Dönem sonunda masraf yerine veya duran varlığa hesaplaşır (`KO88`). |
| **CO-PC** | Product Cost Controlling (Ürün Maliyetleme) | Üretilen mamullerin standart maliyet hesabı (`CK11N`/`CK40N`), üretim sırasındaki WIP (Yarı Mamul) ve sapma (Variance) analizi. |
| **EC-PCA** | Profit Center Accounting (Kâr Merkezleri) | Kendi gelir ve giderine sahip iç iş birimleri bazında (örn. Beyaz Eşya Bölümü, Elektronik Bölümü) dahili bilanço ve gelir tablosu üretir. |
| **CO-PA** | Profitability Analysis / **Margin Analysis** | Müşteri, ürün grubu, bölge, dağıtım kanalı gibi boyutlara göre kârlılık analizi. S/4HANA'da **Account-Based CO-PA (Margin Analysis)** varsayılan ve önerilen yaklaşımdır. |

---

## 3. Universal Journal (`ACDOCA`) Devrimi

Klasik SAP ECC mimarisinde FI, CO, FI-AA, Material Ledger (ML) ve CO-PA verileri birbirinden ayrı tablolarda tutulurdu (`BSEG`, `FAGLFLEXA`, `COEP`, `ANEP`, `MLIT`, `CE1XXXX`). Bu yapı:
- Veri tekrarlarına (redundancy),
- Dönem sonlarında saatler süren **FI–CO mutabakat (reconciliation)** işlerine,
- Toplam tablolarının (`GLT0`, `FAGLFLEXT`, `COSP`, `COSS`) kilitlenmesine (locking) yol açardı.

SAP S/4HANA ile birlikte tüm bu bileşenler **Universal Journal (`ACDOCA`)** adı verilen tek bir sütun bazlı (columnar) tabloda birleştirilmiştir.

```mermaid
flowchart LR
    subgraph ECC["SAP ECC (Parçalı Veri Modeli)"]
        direction TB
        E1["FI-GL: FAGLFLEXA / BSEG"]
        E2["CO: COEP / COSP / COSS"]
        E3["FI-AA: ANEP / ANLC"]
        E4["Material Ledger: MLIT"]
        E5["CO-PA: CE1XXXX"]
    end

    subgraph S4["SAP S/4HANA (Single Source of Truth)"]
        direction TB
        BKPF["BKPF<br/>(Belge Başlık Bilgisi)"]
        ACDOCA[("ACDOCA<br/>Universal Journal<br/>FI + CO + AA + ML + CO-PA<br/>Tek Satırda, Gerçek Zamanlı")]
        BKPF -->|"1 : N"| ACDOCA
    end

    E1 & E2 & E3 & E4 & E5 ==>|"S/4HANA Simplification"| ACDOCA
```

### `ACDOCA`'nın Temel Teknik Özellikleri
- **Primary Key:** `RCLNT` (Client), `RLDNR` (Ledger - örn. `0L` Leading Ledger), `RBUKRS` (Company Code), `GJAHR` (Fiscal Year), `BELNR` (Document Number), `DOCLN` (6 haneli satır numarası — `BSEG`'deki 999 satır sınırı kalkmıştır, 999.999 satıra kadar destekler).
- **Mutabakat İhtiyacı Yoktur (Reconciliation by Design):** FI ve CO aynı satırı paylaştığı için aralarında fark oluşamaz.
- **Paralel Muhasebe (Parallel Ledgers):** `0L` (IFRS) ve `2L` (Yerel VUK/TFRS) gibi farklı muhasebe standartları aynı tabloda `RLDNR` alanı ile ayrıştırılarak paralel tutulur.
- **Gerçek Zamanlı Raporlama:** Toplam tabloları kaldırılmıştır; HANA'nın in-memory columnar motoru agregasyonları (`SUM`, `GROUP BY`) doğrudan `ACDOCA` üzerinden anlık hesaplar.

---

## 4. Temel FI Yapı Taşları

### 4.1. Chart of Accounts (Hesap Planı — CoA)
Bir şirkette kullanılan tüm Defter-i Kebir (G/L) hesaplarının sistematik listesidir. SAP'de 3 katmanlıdır:
1. **Operating CoA:** Günlük operasyonel kayıtların atıldığı zorunlu hesap planı (Company Code ve Controlling Area'ya atanır).
2. **Group CoA:** Konsolidasyon için holding düzeyinde ortak raporlama hesap planı.
3. **Country-Specific CoA:** Yerel mevzuata (örn. Türkiye Tek Düzen Hesap Planı - TDHP) uygun alternatif hesap numaraları.

### 4.2. Document Types (Belge Türleri)
Bir muhasebe belgesinin başlık (`BKPF-BLART`) seviyesinde türünü, numara aralığını (Number Range) ve hangi hesap türlerine kayıt atabileceğini belirler:

| Document Type | Açıklama | Tipik Kaynak Süreç |
| :---: | :--- | :--- |
| **SA** | G/L Account Document | Manuel mahsup / Defter-i Kebir kaydı (`FB50`) |
| **KR** | Vendor Invoice | Manuel satıcı faturası (`FB60`) |
| **RE** | Invoice – Gross | MM Lojistik Fatura Doğrulama (`MIRO`) |
| **KZ** | Vendor Payment | Satıcıya yapılan ödeme (`F-53`, `F110`) |
| **DR** | Customer Invoice | Manuel müşteri faturası (`FB70`) |
| **RV** | Billing Doc. Transfer | SD Faturalama entegrasyonu (`VF01`) |
| **DZ** | Customer Payment | Müşteriden gelen tahsilat (`F-28`) |
| **WE** | Goods Receipt | MM Mal Girişi (`MIGO` 101) |
| **WA** | Goods Issue | MM/SD/PP Mal Çıkışı (`MIGO` 201/261, PGI 601) |
| **AA** | Asset Posting | Duran varlık hareketi ve amortisman |

### 4.3. Posting Keys (Kayıt Anahtarları)
Belge kalemi (`BSCHL`) seviyesinde kaydın **Borç (Debit)** mu **Alacak (Credit)** mı olduğunu, hangi **Hesap Türüne (Account Type)** atılacağını (`S`: G/L, `K`: Vendor, `D`: Customer, `A`: Asset, `M`: Material) ve giriş ekranındaki zorunlu/isteğe bağlı alanları (Field Status) belirler:

| Posting Key | Borç / Alacak | Hesap Türü | Kullanım |
| :---: | :---: | :---: | :--- |
| **40** | Borç (Debit) | G/L (`S`) | Gider veya aktif hesap borçlandırma |
| **50** | Alacak (Credit) | G/L (`S`) | Gelir veya aktif hesap alacaklandırma |
| **21** / **25** | Borç (Debit) | Vendor (`K`) | Satıcı iade / Satıcıya ödeme |
| **31** | Alacak (Credit) | Vendor (`K`) | Satıcı faturası (Borçlanma) |
| **01** | Borç (Debit) | Customer (`D`) | Müşteri faturası (Alacaklanma) |
| **11** / **15** | Alacak (Credit) | Customer (`D`) | Müşteri iade / Müşteriden tahsilat |
| **89** / **99** | Borç / Alacak | Material (`M`) | Stok giriş / çıkış (otomatik) |

---

## 5. Kritik SAP Tabloları (FI / CO)

| Tablo | Açıklama | Önemli Anahtar / Veri Alanları |
| :--- | :--- | :--- |
| **`BKPF`** | Accounting Document Header | `BUKRS`, `BELNR`, `GJAHR`, `BLART` (Doc Type), `BLDAT` (Belge Tarihi), `BUDAT` (Kayıt Tarihi), `WAERS` (Para Birimi) |
| **`ACDOCA`** | Universal Journal Entry Line Items | `RLDNR`, `RBUKRS`, `GJAHR`, `BELNR`, `DOCLN`, `RACCT` (G/L), `RCNTR` (Cost Center), `PRCTR` (Profit Center), `HSL` (Şirket Para Birimi Tutarı), `DRCRK` (S/H) |
| **`BSEG`** | Accounting Document Segment (Open Item Yönetimi için hâlâ mevcut) | `BUKRS`, `BELNR`, `GJAHR`, `BUZEI`, `BSCHL` (Posting Key), `KOART`, `AUGBL` (Denkleştirme Belgesi) |
| **`SKA1`** | G/L Account Master (Chart of Accounts Level) | `KTOPL` (CoA), `SAKNR` (G/L Hesap No), `GLACCOUNT_TYPE` (`X`, `N`, `P`, `S`, `C`) |
| **`SKB1`** | G/L Account Master (Company Code Level) | `BUKRS`, `SAKNR`, `WAERS`, `MITKZ` (Reconciliation Type), `FSTAG` (Field Status Group) |
| **`BUT000`** | Business Partner: General Data (S/4HANA Ana Tablo) | `PARTNER` (BP No), `TYPE`, `NAME_ORG1`, `BU_GROUP` |
| **`LFA1`** | Supplier Master (General Section - CVI ile BP'den senkronize) | `LIFNR` (Satıcı No), `NAME1`, `LAND1`, `STCD2` (Vergi No) |
| **`KNA1`** | Customer Master (General Section - CVI ile BP'den senkronize) | `KUNNR` (Müşteri No), `NAME1`, `LAND1`, `KTOKD` |
| **`CSKS`** | Cost Center Master Data | `KOKRS` (Controlling Area), `KOSTL` (Cost Center), `DATBI`, `PRCTR` |
| **`CEPC`** | Profit Center Master Data | `PRCTR`, `DATBI`, `KOKRS`, `SEGMENT` |

---

## 6. Sık Kullanılan T-Code ve Fiori Uygulamaları

| T-Code | İşlev | S/4HANA Fiori Uygulaması |
| :--- | :--- | :--- |
| **`FB50`** | G/L Hesaplar Arası Muhasebe Kaydı Girişi | *Post General Journal Entries* (`F0718`) |
| **`FB60`** | Satıcı Faturası Girişi (PO'suz / FI Faturası) | *Create Incoming Invoices* (`FB60`) |
| **`FB70`** | Müşteri Faturası Girişi (SD'siz / FI Faturası) | *Create Outgoing Invoices* (`FB70`) |
| **`FB03`** | Muhasebe Belgesi Görüntüleme | *Manage Journal Entries* (`F0717A`) |
| **`FBL3N`** / **`FAGLL03H`** | G/L Hesap Kalemleri Raporu (HANA optimize: `FAGLL03H`) | *Display Line Items in General Ledger* (`F2217`) |
| **`FBL1N`** / **`FBL5N`** | Satıcı / Müşteri Açık ve Kapalı Kalem Raporu | *Manage Supplier/Customer Line Items* (`F0712` / `F0711`) |
| **`FS10N`** / **`FAGLB03`** | G/L Hesap Bakiyeleri (Aylık Borç/Alacak Özeti) | *Display G/L Account Balances* (`F0707A`) |
| **`FS00`** | G/L Hesap Ana Verisi Bakımı (CoA + Company Code) | *Manage G/L Account Master Data* (`F0731A`) |
| **`KS01` / `KSB1`** | Masraf Yeri Oluşturma / Masraf Yeri Fiili Kalem Raporu | *Manage Cost Centers* (`F1443A`) |
| **`F110`** | Otomatik Ödeme Programı (Automatic Payment Run) | *Manage Automatic Payments* (`F0770`) |

---

## 🧭 Navigasyon

| ⬅️ Önceki | 🏠 Modül Ana Sayfası | Sonraki ➡️ |
| :--- | :---: | ---: |
| [Modül 03 Özeti](./README.md) | [03 - Temel Modüller](./README.md) | [02 - MM Malzeme Yönetimi](./02-mm-malzeme-yonetimi.md) |
