# 03. Clean Core Stratejisi, Extensibility ve RISE / GROW with SAP

> **Temel Mühendislik Sorusu:** Geçmişte birçok kurum, SAP ECC çekirdeğini binlerce Z-programı ve standart kod değişikliği (Modification) ile özelleştirdiği için versiyon yükseltmelerini (upgrade) yıllarca ertelemek zorunda kaldı. Bulut çağında SAP çekirdeğini "temiz" tutarken, işletmeye özgü rekabet avantajı sağlayan geliştirmeleri nasıl sürdürülebilir biçimde yapabiliriz?

---

## 1. Clean Core Stratejisi Nedir?

**Clean Core**, hiçbir özelleştirme yapmamak (Zero-Modification) anlamına **gelmez**. Clean Core; kurumsal ERP çekirdeğini mümkün olduğunca standartta tutup, tüm özel geliştirmeleri ve entegrasyonları **bulut uyumlu, yükseltme-kararlı (upgrade-stable) ve SAP tarafından resmi olarak yayınlanmış (released) arayüzler** üzerinden gerçekleştirme disiplinidir.

### Clean Core'un 5 Temel Boyutu

1. **Processes (Süreçler):** "Fit-to-Standard" yaklaşımı. Önce SAP'nin standart Best Practice süreçlerini benimsemek, yalnızca gerçek rekabet farkı yaratan noktalarda genişletme yapmak.
2. **Extensibility (Genişletilebilirlik):** Standart SAP nesnelerini doğrudan değiştirmek yerine, bulut-uyumlu (ABAP Cloud, Key User, BTP Side-by-Side) genişletme modellerini kullanmak.
3. **Data (Veri):** Çekirdekteki ana veri (Master Data) kalitesini yüksek tutmak, eski/kullanılmayan verileri arşivlemek ve veri modelini bozmamak.
4. **Integration (Entegrasyon):** Eski RFC/IDoc veya doğrudan tablo erişimleri yerine SAP Business Accelerator Hub'daki standart **OData V4 / REST API** ve **Event-Driven (SAP Event Mesh)** entegrasyonlarını kullanmak.
5. **Operations (Operasyon):** Otomatikleştirilmiş test (ABAP Unit), CI/CD, ATC (ABAP Test Cockpit) statik kod kontrolleri ve Cloud ALM ile gözlemlenebilirlik.

---

## 2. SAP 3-Tier Extensibility Modeli

Özellikle ECC'den S/4HANA Private Cloud veya On-Premise'e geçen şirketlerin elinde yıllar içinde birikmiş milyonlarca satır klasik ABAP kodu bulunur. Bu kodları bir gecede sıfırlamak gerçekçi değildir. SAP bu dönüşümü yönetebilmek için **3-Tier Extensibility Modelini** tanımlamıştır:

```mermaid
flowchart TD
    subgraph T1["Tier 1: Cloud-Ready / ABAP Cloud (Varsayılan Hedef)"]
        T1A["ABAP Cloud (Language Version 5) & RAP"]
        T1B["Key User Extensibility (In-App)"]
        T1C["SAP BTP Side-by-Side (CAP / BTP ABAP)"]
    end

    subgraph T2["Tier 2: Cloud API Enablement (Kontrollü Köprü)"]
        T2W["Custom Wrapper (C1 Released API)<br/>Unreleased SAP Nesnelerini Sarmalar"]
    end

    subgraph T3["Tier 3: Classic ABAP (Legacy / İstisna)"]
        T3L["Eski Z-Kodları, Klasik BAdI/User-Exit,<br/>Modification (Hedef: Zamanla Emekliye Ayırmak)"]
    end

    subgraph Core["SAP S/4HANA Standard Core"]
        Rel["Released SAP APIs (C1 Contract / RAP BO / CDS)"]
        Unrel["Unreleased Classic SAP Objects (BAPI, FM, Tablolar)"]
    end

    T1A -->|"Yalnızca Released API"| Rel
    T1B -->|"Yalnızca Released API"| Rel
    T1C -->|"OData / REST / Event"| Rel
    T1A -.->|"SAP Resmi API Çıkarana Kadar"| T2W
    T2W -->|"Kontrollü Erişim"| Unrel
    T3L -->|"Yüksek Upgrade Riski"| Unrel
```

