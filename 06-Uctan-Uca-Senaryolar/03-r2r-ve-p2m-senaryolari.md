# 03 — R2R (Record to Report) ve P2M (Plan to Manufacture) Senaryoları

Bu bölümde, kurumsal şirketlerin finansal kapanış omurgasını oluşturan **R2R (Kayıttan Raporlamaya)** sürecini ve üretim işletmelerinin kalbi olan **P2M (Planlamadan Üretime — MTS & MTO)** uçtan uca akışını inceliyoruz.

---

# BÖLÜM 1: R2R (Record to Report / Kayıttan Raporlamaya)

**R2R**, O2C, P2P ve P2M gibi operasyonel süreçlerden gelen milyonlarca finansal kaydın **Universal Journal (`ACDOCA`)** altında toplanması, dönem sonu (Ay/Yıl Sonu) düzeltme ve değerleme işlemlerinin çalıştırılması ve yasal/yönetsel mali tabloların (Bilanço, Gelir Tablosu, Nakit Akış) üretilmesi sürecidir.

## 🔄 R2R Dönem Sonu Kapanış Akışı

```mermaid
sequenceDiagram
    autonumber
    participant Lojistik as Lojistik (MM/SD/PP)
    participant FI_SUB as Alt Defterler (AR/AP/AA)
    participant CO as Kontroling (CO)
    participant GL as Büyük Defter (FI-GL / ACDOCA)
    actor CFO as Finans Yönetimi / Denetim

    Lojistik->>Lojistik: Malzeme Dönemi Kapatma (MMPV) & Açık Teslimat/Üretim Kontrolü
    FI_SUB->>GL: Duran Varlık Amortismanı (AFAB)
    FI_SUB->>GL: Yabancı Para Kur Değerlemesi (FAGL_FCV)
    FI_SUB->>GL: GR/IR Yeniden Sınıflandırma (F.19) & Tahakkuklar (FBS1)
    CO->>GL: Masraf Yeri Dağıtımları & Üretim Mahsuplaştırma (KO88)
    GL->>GL: Muhasebe Dönemi Kapatma (OB52)
    GL->>CFO: Bilanço & Gelir Tablosu (F.01 / F0708) & Konsolidasyon
```

## 📋 Dönem Sonu Kapanış (Month-End Closing) Kritik Adımları

