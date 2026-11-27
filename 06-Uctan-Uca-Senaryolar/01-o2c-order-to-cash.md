# 01 — O2C (Order to Cash / Siparişten Tahsilata) Uçtan Uca Süreç

**Order to Cash (O2C)**, bir müşterinin ürün veya hizmet talebiyle başlayan; satış siparişinin oluşturulması, stok kontrolü, depodan toplama ve sevkiyat, mal çıkışı, faturalama ve nihai nakit tahsilatıyla sonlanan temel gelir döngüsüdür.

Bu belgede, **Anadolu Endüstri A.Ş.** (Şirket Kodu: `1000`) tarafından **Marmara Makine Ltd.** (Müşteri: `C-100250`) firmasına satılan **10 Adet Endüstriyel Pompa (`MAT-PUMP-01`)** üzerinden gerçek bir S/4HANA O2C akışını inceleyeceğiz.

- **Birim Satış Fiyatı:** 10.000 TRY (KDV Hariç) → **Toplam Net Satış:** 100.000 TRY
- **KDV Oranı (%20):** 20.000 TRY → **Toplam Fatura Tutarı:** 120.000 TRY
- **Birim Standart Maliyet (VPRS):** 6.500 TRY → **Toplam Satılan Malın Maliyeti (COGS):** 65.000 TRY

---

## 🔄 Uçtan Uca O2C Sequence Diyagramı

```mermaid
sequenceDiagram
    autonumber
    actor Musteri as Müşteri (C-100250)
    participant SD as Satış & Dağıtım (SD)
    participant LE as Depo & Sevkiyat (LE/WM)
    participant MM as Envanter Yönetimi (MM)
    participant FI as Finansal Muhasebe (FI - ACDOCA)

    Musteri->>SD: Fiyat/Ürün Talebi (Inquiry VA11 / Quotation VA21)
    SD-->>Musteri: Teklif İletimi (Geçerlilik Tarihli)
    Musteri->>SD: Sipariş Onayı (PO Referansı ile)
    SD->>SD: Satış Siparişi Oluşturma (VA01) -> VBAK/VBAP
    Note over SD: ATP (Stok) & FSCM Kredi Kontrolü
    SD->>LE: Teslimat Belgesi Oluşturma (VL01N) -> LIKP/LIPS
    LE->>LE: Toplama (Picking) & Paketleme (Packing)
    LE->>MM: Mal Çıkışı Kaydı / PGI (Hareket Türü 601) -> MATDOC
    MM->>FI: Otomatik Maliyet Kaydı (COGS Dr / Stok Cr - 65.000 TRY)
    SD->>SD: Faturalama Belgesi (VF01) -> VBRK/VBRP
    SD->>FI: Otomatik Gelir Kaydı (Müşteri Dr / Gelir + KDV Cr - 120.000 TRY)
    SD-->>Musteri: e-Fatura Gönderimi
    Musteri->>FI: Banka Havalesi (120.000 TRY)
    FI->>FI: Gelen Ödeme & Denkleştirme (F-28) -> Banka Dr / Müşteri Cr
```

---

## 📋 Adım Adım Süreç, Tablolar, T-Code & Fiori Eşleşmesi

### Adım 1: Ön Satış — Sorgu (Inquiry) ve Teklif (Quotation)
*İsteğe bağlı ancak kurumsal B2B süreçlerde standarttır.*
- **İşlem:** Müşterinin talebi `VA11` ile kaydedilir, bağlayıcı fiyat ve teslimat koşulları `VA21` ile teklife dönüştürülür.
- **T-Code:** `VA11` (Create Inquiry), `VA21` (Create Quotation)
- **Fiori App:** `Manage Sales Quotations` (**F1852**)
- **Etkilenen Tablolar:** `VBAK` (Belge Başlığı - Belge Kategorisi `A` Inquiry, `B` Quotation), `VBAP` (Kalemler), `VBFA` (Belge Akışı).
- **Muhasebe Etkisi:** Yok (Finansal kayıt oluşmaz).