### Katmanların Mühendislik Karşılaştırması

| Kriter | Tier 1 (Cloud-Ready) | Tier 2 (Cloud API Enablement) | Tier 3 (Classic ABAP) |
| :--- | :--- | :--- | :--- |
| **ABAP Dil Sürümü** | **ABAP for Cloud Development** (Version 5) | Standard ABAP (yalnızca wrapper katmanı) | Standard ABAP (Classic) |
| **SAP Nesne Erişimi** | Yalnızca **Released API (`C1` contract)** | Unreleased klasik SAP nesnesini sarmalar ve Tier 1 için `C1` olarak yayınlar | Doğrudan standart tablo, FM, BAPI, Modification |
| **Upgrade Kararlılığı** | **%100 Upgrade-Safe** (SAP sözleşmeli) | Yüksek (Upgrade'de sadece ince wrapper kontrol edilir) | Düşük (SPAU/SPDD müdahalesi ve regresyon riski) |
| **S/4HANA Public Cloud** | **İzin verilir (Tek seçenek)** | Yasak | Yasak |
| **Private Cloud / On-Premise** | **Varsayılan önerilen** | Yalnızca eksik API boşluğunu kapatmak için | Mevcut eski kodlar; yeni geliştirmede kaçınılır |
| **Yönetişim Aracı** | ABAP Test Cockpit (ATC) Cloud Readiness Check | Özel ATC varyantı + düzenli temizlik takibi | Custom Code Migration App ile analiz & dönüşüm |

> **Tier 2 Stratejisi Nasıl İşler?** Diyelim ki S/4HANA Private Cloud'da Tier 1 (ABAP Cloud) ile yeni bir uygulama yazıyorsunuz, ancak ihtiyacınız olan bir SAP işlevi için henüz resmi bir Released API yok. Tier 1 kodunuzu bozup Tier 3'e düşmek yerine, eski BAPI'yi çağıran çok ince bir **Tier 2 Wrapper** sınıfı yazar ve bunu yerel olarak release edersiniz. SAP bir sonraki sürümde resmi API'yi yayınladığında, uygulamanıza dokunmadan sadece o ince wrapper'ı değiştirirsiniz.

---

## 3. In-App Extensibility vs Side-by-Side Extensibility

Clean Core (Tier 1) kapsamında bir geliştirme yaparken verilecek en kritik mimari karar şudur: **Bu genişletme S/4HANA'nın içinde mi (In-App / On-Stack) yoksa dışında, SAP BTP üzerinde mi (Side-by-Side) yaşamalıdır?**

### 3.1. On-Stack (In-App) Extensibility

S/4HANA sisteminin doğrudan kendi veritabanı ve uygulama katmanı içinde çalışır. İki alt kategoriye ayrılır:

- **Key User Extensibility (Low-Code / No-Code):**
  - İş analistleri ve danışmanlar tarafından doğrudan Fiori uygulamaları üzerinden yapılır (*Custom Fields*, *Custom Logic*, *UI Adaptation*, *Custom CDS Views*).
  - Örnek: Satış siparişine "Sözleşme Onay Kodu" özel alanı eklemek ve bu alanı Fiori ekranında + fatura çıktısında göstermek.
- **Developer Extensibility (Embedded Steampunk / ABAP Cloud):**
  - ABAP geliştiricileri tarafından **Eclipse ADT** üzerinden S/4HANA içinde geliştirilir.
  - **RAP (RESTful Application Programming Model)** ve ABAP Cloud kullanır.
  - S/4HANA verisiyle **sıkı bağlı (tightly coupled)**, yüksek hacimli SQL/CDS okuması veya aynı veritabanı LUW (Logical Unit of Work / ACID transaction) içinde çalışması gereken iş mantıkları için idealdir.

### 3.2. Side-by-Side Extensibility (SAP BTP)

Uygulama S/4HANA çekirdeğinden fiziksel olarak ayrılır ve **SAP Business Technology Platform (BTP)** üzerinde çalışır. S/4HANA ile standart **OData V4 / REST API** ve **SAP Event Mesh** üzerinden haberleşir.

- **Teknoloji Özgürlüğü:** Node.js / TypeScript veya Java ile **SAP CAP (Cloud Application Programming Model)** ya da **SAP BTP ABAP Environment (Steampunk)** kullanılabilir.
- **İdeal Senaryolar:**
  - Birden fazla sistemi (ör. S/4HANA + Salesforce + 3PL Lojistik + IoT) birleştiren hub uygulamaları.
  - Dış kullanıcılara (müşteri portalı, tedarikçi portalı, bayi uygulaması) açılan ve yüksek ölçeklenebilirlik (auto-scaling) gerektiren uygulamalar.
  - Yapay zeka (SAP AI Core), makine öğrenmesi veya ERP çekirdeğinden bağımsız hızda sürüm çıkması gereken yenilikçi ürünler.

### Mimari Karar Diyagramı

```mermaid
flowchart TD
    Start["Yeni Genişletme İhtiyacı"] --> Q1{"S/4HANA verisiyle aynı<br/>ACID transaction veya yüksek<br/>hacimli lokal JOIN gerekli mi?"}
    Q1 -->|"Evet (Tightly Coupled)"| Q2{"Basit alan ekleme, UI uyarlama<br/>veya ufak BAdI mantığı mı?"}
    Q2 -->|"Evet"| KeyUser["In-App: Key User Extensibility<br/>(Fiori Low-Code)"]
    Q2 -->|"Hayır (Karmaşık ABAP/RAP)"| DevExt["In-App: Developer Extensibility<br/>(ABAP Cloud / Embedded Steampunk)"]
    Q1 -->|"Hayır (Loosely Coupled)"| Q3{"Çoklu sistem entegrasyonu,<br/>dış portal veya bağımsız<br/>ölçekleme gerekiyor mu?"}
    Q3 -->|"Evet"| SideBySide["Side-by-Side: SAP BTP<br/>(CAP Node.js/Java veya BTP ABAP)"]
    Q3 -->|"Hayır"| DevExt
```

---

## 4. Deployment Modelleri: On-Premise vs RISE with SAP vs GROW with SAP

SAP S/4HANA günümüzde tek bir kurulum şekliyle sunulmaz. Kurumun mevcut ERP olgunluğu, özelleştirme geçmişi ve BT operasyon stratejisine göre üç ana model vardır:

| Mimari & İşletim Kriteri | On-Premise / Any Cloud | RISE with SAP *(S/4HANA Cloud Private Edition)* | GROW with SAP *(S/4HANA Cloud Public Edition)* |
| :--- | :--- | :--- | :--- |
| **Altyapı & İşletim** | Müşteri veya kendi hosting partneri yönetir | SAP yönetir (AWS, Azure, GCP üzerinde **Single-Tenant**) | SAP yönetir (SaaS, **Multi-Tenant** bulut) |
| **Sözleşme & Sorumluluk** | Lisans + Altyapı + Basis ayrı ayrı | **Tek sözleşme** (Yazılım + Altyapı + Teknik Yönetim SLA) | Tamamen yönetilen **SaaS** aboneliği |
| **Geçiş Yaklaşımı** | Greenfield, Brownfield, Selective Data Transition | **Brownfield**, Selective Data Transition veya Greenfield | Yalnızca **Greenfield** (Sıfırdan temiz kurulum) |
| **Upgrade / Yenilik Döngüsü** | Müşteri kontrolünde (yıllık sürümler, 5-7 yıl destek) | Müşteri planlar (yıllık sürümler, en az 5 yılda bir zorunlu) | **Otomatik & Zorunlu** (Yılda 2 ana sürüm + aylık yamalar) |
| **Extensibility İzinleri** | Tier 1, Tier 2, Tier 3 (Tam erişim; Clean Core önerilir) | Tier 1, Tier 2, Tier 3 (Clean Core şiddetle teşvik edilir) | **Yalnızca Tier 1** (ABAP Cloud, Key User, BTP Side-by-Side) |
| **Konfigürasyon & Arayüz** | SAP GUI + Fiori, tam SPRO / IMG erişimi | SAP GUI + Fiori, tam SPRO / IMG erişimi | **Yalnızca Fiori** (SAP GUI yok), **CBC** (Central Business Configuration) |
| **Hedef Müşteri Profili** | Sıkı regülasyon/veri yerleşimi veya tam kontrol isteyenler | Mevcut büyük SAP ECC müşterilerinin buluta dönüşümü | Hızlı büyüyen orta ölçekli şirketler veya Two-Tier ERP iştirakleri |

### RISE with SAP Nedir? (Sadece Hosting Değildir)

**RISE with SAP**, "Business Transformation as a Service" paketidir. Bir kurum ECC'den RISE with SAP'ye geçtiğinde yalnızca sunucularını buluta taşımış olmaz; tek bir sözleşme altında şunları elde eder:
- **SAP S/4HANA Cloud Private Edition** (Hyperscaler üzerinde SAP tarafından işletilen izole ortam),
- **SAP BTP** (Business Technology Platform) bulut kredileri (Side-by-Side Clean Core geliştirmeleri için),
- **SAP Signavio** (mevcut süreç analizi ve süreç madenciliği),
- **SAP Business Network** başlangıç paketi,
- Teknik geçiş ve temizlik araçları (Readiness Check, Custom Code Migration App).

### GROW with SAP Nedir?

**GROW with SAP**, daha önce SAP kullanmamış hızlı büyüyen şirketlerin veya büyük holdinglerin yeni kurulan yan kuruluşlarının (**Two-Tier ERP** mimarisi) haftalar içinde canlıya geçmesini sağlayan, **SAP S/4HANA Cloud Public Edition** merkezli pakettir. Standart sektör en iyi uygulamaları (Best Practices), hazır aktivasyon hızlandırıcıları ve %100 Clean Core (yalnızca Tier 1) garantisiyle gelir.

---

## Özet

- **Clean Core**, standart çekirdeği bozmadan, yayınlanmış API'ler ve bulut-uyumlu araçlarla sürdürülebilir inovasyon yapma stratejisidir.
- **3-Tier Extensibility Modeli**, mevcut klasik ABAP (Tier 3) dünyasından modern ABAP Cloud (Tier 1) dünyasına kontrollü **Tier 2** köprüleriyle güvenli geçiş sağlar.
- Sıkı bağlı işlemler için **In-App (Key User / Developer Extensibility)**, gevşek bağlı ve çoklu sistem senaryoları için **Side-by-Side (SAP BTP)** tercih edilmelidir.
- **RISE with SAP** mevcut büyük ERP'lerin kontrollü bulut dönüşümü (Private Cloud), **GROW with SAP** ise standartlara dayalı hızlı SaaS başlangıcı (Public Cloud) için konumlanır.

---

## Navigasyon

| Önceki | Modül Dizini | Sonraki Modül |
| :--- | :---: | ---: |
| [← 02: Code-to-Data, CDS ve Veri Sadeleştirmesi](./02-code-to-data-ve-cds.md) | [02: SAP S/4HANA Mimarisi](./README.md) | [03: Temel Modüller ve Süreç Entegrasyonu →](../03-Temel-Moduller-ve-Surec-Entegrasyonu/README.md) |
