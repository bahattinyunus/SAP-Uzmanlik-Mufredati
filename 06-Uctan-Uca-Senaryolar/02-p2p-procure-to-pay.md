# 02 — P2P (Procure to Pay / Tedarikten Ödemeye) Uçtan Uca Süreç

**Procure to Pay (P2P)**, işletme içindeki bir malzeme veya hizmet ihtiyacının tespit edilmesinden başlayıp; satınalma siparişi, mal kabulü, 3'lü fatura eşleştirme (3-Way Match) ve tedarikçiye ödemenin yapılmasına kadar uzanan uçtan uca tedarik ve borçlar muhasebesi döngüsüdür.

Bu belgede, **Anadolu Endüstri A.Ş.** (Şirket Kodu: `1000`) tarafından **Ege Metal A.Ş.** (Tedarikçi: `V-200410`) firmasından satın alınan **100 Adet Çelik Gövde (`MAT-BODY-01`)** üzerinden gerçek bir S/4HANA P2P akışını inceleyeceğiz.

- **Sipariş Birim Fiyatı:** 500 TRY → **Toplam Net Tutar:** 50.000 TRY
- **KDV Oranı (%20):** 10.000 TRY → **Toplam Fatura Tutarı:** 60.000 TRY
- **Fiyat Kontrolü (Material Master `MBEW`):** `V` (Moving Average Price / Hareketli Ortalama Fiyat)

---

## 🔄 Uçtan Uca P2P Sequence Diyagramı

```mermaid
sequenceDiagram
    autonumber
    actor TalepEden as Talep Eden / MRP
    participant MM_PUR as Satınalma (MM-PUR)
    actor Tedarikci as Tedarikçi (V-200410)
    participant MM_IM as Depo & Mal Kabul (MM-IM)
    participant FI as Finans (FI-AP / ACDOCA)

    TalepEden->>MM_PUR: Satınalma Talebi / PR (ME51N) -> EBAN
    MM_PUR->>MM_PUR: Onay Akışı & Satınalma Siparişi / PO (ME21N) -> EKKO/EKPO
    MM_PUR->>Tedarikci: PO Gönderimi (PDF / EDI / Ariba Network)
    Tedarikci->>MM_IM: Malzeme Sevkiyatı & İrsaliye
    MM_IM->>MM_IM: Mal Girişi / GR (MIGO 101) -> MATDOC
    MM_IM->>FI: Otomatik Stok Kaydı (Stok Dr / GR-IR Cr - 50.000 TRY)
    Tedarikci->>MM_PUR: e-Fatura Gönderimi (60.000 TRY)
    MM_PUR->>FI: Fatura Kontrolü / 3-Way Match (MIRO) -> RBKP/RSEG
    Note over MM_PUR,FI: PO vs GR vs Fatura Kontrolü
    FI->>FI: Tedarikçi Borç Kaydı (GR-IR Dr + KDV Dr / Tedarikçi Cr)
    FI->>Tedarikci: Otomatik Ödeme (F110 / F-53) -> Tedarikçi Dr / Banka Cr
```

---

## 📋 Adım Adım Süreç, Tablolar, T-Code & Fiori Eşleşmesi

### Adım 1: Satınalma Talebi (Purchase Requisition — PR)
İhtiyaç, bir departman kullanıcısı tarafından manuel olarak veya MRP (`MD01N`) tarafından otomatik olarak oluşturulur.
- **T-Code:** `ME51N` (Create), `ME52N` (Change), `ME54N` (Release / Onay)
- **Fiori App:** `Manage Purchase Requisitions - Professional` (**F2229**), `My Inbox` (**F0862** - Onay)
- **Etkilenen Tablolar:** `EBAN` (Satınalma Talebi Kalemleri), `EBKN` (Hesap Tayini - Masraf Yeri / İç Sipariş varsa).
- **Muhasebe Etkisi:** Yok (Eğer Masraf Yeri/Proje bütçe kontrolü açıksa *Commitment / Taahhüt* kaydı oluşur).

---

### Adım 2: Satınalma Siparişi (Purchase Order — PO)
Satınalma uzmanı onaylanmış PR'ı tedarikçi, fiyat, teslimat tarihi ve ödeme vadesi (ör. 30 gün) belirleyerek yasal bağlayıcılığı olan PO'ya dönüştürür.
- **T-Code:** `ME21N` (Create), `ME29N` (Release / Onay), `ME23N` (Display)
- **Fiori App:** `Manage Purchase Orders` (**F0842A**)
- **Etkilenen Tablolar:**
  - `EKKO`: PO Başlığı (`EBELN`, `LIFNR`, `EKORG`, `ZTERM`)
  - `EKPO`: PO Kalemleri (`MATNR`, `MENGE`, `NETPR`, `WERKS`, `KNTTP`)
  - `EKET`: Termin Satırları
  - `PRCD_ELEMENTS`: Fiyatlandırma ve navlun/iskonto koşulları
- **Muhasebe Etkisi:** Yok (Finansal yevmiye kaydı oluşmaz).

---

