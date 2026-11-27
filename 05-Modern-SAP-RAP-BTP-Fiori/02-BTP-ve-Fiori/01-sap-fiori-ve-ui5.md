# 🎨 SAP Fiori ve SAPUI5 Mimarisi

> **Özet:** SAP Fiori yalnızca yeni bir tema veya ekran seti değil; SAP'nin tüm kurumsal uygulamaları için belirlediği **tasarım sistemi (Design System)** ve kullanıcı deneyimi (UX) felsefesidir. **SAPUI5** ise bu tasarım sistemini tarayıcıda hayata geçiren kurumsal HTML5/JavaScript/TypeScript arayüz çerçevesidir (framework).

---

## 1. SAP Fiori Design Principles (5 Temel Tasarım İlkesi)

Klasik SAP GUI ekranları (ör. `VA01`, `ME21N`) tek bir ekranda onlarca sekme ve yüzlerce alan barındırarak farklı departmanların tüm ihtiyaçlarını aynı anda çözmeye çalışırdı. **SAP Fiori** bu yaklaşımı tersine çevirir ve 5 temel ilkeye dayanır:

| İlke | İngilizce | Mühendislik ve UX Anlamı |
| :--- | :--- | :--- |
| **Rol Tabanlı** | *Role-Based* | Her kullanıcı (ör. Satın Alma Uzmanı vs. Finans Müdürü) yalnızca kendi iş rolüne ait görevleri ve verileri görür. Dev monolitik ekranlar, amaca odaklı küçük uygulamalara bölünür. |
| **Uyarlanabilir** | *Adaptive* | Tek kod tabanı; masaüstü, tablet ve mobil cihazlara responsive olarak uyum sağlar (`minScreenWidth`, `demandPopin`, `sap.f.FlexibleColumnLayout`). |
| **Basit** | *Simple* | **"1-1-3" kuralı:** 1 kullanıcı, 1 ana kullanım senaryosu, en fazla 3 seviye derinlik. Bilişsel yük en aza indirilir. |
| **Tutarlı** | *Coherent* | S/4HANA, SuccessFactors, Ariba veya BTP üzerindeki özel bir CAP uygulaması — tümü aynı **Horizon** teması, ikon seti (`sap-icon://`) ve etkileşim kalıplarını paylaşır. |
| **Keyifli** | *Delightful* | Hızlı yanıt süreleri, anlık doğrulama (Draft & Side Effects), akıllı öneriler ve yalın görsel hiyerarşi ile iş yazılımında tüketici uygulaması kalitesi sunulur. |

---

## 2. Fiori Elements vs. Freestyle SAPUI5

Modern SAP projelerinde frontend geliştiricilerin vermesi gereken en kritik mimari karar, uygulamanın **Fiori Elements** ile mi yoksa **Freestyle SAPUI5** ile mi geliştirileceğidir. SAP'nin önerdiği mühendislik oranı **%80 Fiori Elements / %20 Freestyle SAPUI5** şeklindedir.

### SAP Fiori Elements Nedir?

Fiori Elements, ekranı (XML View ve Controller) elle kodlamak yerine **OData `$metadata` ve CDS UI Annotations** (`@UI.LineItem`, `@UI.SelectionFields`, `@UI.Facets` vb.) okuyarak arayüzü çalışma zamanında (runtime) otomatik üreten **metadata-driven** bir yaklaşımdır.

#### Temel Fiori Elements Şablonları (Floorplans)

| Floorplan | Kullanım Senaryosu | Örnek Uygulama |
| :--- | :--- | :--- |
| **List Report & Object Page (LROP)** | Filtreleme, listeleme, detay inceleme ve CRUD/Draft işlemleri (En yaygın şablon) | Satış Siparişleri Yönetimi, Malzeme Ana Verisi |
| **Analytical List Page (ALP)** | Görsel filtreler (Visual Filters), KPI kartları ve grafik + tablo birleşimi analitik ekranlar | Geciken Teslimat Analizi, Maliyet Merkezi Sapmaları |
| **Overview Page (OVP)** | Yönetici panoları (Dashboard); farklı OData servislerinden beslenen kartlar (List, Chart, Stack) | Tedarik Zinciri Genel Bakış, Finans Kontrol Paneli |
| **Worklist** | Basit bir iş listesini hızlıca tarayıp toplu onay/red aksiyonu alma | Masraf Onay Kuyruğu |
| **Form Entry Object Page** | Liste ekranına gerek kalmadan doğrudan yeni kayıt formu açma | Hızlı Destek Talebi / Arıza Bildirimi |

