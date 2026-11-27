# 02 — MM: Malzeme Yönetimi ve Satınalma

**MM (Materials Management)** modülü, bir işletmenin tedarik zincirinin giriş kapısıdır. Hammadde, yarı mamul, mamul ve hizmetlerin tanımlanması (Ana Veri), ihtiyaçların belirlenmesi (MRP), tedarikçilerden satın alınması (Purchasing), depolara kabulü ve stok takibi (Inventory Management) ile tedarikçi faturalarının doğrulanması (Invoice Verification) süreçlerini yönetir.

---

## 1. Material Master (Malzeme Ana Verisi)

SAP'de bir malzeme tek bir yerde tanımlanır ancak **organizasyonel seviyelere göre bölünmüş görünümler (Views)** halinde saklanır. Bu tasarım sayesinde aynı malzeme, İstanbul fabrikasında `Standart Fiyat (S)` ile değerlenirken İzmir fabrikasında `Hareketli Ortalama Fiyat (V)` ile değerlenebilir.

```mermaid
flowchart TD
    MARA["MARA (Client Seviyesi)<br/>Temel Veriler: MATNR, MTART, MEINS<br/>Tüm şirket için ortak"]
    MAKT["MAKT<br/>Malzeme Tanımları (Dil Bazlı: TR, EN)"]
    MARC["MARC (Plant / Üretim Yeri Seviyesi)<br/>MRP, Satınalma Grubu, Üretim Verileri<br/>WERKS bazlı"]
    MBEW["MBEW (Valuation Area / Değerleme Seviyesi)<br/>Valuation Class (BKLAS), Fiyat Kontrolü (S/V),<br/>Standart/Ortalama Fiyat"]
    MARD["MARD (Storage Location / Depo Yeri Seviyesi)<br/>Depo Bazlı Stok Miktarları (LGORT)<br/>S/4HANA'da MATDOC üzerinden sanal/hibrit"]
    MVKE["MVKE (Sales Org / Satış Seviyesi)<br/>VKORG, VTWEG, Satış Birimi, Hesap Atama Grubu"]

    MARA --> MAKT
    MARA --> MARC
    MARA --> MBEW
    MARA --> MVKE
    MARC --> MARD
```

### Yaygın Malzeme Türleri (`MARA-MTART`)
- **`ROH` (Raw Material):** Hammadde — Satın alınır, satılmaz, üretime girer.
- **`HALB` (Semifinished Product):** Yarı Mamul — Hem üretilebilir hem satın alınabilir.
- **`FERT` (Finished Product):** Mamul — Şirket içinde üretilir ve müşterilere satılır.
- **`HAWA` (Trading Goods):** Ticari Mal — Satın alınır ve işlenmeden doğrudan satılır.
- **`DIEN` (Services):** Hizmet — Fiziksel stoku tutulmayan danışmanlık, nakliye gibi kalemler.

> **Önemli T-Code'lar:** `MM01` (Oluştur), `MM02` (Değiştir), `MM03` (Görüntüle), `MM60` (Malzeme Listesi). S/4HANA'da `MATNR` alan uzunluğu 18 karakterden **40 karaktere** çıkarılmıştır.

---

## 2. Business Partner (BP) Mimarisi

SAP ECC'de satıcılar (`XK01`/`MK01` → `LFA1`/`LFB1`/`LFM1`) ve müşteriler (`XD01`/`VD01` → `KNA1`/`KNB1`/`KNVV`) tamamen ayrı ana veri nesneleriydi. Aynı firma hem tedarikçiniz hem müşteriniz olduğunda iki ayrı kayıt açılırdı.

**SAP S/4HANA'da Business Partner (`BP` T-Code) tek zorunlu giriş noktasıdır.**
- Ana veri önce `BUT000` tablosunda bir **BP** olarak oluşturulur.
- Ardından bu BP'ye **BP Role**'ler atanır:
  - `FLVN00` (FI Vendor — Şirket kodu finansal verileri → `LFB1`)
  - `FLVN01` (MM Supplier — Satınalma organizasyonu verileri → `LFM1`)
  - `FLCU00` / `FLCU01` (FI/SD Customer rolleri → `KNB1` / `KNVV`)
- Arka planda **CVI (Customer-Vendor Integration)** mekanizması, BP'de yapılan değişiklikleri klasik `LFA1`/`KNA1` tablolarıyla otomatik senkronize eder.

---

## 3. Satınalma Süreci (Purchasing) ve Temel Tablolar

Satınalma süreci bir iç taleple başlar, tedarikçi sözleşmesi/siparişiyle resmileşir ve mal kabul + fatura doğrulama ile kapanır.