| Sıra | İşlem Adı | T-Code | Fiori App ID | Ana Tablolar | İş Amacı |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 1 | **Malzeme Dönemi Aç/Kapa** | `MMPV` | `F1595` | `MARV` | Yeni ay stok hareketlerini açar, önceki dönemi kilitler. |
| 2 | **Amortisman Çalıştırma** | `AFAB` | `F1914` | `FAAT_DOC_IT`, `ACDOCA` | Duran varlıkların aylık yıpranma payını giderleştirir. |
| 3 | **Yabancı Para Kur Değerlemesi** | `FAGL_FCV` | `F1597` | `FAGL_BSBW_HISTRY`, `ACDOCA` | Açık dövizli müşteri/satıcı ve banka bakiyelerini ay sonu kuruna değerler (ertesi ayın 1'inde otomatik ters kayıt atar). |
| 4 | **GR/IR Yeniden Sınıflandırma** | `F.19` | `F1596` | `ACDOCA` | Malı gelip faturası gelmeyen (veya tersi) GR/IR bakiyelerini Bilançoda ilgili varlık/borç kalemlerine sınıflar. |
| 5 | **Gider/Gelir Tahakkukları** | `FBS1` / `ACACACT` | `F3886` | `ACDOCA` | Faturası henüz kesilmemiş elektrik, kira, prim gibi giderleri dönemsellik ilkesi gereği tahakkuk ettirir. |
| 6 | **Üretim & CO Kapanışı** | `KKAX`, `KKS2`, `KO88` | `F1818` | `ACDOCA`, `AUFK` | WIP (Yarı Mamul), üretim sapmaları ve masraf yeri dağıtımlarını FI'ya aktarır. |
| 7 | **Kayıt Dönemi Kontrolü** | `OB52` | `F2293` | `T001B` | Kapanan aya yeni fiş girilmesini engeller (Hesap türü bazında: `A`, `D`, `K`, `M`, `S`). |
| 8 | **Mali Tablolar (Raporlama)** | `F.01` | `F0708` | `ACDOCA` | VUK (Türk Tek Düzen Hesap Planı) ve IFRS paralel defter (`0L` / `2L`) bazında Bilanço ve Gelir Tablosu üretimi. |

### Örnek R2R Yevmiye Kayıtları

**1. Aylık Amortisman Kaydı (`AFAB`):**

| Hesap Kodu | Hesap Adı | Borç (Dr) | Alacak (Cr) |
| :--- | :--- | :---: | :---: |
| `77000400` | Genel Yönetim Amortisman Gideri (Masraf Yeri: `CC-100`) | **25.000 TRY** | — |
| `25700000` | Birikmiş Amortismanlar (Accumulated Depreciation) | — | **25.000 TRY** |

**2. Yabancı Para Kur Değerlemesi (`FAGL_FCV` — 10.000 USD Müşteri Alacağı, Kur 34,00 → 35,00):**

| Hesap Kodu | Hesap Adı | Borç (Dr) | Alacak (Cr) |
| :--- | :--- | :---: | :---: |
| `12000999` | Alıcılar Kur Değerleme Düzeltme Hesabı | **10.000 TRY** | — |
| `64600000` | Kambiyo Kârları (Unrealized FX Gain) | — | **10.000 TRY** |

---

# BÖLÜM 2: P2M (Plan to Manufacture / Planlamadan Üretime)

**P2M**, üretim işletmelerinde hammadde ve işçiliğin mamule dönüştürülmesi ve üretim maliyetlerinin gerçek zamanlı hesaplanması sürecidir.

## 🏭 Make-to-Stock (MTS) vs. Make-to-Order (MTO) Farkı

| Özellik | Make-to-Stock (MTS — Stoğa Üretim) | Make-to-Order (MTO — Siparişe Üretim) |
| :--- | :--- | :--- |
| **Tetikleyici** | Talep Tahmini / Planlı Bağımsız İhtiyaçlar (`MD61`) | Müşteri Satış Siparişi (`VA01`) |
| **Planlama Stratejisi** | Strateji `10` veya `40` (Material Master MRP3) | Strateji `20` veya `50` |
| **Stok Sahipliği** | Genel Depo Stoğu (Herhangi bir müşteriye satılabilir) | Müşteri Sipariş Stoğu (Özel Stok `E` — Sadece o siparişe ait) |
| **Maliyet Taşıyıcı** | Üretim Emri (`Production Order`) | Satış Siparişi Kalemi veya Üretim Emri |
| **Örnek Sektör** | Hızlı tüketim (FMCG), standart yedek parça | Özel makine imalatı, gemi/uçak, kişiye özel mobilya |

---

## 🔄 Uçtan Uca P2M Sequence Diyagramı

Örnek Senaryo: **10 Adet Endüstriyel Pompa (`MAT-PUMP-01`)** üretimi.
- **Standart Maliyet (Plan):** 6.500 TRY/adet → 10 adet için **65.000 TRY**
- **Fiili Hammadde Tüketimi:** 42.000 TRY | **Fiili İşçilik & Makine:** 25.000 TRY → **Toplam Fiili Maliyet:** **67.000 TRY**
- **Üretim Sapması (Variance):** +2.000 TRY (Olumsuz Sapma / Unfavorable Variance)

```mermaid
sequenceDiagram
    autonumber
    participant PP_MRP as Planlama (MRP)
    participant PP_SFC as Üretim (PP-SFC)
    participant MM as Depo (MM-IM)
    participant CO as Üretim Kontrolingi (CO-PC)
    participant FI as Finans (FI - ACDOCA)

    PP_MRP->>PP_MRP: MRP Live Çalıştırma (MD01N) -> Planlı Sipariş (PLAF)
    PP_MRP->>PP_SFC: Planlı Siparişi Üretim Emrine Dönüştür (CO40 / CO01) -> AUFK/AFKO
    PP_SFC->>PP_SFC: Üretim Emri Serbest Bırakma (Release)
    MM->>PP_SFC: Hammadde Çıkışı (MIGO 261) -> MATDOC
    MM->>FI: Hammadde Tüketim Kaydı (Hammadde Gideri Dr / Stok Cr - 42.000 TRY)
    PP_SFC->>CO: Operasyon Teyidi / İşçilik & Makine (CO11N) -> AFRU
    CO->>CO: Aktivite Dağıtımı (Üretim Emri Borç / Masraf Yeri Alacak - 25.000 TRY)
    PP_SFC->>MM: Mamul Mal Girişi (MIGO 101) -> MATDOC
    MM->>FI: Mamul Giriş Kaydı (Mamul Stoğu Dr / Üretim Çıktısı Cr - 65.000 TRY)
    CO->>CO: Dönem Sonu: WIP (KKAX) & Sapma Hesaplama (KKS2 -> 2.000 TRY)
    CO->>FI: Mahsuplaştırma / Settlement (KO88 -> Sapma FI'ya Aktarılır)
```

---

## 📋 Adım Adım P2M Süreci, Tablolar ve Muhasebe Kayıtları

### Adım 1: MRP Çalıştırma ve Planlı Sipariş (Planned Order)
- **T-Code:** `MD01N` (MRP Live — S/4HANA HANA-native hızlı MRP), `MD04` (Stok/İhtiyaç Listesi)
- **Fiori App:** `Schedule MRP Runs` (**F1339**), `Monitor Material Coverage` (**F2101A**)
- **Etkilenen Tablolar:** `PLAF` (Planned Orders), `RESB` (Bileşen Rezervasyonları).
- **İşlem:** Ürün Ağacı (**BOM** — `CS01` / `STKO`, `STPO`) patlatılır; eksik hammaddeler için PR (P2P), üretilecek mamuller için Planned Order oluşturulur.

### Adım 2: Üretim Emri Oluşturma ve Serbest Bırakma (Production Order)
- **T-Code:** `CO40` (Planlı Siparişten Dönüştürme), `CO01` (Manuel Oluşturma), `CO02` (Serbest Bırakma - REL)
- **Fiori App:** `Manage Production Orders` (**F2336**)
- **Etkilenen Tablolar:** `AUFK` (Sipariş Başlığı), `AFKO` (PP Başlık Verileri), `AFPO` (Sipariş Kalemleri), `AFVC` (Operasyonlar / İş Planı - Routing `CA01`).
- **Muhasebe Etkisi:** Yok (Sadece Plan Maliyet hesaplanır).

### Adım 3: Üretim Emrine Hammadde Çıkışı (Goods Issue — 261)
Üretim için gerekli çelik gövde, motor ve contalar depodan üretim hattına çekilir.
- **T-Code:** `MIGO` (Goods Issue — Order) veya teyit sırasında otomatik **Backflush**
- **Fiori App:** `Post Goods Movement` (**MIGO**) / `Pick Components for Production Orders`
- **Hareket Türü:** `261` (Üretim Emrine Tüketim Çıkışı)
- **Tablolar:** `MATDOC`, `ACDOCA`
- **Muhasebe Kaydı:**

| Hesap Kodu | Hesap Adı | Borç (Dr) | Alacak (Cr) | CO Nesnesi |
| :--- | :--- | :---: | :---: | :--- |
| `71000000` | Direkt İlk Madde ve Malzeme Gideri (Consumption) | **42.000 TRY** | — | Üretim Emri `1000450` |
| `15000000` | Hammadde Stoğu (Raw Material Inventory) | — | **42.000 TRY** | — |

### Adım 4: Üretim Teyidi (Confirmation — `CO11N`)
Operatörler tamamlanan miktarı, harcanan makine saatini ve işçilik süresini sisteme bildirir.
- **T-Code:** `CO11N` (Single Screen Entry of Confirmations)
- **Fiori App:** `Confirm Production Operation` (**F3069**)
- **Tablolar:** `AFRU` (Teyit Tablosu), `ACDOCA` (S/4HANA'da CO aktivite kayıtları doğrudan `ACDOCA`'ya yazılır).
- **CO Aktivite Kaydı (İkincil Maliyet Öğesi — Secondary Cost Element):**

| Maliyet Öğesi | Açıklama | Borç (Dr) | Alacak (Cr) |
| :--- | :--- | :---: | :---: |
| `94300100` | Direkt İşçilik & Makine Aktivitesi (`Üretim Emri 1000450`) | **25.000 TRY** | — |
| `94300100` | Üretim Masraf Yeri Alacağı (`CC-PROD-01`) | — | **25.000 TRY** |

> [!NOTE]
> Bu aşamada Üretim Emri `1000450` üzerindeki **Toplam Fiili Maliyet (Borç)** = 42.000 + 25.000 = **67.000 TRY** olmuştur.

### Adım 5: Mamul Mal Girişi (Goods Receipt — 101)
Üretimi tamamlanan 10 adet pompa mamul deposuna alınır.
- **T-Code:** `MIGO` (Goods Receipt — Order, Hareket Türü `101`)
- **Fiori App:** `Post Goods Receipt for Production Order` (**F3110**)
- **Tablolar:** `MATDOC`, `ACDOCA`
- **Muhasebe Kaydı (Standart Maliyet: 10 × 6.500 = 65.000 TRY):**

| Hesap Kodu | Hesap Adı | Borç (Dr) | Alacak (Cr) | CO Nesnesi |
| :--- | :--- | :---: | :---: | :--- |
| `15200000` | Mamuller Stok Hesabı (Finished Goods) | **65.000 TRY** | — | — |
| `71900000` | Üretim Çıktısı / Stok Değişimi (Factory Output) | — | **65.000 TRY** | Üretim Emri `1000450` |

### Adım 6: Dönem Sonu — WIP, Sapma ve Mahsuplaştırma (`KO88`)
Ay sonunda Üretim Emrinin bakiyesi kapatılır:
- **Durum 1 — Üretim Henüz Bitmediyse (`REL` statüsü):** Harcanan maliyetler **WIP (Work in Process / Yarı Mamul)** olarak hesaplanır (`KKAX`) ve Bilançoda `151 Yarı Mamuller` hesabına aktarılır.
- **Durum 2 — Üretim Tamamlandıysa (`DLV` / `TECO` statüsü):**
  - **Sapma Hesaplama (`KKS2`):** Fiili Maliyet (67.000) − Teslim Edilen Standart Değer (65.000) = **+2.000 TRY Sapma (Price/Quantity/Efficiency Variance)**.
  - **Mahsuplaştırma (`KO88` — Tekil / `CO88` — Toplu | Fiori: `Run Settlement - Actual` `F4568`):** 2.000 TRY sapma Üretim Emrinden sıfırlanır ve FI/CO-PA Gelir Tablosuna aktarılır.
- **Mahsuplaştırma Muhasebe Kaydı (`KO88`):**

| Hesap Kodu | Hesap Adı | Borç (Dr) | Alacak (Cr) | Açıklama |
| :--- | :--- | :---: | :---: | :--- |
| `62000900` | Üretim Sapma Gideri (Production Variance — `PRD-PRF`) | **2.000 TRY** | — | Olumsuz sapma dönem kâr/zararına yansır (`CO-PA`) |
| `71900000` | Üretim Çıktısı / Mahsup Hesabı | — | **2.000 TRY** | Üretim Emri `1000450` bakiyesi **0 TRY** olur |

---

## 📊 P2M Özet Tablosu

| Adım | Süreç | T-Code | Fiori App ID | Ana Tablolar | Finansal / CO Etkisi |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | MRP Çalıştırma | `MD01N` | `F1339` | `PLAF`, `RESB` | Yok |
| 2 | Üretim Emri | `CO01` / `CO40` | `F2336` | `AUFK`, `AFKO`, `AFPO` | Plan Maliyet |
| 3 | Hammadde Çıkışı (261) | `MIGO` | `MIGO` | `MATDOC`, `ACDOCA` | **Dr** Hammadde Gideri / **Cr** Stok |
| 4 | Operasyon Teyidi | `CO11N` | `F3069` | `AFRU`, `ACDOCA` | **Dr** Üretim Emri / **Cr** Masraf Yeri |
| 5 | Mamul Girişi (101) | `MIGO` | `F3110` | `MATDOC`, `ACDOCA` | **Dr** Mamul Stoğu / **Cr** Üretim Çıktısı |
| 6 | Sapma & Mahsup | `KKS2`, `KO88` | `F4568` | `ACDOCA` | **Dr** Üretim Sapması / **Cr** Üretim Emri |

---

## 🔗 Navigasyon
- ⬅️ [02 — P2P (Procure to Pay / Tedarikten Ödemeye)](./02-p2p-procure-to-pay.md)
- 🏠 [06 — Uçtan Uca Senaryolar Ana Sayfa](./README.md)
- ➡️ [07 — Pratik Lablar ve Vaka Çalışmaları](../07-Pratik-Lablar-ve-Vaka-Calismalari/README.md)
