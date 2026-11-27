# 03 — SAP Organizasyonel Yapıları (Enterprise Structure)

**Enterprise Structure (Kurumsal Yapı)**, gerçek dünyadaki bir şirketin veya holdingin hukuki, finansal, lojistik, üretim ve satış organizasyonunun SAP veritabanındaki dijital iskeletidir.

Bir SAP projesinde verilecek **en kritik mimari karar** Enterprise Structure tasarımıdır. Çünkü canlıya geçildikten ve işlem verisi (`ACDOCA`, `MATDOC`, `VBAK`) birikmeye başladıktan sonra bir `Company Code` veya `Plant` yapısını değiştirmek neredeyse imkânsızdır ve çok yüksek maliyetli bir yeniden yapılandırma (SLO / Landscape Transformation) gerektirir.

---

## 1. Temel Organizasyonel Birimler

Her bir organizasyonel birim, SAP'de belirli bir modülün sorumluluğundadır, teknik bir **alan adına (Field Name)** ve bir **uyarlama tablosuna** karşılık gelir:

| Organizasyonel Birim | Teknik Alan | Tablo | Ana Modül | Mühendislik & İş Tanımı |
| :--- | :---: | :---: | :---: | :--- |
| **Client (Mandant)** | `MANDT` | `T000` | Basis / Tüm | Sistemdeki en üst ticari ve mantıksal veri izolasyon sınırı (Holding / Grup seviyesi). |
| **Operating Concern** | `ERKRS` | `TKEB` | CO-PA | Kârlılık Analizi için en üst yönetim raporlama birimi. Birden fazla Controlling Area'yı kapsayabilir. |
| **Controlling Area** | `KOKRS` | `TKA01` | CO | Yönetim muhasebesi (maliyet merkezleri, iç siparişler, ürün maliyetleme) alanı. |
| **Company Code** | `BUKRS` | `T001` | **FI** | **Bağımsız tüzel kişilik (Şirket).** Yasal Bilanço (Balance Sheet) ve Gelir Tablosu (P&L) bu seviyede üretilir. |
| **Plant (Üretim Yeri / Tesis)** | `WERKS` | `T001W` | **LO / MM / PP** | Fiziksel veya mantıksal operasyon tesisi (Fabrika, Dağıtım Merkezi, Şube). **Stok değerleme (Valuation) ve MRP** bu seviyede çalışır. |
| **Storage Location (Depo Yeri)** | `LGORT` | `T001L` | MM | Bir Plant içindeki fiziksel stok alt bölümü (Hammadde, Yarı Mamul, Mamul, Karantina). |
| **Sales Organization** | `VKORG` | `TVKO` | **SD** | Ürün ve hizmetlerin satışından hukuken sorumlu ticari birim. |
| **Distribution Channel** | `VTWEG` | `TVTW` | SD | Ürünlerin müşteriye ulaşma kanalı (Toptan, Bayi, E-Ticaret, İhracat). |
| **Division (Bölüm)** | `SPART` | `TSPA` | SD | Ürün veya hizmet grubu (Binek Araç, Yedek Parça, Servis). |
| **Purchasing Organization** | `EKORG` | `T024E` | **MM** | Tedarikçilerle fiyat ve sözleşme pazarlığı yapan satınalma birimi. |

> **Sales Area (Satış Alanı) Formülü:** SAP SD'de her satış belgesi mutlaka bir **Sales Area** kombinasyonuna bağlıdır:
> `Sales Area = Sales Organization (VKORG) + Distribution Channel (VTWEG) + Division (SPART)`

---

## 2. Hiyerarşi ve Kardinalite (Cardinality) Kuralları

Organizasyonel birimler arasındaki ilişkiler (Assignment — `SPRO > Enterprise Structure > Assignment`) kesin veritabanı kardinalite kurallarına tabidir:

| Üst Birim (Parent) | Alt Birim (Child) | Kardinalite | Kritik Teknik Kural |
| :--- | :--- | :---: | :--- |
| **Client** | Operating Concern / Controlling Area / Company Code | `1 : N` | Tek Client altında birden fazla şirket yer alabilir. |
| **Operating Concern** | Controlling Area | `1 : N` | Birden fazla Controlling Area aynı Operating Concern'e bağlanabilir. |
| **Controlling Area** | Company Code | `1 : N` | Aynı Hesap Planı (Chart of Accounts) ve Mali Yıl Varyantını paylaşan şirketler tek Controlling Area altında birleşebilir (**Cross-Company Cost Accounting**). |
| **Company Code** | Plant | `1 : N` | **Bir Plant yalnızca TEK bir Company Code'a bağlı olabilir.** |
| **Plant** | Storage Location | `1 : N` | `LGORT` kodu Plant içinde tekildir (farklı Plant'lerde aynı `0001` kodu kullanılabilir). |
| **Company Code** | Sales Organization | `1 : N` | **Bir Sales Organization yalnızca TEK bir Company Code'a bağlı olabilir.** |
| **Sales Org + Dist. Channel** | Plant | `N : M` | Bir satış organizasyonu birden fazla tesisten (hatta başka şirket kodunun tesisinden — **Intercompany Sales**) mal satabilir. |
| **Purchasing Organization** | Company Code / Plant | `Esnek` | 3 farklı tasarım modeli vardır: **Merkezi (Cross-Company)**, **Şirket Bazlı**, **Tesis Bazlı (Plant-Specific)**. |

---

## 3. SAP Enterprise Structure Hiyerarşi Diyagramı

```mermaid
flowchart TD
    CL["Client (MANDT) — En Üst İzolasyon"]
    OC["Operating Concern (ERKRS) — CO-PA"]
    CA["Controlling Area (KOKRS) — CO"]

    CC1["Company Code 1000 (BUKRS) — Şirket A"]
    CC2["Company Code 2000 (BUKRS) — Şirket B"]

    P1["Plant 1100 (WERKS) — Fabrika 1"]
    P2["Plant 1200 (WERKS) — Fabrika 2"]
    SO1["Sales Org S200 (VKORG)"]
    PO1["Purchasing Org P000 (EKORG)"]

    SL1["Storage Loc 0001 (LGORT) — Hammadde"]
    SL2["Storage Loc 0002 (LGORT) — Mamul"]
    SA["Sales Area (VKORG + VTWEG + SPART)"]

    CL --> OC --> CA
    CA --> CC1
    CA --> CC2

    CC1 --> P1
    CC1 --> P2
    CC2 --> SO1

    P1 --> SL1
    P1 --> SL2
    SO1 --> SA

    PO1 -. "Plant Ataması (N:M)" .-> P1
    PO1 -. "Plant Ataması (N:M)" .-> P2
    SA -. "Teslimat Tesisi (N:M)" .-> P1

    style CL fill:#eceff1,stroke:#455a64,stroke-width:2px
    style CA fill:#f3e5f5,stroke:#6a1b9a,stroke-width:2px
    style CC1 fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    style CC2 fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    style P1 fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
    style P2 fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
    style SO1 fill:#fff3e0,stroke:#ef6c00,stroke-width:2px
    style PO1 fill:#fce4ec,stroke:#ad1457,stroke-width:2px
```

---

## 4. Gerçek Şirket Modellemesi: "Anadolu Otomotiv Holding A.Ş."

Soyut kavramları somutlaştırmak için Türkiye ve Avrupa'da faaliyet gösteren kurgusal bir sanayi grubunun (**Anadolu Otomotiv Holding A.Ş.**) SAP S/4HANA Enterprise Structure tasarımını inceleyelim.

### İş Gereksinimleri
- Holdingin Türkiye'de bir **Üretim Şirketi** (Bursa ve Kocaeli'de iki fabrika), bir **Pazarlama & Dağıtım Şirketi** ve Almanya'da bir **Avrupa Satış Şirketi** bulunmaktadır.
- Tüm Türkiye şirketleri aynı hesap planını (`TRCA`) ve para birimini (`TRY`) kullanarak konsolide maliyet takibi yapmak istemektedir.
- Hammadde alımları holding genelinde **merkezi satınalma** ile pazarlık edilmektedir; ancak Bursa fabrikasının yerel sarf malzeme alımları için kendi yerel satınalma birimi vardır.

### SAP Organizasyonel Eşleştirmesi