| Aşama | Belge | T-Code | Temel Tablolar | Açıklama |
| :--- | :--- | :---: | :--- | :--- |
| **1. İhtiyaç** | Purchase Requisition (PR - SAT) | `ME51N` | `EBAN` | İç birimlerin veya MRP'nin oluşturduğu satınalma talebi |
| **2. Teklif** | Request for Quotation (RFQ) | `ME41` / `ME47` | `EKKO` / `EKPO` | Tedarikçilerden fiyat teklifi toplama ve kıyaslama (`ME49`) |
| **3. Sipariş** | Purchase Order (PO - SAS) | `ME21N` | `EKKO` (Başlık), `EKPO` (Kalem), `EKET` (Termin) | Tedarikçiye gönderilen yasal bağlayıcılığı olan sipariş |
| **4. Bilgi Kaydı** | Purchasing Info Record (PIR) | `ME11` | `EINA` / `EINE` | Malzeme + Tedarikçi bazında fiyat, teslim süresi ve koşul hafızası |
| **5. Mal Kabul** | Goods Receipt (GR) | `MIGO` | `MATDOC` | Fiziksel malın depoya alınması (Movement Type `101`) |
| **6. Fatura** | Logistics Invoice Verification (LIV) | `MIRO` | `RBKP` / `RSEG` | **3-Way Match** (PO ↔ GR ↔ Fatura) kontrolü ile satıcı faturasının işlenmesi |

---

## 4. Stok Yönetimi (Inventory Management) ve `MATDOC`

SAP ECC'de malzeme hareketleri `MKPF` (başlık) ve `MSEG` (kalem) tablolarında, toplam stoklar ise `MARD`, `MCHB`, `MKOL` gibi 26 farklı toplam/hibrit tabloda tutuluyordu. Bu durum yüksek hacimli depolarda ciddi tablo kilitlenmelerine (database locks) neden olurdu.

**SAP S/4HANA ile tüm stok hareketleri tek bir `MATDOC` tablosunda birleştirilmiştir:**
- `INSERT-only` mimarisiyle çalışır (kayıt güncellenmez, yeni hareket satırı eklenir; kilitlenme minimuma iner).
- Eski `MKPF`, `MSEG`, `MARD` gibi tablolar uyumluluk için **CDS Compatibility Views** üzerinden `MATDOC`'tan anlık okunur.

### Kritik Hareket Türleri (Movement Types — `BWART`)

| Movement Type | Açıklama | Stok Etkisi | Finansal Etki (Muhasebe Kaydı) |
| :---: | :--- | :---: | :--- |
| **101** | Satınalma Siparişine (PO) veya Üretim Siparişine Mal Girişi | `+` Stok Artışı | Stok Hesabı **Borç** / GR-IR (veya Üretim Değişim) **Alacak** |
| **102** | 101 Mal Girişinin İptali (Ters Kayıt) | `-` Stok Azalışı | 101 kaydının tam tersi |
| **201** | Masraf Yerine (Cost Center) Mal Çıkışı (Tüketim) | `-` Stok Azalışı | Gider Hesabı (CO Masraf Yeri) **Borç** / Stok Hesabı **Alacak** |
| **261** | Üretim Siparişine (Production Order) Hammadde Çıkışı | `-` Stok Azalışı | Üretim Sarf Gideri (Üretim Siparişi) **Borç** / Hammadde Stoku **Alacak** |
| **301 / 311** | Plant'ler Arası (`301`) / Depolar Arası (`311`) Transfer | Nötr (Yer Değişimi) | `311`: Muhasebe kaydı oluşmaz / `301`: Farklı değerleme alanıysa oluşur |
| **561** | İlk Stok Yükleme (Go-Live Açılış Stoğu) | `+` Stok Artışı | Stok Hesabı **Borç** / İlk Stok Açılış Hesabı **Alacak** |
| **601** | Satış Siparişi / Teslimat İçin Müşteriye Mal Çıkışı (PGI) | `-` Stok Azalışı | Satılan Malın Maliyeti - SMM (`COGS`) **Borç** / Mamul Stoku **Alacak** |

---

## 5. MM–FI Otomatik Hesap Tayini (`OBYC`)

Kullanıcı `MIGO` ekranında bir mal girişi yaptığında muhasebe hesap numarası girmez. SAP, arka planda **OBYC** konfigürasyon tablosu (`T030`) üzerinden doğru Defter-i Kebir (G/L) hesaplarını deterministik olarak bulur.