### Karşılaştırma Tablosu: Fiori Elements vs. Freestyle SAPUI5

| Kriter | SAP Fiori Elements (OData V4) | Freestyle SAPUI5 |
| :--- | :--- | :--- |
| **Geliştirme Hızı** | Çok yüksek (UI kodunun %80-90'ı annotation'lardan otomatik üretilir) | Orta / Düşük (View, Controller, Routing, i18n elle yazılır) |
| **Tasarım Esnekliği** | Şablon sınırları içinde (ancak **Flexible Programming Model** ile custom section/page eklenebilir) | Sınırsız (özel çizimler, Gantt şemaları, haritalar, özel sihirbazlar) |
| **Bakım Maliyeti** | Çok düşük (SAP UI5 sürümleri güncellendikçe UX iyileştirmeleri otomatik gelir) | Yüksek (UI kodunun bakımı ve testleri geliştirme ekibine aittir) |
| **Backend Bağımlılığı** | Güçlü OData V4/V2 + CDS Annotation (RAP veya CAP) gerektirir | Herhangi bir OData veya REST JSON API ile çalışabilir |
| **Ne Zaman Seçilmeli?** | Standart kurumsal CRUD, raporlama, onay ve analitik ekranlar | Çok özel kullanıcı etkileşimi gerektiren B2C/saha ekranları, barkod/kiosk arayüzleri |

> [!TIP]
> **Flexible Programming Model (FPM):** OData V4 tabanlı Fiori Elements uygulamalarında "ya hep ya hiç" ikilemi kalkmıştır. Bir List Report / Object Page içinde standart bölümleri annotation ile üretirken, yalnızca özel ihtiyaç duyulan tek bir sekmeyi **Building Blocks** (`<macros:Table>`, `<macros:Chart>`) ve Custom Fragment ile genişletebilirsiniz.

---

## 3. SAPUI5 MVC Mimarisi ve Uygulama Yaşam Döngüsü

SAPUI5, sıkı bir **MVC (Model-View-Controller)** tasarım desenini uygular. Modern projelerde tüm uygulamalar `sap.ui.core.UIComponent` miras alan bir **Component** olarak paketlenir ve **SAP Fiori Launchpad (FLP)** / **SAP Build Work Zone** içinde barındırılır.

```mermaid
flowchart LR
    subgraph App["SAPUI5 Application (UIComponent)"]
        MNF["manifest.json\n(App Descriptor)"]
        CMP["Component.js\n(Init & Router)"]
        
        subgraph MVC["MVC Katmanı"]
            VIEW["XML View\n(View1.view.xml)"]
            CTRL["Controller\n(View1.controller.js / .ts)"]
            MOD["Models\n(OData V4 / JSON / i18n)"]
        end
    end

    BACKEND["SAP RAP / CAP\n(OData V4 Service)"]

    MNF -->|"Modelleri & Rotaları Tanımlar"| CMP
    CMP -->|"Router ile Yükler"| VIEW
    VIEW <-->|"Event & UI Ref"| CTRL
    VIEW <-->|"Data Binding"| MOD
    CTRL -->|"Action / Filter / Context"| MOD
    MOD <-->|"HTTPS ($batch, JSON)"| BACKEND
```

### Katmanların Sorumlulukları

- **Model:** Uygulama verilerini tutar ve backend ile haberleşir (`ODataModel` V4, yerel UI durumu için `JSONModel`, çoklu dil metinleri için `ResourceModel` / `i18n`).
- **View (`*.view.xml`):** Arayüz yapısını bildirimsel (declarative) XML olarak tanımlar. İş mantığı içermez. Gerçek bir örnek için bkz: [examples/View1.view.xml](./examples/View1.view.xml).
- **Controller (`*.controller.js` veya `.ts`):** Kullanıcı olaylarını (`press`, `search`, `selectionChange`) yakalar, model üzerinde filtreleme/aksiyon tetikler ve navigasyonu yönetir.
- **Formatter (`formatter.js` / `.ts`):** Modeldeki ham veriyi (ör. `criticality: 3`) görsel duruma (ör. `ValueState.Success`) dönüştüren saf (pure) yardımcı fonksiyonları barındırır.