```mermaid
flowchart TD
    CL["Client 500 — Anadolu Otomotiv Holding (PRD)"]
    OC["Operating Concern: AOH1 (Global Kârlılık Analizi)"]
    CA["Controlling Area: AOH0 (Grup Maliyet Kontrolü — EUR/TRY)"]

    CC1["Company Code: 1000 — Anadolu Üretim A.Ş. (TRY)"]
    CC2["Company Code: 2000 — Anadolu Pazarlama A.Ş. (TRY)"]
    CC3["Company Code: 3000 — Anadolu Europe GmbH (EUR)"]

    P1["Plant: 1100 — Bursa Ana Fabrikası"]
    P2["Plant: 1200 — Kocaeli Yedek Parça Tesisi"]

    SL1["0001: Hammadde"]
    SL2["0002: Yarı Mamul"]
    SL3["0003: Mamul"]
    SL4["0099: Karantina"]

    SO2["Sales Org: S200 — Yurt İçi Satış (2000)"]
    SO3["Sales Org: S300 — Avrupa Satış (3000)"]

    PO0["Purch. Org: P000 — Merkezi Satınalma"]
    PO1["Purch. Org: P110 — Bursa Yerel Satınalma"]

    CL --> OC --> CA
    CA --> CC1
    CA --> CC2
    CA --> CC3

    CC1 --> P1
    CC1 --> P2
    P1 --> SL1
    P1 --> SL2
    P1 --> SL3
    P1 --> SL4

    CC2 --> SO2
    CC3 --> SO3

    PO0 -. "Tedarik" .-> P1
    PO0 -. "Tedarik" .-> P2
    PO1 -. "Yerel Alım" .-> P1
    SO2 -. "Sevkiyat (Intercompany)" .-> P1
    SO3 -. "İhracat Sevkiyatı" .-> P1
```

### Bu Yapının Veritabanı Tablolarına Yansıması

Anadolu Pazarlama (`2000`), Bayi kanalından (`10`) Binek Araç (`01`) satışı yaptığında ve ürün Bursa Fabrikası (`1100`) Mamul Deposundan (`0003`) çıktığında, SAP veritabanında oluşan anahtar sütunlar şunlardır:

| Tablo | Süreç | Kaydedilen Organizasyonel Anahtarlar |
| :--- | :--- | :--- |
| **`VBAK`** (Satış Siparişi Başlık) | Satış Siparişi (`VA01`) | `MANDT=500`, `VKORG=S200`, `VTWEG=10`, `SPART=01` |
| **`VBAP`** (Satış Siparişi Kalem) | Sevkiyat Tesisi Ataması | `WERKS=1100` (Üretim tesisi), `LGORT=0003` |
| **`MATDOC`** (Malzeme Belgesi) | Mal Çıkışı (`MIGO`) | `MANDT=500`, `BUKRS=1000`, `WERKS=1100`, `LGORT=0003` |
| **`ACDOCA`** (Universal Journal) | Muhasebe & Maliyet Kaydı | `RCLNT=500`, `RBUKRS=1000` (ve `2000` Intercompany), `KOKRS=AOH0` |

---

## 5. Tasarım İlkeleri ve Sık Yapılan Hatalar

1. **Gereksiz `Company Code` Açmayın:** Bir iş birimi bağımsız tüzel kişilik değilse (vergi numarası ve yasal bilançosu ayrı değilse) yeni bir `Company Code` değil, **Profit Center (Kâr Merkezi)** veya **Plant** olarak modellenmelidir.
2. **Stok Değerleme Sınırını (`Plant`) Doğru Çizin:** Bir malzemenin maliyeti (Standart Fiyat veya Hareketli Ortalama Fiyat) `Plant` seviyesinde tutulur. Farklı maliyet/MRP yönetimi gereken fiziksel lokasyonlar ayrı `Plant` olmalıdır.
3. **Merkezi vs. Yerel Satınalma Dengesi:** `EKORG` (Purchasing Org) şirket koduna bağlanmadan doğrudan birden fazla `Plant`'e atanırsa **Cross-Company (Merkezi) Satınalma** yapılabilir; bu sayede holding genelinde tek tedarikçi sözleşmesiyle hacim indirimi sağlanır.
4. **S/4HANA'da Controlling Area Yaklaşımı:** SAP S/4HANA'da **1 Controlling Area : N Company Code** yaklaşımı en iyi uygulamadır (Best Practice). Bu sayede Universal Journal (`ACDOCA`) üzerinde gerçek zamanlı grup raporlaması ve şirketler arası maliyet aktarımı sorunsuz çalışır.

---

## 🔗 Navigasyon

- ⬅️ **Önceki Konu:** [02 — SAP Terminolojisi, Veri Türleri ve Sistem Peyzajı](./02-sap-terminoloji-ve-veri-turleri.md)
- ⬆️ **Modül Ana Sayfası:** [01 — ERP ve SAP Temelleri](./README.md)
- ➡️ **Sonraki Modül:** [02 — SAP S/4HANA Mimarisi](../02-SAP-S4HANA-Mimarisi/README.md)
