# 🚀 05 — Modern SAP: RAP, BTP ve Fiori

![SAP RAP](https://img.shields.io/badge/Backend-SAP_RAP-008FD3?style=for-the-badge&logo=sap&logoColor=white)
![SAP BTP](https://img.shields.io/badge/Cloud_PaaS-SAP_BTP_%26_CAP-0FAAFF?style=for-the-badge&logo=sap&logoColor=white)
![SAP Fiori](https://img.shields.io/badge/UX-SAP_Fiori_%26_UI5-F0AB00?style=for-the-badge&logo=sap&logoColor=black)

Modern SAP mühendisliği artık yalnızca klasik ABAP raporları ve SAP GUI ekranlarından ibaret değildir. **S/4HANA** ile birlikte SAP ekosistemi; **Clean Core** (temiz çekirdek) prensibine dayalı, API-first (OData V4), bulut yerel (Cloud-Native) ve rol tabanlı web kullanıcı deneyimi (SAP Fiori) sunan çok katmanlı modern bir yazılım yığınına (Modern SAP Stack) dönüşmüştür.

![Modern SAP Teknoloji Yığını](../assets/images/modern-sap-stack.png)

---

## 🎯 Öğrenme Hedefleri

Bu modülü tamamladığınızda aşağıdaki konularda mimari ve pratik yetkinlik kazanacaksınız:

- **SAP RAP (ABAP RESTful Application Programming Model):** CDS View'ler, Behavior Definition (BDEF), EML ve Draft Handling ile S/4HANA içinde modern OData V4 servisleri ve transaksiyonel uygulamalar geliştirmek.
- **OData V2 / V4 & API Ekosistemi:** RESTful veri protokolü, `$metadata`, `$expand`, `$batch`, ETag (Optimistic Locking) ve CSRF Token mekanizmalarını kavramak.
- **SAP Fiori & SAPUI5:** Fiori tasarım ilkelerini, **Fiori Elements** (annotation-driven) ile **Freestyle SAPUI5** (MVC) arasındaki mühendislik farklarını ve OData V4 veri bağlamayı (Data Binding) uygulamak.
- **SAP BTP & CAP:** **Business Technology Platform** hesap hiyerarşisini, Cloud Foundry / Kyma / Steampunk runtime seçimlerini, Node.js/TypeScript veya Java tabanlı **SAP CAP** ile side-by-side genişletme (extension) geliştirmeyi ve BTP güvenlik/entegrasyon servislerini (XSUAA, Destination, Cloud Connector, Event Mesh, AI Core & Joule) tasarlamak.

---

## 🏗️ Modern SAP Teknoloji Yığını (Uçtan Uca Mimari)

Modern bir SAP projesinde **In-App Extensibility (RAP)** ve **Side-by-Side Extensibility (BTP & CAP)** birbirinin rakibi değil, tamamlayıcısıdır:

```mermaid
flowchart TB
    subgraph UX["Kullanıcı Deneyimi (SAP Fiori UX)"]
        FLP["SAP Build Work Zone / Fiori Launchpad"]
        FE["Fiori Elements (Annotation-Driven)"]
        UI5["Freestyle SAPUI5 (MVC + OData V4)"]
        JOULE["SAP Joule (AI Copilot)"]
    end

    subgraph BTP["SAP Business Technology Platform (Side-by-Side)"]
        CAP["SAP CAP (Node.js / TypeScript / Java)"]
        INT["Integration Suite & Event Mesh"]
        SEC["IAS & XSUAA (OAuth 2.0 / JWT)"]
        DEST["Destination & Connectivity Service"]
        AICORE["SAP AI Core (GenAI Hub)"]
    end

    subgraph S4["SAP S/4HANA Core (Clean Core / In-App)"]
        SB["Service Binding (OData V4 / V2)"]
        RAP["SAP RAP (CDS + BDEF + EML)"]
        HANA[("SAP HANA In-Memory DB")]
    end

    FLP --> FE
    FLP --> UI5
    FLP --> JOULE

    FE -->|"OData V4 (HTTPS)"| SB
    UI5 -->|"OData V4 (HTTPS)"| CAP
    JOULE --> AICORE

    CAP -->|"Cloud Connector / Principal Propagation"| DEST
    DEST -->|"Standard API / OData"| SB
    CAP <-->|"Async Events"| INT
    INT <--> S4
    SEC -.->|"AuthN / AuthZ"| CAP
    SEC -.->|"SSO / SAML"| FLP

    SB --> RAP
    RAP -->|"Code-to-Data"| HANA
```

### Hangi Yaklaşım Ne Zaman Seçilir?

| Kriter | SAP RAP (On-Stack / In-App) | SAP CAP on BTP (Side-by-Side) |
| :--- | :--- | :--- |
| **Çalışma Ortamı** | S/4HANA (ABAP Cloud) veya BTP ABAP Environment | SAP BTP (Cloud Foundry veya Kyma / Kubernetes) |
| **Programlama Dili** | ABAP Cloud + CDS (Core Data Services) | Node.js / TypeScript veya Java + CDS |
| **İdeal Kullanım Alanı** | Çekirdek ERP verisiyle yoğun (tightly-coupled) transaksiyonel uygulamalar ve yüksek hacimli HANA sorguları | Çoklu sistem orkestrasyonu, dış paydaş (B2B/B2C) portalları, AI/ML & IoT servisleri, gevşek bağlı (loosely-coupled) mikroservisler |
| **Clean Core Etkisi** | Released API'ler üzerinden güvenli On-Stack genişletme (Tier 1) | S/4HANA çekirdeğinden tamamen izole bulut uzantısı |
| **UI Katmanı** | Fiori Elements (UI Annotations) veya Freestyle SAPUI5 | Fiori Elements (CAP CDS Annotations), SAPUI5, React/Angular vb. |

---

## 📂 Alt Modüller

Bu modül iki ana uzmanlık alanına ayrılmıştır:

| # | Alt Modül | Odak Alanı | Öne Çıkan Konular & Örnekler |
| :---: | :--- | :--- | :--- |
| **01** | **[01-RAP-ve-OData](./01-RAP-ve-OData/README.md)** | S/4HANA Backend & API Katmanı | RAP mimarisi (CDS, BDEF, EML, Draft), OData V2 vs V4, ETag/CSRF, Business Accelerator Hub, `.asddls` / `.bdef` / `.abap` kod örnekleri |
| **02** | **[02-BTP-ve-Fiori](./02-BTP-ve-Fiori/README.md)** | Bulut Platformu, CAP & Modern UX | Fiori tasarım ilkeleri, Fiori Elements vs Freestyle SAPUI5, OData V4 Data Binding, BTP mimarisi (CF/Kyma/Steampunk), CAP, Event Mesh, XSUAA, AI Core & Joule, `.cds` / `.view.xml` kod örnekleri |

---

## 🧭 Modül Navigasyonu

| ⬅️ Önceki Modül | 🏠 Ana Sayfa | ➡️ Sonraki Modül |
| :--- | :---: | ---: |
| [04 — ABAP ve Geliştirme Ortamı](../04-ABAP-ve-Gelistirme-Ortami/README.md) | [Ana Müfredat](../README.md) | [06 — Uçtan Uca Senaryolar](../06-Uctan-Uca-Senaryolar/README.md) |