---

## 4. `manifest.json` (App Descriptor)

`manifest.json`, bir SAPUI5 uygulamasının "kimlik kartı ve konfigürasyon merkezi"dir. Kod yazmadan OData servis bağlantılarını, modelleri, navigasyon rotalarını ve Fiori Launchpad tile (karo) bilgilerini tanımlar.

Üç ana isim alanından (namespace) oluşur:
1. **`sap.app`**: Uygulama ID'si, veri kaynakları (`dataSources`), i18n yolu ve FLP navigasyon niyetleri (`crossNavigation`).
2. **`sap.ui`**: Desteklenen cihaz tipleri (`desktop`, `tablet`, `phone`) ve teknoloji (`UI5`).
3. **`sap.ui5`**: Kullanılan kütüphaneler (`sap.m`, `sap.f`), model tanımları (`models`), kök view ve `routing` konfigürasyonu.

```json
{
  "_version": "1.65.0",
  "sap.app": {
    "id": "sap.uzmanlik.siparis",
    "type": "application",
    "i18n": "i18n/i18n.properties",
    "title": "{{appTitle}}",
    "dataSources": {
      "mainService": {
        "uri": "/odata/v4/catalog/",
        "type": "OData",
        "settings": {
          "odataVersion": "4.0"
        }
      }
    }
  },
  "sap.ui5": {
    "dependencies": {
      "minUI5Version": "1.124.0",
      "libs": {
        "sap.m": {},
        "sap.f": {},
        "sap.ui.core": {}
      }
    },
    "models": {
      "i18n": {
        "type": "sap.ui.model.resource.ResourceModel",
        "settings": {
          "bundleName": "sap.uzmanlik.siparis.i18n.i18n"
        }
      },
      "": {
        "dataSource": "mainService",
        "preload": true,
        "settings": {
          "synchronizationMode": "None",
          "operationMode": "Server",
          "autoExpandSelect": true,
          "earlyRequests": true
        }
      }
    },
    "routing": {
      "config": {
        "routerClass": "sap.m.routing.Router",
        "viewType": "XML",
        "viewPath": "sap.uzmanlik.siparis.view",
        "controlId": "app",
        "controlAggregation": "pages"
      },
      "routes": [
        { "name": "RouteOrders", "pattern": "", "target": ["TargetOrders"] },
        { "name": "RouteOrderDetail", "pattern": "Orders({orderId})", "target": ["TargetOrderDetail"] }
      ]
    }
  }
}
```

> [!NOTE]
> `autoExpandSelect: true` ayarı **OData V4 Model**'in en güçlü optimizasyonlarından biridir: UI5 çalışma zamanı, XML View'de hangi alanların (`orderNumber`, `customer/companyName`) bağlandığını otomatik analiz eder ve backend'e yalnızca o sütunları isteyen `$select` ve `$expand` parametrelerini üretir.

---

## 5. Data Binding ve OData V4 Model

SAPUI5'te **Data Binding**, modeldeki veri ile ekrandaki UI kontrollerini otomatik senkronize eder.

### Binding Türleri

| Binding Türü | Sözdizimi Örneği | Kullanım Yeri |
| :--- | :--- | :--- |
| **Property Binding** | `text="{customer/companyName}"` | Tek bir skaler alanın bir kontrole bağlanması |
| **Aggregation Binding** | `items="{path: '/Orders', parameters: {$count: true}}"` | Tablo satırları (`sap.m.Table`) veya liste öğeleri (`sap.m.List`) |
| **Element (Context) Binding** | `oView.bindElement("/Orders(ID=...,IsActiveEntity=true)")` | Detay sayfasında tüm kontrollerin tek bir kayda bağlanması |
| **Expression Binding** | `text="{= ${totalAmount} > 10000 ? 'Yüksek Tutar' : 'Standart' }"` | Basit koşullu biçimlendirmeleri doğrudan XML içinde yazma |

