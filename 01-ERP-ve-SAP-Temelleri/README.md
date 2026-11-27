# 01 — ERP ve SAP Temelleri

Bu modül, yazılım mühendisliği ve dağıtık sistemler geçmişine sahip geliştiricilerin, mimarların ve teknik danışmanların **ERP (Enterprise Resource Planning)** dünyasına ve **SAP ekosisteminin temel mühendislik felsefesine** sağlam bir giriş yapmasını hedefler.

Modern bulut-yerel (cloud-native) dünyadan gelen mühendisler için SAP ilk bakışta alışılmadık görünebilir: *Neden her şey tek bir çekirdek veritabanında? Neden "Client" diye bir kavram var? Kod ve konfigürasyon neden Git yerine Transport Request ile taşınıyor?* Bu modül, bu sorulara yalnızca "nasıl" değil, **mühendislik açısından "neden"** yanıtlarını verir.

---

## 🎯 Öğrenme Hedefleri

Bu modülü tamamladığınızda aşağıdaki yetkinliklere sahip olacaksınız:

- **Mimari Farkındalık:** Mikroservis / dağıtık sistem mimarisi ile SAP'nin entegre monolitik **"Single Source of Truth"** felsefesi arasındaki ACID, veri tutarlılığı ve performans ödünleşimlerini (trade-offs) analiz edebilme.
- **SAP Veri & Sistem Okuryazarlığı:** `Client (Mandant)` izolasyonunu, Master / Transactional / Customizing veri ayrımını, `T-Code` çalışma mantığını ve `DEV → QAS → PRD` 3 katmanlı sistem peyzajı ile `STMS` (Transport Management) yaşam döngüsünü kavrayabilme.
- **Organizasyonel Modelleme:** Bir holding veya şirketin hukuki, finansal, lojistik ve ticari yapısını SAP **Enterprise Structure** (`Company Code`, `Plant`, `Storage Location`, `Sales Org`, `Purchasing Org`, `Controlling Area`) bileşenleriyle veritabanı seviyesinde modelleyebilme.

---

## 📚 Modül İçeriği

| Sıra | Konu | Odak Alanları |
| :---: | :--- | :--- |
| **01** | [Monolitik ERP vs. Mikroservis Mimarisi](./01-monolit-vs-mikroservis.md) | Single Source of Truth, ACID garantisi, SAP LUW, Eventual Consistency vs. Strong Consistency, Clean Core & Event-Driven hibrit yapı |
| **02** | [SAP Terminolojisi, Veri Türleri ve Sistem Peyzajı](./02-sap-terminoloji-ve-veri-turleri.md) | Client (`MANDT`), Master/Transactional/Customizing veri türleri, `SPRO`, `T-Code`, 3-Tier Landscape (`DEV→QAS→PRD`), `STMS`, SAP GUI vs. Fiori |
| **03** | [SAP Organizasyonel Yapıları (Enterprise Structure)](./03-organizasyonel-yapilar.md) | Client, Operating Concern, Controlling Area, Company Code (`BUKRS`), Plant (`WERKS`), Storage Location (`LGORT`), Sales & Purchasing Org, Gerçek Şirket Modellemesi |

---

## 🧭 Öğrenme Akışı

```mermaid
flowchart LR
    A["01. Mimari Felsefe - Monolit vs Mikroservis"] --> B["02. Sistem ve Veri - Client, Veri Türleri, STMS"]
    B --> C["03. Enterprise Structure - BUKRS, WERKS, VKORG"]
    C --> D["Modül 02: SAP S/4HANA Mimarisi"]

    style A fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    style B fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
    style C fill:#fff3e0,stroke:#ef6c00,stroke-width:2px
    style D fill:#f3e5f5,stroke:#6a1b9a,stroke-width:2px
```

---

## 🔗 Navigasyon

- 🏠 **Ana Müfredat:** [SAP Uzmanlık Müfredatı](../README.md)
- ➡️ **Sonraki Modül:** [02 — SAP S/4HANA Mimarisi](../02-SAP-S4HANA-Mimarisi/README.md)
