# 🚀 01 — SAP RAP ve OData Servis Mimarisi

Bu alt modül, modern SAP S/4HANA ve SAP BTP ABAP Environment (ABAP Cloud) geliştirme dünyasının kalbi olan **SAP RAP (ABAP RESTful Application Programming Model)** mimarisini ve kurumsal API iletişim standardı olan **OData (V2 & V4)** protokolünü mühendislik perspektifiyle derinlemesine ele alır.

Klasik `SEGW` (SAP Gateway Service Builder) ile manuel DPC/MPC sınıfları yazma dönemi geride kaldı. Modern SAP dünyasında veri modeli (**CDS View Entities**), iş mantığı (**Behavior Definition & Pool**) ve servis sunumu (**Service Definition & Binding**) tek bir bütünsel, **Clean Core** uyumlu mimaride birleşir.

---

## 🎯 Öğrenme Hedefleri

Bu alt modülü tamamladığınızda:
- **RAP Mimarisinin 3 Katmanını** (Data Modeling & Behavior, Business Service Provisioning, Service Consumption) ve bu katmanlar arasındaki nesne ilişkilerini kavrayacaksınız.
- **Managed**, **Unmanaged** ve **Managed with Unmanaged Save** yaklaşımlarını gerçek proje senaryolarına göre karşılaştırıp doğru mimari kararı verebileceksiniz.
- **EML (Entity Manipulation Language)**, **Determinations**, **Validations**, **Actions** ve **Draft Handling** mekanizmalarını çalışan ABAP Cloud kod örnekleriyle okuyup yazabileceksiniz.
- **OData V2 ve V4** arasındaki protokol farklarını, query parametrelerini (`$select`, `$filter`, `$expand`, `$batch`), **ETag (Optimistic Locking)** ve **CSRF Token** güvenlik mekanizmalarını uygulayabileceksiniz.
- **SAP Business Accelerator Hub (`api.sap.com`)** üzerinden standart S/4HANA API'lerini keşfetmeyi öğreneceksiniz.

---

## 🏗️ SAP RAP Mimari Katmanları

```mermaid
flowchart TB
    subgraph L1["1. Data Modeling & Behavior (Veri ve İş Mantığı Katmanı)"]
        DB[("HANA DB Tablosu\n(ztravel_demo)")] --> IView["Interface Root View Entity\n(ZI_TRAVEL_DEMO)"]
        IView --> BDEF["Behavior Definition\n(Managed / Unmanaged)"]
        BDEF --> BPool["Behavior Pool (ABAP / EML)\n(zbp_i_travel_demo)"]
    end

    subgraph L2["2. Business Service Provisioning (Servis Katmanı)"]
        IView --> PView["Projection View + UI Annotations\n(ZC_TRAVEL_DEMO)"]
        BDEF --> PBDEF["Behavior Projection\n(ZC_TRAVEL_DEMO BDEF)"]
        PView --> SDef["Service Definition\n(ZUI_TRAVEL_DEMO_O4)"]
        SDef --> SBind["Service Binding\n(OData V4 UI / Web API)"]
    end

    subgraph L3["3. Service Consumption (Tüketim Katmanı)"]
        SBind --> Fiori["SAP Fiori Elements\n(List Report / Object Page)"]
        SBind --> ExtAPI["Harici İstemciler\n(BTP CAP, Node.js, Postman, Mobile)"]
    end
```

---

## 📂 Modül İçeriği ve Dosya Dizini

### 📖 Teknik Rehberler
| Dosya | Konu Özeti |
| :--- | :--- |
| [01-rap-mimarisi-ve-bo.md](./01-rap-mimarisi-ve-bo.md) | RAP mimarisi, CDS Root & Projection View'lar, BDEF, Managed vs Unmanaged, EML, Determinations, Validations, Actions, Draft Handling, Service Definition & Binding. |
| [02-odata-v2-v4-ve-api.md](./02-odata-v2-v4-ve-api.md) | OData V2 vs V4, RESTful URL tasarımı, `$metadata`, `$select`, `$filter`, `$expand`, `$top`/`$skip`, `$batch`, ETag & Optimistic Locking, CSRF Token ve SAP Business Accelerator Hub. |

### 💻 Çalışır Syntax'lı RAP Kod Örnekleri (`examples/`)
Tüm örnek dosyalar birbirine bağlı uçtan uca bir **Kurumsal Seyahat Yönetimi (Travel Demo)** RAP Business Object'ini oluşturur (`strict ( 2 )` ve `with draft` uyumlu):

| Dosya | RAP Nesne Türü | Açıklama |
| :--- | :--- | :--- |
| [zi_travel_demo.asddls](./examples/zi_travel_demo.asddls) | CDS Root View Entity | Temel veri modeli, semantik anotasyonlar, ETag alanları ve standart association tanımları. |
| [zc_travel_demo.asddls](./examples/zc_travel_demo.asddls) | CDS Projection View | Fiori Elements için `@UI` anotasyonları, arama, Value Help ve aksiyon butonları. |
| [zi_travel_demo.bdef](./examples/zi_travel_demo.bdef) | Behavior Definition | Managed BO, Draft tablosu, field control, actions, determinations, validations, side effects ve mapping. |
| [zbp_i_travel_demo.abap](./examples/zbp_i_travel_demo.abap) | Behavior Pool (ABAP) | `READ ENTITIES` ve `MODIFY ENTITIES` (EML) kullanarak feature control, authorization, action, determination ve validation implementasyonu. |

---

## 🧭 Navigasyon

- ⬆️ **Üst Modül:** [05 — Modern SAP: RAP, BTP ve Fiori](../README.md)
- ➡️ **Sonraki Alt Modül:** [02 — SAP BTP, CAP ve Fiori/UI5](../02-BTP-ve-Fiori/README.md)
- ⬅️ **Önceki Ana Modül:** [04 — ABAP ve Geliştirme Ortamı](../../04-ABAP-ve-Gelistirme-Ortami/README.md)
- 🏠 **Ana Müfredat:** [SAP Uzmanlık Müfredatı](../../README.md)
