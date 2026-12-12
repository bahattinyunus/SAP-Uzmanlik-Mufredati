<div align="center">

![SAP Uzmanlık Müfredatı Banner](assets/images/banner-hero.png)

# 🛠️ SAP Uzmanlık Müfredatı (S/4HANA, OO-ABAP, RAP, BTP & Fiori)

[![SAP S/4HANA](https://img.shields.io/badge/SAP-S%2F4HANA-008FD3?style=for-the-badge&logo=sap&logoColor=white)](02-SAP-S4HANA-Mimarisi/README.md)
[![ABAP Cloud](https://img.shields.io/badge/Language-OO--ABAP%20%2F%20Cloud-F59E0B?style=for-the-badge)](04-ABAP-ve-Gelistirme-Ortami/README.md)
[![RAP & OData V4](https://img.shields.io/badge/API-RAP%20%26%20OData_V4-10B981?style=for-the-badge)](05-Modern-SAP-RAP-BTP-Fiori/01-RAP-ve-OData/README.md)
[![SAP BTP & Fiori](https://img.shields.io/badge/Cloud-SAP%20BTP%20%26%20Fiori-6366F1?style=for-the-badge)](05-Modern-SAP-RAP-BTP-Fiori/02-BTP-ve-Fiori/README.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

**IT profesyonelleri, sistem mimarları ve yazılım geliştiriciler için sıfırdan ileri seviyeye yapılandırılmış açık kaynak SAP Ekosistemi, S/4HANA Mimarisi, Modern OO-ABAP, RAP, BTP ve Fiori UX mühendislik yol haritası.**

[📚 Müfredat Haritası](#-müfredat-haritası) • [🧪 Pratik Lablar](07-Pratik-Lablar-ve-Vaka-Calismalari/README.md) • [⚡ Cheatsheets & Mülakat](08-Cheatsheets-ve-Kariyer/README.md) • [📖 A-Z Sözlük](GLOSSARY.md) • [🤝 Katkıda Bulun](CONTRIBUTING.md)

</div>

---

> **Mühendislik Manifestosu:** Klasik yazılım geliştirme (Java, C++, .NET) veya modern bulut/web teknolojileri (Node.js, Go, Microservices) geçmişinden gelip dünyanın en büyük kurumsal ekosistemlerinden biri olan SAP dünyasına adım atanlar için özel olarak hazırlanmıştır. Bu repo menü veya ekran ezberletmek yerine **sistemin arkasındaki mühendislik felsefesini, veri mimarisini ve uçtan uca kurumsal akışları** öğretir.

---

## 📑 İçindekiler

1. [Müfredat Haritası](#-müfredat-haritası)
2. [Neden SAP? (Mikroservislere Karşı Kurumsal Monolit)](#1-neden-sap-mikroservislere-karşı-kurumsal-monolit)
3. [SAP S/4HANA ve Veritabanı Mimarisi](#2-sap-s4hana-ve-veritabanı-mimarisi)
4. [Temel Modüller ve Süreç Entegrasyonu](#3-temel-modüller-ve-süreç-entegrasyonu)
5. [Modern OO-ABAP, CDS ve AMDP Kültürü](#4-modern-oo-abap-cds-ve-amdp-kültürü)
6. [Modern SAP Stack: RAP, BTP ve Fiori](#5-modern-sap-stack-rap-btp-ve-fiori)
7. [Uçtan Uca Kurumsal Senaryolar (O2C & P2P)](#6-uçtan-uca-kurumsal-senaryolar-o2c--p2p)
8. [Kod Örnekleri ve Pratik Laboratuvarlar](#-kod-örnekleri-ve-pratik-laboratuvarlar)
9. [Çalışma Yol Haritası](#-çalışma-yol-haritası)
10. [Katkıda Bulunma ve Lisans](#-katkıda-bulunma-ve-lisans)

---

## 🗺️ Müfredat Haritası

| # | Modül | Odak Alanı | Öne Çıkan İçerikler |
| :---: | :--- | :--- | :--- |
| **01** | [**ERP ve SAP Temelleri**](01-ERP-ve-SAP-Temelleri/README.md) | Kurumsal Mimari & Terminoloji | [Monolit vs Mikroservis](01-ERP-ve-SAP-Temelleri/01-monolit-vs-mikroservis.md) • [Veri Türleri & STMS](01-ERP-ve-SAP-Temelleri/02-sap-terminoloji-ve-veri-turleri.md) • [Organizasyonel Yapılar](01-ERP-ve-SAP-Temelleri/03-organizasyonel-yapilar.md) |
| **02** | [**SAP S/4HANA Mimarisi**](02-SAP-S4HANA-Mimarisi/README.md) | HANA DB & Clean Core | [In-Memory & Columnar](02-SAP-S4HANA-Mimarisi/01-hana-in-memory-ve-columnar.md) • [Code-to-Data & ACDOCA](02-SAP-S4HANA-Mimarisi/02-code-to-data-ve-cds.md) • [Clean Core & RISE](02-SAP-S4HANA-Mimarisi/03-clean-core-ve-rise.md) |
| **03** | [**Temel Modüller & Entegrasyon**](03-Temel-Moduller-ve-Surec-Entegrasyonu/README.md) | FI/CO, MM, SD, PP | [FI/CO](03-Temel-Moduller-ve-Surec-Entegrasyonu/01-fi-co-finans-maliyet.md) • [MM](03-Temel-Moduller-ve-Surec-Entegrasyonu/02-mm-malzeme-yonetimi.md) • [SD](03-Temel-Moduller-ve-Surec-Entegrasyonu/03-sd-satis-dagitim.md) • [PP](03-Temel-Moduller-ve-Surec-Entegrasyonu/04-pp-uretim-planlama.md) |
| **04** | [**ABAP ve Geliştirme Ortamı**](04-ABAP-ve-Gelistirme-Ortami/README.md) | Modern OO-ABAP, CDS, AMDP | [Eclipse ADT & abapGit](04-ABAP-ve-Gelistirme-Ortami/01-adt-eclipse-ve-abapgit.md) • [Modern OO-ABAP](04-ABAP-ve-Gelistirme-Ortami/02-modern-oo-abap-rehberi.md) • [CDS & AMDP](04-ABAP-ve-Gelistirme-Ortami/03-cds-ve-amdp-derinlemesine.md) • [`examples/`](04-ABAP-ve-Gelistirme-Ortami/examples/) |
| **05** | [**Modern SAP: RAP, BTP & Fiori**](05-Modern-SAP-RAP-BTP-Fiori/README.md) | Bulut & Web Mimarisi | [RAP & OData V4](05-Modern-SAP-RAP-BTP-Fiori/01-RAP-ve-OData/README.md) • [SAP Fiori, UI5 & BTP CAP](05-Modern-SAP-RAP-BTP-Fiori/02-BTP-ve-Fiori/README.md) |
| **06** | [**Uçtan Uca Senaryolar**](06-Uctan-Uca-Senaryolar/README.md) | Gerçek Kurumsal Akışlar | [O2C (Order to Cash)](06-Uctan-Uca-Senaryolar/01-o2c-order-to-cash.md) • [P2P (Procure to Pay)](06-Uctan-Uca-Senaryolar/02-p2p-procure-to-pay.md) • [R2R & P2M](06-Uctan-Uca-Senaryolar/03-r2r-ve-p2m-senaryolari.md) |
| **07** | [**Pratik Lablar & Vaka Çalışmaları**](07-Pratik-Lablar-ve-Vaka-Calismalari/README.md) | Çözümlü Hands-On Görevler | [Lab 01: SQL/CDS](07-Pratik-Lablar-ve-Vaka-Calismalari/lab-01-siparis-tablo-analizi.md) • [Lab 02: OO-ABAP](07-Pratik-Lablar-ve-Vaka-Calismalari/lab-02-oo-abap-indirim-motoru.md) • [Lab 03: RAP](07-Pratik-Lablar-ve-Vaka-Calismalari/lab-03-ilk-rap-servisin.md) • [Lab 04: BTP CAP](07-Pratik-Lablar-ve-Vaka-Calismalari/lab-04-btp-cap-entegrasyon.md) |
| **08** | [**Cheatsheets & Kariyer**](08-Cheatsheets-ve-Kariyer/README.md) | Hızlı Başvuru & Mülakat | [80+ T-Code & Fiori](08-Cheatsheets-ve-Kariyer/01-tcode-ve-fiori-app-sozlugu.md) • [Tablo ER Haritası](08-Cheatsheets-ve-Kariyer/02-kritik-sap-tablolari-haritasi.md) • [30 Mülakat Sorusu](08-Cheatsheets-ve-Kariyer/03-mulakat-sorulari-ve-cevaplari.md) • [Sertifikasyon](08-Cheatsheets-ve-Kariyer/04-sertifikasyon-ve-ogrenme-kaynaklari.md) |
| **📖** | [**A-Z SAP Terimler Sözlüğü**](GLOSSARY.md) | 65+ Temel Kavram | `ACDOCA`, `BAdI`, `Clean Core`, `Delta Merge`, `EML`, `MATDOC`, `STMS`, `VDM`, `XSUAA` ve daha fazlası |

---

## 1. Neden SAP? (Mikroservislere Karşı Kurumsal Monolit)

Modern yazılım geliştiriciler genellikle dağıtık mimariler (Distributed Systems) ve izole veritabanları üzerinde çalışır. Ancak küresel bir üretim, perakende veya lojistik şirketini yönetirken **eventual consistency** kaynaklı finansal tutarsızlıklar kabul edilemez.

SAP, **"Single Source of Truth" (Tek Gerçeklik Kaynağı)** felsefesiyle çalışır. Bir satış temsilcisi sipariş girdiğinde:
- Depo stoğu anında rezerve edilir (**MM**),
- Üretim hattında eksik bileşen için malzeme ihtiyacı tetiklenir (**PP**),
- Mal çıkışı ve faturalama anında finansal muhasebe ve kârlılık kayıtları atomik olarak (**ACID / SAP LUW**) oluşur (**FI/CO**).

Farklı departmanlar aynı veritabanındaki ortak tabloları (`ACDOCA`, `MATDOC`) kendi iş süreçlerinin penceresinden okur.

> 📖 **Derinlemesine oku:** [01-ERP-ve-SAP-Temelleri/01-monolit-vs-mikroservis.md](01-ERP-ve-SAP-Temelleri/01-monolit-vs-mikroservis.md)

---

## 2. SAP S/4HANA ve Veritabanı Mimarisi

Eski nesil SAP R/3 (ECC) sistemleri; Oracle, MS SQL, IBM DB2 gibi disk tabanlı geleneksel RDBMS'ler üzerinde çalışırdı. Disk I/O ve satır bazlı taramalar kurumsal ölçekte darboğaz yarattığı için SAP kendi veritabanını geliştirdi: **SAP HANA (High-Performance Analytic Appliance)**.

![SAP R/3 vs S/4HANA Mimarisi](assets/images/s4hana-architecture.png)

### HANA'yı Devrimsel Yapan 3 Temel Mimari Özellik
- **In-Memory Computing (RAM Üzerinde Çalışma):** Aktif veriler SSD/HDD yerine doğrudan RAM'de tutulur; disk yalnızca kalıcılık (Savepoint & Redo Log) içindir.
- **Columnar Storage (Sütun Bazlı Depolama):** Veriler sütunlar halinde saklanır ve *Dictionary Encoding* ile yüksek oranda sıkıştırılır. Milyonlarca satırlık finansal tablodan sadece `KDV` sütununu toplamak milisaniyeler sürer.
- **Code-to-Data Paradigması (Code Pushdown):** Eski mimaride veriler DB'den Application Server'a çekilip (*Data-to-Code*) işlenirdi. HANA ile birlikte aggregation, join ve hesaplamalar **CDS Views** ve **AMDP** üzerinden doğrudan veritabanı katmanına indirildi.

> 📖 **Derinlemesine oku:** [02-SAP-S4HANA-Mimarisi/README.md](02-SAP-S4HANA-Mimarisi/README.md)

---

## 3. Temel Modüller ve Süreç Entegrasyonu

SAP'yi anlamak, kod yazmaktan önce şirket departmanlarının veri seviyesinde nasıl konuştuğunu anlamaktır.

![SAP Single Source of Truth ve Temel Modüller](assets/images/sap-modules-ecosystem.png)

| Modül Kodu | Açılımı | İşlevi ve IT Karşılığı | Kritik Tablolar |
| :--- | :--- | :--- | :--- |
| [**FI / CO**](03-Temel-Moduller-ve-Surec-Entegrasyonu/01-fi-co-finans-maliyet.md) | Financial Accounting & Controlling | Şirketin finansal defteri ve maliyet kontrol merkezi (GL, AP, AR, Kârlılık). | `ACDOCA`, `BKPF`, `SKA1` |
| [**MM**](03-Temel-Moduller-ve-Surec-Entegrasyonu/02-mm-malzeme-yonetimi.md) | Materials Management | Satın alma, tedarikçi yönetimi, depo ve stok hareketleri. | `MARA`, `EKKO`, `EKPO`, `MATDOC` |
| [**SD**](03-Temel-Moduller-ve-Surec-Entegrasyonu/03-sd-satis-dagitim.md) | Sales and Distribution | Müşteri yönetimi, fiyatlandırma, teslimat ve faturalama. | `VBAK`, `VBAP`, `LIKP`, `VBRK` |
| [**PP**](03-Temel-Moduller-ve-Surec-Entegrasyonu/04-pp-uretim-planlama.md) | Production Planning | Ürün ağaçları (BOM), iş merkezleri, MRP ve üretim emirleri. | `STKO`, `STPO`, `AFKO`, `AFPO` |

> 📖 **Derinlemesine oku:** [03-Temel-Moduller-ve-Surec-Entegrasyonu/README.md](03-Temel-Moduller-ve-Surec-Entegrasyonu/README.md)

---

## 4. Modern OO-ABAP, CDS ve AMDP Kültürü

ABAP (Advanced Business Application Programming), SAP'nin ana kurumsal dilidir. Günümüzde tamamen **Nesne Yönelimli (OO-ABAP)** ve **ABAP Cloud** standartlarında kullanılır. Kodlar artık eski `SE38` ekranlarından değil, **Eclipse ADT (ABAP Development Tools)** üzerinden **abapGit** ve **ABAP Unit** entegrasyonuyla geliştirilir.

**Modern bir OO-ABAP Sınıf (Class) Örneği:**

```abap
CLASS zcl_invoice_calculator DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS:
      constructor
        IMPORTING iv_amount   TYPE p
                  iv_currency TYPE waers,
      calculate_tax
        RETURNING VALUE(rv_tax) TYPE p.

  PRIVATE SECTION.
    DATA: mv_amount   TYPE p LENGTH 13 DECIMALS 2,
          mv_currency TYPE waers.
ENDCLASS.

CLASS zcl_invoice_calculator IMPLEMENTATION.
  METHOD constructor.
    mv_amount   = iv_amount.
    mv_currency = iv_currency.
  ENDMETHOD.

  METHOD calculate_tax.
    " %20 KDV hesaplaması
    rv_tax = mv_amount * '0.20'.
  ENDMETHOD.
ENDCLASS.
```

> 💻 **Daha fazlası (ABAP Unit testleri, CDS View Entity ve AMDP örnekleri):** [04-ABAP-ve-Gelistirme-Ortami/examples/](04-ABAP-ve-Gelistirme-Ortami/examples/)

---

## 5. Modern SAP Stack: RAP, BTP ve Fiori

Klasik mavi/gri SAP GUI ekranları yerini rol tabanlı modern web uygulamalarına ve **Clean Core** (temiz çekirdek) mimarisine bıraktı:

![Modern SAP Technology Stack ve Clean Core](assets/images/modern-sap-stack.png)

- **Frontend (SAP Fiori & UI5):** HTML5/TypeScript tabanlı SAPUI5 kütüphanesi ve CDS annotation'ları ile sıfır-kod arayüz üreten **Fiori Elements**.
- **Backend (SAP RAP — RESTful ABAP Programming Model):** HANA tablolarını CDS View Entity ile modelleyen, iş mantığını Behavior Pool (EML) ile yöneten ve dışarıya standart **OData V4** servisi açan modern framework.
- **PaaS (SAP BTP — Business Technology Platform):** S/4HANA çekirdeğini bozmadan (*Side-by-Side Extensibility*) Node.js, TypeScript veya Java (**SAP CAP**) ile mikroservis, Integration Suite, Event Mesh ve **SAP AI Core** çözümleri geliştirmek için kullanılan bulut platformu.

> 📖 **Derinlemesine oku:** [05-Modern-SAP-RAP-BTP-Fiori/README.md](05-Modern-SAP-RAP-BTP-Fiori/README.md)

---

## 6. Uçtan Uca Kurumsal Senaryolar (O2C & P2P)

Sistemin bütününü kavramak için izole ekranlar yerine şirket genelinde akan uçtan uca (End-to-End) iş süreçlerini takip etmeliyiz:

![O2C ve P2P Uçtan Uca Süreç Akışları](assets/images/o2c-p2p-flow.png)

- **O2C (Order to Cash — Siparişten Tahsilata):** `VA01` Müşteri Siparişi (SD) → ATP Stok Kontrolü (MM) → `VL01N` Teslimat & Mal Çıkışı / PGI (MM + FI) → `VF01` Faturalama (SD + FI) → `F-28` Tahsilat (FI). 👉 [Detaylı akış & yevmiye kayıtları](06-Uctan-Uca-Senaryolar/01-o2c-order-to-cash.md)
- **P2P (Procure to Pay — Tedarikten Ödemeye):** MRP İhtiyacı (PP) → `ME51N` Talep & `ME21N` Satın Alma Siparişi (MM) → `MIGO` Mal Girişi 101 (MM + FI) → `MIRO` 3-Way Match Fatura Doğrulama (MM + FI) → `F110` Tedarikçi Ödemesi (FI). 👉 [Detaylı akış & yevmiye kayıtları](06-Uctan-Uca-Senaryolar/02-p2p-procure-to-pay.md)
- **R2R & P2M:** Dönem sonu kapanışı (Record to Report) ve üretim akışı (Plan to Manufacture). 👉 [Detaylı rehber](06-Uctan-Uca-Senaryolar/03-r2r-ve-p2m-senaryolari.md)

---

## 💻 Kod Örnekleri ve Pratik Laboratuvarlar

Repo içerisinde doğrudan inceleyebileceğiniz gerçek kod örnekleri ve çözümlü pratik laboratuvarlar bulunur:

| Kategori | Dosyalar |
| :--- | :--- |
| **OO-ABAP, CDS & AMDP** | [`zcl_invoice_calculator.abap`](04-ABAP-ve-Gelistirme-Ortami/examples/zcl_invoice_calculator.abap) • [`zcl_modern_abap_patterns.abap`](04-ABAP-ve-Gelistirme-Ortami/examples/zcl_modern_abap_patterns.abap) • [`zi_sales_order_analytics.asddls`](04-ABAP-ve-Gelistirme-Ortami/examples/zi_sales_order_analytics.asddls) • [`zcl_amdp_stock_analysis.abap`](04-ABAP-ve-Gelistirme-Ortami/examples/zcl_amdp_stock_analysis.abap) |
| **SAP RAP (OData V4)** | [`zi_travel_demo.asddls`](05-Modern-SAP-RAP-BTP-Fiori/01-RAP-ve-OData/examples/zi_travel_demo.asddls) • [`zc_travel_demo.asddls`](05-Modern-SAP-RAP-BTP-Fiori/01-RAP-ve-OData/examples/zc_travel_demo.asddls) • [`zi_travel_demo.bdef`](05-Modern-SAP-RAP-BTP-Fiori/01-RAP-ve-OData/examples/zi_travel_demo.bdef) • [`zbp_i_travel_demo.abap`](05-Modern-SAP-RAP-BTP-Fiori/01-RAP-ve-OData/examples/zbp_i_travel_demo.abap) |
| **SAP CAP & UI5** | [`schema.cds`](05-Modern-SAP-RAP-BTP-Fiori/02-BTP-ve-Fiori/examples/schema.cds) • [`cat-service.cds`](05-Modern-SAP-RAP-BTP-Fiori/02-BTP-ve-Fiori/examples/cat-service.cds) • [`View1.view.xml`](05-Modern-SAP-RAP-BTP-Fiori/02-BTP-ve-Fiori/examples/View1.view.xml) |
| **Hands-On Lablar** | [Lab 01: O2C Tablo & CDS Analizi](07-Pratik-Lablar-ve-Vaka-Calismalari/lab-01-siparis-tablo-analizi.md) • [Lab 02: OO-ABAP İndirim Motoru](07-Pratik-Lablar-ve-Vaka-Calismalari/lab-02-oo-abap-indirim-motoru.md) • [Lab 03: İlk RAP Servisin](07-Pratik-Lablar-ve-Vaka-Calismalari/lab-03-ilk-rap-servisin.md) • [Lab 04: BTP CAP Entegrasyonu](07-Pratik-Lablar-ve-Vaka-Calismalari/lab-04-btp-cap-entegrasyon.md) |

---

## 🚀 Çalışma Yol Haritası

```mermaid
flowchart LR
    M1["01. ERP & SAP<br/>Temelleri"] --> M2["02. S/4HANA<br/>Mimarisi"]
    M2 --> M3["03. Temel Modüller<br/>FI/CO • MM • SD • PP"]
    M3 --> M4["04. Modern OO-ABAP<br/>ADT • CDS • AMDP"]
    M4 --> M5["05. Modern SAP<br/>RAP • BTP • Fiori"]
    M5 --> M6["06. Uçtan Uca<br/>O2C • P2P • P2M"]
    M6 --> M7["07. Pratik Lablar<br/>4 Vaka Çalışması"]
    M7 --> M8["08. Mülakat &<br/>Sertifikasyon"]
```

1. **Temelleri Oturt (Hafta 1):** [01-ERP-ve-SAP-Temelleri](01-ERP-ve-SAP-Temelleri/README.md) ve [02-SAP-S4HANA-Mimarisi](02-SAP-S4HANA-Mimarisi/README.md) ile terminolojiye ve HANA iç yapısına hakim ol.
2. **İş Süreçlerini Kavra (Hafta 2):** [03-Temel-Moduller](03-Temel-Moduller-ve-Surec-Entegrasyonu/README.md) ve [06-Uctan-Uca-Senaryolar](06-Uctan-Uca-Senaryolar/README.md) ile tabloların muhasebe ve lojistikle nasıl konuştuğunu gör.
3. **Kodlama ve Modern Stack (Hafta 3–4):** Ücretsiz [SAP BTP / ABAP Trial ortamını kur](08-Cheatsheets-ve-Kariyer/04-sertifikasyon-ve-ogrenme-kaynaklari.md), [04-ABAP](04-ABAP-ve-Gelistirme-Ortami/README.md) ve [05-RAP-BTP-Fiori](05-Modern-SAP-RAP-BTP-Fiori/README.md) modüllerini takip ederek [07-Pratik-Lablar](07-Pratik-Lablar-ve-Vaka-Calismalari/README.md) içindeki 4 laboratuvarı tamamla.
4. **Kariyer ve Mülakat Hazırlığı (Hafta 5+):** [80+ T-Code Sözlüğü](08-Cheatsheets-ve-Kariyer/01-tcode-ve-fiori-app-sozlugu.md), [Tablo ER Haritası](08-Cheatsheets-ve-Kariyer/02-kritik-sap-tablolari-haritasi.md) ve [30 Teknik Mülakat Sorusu](08-Cheatsheets-ve-Kariyer/03-mulakat-sorulari-ve-cevaplari.md) ile bilgini pekiştir.

---

## 🤝 Katkıda Bulunma ve Lisans

Bu müfredat açık kaynaktır ve SAP ekosistemine değer katmak isteyen herkesin katkısına açıktır.

- Katkı kuralları, branch stratejisi ve stil rehberi için [**CONTRIBUTING.md**](CONTRIBUTING.md) dosyasını okuyun.
- Topluluk standartları için [**CODE_OF_CONDUCT.md**](CODE_OF_CONDUCT.md) belgesine göz atın.
- Bu proje [**MIT Lisansı**](LICENSE) ile lisanslanmıştır.

---

<div align="center">
  <sub>Mühendislik disiplini ve açık kaynak ruhuyla hazırlanmıştır. ⭐ Repoyu beğendiyseniz yıldız vermeyi unutmayın!</sub>
</div>
ਊ瀼愠楬湧∽散瑮牥㸢 㰠畳㹢敄楳湧戠⁹猼牴湯㹧牁瑡䐠湹浡捩㱳猯牴湯㹧⼼畳㹢㰊瀯ਾ

---

<!-- ARAT-DYNAMICS-BRAND -->
<div align="center">

<a href="https://github.com/ARAT-DYNAMICS">
  <img src="https://img.shields.io/badge/ARAT_DYNAMICS-ENGINEERING%20%26%20OPEN%20SOURCE-0B1F3A?style=for-the-badge" alt="Arat Dynamics" />
</a>

<br/><br/>

<img src="https://img.shields.io/badge/PROJECT%20FOCUS-E%C4%9E%C4%B0T%C4%B0M%20%26%20AKADEM%C4%B0-163A5F?style=for-the-badge" alt="Project focus: EĞİTİM & AKADEMİ" />
<img src="https://img.shields.io/badge/OPEN%20SOURCE-ARAT%20DYNAMICS-8B6F47?style=for-the-badge" alt="Open source by Arat Dynamics" />

<br/><br/>

<sub><strong>BUILDING WHAT COMES NEXT</strong></sub><br/>
<sub>Designed &amp; engineered by</sub><br/>
<a href="https://github.com/ARAT-DYNAMICS"><strong>Arat Dynamics</strong></a>
&nbsp;&middot;&nbsp;
<strong>Bahattin Yunus ÇETİN</strong>

</div>
<!-- /ARAT-DYNAMICS-BRAND -->