### Adım 3: Mal Girişi (Goods Receipt — GR)
Tedarikçi ürünleri depoya teslim ettiğinde, depo görevlisi PO numarasına referans vererek fiziksel mal kabulünü yapar.
- **T-Code:** `MIGO` (A01 Goods Receipt — R01 Purchase Order)
- **Fiori App:** `Post Goods Receipt for Purchasing Document` (**F0843**)
- **Hareket Türü (Movement Type):** `101` (Satınalma Siparişinden Serbest Stoğa Giriş)
- **Etkilenen Tablolar:**
  - `MATDOC`: Malzeme belgesi oluşturulur, depo stoğu +100 artar.
  - `EKBE`: PO Geçmişi (Purchase Order History — Mal girişi satırı eklenir).
  - `ACDOCA`: Universal Journal (Otomatik FI muhasebe kaydı, Belge Türü `WE`).
- **Otomatik Muhasebe Kaydı (OBYC: `BSX` ve `WRX`):**

| Hesap Kodu | Hesap Adı (TR / EN) | Borç (Dr) | Alacak (Cr) | Açıklama |
| :--- | :--- | :---: | :---: | :--- |
| `15000000` | İlk Madde ve Malzeme Stoğu (Raw Material Inventory) | **50.000 TRY** | — | Stok değeri PO fiyatı üzerinden artar |
| `32900100` | Mal Girişi / Fatura Girişi Ara Hesabı (GR/IR Clearing) | — | **50.000 TRY** | Faturası henüz gelmemiş geçici yükümlülük |

> [!IMPORTANT]
> **GR/IR Hesabı Neden Var?** Mal depoya girdiğinde şirket bir varlık (Stok) kazanmıştır ve buna karşılık bir borcu doğmuştur; ancak tedarikçi faturası henüz gelmediği için doğrudan `320 Tedarikçiler` cari hesabına yazılamaz. GR/IR ara hesabı, mal kabulü ile fatura girişi arasındaki zaman farkını köprüler ve fatura geldiğinde sıfırlanır.

---

### Adım 4: Lojistik Fatura Kontrolü (Invoice Verification — 3-Way Match)
Tedarikçiden fatura geldiğinde muhasebe/satınalma ekibi **MIRO** ile faturayı PO ve GR ile karşılaştırarak (**3-Way Match**) sisteme girer.
- **T-Code:** `MIRO` (Enter Incoming Invoice), `MIR7` (Park Invoice), `MRBR` (Blokeli Faturaları Serbest Bırak)
- **Fiori App:** `Create Supplier Invoice` (**F0859**), `Manage Supplier Invoices` (**F0859A**)
- **3-Way Match Kontrolü:**
  1. **PO (Sipariş):** 100 Adet × 500 TRY = 50.000 TRY
  2. **GR (Mal Girişi):** Depoya fiilen 100 Adet girdi.
  3. **Invoice (Fatura):** Tedarikçi 100 Adet × 500 TRY + 10.000 KDV = 60.000 TRY fatura kesti. → **Tam Eşleşme!**
- **Etkilenen Tablolar:**
  - `RBKP`: Lojistik Fatura Başlığı (`BELNR`, `GJAHR`, `RMWWR`, `LIFNR`)
  - `RSEG`: Lojistik Fatura Kalemleri (`EBELN`, `EBELP`, `WRBTR`, `MENGE`)
  - `EKBE`: PO Geçmişine fatura satırı eklenir.
  - `ACDOCA`: Tedarikçi Faturası FI Belgesi (Belge Türü `RE`).
- **Otomatik Muhasebe Kaydı:**

| Hesap Kodu | Hesap Adı (TR / EN) | Borç (Dr) | Alacak (Cr) | Açıklama |
| :--- | :--- | :---: | :---: | :--- |
| `32900100` | GR/IR Ara Hesabı (GR/IR Clearing) | **50.000 TRY** | — | Adım 3'teki GR/IR alacağı borçlanarak sıfırlanır |
| `19100020` | İndirilecek KDV %20 (Input VAT) | **10.000 TRY** | — | Vergi dairesinden mahsup edilecek KDV |
| `32000000` | Satıcılar / Tedarikçi Cari (`V-200410`) | — | **60.000 TRY** | Tedarikçi açık kalemi (ödenebilir borç) oluşur |

---

### Adım 5: Giden Ödeme (Outgoing Payment)
Faturanın vadesi geldiğinde tedarikçiye ödeme yapılır ve cari borç denkleştirilir.
- **T-Code:** `F110` (Automatic Payment Program — Toplu Ödeme), `F-53` (Post Outgoing Payments — Manuel Ödeme)
- **Fiori App:** `Manage Automatic Payments` (**F0770**), `Post Outgoing Payments` (**F1612**)
- **Etkilenen Tablolar:**
  - `REGUH` / `REGUP`: `F110` ödeme programı öneri ve yürütme tabloları.
  - `ACDOCA`: Ödeme belgesi (Belge Türü `ZP` veya `KZ`), faturanın `AUGBL` (Clearing Document) alanı güncellenir.
- **Muhasebe Kaydı:**

