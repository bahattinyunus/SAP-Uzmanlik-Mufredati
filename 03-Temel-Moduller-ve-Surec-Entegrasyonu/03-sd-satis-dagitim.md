# 03 — SD: Satış ve Dağıtım

**SD (Sales and Distribution)** modülü, bir işletmenin gelir üreten ön yüzüdür. Müşteri talebinin alınmasından fiyat teklifi hazırlanmasına, satış siparişinin oluşturulmasına, stok uygunluğunun (ATP) kontrol edilmesine, sevkiyata (Delivery & Goods Issue) ve faturalamaya (Billing) kadar tüm **Order-to-Cash (O2C)** sürecinin lojistik ve ticari omurgasını oluşturur.

---

## 1. SD Organizasyon Yapısı (SD Enterprise Structure)

SD'de her satış işlemi, üçlü bir kombinasyon olan **Sales Area (Satış Alanı)** bağlamında yürütülür:
**`Sales Area = Sales Organization (VKORG) + Distribution Channel (VTWEG) + Division (SPART)`**

```mermaid
flowchart TD
    CC["Company Code (BUKRS)<br/>Yasal Şirket (Örn: TR01)"]
    SO["Sales Organization (VKORG)<br/>Satıştan Yasal Sorumlu Birim<br/>(Örn: TR10 Yurtiçi Satış)"]
    DC["Distribution Channel (VTWEG)<br/>Dağıtım Kanalı<br/>(10: Toptan, 20: Perakende, 30: E-Ticaret)"]
    DIV["Division (SPART)<br/>Ürün Grubu / Bölüm<br/>(01: Elektronik, 02: Beyaz Eşya)"]
    SA["Sales Area<br/>(TR10 / 10 / 01)"]
    PLT["Delivering Plant (WERKS)<br/>Sevkiyatı Yapan Fabrika/Depo"]
    SHP["Shipping Point (VSTEL)<br/>Fiziksel Yükleme Rampası / Noktası"]

    CC --> SO
    SO --> DC
    SO --> DIV
    DC & DIV --> SA
    SO -.->|"M:N Atama"| PLT
    PLT --> SHP
```

- **Sales Organization (`VKORG`):** Satış ve dağıtım şartlarını belirleyen, yasal olarak tek bir `Company Code`'a bağlı en üst SD birimidir.
- **Distribution Channel (`VTWEG`):** Ürünlerin müşteriye ulaşma kanalıdır (Bayi, Doğrudan Satış, İhracat, E-Ticaret).
- **Division (`SPART`):** Ürün hatlarını temsil eder (farklı fiyatlandırma, vade ve indirim kuralları tanımlanabilir).
- **Shipping Point (`VSTEL`):** Fiziksel sevkiyatın (Outbound Delivery) yapıldığı yükleme noktasıdır. Her teslimat belgesi (`LIKP`) mutlaka tek bir Shipping Point üzerinden açılır.

---

## 2. Customer Master (Business Partner — BP)

S/4HANA'da müşteri ana verisi de `BP` işlemi üzerinden yönetilir ve üç veri segmentine ayrılır:
1. **General Data (`BUT000` / `KNA1`):** Adres, iletişim, vergi numarası (tüm şirket için ortak).
2. **Company Code Data (`KNB1` — BP Role `FLCU00`):** Mutabakat hesabı (Reconciliation Account - örn. `120`), ödeme koşulları, ihtar (Dunning) bilgileri.
3. **Sales Area Data (`KNVV` — BP Role `FLCU01`):** Fiyat grubu, teslimat önceliği, Incoterms, sevkiyat şartı (Shipping Condition), müşteri hesap atama grubu (`KTGRD` — `VKOA` için kritik).
4. **Partner Functions (`KNVP`):** Bir müşterinin farklı rolleri ayrıştırılabilir:
   - `SP` (Sold-to Party — Sipariş Veren)
   - `SH` (Ship-to Party — Malı Teslim Alan)
   - `BP` (Bill-to Party — Fatura Adresi)
   - `PY` (Payer — Ödemeyi Yapan)

---

## 3. Satış Belge Akışı (Sales Document Flow)

SAP SD'de her belge, bir önceki belgeye referansla (**Copy Control — `VTAA`/`VTLA`/`VTFA`**) oluşturulur. Bu zincir `VBFA` (Document Flow) tablosunda izlenir.

