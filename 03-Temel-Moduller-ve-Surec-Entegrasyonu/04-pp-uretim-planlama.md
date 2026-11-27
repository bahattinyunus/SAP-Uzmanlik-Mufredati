# 04 — PP: Üretim Planlama ve Kontrol

**PP (Production Planning)** modülü, bir işletmenin talep tahminlerini ve müşteri siparişlerini somut üretim planlarına dönüştürür; hangi bileşenlerden ne kadar gerektiğini (MRP), hangi makinelerde hangi sırayla üretileceğini (Routing & Work Center) ve üretimin fiili maliyetlerini yönetir.

---

## 1. PP Temel Ana Verileri (Master Data)

Üretim yapabilmek için SAP'de dört temel ana verinin birbirine bağlı olması gerekir: **Material Master** (`MARA`/`MARC`), **BOM**, **Work Center** ve **Routing**. S/4HANA'da bu bileşenleri birleştiren **Production Version (`C223` / `MKAL`)** kullanımı **zorunludur**.

```mermaid
flowchart TB
    PV["Production Version (MKAL)<br/>(S/4HANA'da Zorunlu Birleştirici)"]
    BOM["BOM — Ürün Ağacı<br/>(CS01: STKO / STPO)<br/>NE üretilecek? Hangi bileşenler?"]
    RTG["Routing — İş Planı<br/>(CA01: PLKO / PLPO)<br/>NASIL ve HANGİ SIRAYLA üretilecek?"]
    WC["Work Center — İş Yeri<br/>(CR01: CRHD / CRCO)<br/>NEREDE üretilecek? (Makine/Hat/Ekip)"]
    CC["Cost Center & Activity Types (CO)<br/>(CSKS / KP26)<br/>Makine Saati & İşçilik Maliyeti"]

    PV --> BOM
    PV --> RTG
    RTG -->|"Her Operasyon Bir İş Yerine Bağlanır"| WC
    WC -->|"Maliyet & Kapasite Köprüsü"| CC
```

### 1.1. BOM (Bill of Materials — Ürün Ağacı)
Bir mamulü veya yarı mamulü üretmek için gereken tüm bileşenlerin ve miktarlarının hiyerarşik reçetesidir.
- **T-Code:** `CS01` (Oluştur), `CS03` (Görüntüle), `CS11`/`CS12` (Çok Seviyeli BOM Patlatma).
- **Tablolar:** `MAST` (Malzeme–BOM bağı), `STKO` (BOM Başlık), `STPO` (BOM Kalemleri / Bileşenler).

### 1.2. Work Center (İş Yeri)
Üretim operasyonlarının fiziksel olarak gerçekleştirildiği makine, montaj hattı veya çalışan grubudur. Üç kritik veri içerir:
1. **Scheduling (Çizelgeleme):** Operasyon süresini hesaplayan formüller.
2. **Capacity (Kapasite):** Vardiya saatleri, kullanılabilir makine sayısı.
3. **Costing (Maliyetleme):** İş yerinin bağlı olduğu **CO Cost Center (`CRCO`)** ve **Activity Types** (örn. `MACH` Makine Saati, `LABR` İşçilik Saati).
- **T-Code:** `CR01` / `CR03` | **Tablolar:** `CRHD` (Başlık), `CRCO` (Cost Center ataması), `KAKO` (Kapasite).

### 1.3. Routing (İş Planı / Rota)
Ürünün üretim aşamalarını (Operasyon `0010 Kesim`, `0020 Kaynak`, `0030 Boya`, `0040 Montaj`), her operasyonun hangi Work Center'da ne kadar süreceğini (Setup, Machine, Labor) ve hangi BOM bileşeninin hangi operasyonda tüketileceğini (Component Allocation) tanımlar.
- **T-Code:** `CA01` / `CA03` | **Tablolar:** `MAPL` (Malzeme–Rota bağı), `PLKO` (Başlık), `PLPO` (Operasyonlar).

---

## 2. MRP (Material Requirements Planning) ve MRP Live (`MD01N`)

MRP'nin amacı, **doğru malzemenin, doğru miktarda, doğru zamanda** hazır olmasını garanti etmektir.

