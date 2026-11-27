# 02 — SAP Terminolojisi, Veri Türleri ve Sistem Peyzajı (Landscape)

SAP ekosisteminde çalışırken karşılaşılan kavramlar, klasik yazılım geliştirme dünyasındaki karşılıklarıyla eşleştirildiğinde çok daha hızlı anlaşılır. Bu doküman; **Client (Mandant)** yapısını, SAP'deki **veri türlerini**, **T-Code** mantığını, **3-Tier System Landscape + Transport Management (STMS)** akışını ve **SAP GUI vs. Fiori** ayrımını teknik derinlikle açıklar.

---

## 1. Client (Mandant) Kavramı

SAP'de **Client (Mandant)**, tek bir SAP sistemi ve tek bir veritabanı içinde yer alan **en üst düzey mantıksal izolasyon (multi-tenancy) birimidir**.

- Her Client, 3 haneli bir numarayla tanımlanır (örneğin `100`, `200`, `500`).
- Veritabanı seviyesinde, iş verisi tutan neredeyse tüm tabloların **ilk birincil anahtar (Primary Key) sütunu `MANDT`** (veya `ACDOCA`'da `RCLNT`) alanıdır.
- Bir kullanıcı `500` numaralı Client'a giriş yaptığında, SAP veritabanı arayüzü (Open SQL / ABAP SQL) çalıştırılan her sorguya otomatik olarak `WHERE MANDT = '500'` koşulunu ekler. Böylece bir Client'taki kullanıcı başka bir Client'ın verisini göremez.

### Client-Dependent vs. Client-Independent (Cross-Client) Ayrımı

| Özellik | Client-Dependent (Client Bağımlı) | Client-Independent (Cross-Client) |
| :--- | :--- | :--- |
| **Tabloda `MANDT` Sütunu** | **Vardır** (İlk PK alanı) | **Yoktur** |
| **Kapsam** | Yalnızca oturum açılan Client'ı etkiler | Sistemdeki **tüm Client'ları** etkiler |
| **Örnekler** | Ana veriler (`MARA`, `BUT000`), işlem verileri (`ACDOCA`, `VBAK`), çoğu SPRO uyarlaması (`T001`) | ABAP programları, Data Dictionary (`DDIC`) tablo tanımları, CDS View'lar, Fiori uygulamaları |
| **Transport Türü** | Customizing Request (uyarlamalar için) | Workbench Request |

> **Standart SAP Client'ları:** `000` (SAP referans Client — asla doğrudan iş yapılmaz), `001` (şablon kopya), müşteri sistemlerinde yaygın olarak `100` (DEV Customizing), `110` (DEV Unit Test), `300` (QAS), `500` (PRD).

---

## 2. SAP'de Veri Türleri (Data Categories)

SAP veritabanındaki tüm tablolar ve nesneler, değişim sıklığı ve sistemdeki rolüne göre **4 ana kategoriye** ayrılır:

| Veri Türü | Tanım ve Özellikler | Değişim Sıklığı | Gerçek SAP Tablo & T-Code Örnekleri |
| :--- | :--- | :--- | :--- |
| **1. Master Data (Ana Veri)** | İş süreçlerinin temel varlıklarıdır (Müşteri, Tedarikçi, Malzeme, Hesap Planı). Birden fazla modül tarafından ortak kullanılır. | Düşük / Orta | Malzeme: `MARA`, `MARC`, `MARD` (`MM01/02/03`)<br/>İş Ortağı: `BUT000` (`BP`)<br/>Ana Hesap: `SKA1`, `SKB1` (`FS00`) |
| **2. Transactional Data (İşlem / Hareket Verisi)** | Günlük iş olaylarını temsil eder. Her zaman Ana Veri ve Organizasyonel birimlere referans verir; zaman damgalıdır ve hacmi çok yüksektir. | **Çok Yüksek** | Satış Siparişi: `VBAK`, `VBAP` (`VA01`)<br/>Satınalma Siparişi: `EKKO`, `EKPO` (`ME21N`)<br/>Malzeme Belgesi: `MATDOC` (`MIGO`)<br/>Muhasebe Belgesi: `BKPF`, `ACDOCA` (`FB03`) |
| **3. Configuration / Customizing Data (Uyarlama Verisi)** | Sistemin iş kurallarını ve davranışını belirleyen parametrelerdir. **`SPRO`** (IMG) üzerinden tanımlanır ve DEV'den PRD'ye taşınır. | Çok Düşük (Proje/Değişiklik bazlı) | Şirket Kodları: `T001` (`OX02`)<br/>Belge Türleri: `T003` (`OBA7`)<br/>Stok Hareket Türleri: `T156` (`OMJJ`) |
| **4. Repository / Workbench Data** | Sistemin kaynak kodları, ekranları, tablo yapıları ve API'leridir. Cross-client'tır. | Geliştirme döngüsüne bağlı | ABAP Programları (`SE38`), Sınıflar (`SE24`), DDIC (`SE11`), CDS View'lar (Eclipse ADT) |

### Veri İlişkisi Özeti

> **Formül:** `Configuration Data (Kurallar)` + `Master Data (Kim / Ne)` → **`Transactional Data (Ne Oldu?)`**
>
> *Örnek:* `1000` Şirket Kodu (Customizing) üzerinde `M-450` malzemesi (Master Data) için `T-900` tedarikçisinden (Master Data) 500 adet satınalma siparişi `4500018291` (Transactional Data) oluşturulur.

---

## 3. T-Code (Transaction Code) Mantığı

**T-Code (İşlem Kodu)**, SAP içinde belirli bir ABAP programını ve başlangıç ekranını (Dynpro) doğrudan çalıştıran kısa koddur. Teknik olarak `TSTC` tablosunda `T-Code → Program Adı + Ekran No` eşleştirmesi tutulur.

### İsimlendirme Konvansiyonu

Çoğu standart SAP işlem kodunda son rakamlar CRUD mantığını yansıtır:
- **`01`** → Create (Oluştur): `VA01` (Satış Siparişi Oluştur), `MM01` (Malzeme Oluştur), `XK01` / `BP`
- **`02`** → Change (Değiştir): `VA02`, `MM02`
- **`03`** → Display (Görüntüle): `VA03`, `MM03`, `FB03`
- **`N` eki** → EnjoySAP (Yeni nesil ekran): `ME21N`, `ME22N`, `ME23N`

### Komut Satırı (OK-Code) Önekleri

| Komut | İşlevi |
| :--- | :--- |
| `/n<tcode>` | Mevcut oturumu kapatıp yeni T-Code'u açar (ör. `/nSE11`) |
| `/o<tcode>` | Mevcut ekranı koruyarak yeni pencerede açar (ör. `/oST22`) |
| `/h` | Çalışan ekranda **ABAP Debugger**'ı aktif eder |
| `/nend` | Onay sorarak SAP oturumunu kapatır |
| `/nex` | Onay sormadan tüm pencereleri anında kapatır |

### Teknik Uzmanlar İçin Temel T-Code Listesi

| T-Code | Kategori | Görevi |
| :--- | :--- | :--- |
| `SPRO` | Uyarlama | SAP Project Reference Object — Tüm sistem konfigürasyon ağacı (IMG) |
| `SE11` | Geliştirme | ABAP Data Dictionary (Tablolar, Yapılar, Veri Elemanları, View'lar) |
| `SE16N` | Veri Analizi | Veritabanı tablo içeriğini filtreleyerek görüntüleme |
| `SE80` | Geliştirme | Object Navigator (Paketler, Programlar, Fonksiyon Grupları, Sınıflar) |
| `ST22` | Hata Analizi | ABAP Runtime Errors (Short Dump inceleme) |
| `SM37` | Operasyon | Arka plan işlerini (Background Jobs) izleme ve yönetme |
| `SM12` | Operasyon | Veritabanı/Uygulama kilit kayıtlarını (Lock Entries) görüntüleme |
| `SU53` | Yetki | Son başarısız yetki kontrolünün (Authorization Object) analizi |
| `SE09` / `SE10` | Transport | Transport Request oluşturma, yönetme ve serbest bırakma (Release) |
| `STMS` | Transport | Transport Management System — Sistemler arası taşıma kuyruğu |

---

## 4. 3-Tier SAP System Landscape (DEV → QAS → PRD) ve STMS

Kurumsal bir SAP ortamında canlı sistemde (`PRD`) doğrudan kod yazmak veya uyarlama (`SPRO`) yapmak **kesinlikle yasaktır** (sistem seviyesinde `SCC4` ve `SE06` ile kilitlidir). Tüm değişiklikler kontrollü bir 3 katmanlı peyzajdan geçer:

```mermaid
flowchart LR
    subgraph DEV["DEV — Geliştirme Sistemi"]
        D100["Client 100: Customizing ve ABAP Dev"]
        D110["Client 110: Unit Test (SCC1)"]
        D100 -. "Local Copy" .-> D110
    end

    subgraph QAS["QAS — Kalite ve Test Sistemi"]
        Q300["Client 300: Integration Test ve UAT"]
    end

    subgraph PRD["PRD — Canlı (Production) Sistemi"]
        P500["Client 500: Gerçek İş Operasyonları"]
    end

    TR["Transport Request (SE09): Workbench / Customizing"]
    DIR[("/usr/sap/trans (Cofile ve Datafile)")]

    D100 -- "1. Release TR" --> TR
    TR -- "2. Export" --> DIR
    DIR -- "3. STMS Import" --> Q300
    Q300 -- "4. UAT Onayı + STMS Import" --> P500

    style DEV fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    style QAS fill:#fff8e1,stroke:#f57f17,stroke-width:2px
    style PRD fill:#ffebee,stroke:#c62828,stroke-width:2px
```

### Transport Management System (STMS) Nasıl Çalışır?

Yazılım mühendisliği açısından **Transport Request (TR)**, bir **Git Commit + Immutable Release Artifact** paketine benzetilebilir:

1. **Kayıt (Capture):** Bir geliştirici ABAP kodu yazdığında (**Workbench Request**) veya fonksiyonel danışman `SPRO` ayarı yaptığında (**Customizing Request**), SAP değişikliği bir TR numarası altına (ör. `DEVK904812`) kaydeder.
2. **Release (`SE09`/`SE10`):** Geliştirme bittiğinde önce alt görev (Task), ardından ana Request serbest bırakılır. Bu işlem işletim sistemi düzeyinde paylaşılan `/usr/sap/trans` dizinine iki dosya yazar:
   - **Cofile (`K904812.DEV`):** Taşıma komutları ve meta veriler.
   - **Datafile (`R904812.DEV`):** Taşınacak gerçek kod veya tablo verileri.
3. **Import (`STMS`):** Basis ekibi (veya ChaRM / CI-CD otomasyonu) `STMS` üzerinden ilgili Request'i önce `QAS` kuyruğundan içeri alır.
4. **UAT ve Canlıya Geçiş:** İş birimleri `QAS` ortamında test onayı verdikten sonra **aynı değişmez paket** `PRD` sistemine import edilir.

> **Not:** Master Data ve Transactional Data **asla Transport Request ile taşınmaz**. Bunlar her sistemde iş süreçleriyle, veri göçü araçlarıyla (S/4HANA Migration Cockpit — `LTMC`/Fiori) veya arayüzlerle oluşturulur.

---

## 5. Kullanıcı Arayüzü Evrimi: SAP GUI vs. SAP Fiori Launchpad

SAP kullanıcı deneyimi, masaüstü istemci tabanlı klasik **SAP GUI**'den modern web/mobil tabanlı **SAP Fiori**'ye evrilmiştir. S/4HANA projelerinde her iki arayüz de bir arada (hibrit) kullanılabilir; ancak son kullanıcılar için hedef arayüz Fiori'dir.

| Özellik | SAP GUI (Classic) | SAP Fiori Launchpad (Modern) |
| :--- | :--- | :--- |
| **Teknoloji & Protokol** | Masaüstü uygulaması, DIAG protokolü, ABAP Dynpro ekranları | Web tarayıcısı, **SAPUI5 (HTML5/JS)**, **OData v2/v4**, RESTful ABAP (RAP) |
| **Tasarım Felsefesi** | **Fonksiyon odaklı (Function-centric):** Tek bir T-Code onlarca sekme ve yüzlerce alan içerir | **Rol ve görev odaklı (Role-based):** Kullanıcı sadece kendi işine özel sade karolar (Tiles) görür |
| **Cihaz Desteği** | Yalnızca Windows/macOS/Java masaüstü | Responsive: Masaüstü, tablet ve mobil cihazlar |
| **Örnek Ekran** | `ME21N` (Satınalma Siparişi Oluştur) — karmaşık çoklu sekme | **Manage Purchase Orders (`F0842A`)** — filtreli liste, KPI kartları, tek tıkla onay |
| **Kimler Kullanır?** | Basis, ABAP geliştiricileri (bazı araçlar), ileri düzey süper kullanıcılar | Son kullanıcılar, yöneticiler, onay mekanizmaları, analitik dashboard kullanıcıları |

---

## 🔗 Navigasyon

- ⬅️ **Önceki Konu:** [01 — Monolitik ERP vs. Mikroservis Mimarisi](./01-monolit-vs-mikroservis.md)
- ⬆️ **Modül Ana Sayfası:** [01 — ERP ve SAP Temelleri](./README.md)
- ➡️ **Sonraki Konu:** [03 — SAP Organizasyonel Yapıları (Enterprise Structure)](./03-organizasyonel-yapilar.md)