```mermaid
flowchart LR
    INQ["1. Inquiry<br/>Müşteri Sorgusu<br/>(VA11)"]
    QUO["2. Quotation<br/>Fiyat Teklifi<br/>(VA21)"]
    SO["3. Sales Order<br/>Satış Siparişi<br/>(VA01)<br/>VBAK / VBAP"]
    DEL["4. Outbound Delivery<br/>Sevkiyat & Picking<br/>(VL01N)<br/>LIKP / LIPS"]
    PGI["5. Post Goods Issue<br/>Mal Çıkışı (601)<br/>(VL02N)<br/>MATDOC + ACDOCA"]
    BIL["6. Billing / Invoice<br/>Faturalama<br/>(VF01)<br/>VBRK / VBRP + ACDOCA"]

    INQ --> QUO --> SO --> DEL --> PGI --> BIL
```

### Satış Siparişinin 3 Katmanlı Yapısı
1. **Header (`VBAK`):** Müşteri, sipariş türü (`OR` Standard Order), belge tarihi, toplam net değer.
2. **Item (`VBAP`):** Malzeme, miktar, birim fiyat, Item Category (`TAN` Standart Kalem, `TANN` Bedelsiz Kalem, `TAS` Üçüncü Parti).
3. **Schedule Line (`VBEP`):** Teslimat tarihleri ve onaylanan (ATP) miktarlar. Bir kalem birden fazla termin satırına bölünebilir.

---

## 4. Condition Technique ve Fiyatlandırma (`PRCD_ELEMENTS`)

SAP SD'de fiyat, iskonto, navlun, ek ücret ve KDV hesaplamalarının tamamı **Condition Technique** adlı kural motoruyla yapılır.

```mermaid
flowchart LR
    PP["Pricing Procedure<br/>(Hesaplama Şeması - RVAA01)"] --> CT["Condition Types<br/>(PR00 Fiyat, K007 İskonto, MWST KDV)"]
    CT --> AS["Access Sequence<br/>(Arama Stratejisi: En Özelden Genele)"]
    AS --> TAB["Condition Tables<br/>(Örn: Müşteri+Malzeme → Fiyat Listesi → Malzeme)"]
    TAB --> REC["Condition Records (VK11)<br/>(Gerçek Fiyat Değerleri)"]
    REC --> PRCD[("PRCD_ELEMENTS<br/>Sipariş/Fatura Fiyat Kalemleri")]
```

- **S/4HANA Farkı (`KONV` → `PRCD_ELEMENTS`):** ECC'de tüm sipariş/fatura fiyat koşulları cluster tablo olan `KONV`'da saklanırdı. S/4HANA'da `KONV` kaldırılmış, yerine şeffaf ve HANA optimize **`PRCD_ELEMENTS`** tablosu getirilmiştir (`VBAK-KNUMV` veya `VBRK-KNUMV` anahtarıyla bağlanır).
- **Pricing Procedure Belirleme (`OVKK`):** `Sales Area` + `Document Pricing Procedure` (Sipariş türünden gelir) + `Customer Pricing Procedure` (Müşteri ana verisinden gelir).

---

## 5. ATP (Available-to-Promise) Kontrolü

Satış siparişi (`VA01`) girildiği anda SD, MM ve PP verilerini okuyarak müşteriye **taahhüt edilebilecek en erken teslim tarihini** hesaplar.
- **ATP Formülü:** `Kullanılabilir Stok = Depo Stoğu + Planlanan Girişler (PO, Üretim Siparişi) - Mevcut Taahhütler (Açık Satış Siparişleri, Rezervasyonlar)`
- **Checking Group (`MARC-MTVFP`):** Malzeme ana verisinde tanımlanır (örn. `01` Günlük İhtiyaç, `02` Münferit İhtiyaç).
- **S/4HANA İnovasyonu — aATP (Advanced ATP):** `BOP` (Backorder Processing), Product Allocation (PAL) ve Alternative-Based Confirmation (ABC — stok yoksa başka fabrikadan otomatik yönlendirme) özellikleri Fiori üzerinden yönetilir.

---

## 6. SD–FI Entegrasyonu (`VKOA`) ve Muhasebe Kayıtları

SD sürecinde muhasebeye iki farklı noktada otomatik yevmiye kaydı gider:

### A) Mal Çıkışı Aşaması (PGI — `VL02N`, Movement Type `601`)
Bu aşamada entegrasyon **MM–FI (`OBYC`)** üzerinden çalışır:
- **Borç (Dr):** `620 Satılan Mamullerin Maliyeti (COGS)` (`GBB-VAX`)
- **Alacak (Cr):** `152 Mamul Stoku` (`BSX`)

### B) Faturalama Aşaması (`VF01` → `VKOA` Hesap Tayini)
Fatura kaydedildiğinde sistem `VKOA` konfigürasyon tablosundan satış geliri, iskonto ve vergi hesaplarını bulur. `VKOA` şu 5 anahtarı birleştirerek G/L hesabını tayin eder:
1. **Chart of Accounts** (`INT` / `TDHP`)
2. **Sales Organization** (`VKORG`)
3. **Customer Account Assignment Group** (`KNVV-KTGRD` — örn. `01` Yurtiçi, `02` İhracat)
4. **Material Account Assignment Group** (`MVKE-KTGRM` — örn. `03` Mamul, `04` Hizmet)
5. **Account Key** (Pricing Procedure'dan gelir: `ERL` Satış Geliri, `ERS` Satış İskontosu, `MWS` Hesaplanan KDV)

**Örnek Fatura Muhasebe Kaydı (1.000 TL Satış, 100 TL İskonto, %20 KDV):**
- **Borç (Dr):** `120 Alıcılar (Müşteri Cari)` — `1.080,00 TL`
- **Borç (Dr):** `611 Satış İskontoları` (`ERS`) — `100,00 TL`
- **Alacak (Cr):** `600 Yurtiçi Satışlar` (`ERL`) — `1.000,00 TL`
- **Alacak (Cr):** `391 Hesaplanan KDV` (`MWS`) — `180,00 TL`

---

## 7. Kritik SAP Tabloları ve T-Code'lar (SD)

| Tablo | Açıklama | Temel Anahtar Alanlar |
| :--- | :--- | :--- |
| **`VBAK` / `VBAP`** | Sales Document: Header / Item | `VBELN` (Sipariş No), `POSNR` (Kalem), `KUNNR`, `MATNR`, `NETWR`, `KNUMV` |
| **`VBEP`** | Sales Document: Schedule Line Data | `VBELN`, `POSNR`, `ETENR`, `EDATU` (Teslim Tarihi), `BMENG` (Onaylı Miktar) |
| **`VBFA`** | Sales Document Flow (Belge Akış Zinciri) | `VBELV` (Önceki Belge), `VBELN` (Sonraki Belge), `VBTYP_N` |
| **`LIKP` / `LIPS`** | Outbound Delivery: Header / Item | `VBELN` (Teslimat No), `POSNR`, `VSTEL`, `WADAT_IST` (Fiili PGI Tarihi), `LFIMG` |
| **`VBRK` / `VBRP`** | Billing Document: Header / Item | `VBELN` (Fatura No), `POSNR`, `FKART` (Fatura Türü), `KUNRG` (Payer), `NETWR` |
| **`PRCD_ELEMENTS`** | Pricing Elements (S/4HANA Condition Data) | `KNUMV`, `KPOSN`, `KSCHL` (Condition Type), `KWERT` (Tutar) |

| T-Code | İşlev | T-Code | İşlev |
| :--- | :--- | :--- | :--- |
| **`VA01` / `VA03`** | Satış Siparişi Oluştur / Görüntüle | **`VF01` / `VF03`** | Fatura Oluştur / Görüntüle |
| **`VL01N` / `VL02N`** | Teslimat Oluştur / Picking & PGI Yap | **`VF04`** | Toplu Faturalama Listesi |
| **`VK11` / `VK13`** | Fiyat Koşul Kaydı Oluştur / Görüntüle | **`VKOA`** | SD–FI Gelir Hesap Tayini Konfigürasyonu |
| **`CO09`** | ATP (Kullanılabilirlik) Genel Bakış | **`VA05`** | Satış Siparişleri Listesi |

---

## 🧭 Navigasyon

| ⬅️ Önceki | 🏠 Modül Ana Sayfası | Sonraki ➡️ |
| :--- | :---: | ---: |
| [02 - MM Malzeme Yönetimi](./02-mm-malzeme-yonetimi.md) | [03 - Temel Modüller](./README.md) | [04 - PP Üretim Planlama](./04-pp-uretim-planlama.md) |