### MRP Hesaplama Mantığı
1. **Net İhtiyaç Hesabı:** `Mevcut Stok + Açık Girişler - Bağımlı/Bağımsız Talepler (Satış Siparişleri, Tahminler PIR)`
2. **Lot-Sizing (Parti Büyüklüğü):** Eksik miktarın nasıl sipariş edileceği (`EX` Lot-for-Lot, `FX` Sabit Parti, `WB` Haftalık).
3. **Tedarik Türüne Göre Öneri Üretimi (`MARC-BESKZ`):**
   - **İç Üretim (`E`):** **Planned Order (`PLAF`)** üretir → Daha sonra Production Order'a dönüştürülür.
   - **Dış Tedarik (`F`):** **Purchase Requisition (`EBAN`)** üretir → MM Satınalma sürecine aktarılır.
4. **BOM Patlatma:** Üst ürün için Planned Order oluştuğunda, alt bileşenler için otomatik bağımlı ihtiyaç (Dependent Requirement) oluşturup alt seviyeleri de planlar.

### Klasik MRP (`MD01`) vs. S/4HANA MRP Live (`MD01N`)
- Klasik ABAP tabanlı `MD01` tüm malzeme verilerini uygulama sunucusuna çektiği için gece saatlerce süren batch işler gerektirirdi.
- **S/4HANA MRP Live (`MD01N`)**, Code-to-Data (AMDP / SQLScript) yaklaşımıyla hesaplamayı doğrudan **HANA In-Memory veritabanında** paralel olarak çalıştırır; çalışma süresini saatlerden **dakikalara** indirir.
- **`MD04` (Stock/Requirements List):** Planlamacıların en sık kullandığı dinamik kokpittir; bir malzemenin anlık stokunu, tüm giriş/çıkış belgelerini ve MRP önerilerini kronolojik olarak gösterir.

---

## 3. Production Order (Üretim Siparişi) Yaşam Döngüsü

Üretim siparişi, planlama aşamasından fiili yürütmeye geçiş belgesidir. Aşağıdaki yaşam döngüsünü izler:

```mermaid
flowchart LR
    P1["1. Oluşturma (CRTD)<br/>CO01 / MD04 Dönüşüm<br/>BOM & Rota Kopyalanır"]
    P2["2. Serbest Bırakma (REL)<br/>CO02<br/>Malzeme Rezervasyonu Aktif"]
    P3["3. Mal Çıkışı (GI - 261)<br/>MIGO / Backflush<br/>Hammadde → Üretim"]
    P4["4. Teyit (CNF)<br/>CO11N<br/>Üretilen Adet + Makine/İşçilik"]
    P5["5. Mal Girişi (GR - 101)<br/>MIGO / Otomatik<br/>Mamul → Depo Stoku"]
    P6["6. Teknik Kapanış & Hesaplaşma<br/>TECO → KO88<br/>WIP / Sapma (Variance) → FI/CO"]

    P1 --> P2 --> P3 --> P4 --> P5 --> P6
```

| Aşama | Statü | T-Code | Sistemde Ne Olur? |
| :--- | :---: | :---: | :--- |
| **1. Oluşturma** | `CRTD` | `CO01` / `CO40` | `AFKO`/`AFPO`/`AUFK` kayıtları oluşur. BOM'dan `RESB` (Rezervasyon) ve Routing'den operasyonlar çekilir. |
| **2. Serbest Bırakma** | `REL` | `CO02` | Malzeme kullanılabilirlik (ATP) ve kapasite kontrolü yapılır. Depo çekimi ve teyit işlemlerine izin açılır. |
| **3. Mal Çıkışı (GI)** | `GMPS` | `MIGO` (`261`) | Hammaddeler depodan çekilip üretim siparişine yüklenir (veya `Backflush` ile teyit anında otomatik düşer). |
| **4. Operasyon Teyidi** | `PCNF` / `CNF` | `CO11N` | Üretilen sağlam/hurda adet ile fiili makine/işçilik saatleri girilir; maliyet CO üzerinden siparişe aktarılır. |
| **5. Mamul Girişi (GR)** | `DLV` | `MIGO` (`101`) | Üretilen mamul standart maliyetle (`MBEW-STPRS`) depoya alınır; sipariş alacaklandırılır. |
| **6. Kapanış & Hesaplaşma** | `TECO` / `CLSD` | `CO02` → `KO88` | Dönem sonunda üretim siparişinin fiili maliyeti ile standart maliyeti arasındaki fark (**Variance**) FI/CO'ya kapatılır. |

---

## 4. PP–MM–CO Entegrasyonu ve Maliyet Akışı

Üretim siparişi, CO modülünde bir **Maliyet Toplayıcı (Cost Collector)** gibi davranır. Süreç boyunca siparişe yüklenen **Fiili Maliyetler (Borç)** ile depoya alınan mamulün **Standart Değeri (Alacak)** arasındaki fark dönem sonunda hesaplaşır.