| Hesap Kodu | Hesap Adı (TR / EN) | Borç (Dr) | Alacak (Cr) | Açıklama |
| :--- | :--- | :---: | :---: | :--- |
| `32000000` | Satıcılar / Tedarikçi Cari (`V-200410`) | **60.000 TRY** | — | Tedarikçi açık faturası kapatılır |
| `10200200` | Bankalar — Giden Ödeme Ara Hesabı (Bank) | — | **60.000 TRY** | Bankadan nakit çıkışı (EBS ile ana banka hesabına kapanır) |

---

## 📊 P2P Uçtan Uca Veri Akışı Özet Tablosu

| Adım | Süreç | T-Code | Fiori App ID | Ana Tablolar | Finansal Etki (ACDOCA) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Satınalma Talebi | `ME51N` | `F2229` | `EBAN`, `EBKN` | Yok |
| 2 | Satınalma Siparişi | `ME21N` | `F0842A` | `EKKO`, `EKPO`, `EKET` | Yok |
| 3 | Mal Girişi (101) | `MIGO` | `F0843` | `MATDOC`, `EKBE`, `ACDOCA` | **Dr** Stok / **Cr** GR-IR |
| 4 | Fatura Kontrolü | `MIRO` | `F0859` | `RBKP`, `RSEG`, `EKBE`, `ACDOCA` | **Dr** GR-IR + KDV / **Cr** Satıcı |
| 5 | Ödeme | `F110` / `F-53` | `F0770` | `REGUH`, `REGUP`, `ACDOCA` | **Dr** Satıcı / **Cr** Banka |

---

## ⚠️ 3-Way Match Fiyat ve Miktar Farkı Senaryosu

Gerçek hayatta tedarikçi faturası her zaman PO ve GR ile birebir örtüşmez. SAP, **Tolerans Anahtarları (`OMR6` — `PP` Fiyat Farkı, `DQ` Miktar Farkı)** ile sapmaları denetler.

### Senaryo A: Fiyat Farkı (Price Variance)
- **PO & GR:** 100 Adet × 500 TRY = 50.000 TRY
- **Gelen Fatura:** 100 Adet × 550 TRY = **55.000 TRY** (+11.000 KDV = 66.000 TRY). **+5.000 TRY fiyat farkı!**
- **Sistem Davranışı:**
  1. Fark tolerans limitini (`PP`) aşıyorsa fatura **ödeme blokeli (`R` — Payment Block)** kaydedilir (`F110` ödemez; satınalma onayıyla `MRBR` üzerinden açılır).
  2. **Muhasebe Kaydı Malzemenin Fiyat Kontrolüne Göre Değişir:**
     - **Fiyat Kontrolü `V` (Hareketli Ortalama Fiyat) ve depoda 100 adet hâlâ duruyorsa:** 5.000 TRY fark doğrudan **Stok Hesabına (`15000000`)** borç yazılır, malzemenin yeni ortalama birim fiyatı 550 TRY olur. (Eğer stokun yarısı üretime çekildiyse, yarısı stoka, yarısı `PRD` Fiyat Farkı gider hesabına yazılır!)
     - **Fiyat Kontrolü `S` (Standart Fiyat) ise:** Stok değeri değişmez; 5.000 TRY farkın tamamı **Fiyat Farkı Hesabına (`OBYC - PRD`)** yazılır:

| Hesap Kodu | Hesap Adı | Borç (Dr) | Alacak (Cr) |
| :--- | :--- | :---: | :---: |
| `32900100` | GR/IR Ara Hesabı | **50.000 TRY** | — |
| `62100900` | Satınalma Fiyat Farkları (`PRD` — `S` fiyatlıysa) | **5.000 TRY** | — |
| `19100020` | İndirilecek KDV (%20) | **11.000 TRY** | — |
| `32000000` | Satıcılar (`V-200410`) | — | **66.000 TRY** |

### Senaryo B: Miktar Farkı (Quantity Variance)
- **PO:** 100 Adet | **GR:** 80 Adet (Eksik teslimat) | **Fatura:** 100 Adet geldi.
- **Sistem Davranışı:**
  - `MIRO` ekranında sistem varsayılan olarak sadece mal girişi yapılmış **80 adedi** önerir.
  - Kullanıcı 100 adet girerse tolerans (`DQ`) aşılır ve fatura **Miktar Blokeli** kaydedilir. GR/IR hesabında 20 adetlik (10.000 TRY) borç bakiyesi açık kalır.
  - **Çözüm:** Tedarikçiden kalan 20 adet teslim alınıp `MIGO` 101 yapıldığında GR/IR kapanır; ya da tedarikçiden 20 adetlik **İade/Fiyat Farkı Faturası (Credit Memo)** talep edilir.

---

## 🔗 Navigasyon
- ⬅️ [01 — O2C (Order to Cash / Siparişten Tahsilata)](./01-o2c-order-to-cash.md)
- ➡️ [03 — R2R (Record to Report) ve P2M (Plan to Manufacture)](./03-r2r-ve-p2m-senaryolari.md)