---

### Adım 2: Satış Siparişi (Sales Order)
Teklif onaylandığında veya doğrudan sipariş geldiğinde satış siparişi oluşturulur.
- **T-Code:** `VA01` (Create), `VA02` (Change), `VA03` (Display)
- **Fiori App:** `Manage Sales Orders` (**F1873**) / `Create Sales Orders - VA01`
- **Otomatik Kontroller:**
  1. **Pricing (Fiyatlandırma):** Koşul tekniği (Condition Technique) ile `PR00` (Fiyat), `K007` (İskonto), `MWST` (KDV), `VPRS` (Maliyet) belirlenir.
  2. **ATP (Available-to-Promise):** İstenen tarihte stok veya üretim/tedarik planı uygunluğu denetlenir (`CO09`).
  3. **Credit Check (FSCM):** Müşterinin risk sınıfı ve kredi limiti kontrol edilir (`UKM_BP`).
- **Etkilenen Tablolar:**
  - `VBAK`: Satış Belgesi Başlığı (`VBELN`, `KUNNR`, `NETWR`, `VKORG`)
  - `VBAP`: Satış Belgesi Kalemleri (`MATNR`, `KWMENG`, `WERKS`, `NETPR`)
  - `VBEP`: Termin Satırları (Onaylanan miktar ve teslimat tarihi)
  - `PRCD_ELEMENTS`: S/4HANA Fiyatlandırma Koşulları (ECC'deki `KONV` yerine)
- **Muhasebe Etkisi:** Yok (Sadece kredi riski artar, yevmiye oluşmaz).

---

### Adım 3: Dışa Dönük Teslimat & Toplama (Outbound Delivery & Picking)
Sevkiyat tarihi geldiğinde depo operasyonu başlatılır.
- **T-Code:** `VL01N` (Create Outbound Delivery), `VL02N` (Change/Pick/PGI), `VL10A` (Toplu Teslimat)
- **Fiori App:** `Create Outbound Deliveries - From Sales Orders` (**F0869A**), `Manage Outbound Deliveries` (**F0867A**)
- **İşlem:** Depo çalışanı ürünleri raflardan toplar (**Picking**), gerekirse paletler/koliler (**Packing**). EWM entegrasyonu varsa Warehouse Task oluşturulur.
- **Etkilenen Tablolar:**
  - `LIKP`: Teslimat Başlığı (`VBELN`, `VSTEL`, `WADAT_IST`)
  - `LIPS`: Teslimat Kalemleri (`MATNR`, `LFIMG`, `LGORT`, `VGBEL` → Sipariş referansı)
  - `VBFA`: Sipariş → Teslimat belge akışı bağlantısı
- **Muhasebe Etkisi:** Yok (Ürün henüz şirket mülkiyetinden çıkmadı).

---

### Adım 4: Mal Çıkışı Kaydı (Post Goods Issue — PGI)
Ürün kamyona yüklenip sevkiyat onaylandığında **PGI** butonuna basılır. Bu adım, **Lojistik ile Finansın ilk temas noktasıdır.**
- **T-Code:** `VL02N` (Post Goods Issue butonu) veya `VL06G` (Toplu PGI)
- **Fiori App:** `Manage Outbound Deliveries` (**F0867A**) → *Post GI*
- **Hareket Türü (Movement Type):** `601` (Müşteriye Mal Çıkışı)
- **Etkilenen Tablolar:**
  - `MATDOC`: S/4HANA Malzeme Belgesi (ECC'deki `MKPF`/`MSEG` birleşimi; stok düşülür)
  - `ACDOCA`: Universal Journal (Otomatik FI/CO muhasebe belgesi)
  - `LIKP`: `WBSTK` (Mal hareketi durumu) = `C` (Tamamlandı)
- **Otomatik Muhasebe Kaydı (OBYC: `GBB-VAX` ve `BSX`):**

| Hesap Kodu | Hesap Adı (TR / EN) | Borç (Dr) | Alacak (Cr) | Açıklama |
| :--- | :--- | :---: | :---: | :--- |
| `62100000` | Satılan Ticari/Mamul Mal Maliyeti (COGS) | **65.000 TRY** | — | Maliyet hesaplarına gider yazılır (`CO-PA` / Margin Analysis güncellenir) |
| `15200000` | Mamuller Stok Hesabı (Finished Goods Inventory) | — | **65.000 TRY** | Depo envanter değeri standart maliyet üzerinden düşülür |

> [!TIP]
> **S/4HANA COGS Split (Maliyet Kırılımı):** S/4HANA'da 65.000 TRY tek bir COGS hesabına yazılmak yerine, maliyet bileşen yapısına göre (Hammadde, İşçilik, Genel Üretim Gideri) alt hesaplara otomatik bölünebilir.

---

### Adım 5: Faturalama (Billing / Invoice)
Mal çıkışı tamamlandıktan sonra müşteriye yasal fatura düzenlenir.
- **T-Code:** `VF01` (Create Billing Document), `VF04` (Toplu Faturalama)
- **Fiori App:** `Create Billing Documents` (**F0798**), `Manage Billing Documents` (**F0797**)
- **Hesap Belirleme:** `VKOA` konfigürasyonu üzerinden satış organizasyonu, müşteri hesap tayin grubu ve malzeme hesap tayin grubuna göre gelir hesabı bulunur.
- **Etkilenen Tablolar:**
  - `VBRK`: Fatura Başlığı (`VBELN`, `FKDAT`, `NETWR`, `MWSBK`)
  - `VBRP`: Fatura Kalemleri (`MATNR`, `FKIMG`, `NETWR`, `VGBEL` → Teslimat referansı)
  - `BKPF` / `ACDOCA`: FI Müşteri Faturası Belgesi (Belge Türü `RV`)
- **Otomatik Muhasebe Kaydı:**

| Hesap Kodu | Hesap Adı (TR / EN) | Borç (Dr) | Alacak (Cr) | Açıklama |
| :--- | :--- | :---: | :---: | :--- |
| `12000000` | Alıcılar / Müşteri Cari (`C-100250` Alt Hesabı) | **120.000 TRY** | — | Müşteri açık kalem (Open Item) oluşur |
| `60000000` | Yurtiçi Satışlar / Gelir (Revenue) | — | **100.000 TRY** | Net satış hasılatı (`CO-PA` gelir güncellemesi) |
| `39100020` | Hesaplanan KDV %20 (Output VAT) | — | **20.000 TRY** | Devlete ödenecek KDV yükümlülüğü |

---

### Adım 6: Gelen Ödeme ve Denkleştirme (Incoming Payment & Clearing)
Müşteri vadesinde 120.000 TRY banka havalesini yaptığında tahsilat işlenir ve açık fatura kapatılır (Clearing).
- **T-Code:** `F-28` (Post Incoming Payments), `FF_5` (Elektronik Banka Ekstresi - EBS / MT940 / CAMT.053)
- **Fiori App:** `Post Incoming Payments` (**F1345**), `Reprocess Bank Statement Items` (**F1520**)
- **Etkilenen Tablolar:**
  - `ACDOCA`: Tahsilat belgesi (Belge Türü `DZ`), eski açık kalemdeki `AUGBL` (Denkleştirme Belgesi) ve `AUGDT` (Denkleştirme Tarihi) alanları dolar.
- **Muhasebe Kaydı:**

| Hesap Kodu | Hesap Adı (TR / EN) | Borç (Dr) | Alacak (Cr) | Açıklama |
| :--- | :--- | :---: | :---: | :--- |
| `10200100` | Bankalar — Gelen Havale Ara Hesabı (Bank) | **120.000 TRY** | — | Nakit girişi |
| `12000000` | Alıcılar / Müşteri Cari (`C-100250`) | — | **120.000 TRY** | Müşteri açık faturası denkleştirilip kapatılır |

---

## 📊 O2C Uçtan Uca Veri Akışı Özet Tablosu

| Adım | Süreç | T-Code | Fiori App ID | Ana Tablolar | Finansal Etki (ACDOCA) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Teklif | `VA21` | `F1852` | `VBAK`, `VBAP` | Yok |
| 2 | Satış Siparişi | `VA01` | `F1873` | `VBAK`, `VBAP`, `VBEP`, `PRCD_ELEMENTS` | Yok (Kredi riski artar) |
| 3 | Teslimat & Toplama | `VL01N` | `F0869A` | `LIKP`, `LIPS`, `VBFA` | Yok |
| 4 | Mal Çıkışı (PGI) | `VL02N` | `F0867A` | `MATDOC`, `ACDOCA` | **Dr** COGS / **Cr** Stok |
| 5 | Faturalama | `VF01` | `F0798` | `VBRK`, `VBRP`, `ACDOCA` | **Dr** Müşteri / **Cr** Gelir + KDV |
| 6 | Tahsilat | `F-28` | `F1345` | `ACDOCA` | **Dr** Banka / **Cr** Müşteri |

---

## ⚠️ Olası Hata ve İstisna Senaryoları (Troubleshooting)

### 1. ATP (Available-to-Promise) Stok Yetersizliği
- **Belirti:** `VA01` sırasında 10 adet sipariş girildiğinde sistem yalnızca 6 adet onaylar veya teslimat tarihini 14 gün ileri atar; `VL01N` yapıldığında *"Only 0 EA of material MAT-PUMP-01 available"* hatası alınır.
- **Kök Neden:** Depoda kullanılabilir serbest stok (Unrestricted Stock) yoktur, stok başka bir siparişe rezerve edilmiştir veya kalite kontrol (`QI`) stoğundadır.
- **Çözüm Adımları:**
  1. `MD04` (Stock/Requirements List) veya `CO09` (Availability Overview) ekranından stok ve mevcut talepleri incele.
  2. S/4HANA'da **aATP (Advanced ATP)** ve **BOP (Backorder Processing — `F2158`)** ile kritik müşteriye öncelik vererek stok yeniden dağıtımı yap.
  3. Stok gerçekten yoksa MRP ile üretim (`P2M`) veya satınalma (`P2P`) tetikle.

### 2. Kredi Limiti Aşımı (FSCM Credit Block)
- **Belirti:** `VA01` kaydedilirken *"Dynamic credit check has been exceeded"* uyarısı verir; belge kaydedilir ancak **Delivery Block** alır (`VL01N` yapılamaz).
- **Kök Neden:** Müşterinin açık faturaları + açık siparişleri + yeni sipariş tutarı, `UKM_BP` üzerinde tanımlı kredi limitini aşmıştır veya vadesi geçmiş (overdue) borcu vardır.
- **Çözüm Adımları:**
  1. Finans/Kredi yöneticisi `UKM_CASE` veya Fiori **`Manage Documented Credit Decisions` (`F1764`)** uygulamasından bloke olan siparişi inceler.
  2. Müşteriden avans/tahsilat (`F-28` / `F-29`) alınır veya kredi limiti geçici artırılır.
  3. Yönetici blokajı kaldırır (*Release*); ardından `VL01N` ile sevkiyat devam eder.

### 3. Faturalamada Muhasebe Belgesi Oluşmaması (Account Determination Error)
- **Belirti:** `VF01` ile fatura oluşur ancak *"Error in account determination"* mesajı nedeniyle `ACDOCA`'ya aktarılmaz (`VBRK-RFBSK` = Bloke).
- **Çözüm:** `VFX3` (Release Billing Documents for Accounting) üzerinden hatayı analiz et, `VKOA` tablosunda eksik gelir hesabı eşleşmesini tamamla ve belgeyi tekrar muhasebeleştir.

---

## 🔗 Navigasyon
- ⬅️ [06 — Uçtan Uca Senaryolar Ana Sayfa](./README.md)
- ➡️ [02 — P2P (Procure to Pay / Tedarikten Ödemeye)](./02-p2p-procure-to-pay.md)