| İşlem | Modül Köprüsü | Muhasebe / Maliyet Etkisi |
| :--- | :---: | :--- |
| **Hammadde Çıkışı (`261`)** | PP → MM → FI/CO | **Borç:** Üretim Sarf Gideri (*Üretim Siparişi borçlanır*) / **Alacak:** `150 Hammadde Stoku` (`BSX`) |
| **Aktivite Teyidi (`CO11N`)** | PP → CO | İkincil Maliyet Aktarımı (Secondary Cost Allocation): **Borç:** Üretim Siparişi / **Alacak:** Üretim Masraf Yeri (`KP26` tarife × fiili saat) |
| **Mamul Girişi (`101`)** | PP → MM → FI/CO | **Borç:** `152 Mamul Stoku` (`BSX`, Standart Fiyat × Adet) / **Alacak:** Üretim Değişim Hesabı (`GBB-AUF`, *Üretim Siparişi alacaklanır*) |
| **Dönem Sonu WIP (`KKAX`)** | PP → CO → FI | Sipariş ay sonunda henüz `DLV`/`TECO` değilse, biriken maliyet **Yarı Mamul (WIP)** olarak bilançoya alınır. |
| **Hesaplaşma (`KO88`)** | PP → CO → FI | Sipariş `DLV`/`TECO` olduğunda: `Fiili Maliyet - Standart Maliyet = Üretim Sapması (PRD)` → FI Gelir Tablosu ve CO-PA'ya aktarılır; sipariş bakiyesi sıfırlanır. |

---

## 5. Kritik SAP Tabloları ve T-Code'lar (PP)

| Tablo | Açıklama | Temel Anahtar / Alanlar |
| :--- | :--- | :--- |
| **`STKO` / `STPO`** | BOM Header / BOM Items | `STLTY`, `STLNR`, `IDNRK` (Bileşen Malzeme), `MENGE` |
| **`CRHD` / `CRCO`** | Work Center Header / Cost Center Assignment | `OBJID`, `ARBPL` (İş Yeri), `WERKS`, `KOSTL` |
| **`PLKO` / `PLPO`** | Routing Header / Operations | `PLNTY`, `PLNNR`, `VORNR` (Operasyon No), `ARBID` |
| **`PLAF`** | Planned Orders (MRP Çıktısı) | `PLNUM`, `MATNR`, `PLWRK`, `GSMNG` (Planlanan Miktar) |
| **`AUFK`** | Order Master Data (Genel Sipariş Başlığı) | `AUFNR` (Sipariş No), `AUART` (Sipariş Türü - örn. `PP01`), `WERKS`, `BUKRS` |
| **`AFKO`** | Production Order Header Data (PP Özel) | `AUFNR`, `PLNBEZ` (Üretilen Malzeme), `GSTRP`/`GLTRP` (Başlangıç/Bitiş Tarihi) |
| **`AFPO`** | Production Order Item Data | `AUFNR`, `POSNR`, `MATNR`, `PSMNG` (Sipariş Miktarı), `WEMNG` (Teslim Alınan) |
| **`RESB`** | Material Reservations / Dependent Requirements | `RSNUM`, `RSPOS`, `MATNR`, `BDMNG` (İhtiyaç), `ENMNG` (Çekilen) |

| T-Code | İşlev | T-Code | İşlev |
| :--- | :--- | :--- | :--- |
| **`CS01` / `CS03`** | BOM Oluştur / Görüntüle | **`MD01N`** | S/4HANA MRP Live Çalıştırma |
| **`CR01` / `CA01`** | Work Center / Routing Oluştur | **`MD04`** | Stok / İhtiyaç Listesi (Dinamik MRP Ekranı) |
| **`C223`** | Production Version Bakımı | **`CO01` / `CO03`** | Production Order Oluştur / Görüntüle |
| **`CO11N`** | Operasyon Bazlı Üretim Teyidi | **`COOIS`** | Üretim Siparişi Bilgi Sistemi (Toplu Rapor) |
| **`KO88`** | Üretim Siparişi Hesaplaşması (Settlement) | **`CK11N`** | Standart Ürün Maliyet Hesabı |

---

## 🧭 Navigasyon

| ⬅️ Önceki | 🏠 Modül Ana Sayfası | Sonraki Modül ➡️ |
| :--- | :---: | ---: |
| [03 - SD Satış ve Dağıtım](./03-sd-satis-dagitim.md) | [03 - Temel Modüller](./README.md) | [04 - ABAP ve Geliştirme Ortamı](../04-ABAP-ve-Gelistirme-Ortami/README.md) |