### Controller İçinde OData V4 Filtreleme ve Bound Action Çağırma

[examples/View1.view.xml](./examples/View1.view.xml) dosyasındaki tabloda arama ve CAP/RAP üzerinde tanımlı `approveOrder` aksiyonunu çağırmanın modern SAPUI5 controller karşılığı:

```javascript
sap.ui.define([
    "sap/ui/core/mvc/Controller",
    "sap/ui/model/Filter",
    "sap/ui/model/FilterOperator",
    "sap/m/MessageToast",
    "sap/m/MessageBox"
], function (Controller, Filter, FilterOperator, MessageToast, MessageBox) {
    "use strict";

    return Controller.extend("sap.uzmanlik.siparis.controller.View1", {

        // Sunucu taraflı ($filter) OData V4 araması
        onSearchOrders: function (oEvent) {
            const sQuery = oEvent.getParameter("query");
            const oBinding = this.byId("ordersTable").getBinding("items");

            const aFilters = sQuery
                ? [new Filter("orderNumber", FilterOperator.Contains, sQuery)]
                : [];

            oBinding.filter(aFilters);
        },

        // Seçili satır üzerinde OData V4 Bound Action (CatalogService.approveOrder) tetikleme
        onApproveSelectedOrder: async function () {
            const oSelectedItem = this.byId("ordersTable").getSelectedItem();
            if (!oSelectedItem) { return; }

            const oContext = oSelectedItem.getBindingContext();
            const oModel = this.getView().getModel();

            // Bound Action Context oluşturma
            const oAction = oModel.bindContext("CatalogService.approveOrder(...)", oContext);
            oAction.setParameter("comment", "Fiori arayüzünden onaylandı.");

            try {
                await oAction.execute();
                MessageToast.show("Sipariş başarıyla onaylandı.");
                oContext.refresh(); // Güncel status ve s4SalesOrder bilgisini çek
            } catch (oError) {
                MessageBox.error("Onay sırasında hata oluştu: " + oError.message);
            }
        }
    });
});
```

---

## 6. Geliştirme Ortamı: SAP Business Application Studio (BAS) & UI5 Tooling

Eski SAP Web IDE emekliye ayrılmıştır. Modern SAPUI5 ve Fiori geliştirme iki ana ortamda yapılır:

1. **SAP Business Application Studio (BAS):** SAP BTP üzerinde çalışan, VS Code (Eclipse Theia) tabanlı bulut IDE'sidir. `Dev Space` (ör. *SAP Fiori*, *Full Stack Cloud Application*) seçildiğinde tüm SAP CLI araçları (`cds`, `cf`, `mbt`, `ui5`, Fiori Tools) önceden kurulu gelir ve BTP Destination'larına doğrudan erişir.
2. **Lokal VS Code + SAP Fiori Tools & UI5 Tooling:** Kendi bilgisayarınızda Node.js üzerinde çalışmak için `@ui5/cli` ve VS Code *SAP Fiori Tools - Extension Pack* eklentileri kullanılır.

### UI5 Tooling (`ui5.yaml`) Temel Komutları

```bash
# Yeni Fiori / UI5 projesi üretme (Fiori Tools Generator)
npx @sap/generator-fiori

# Lokal geliştirme sunucusunu başlatma (Backend OData proxy ile)
npm start   # arka planda: fiori run --open "index.html" veya ui5 serve

# Üretim (Production) bundle oluşturma (Component-preload.js + minification)
ui5 build --all

# BTP Cloud Foundry'ye dağıtım için MTA (Multi-Target Application) paketi derleme
mbt build && cf deploy mta_archives/siparis-app_1.0.0.mtar
```

---

## 🔗 İlgili Örnek Dosya

- **[examples/View1.view.xml](./examples/View1.view.xml)** — `DynamicPage`, `OverflowToolbar`, OData V4 `$expand`/`$count` binding ve responsive `sap.m.Table` içeren tam XML View örneği.

---

| ⬅️ Alt Modül Ana Sayfası | ➡️ Sonraki Konu |
| :--- | ---: |
| [02-BTP-ve-Fiori README](./README.md) | [02 — SAP BTP ve CAP Mimarisi](./02-sap-btp-ve-cap.md) |