```mermaid
flowchart LR
    MIGO["MIGO Hareketi<br/>(Örn: 101 Mal Girişi)"]
    VAL["Valuation Area (Plant)<br/>→ Valuation Grouping Code"]
    MAT["Material Master (MBEW)<br/>→ Valuation Class<br/>(Örn: 3000 Hammadde, 7920 Mamul)"]
    MOV["Movement Type (101)<br/>→ Transaction Key<br/>(BSX, WRX, GBB, PRD)"]
    OBYC{{"OBYC (T030)<br/>Hesap Tayin Motoru"}}
    GL["Otomatik G/L Hesapları<br/>BSX → 150.01 Hammadde Stoku<br/>WRX → 327.01 GR/IR Ara Hesabı"]

    MIGO --> VAL & MAT & MOV
    VAL & MAT & MOV --> OBYC
    OBYC --> GL
```

### Temel `OBYC` İşlem Anahtarları (Transaction Keys)
- **`BSX` (Inventory Posting):** Bilanço stok hesabı (Hammadde `150`, Yarı Mamul `151`, Mamul `152`, Ticari Mal `153`).
- **`WRX` (GR/IR Clearing Account):** Mal kabul ile fatura doğrulama arasındaki geçici köprü hesabı.
- **`GBB` (Offsetting Entry for Inventory Posting):** Stok karşılık hesapları. *Account Modifier* ile alt kırılıma ayrılır:
  - `GBB-VBR`: Masraf yerine (`201`) veya üretime (`261`) sarf gideri.
  - `GBB-VAX` / `GBB-VAY`: Satış teslimatı (`601`) Satılan Malın Maliyeti (COGS).
  - `GBB-BSA`: İlk stok yükleme (`561`) karşılık hesabı.
- **`PRD` (Price Differences):** Standart fiyat (`S`) ile izlenen malzemede PO fiyatı ile standart fiyat arasındaki farkın atıldığı hesap.

### Örnek Muhasebe Akışı (P2P — 100 TL Hammadde Alımı, %20 KDV)
1. **Mal Girişi (`MIGO` — Movement Type `101`):**
   - **Borç (Dr):** `150 Hammadde Stoku` (`BSX`) — `100,00 TL`
   - **Alacak (Cr):** `327 GR/IR Ara Hesabı` (`WRX`) — `100,00 TL`
2. **Fatura Doğrulama (`MIRO`):**
   - **Borç (Dr):** `327 GR/IR Ara Hesabı` (`WRX`) — `100,00 TL` *(Ara hesap sıfırlanır)*
   - **Borç (Dr):** `191 İndirilecek KDV` — `20,00 TL`
   - **Alacak (Cr):** `320 Satıcılar (Tedarikçi Cari)` — `120,00 TL`

---

## 6. MM Perspektifinden MRP Temelleri

MRP (Material Requirements Planning), hem PP hem MM modülünü ilgilendiren kritik bir planlama motorudur. Dışarıdan tedarik edilen malzemeler (Procurement Type `F` — `MARC-BESKZ`) için MRP:
- **Tüketim Bazlı Planlama (Consumption-Based Planning — `VB` Reorder Point):** Stok belirli bir emniyet/yeniden sipariş noktasının altına düştüğünde otomatik **Purchase Requisition (`EBAN`)** üretir.
- **Malzeme İhtiyaç Planlaması (`PD`):** Satış siparişleri veya üretim BOM'larından gelen taleplere göre net ihtiyacı hesaplar ve teslim süresi (`MARC-PLIFZ`) kadar geriye giderek tedarik önerisi oluşturur.

---

## 7. Sık Kullanılan T-Code'lar (MM)

| T-Code | İşlev | T-Code | İşlev |
| :--- | :--- | :--- | :--- |
| **`MM01` / `MM03`** | Malzeme Ana Verisi Oluştur / Görüntüle | **`MIGO`** | Tüm Stok Hareketleri (GR, GI, Transfer, İptal) |
| **`BP`** | Business Partner (Tedarikçi / Müşteri) Bakımı | **`MIRO`** | Lojistik Fatura Doğrulama |
| **`ME51N`** | Satınalma Talebi (PR) Oluşturma | **`MMBE`** | Malzeme Stok Genel Bakış (Plant / Depo / Parti) |
| **`ME21N` / `ME23N`** | Satınalma Siparişi (PO) Oluştur / Görüntüle | **`MB51`** | Malzeme Hareket Belgesi Listesi (`MATDOC` raporu) |
| **`ME2M` / `ME2N`** | Malzeme / Belge Bazında PO Raporlama | **`OBYC`** | MM–FI Otomatik Hesap Tayini Konfigürasyonu |

---

## 🧭 Navigasyon

| ⬅️ Önceki | 🏠 Modül Ana Sayfası | Sonraki ➡️ |
| :--- | :---: | ---: |
| [01 - FI/CO Finans ve Maliyet](./01-fi-co-finans-maliyet.md) | [03 - Temel Modüller](./README.md) | [03 - SD Satış ve Dağıtım](./03-sd-satis-dagitim.md) |
