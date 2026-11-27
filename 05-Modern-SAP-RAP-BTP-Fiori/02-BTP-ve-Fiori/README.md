# ☁️ 05.02 — SAP BTP, CAP ve SAP Fiori / UI5

![SAP BTP](https://img.shields.io/badge/Platform-SAP_BTP-0FAAFF?style=for-the-badge&logo=sap&logoColor=white)
![SAP CAP](https://img.shields.io/badge/Framework-SAP_CAP-107E3E?style=for-the-badge)
![SAP Fiori](https://img.shields.io/badge/Frontend-SAPUI5_%2F_Fiori-F0AB00?style=for-the-badge)

Bu alt modül, modern SAP ekosisteminin **kullanıcı deneyimi (SAP Fiori & SAPUI5)** ve **bulut yerel genişletme platformu (SAP BTP & CAP)** katmanlarını mühendislik perspektifiyle ele alır. Amaç; Clean Core stratejisine sadık kalarak S/4HANA etrafında ölçeklenebilir, güvenli, olay güdümlü (event-driven) ve yapay zeka destekli kurumsal uygulamaların nasıl tasarlandığını göstermektir.

---

## 📚 Konu Dizini

| # | Doküman | Kapsam |
| :---: | :--- | :--- |
| **01** | **[01-sap-fiori-ve-ui5.md](./01-sap-fiori-ve-ui5.md)** | SAP Fiori Design Principles, Fiori Elements (List Report, Object Page, ALP, OVP) vs Freestyle SAPUI5, MVC Mimarisi, `manifest.json`, OData V4 Data Binding, SAP BAS & UI5 Tooling |
| **02** | **[02-sap-btp-ve-cap.md](./02-sap-btp-ve-cap.md)** | SAP BTP Hesap Hiyerarşisi (Global Account → Subaccount → Space), Cloud Foundry vs Kyma vs ABAP Environment, SAP CAP (Node.js/TS & Java), Integration Suite, Event Mesh, Destination & Cloud Connector, XSUAA/IAS, SAP AI Core & Joule |

---

## 💻 Örnek Kod Dosyaları (`examples/`)

Gerçek bir **Kurumsal Sipariş ve Katalog Yönetimi** senaryosu üzerinden hazırlanmış çalışır sözdizimli (syntax) örnekler:

| Dosya | Teknoloji | Açıklama |
| :--- | :--- | :--- |
| **[examples/schema.cds](./examples/schema.cds)** | SAP CAP CDS | `@sap/cds/common` (`cuid`, `managed`, `Currency`) kullanan, Composition/Association ilişkili veri modeli (`Products`, `Customers`, `Orders`, `OrderItems`) |
| **[examples/cat-service.cds](./examples/cat-service.cds)** | SAP CAP + Fiori Annotations | OData V4 servis projeksiyonu, `@odata.draft.enabled`, `@restrict` yetkilendirme, custom action'lar (`approveOrder`, `rejectOrder`) ve Fiori Elements `@UI.*` annotation'ları |
| **[examples/View1.view.xml](./examples/View1.view.xml)** | SAPUI5 XML View | `sap.f.DynamicPage`, filtre/aksiyon toolbar'ı, OData V4 model binding (`$expand`, `$count`) ve responsive `sap.m.Table` kullanan modern SAPUI5 ekranı |

---

## 🧭 Alt Modül Navigasyonu

| ⬅️ Önceki Alt Modül | ⬆️ Üst Modül | ➡️ Sonraki Modül |
| :--- | :---: | ---: |
| [01 — RAP ve OData](../01-RAP-ve-OData/README.md) | [05 — Modern SAP: RAP, BTP ve Fiori](../README.md) | [06 — Uçtan Uca Senaryolar](../../06-Uctan-Uca-Senaryolar/README.md) |
