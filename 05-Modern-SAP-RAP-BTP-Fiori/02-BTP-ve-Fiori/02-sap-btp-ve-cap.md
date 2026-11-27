# ☁️ SAP BTP (Business Technology Platform) ve SAP CAP

> **Özet:** **SAP BTP**, SAP'nin "Clean Core" stratejisinin bulut temelidir. S/4HANA çekirdeğini özel kodlarla kirletmeden; uygulama geliştirme, entegrasyon, veri/analitik, otomasyon ve üretken yapay zeka (AI) çözümlerini **Side-by-Side (Yan Yana)** mimariyle inşa etmemizi sağlayan kurumsal PaaS (Platform as a Service) ortamıdır.

---

## 1. SAP BTP Hesap ve Yönetim Hiyerarşisi

SAP BTP üzerinde kaynaklar, faturalandırma, güvenlik izolasyonu ve ortam ayrımı (DEV / QAS / PRD) hiyerarşik bir modelle yönetilir:

```mermaid
flowchart TB
    GA["Global Account\n(Şirket Sözleşmesi & Entitlements / Kota)"]

    DIR1["Directory: ERP Extensions\n(İsteğe Bağlı Mantıksal Gruplama)"]
    DIR2["Directory: Data & AI"]

    SUB_DEV["Subaccount: DEV\n(Region: eu10 - AWS Frankfurt)"]
    SUB_QAS["Subaccount: QAS\n(Region: eu10 - AWS Frankfurt)"]
    SUB_PRD["Subaccount: PRD\n(Region: eu10 - AWS Frankfurt)"]
    SUB_AI["Subaccount: AI-PRD\n(Region: eu10)"]

    CF_ORG["Cloud Foundry Org"]
    SP_APP["Space: core-apps"]
    SP_INT["Space: integrations"]
    KYMA["Kyma Cluster (K8s)\nNamespace: prod-ext"]
    ABAP["ABAP Environment\n(Steampunk Instance)"]

    GA --> DIR1
    GA --> DIR2
    DIR1 --> SUB_DEV
    DIR1 --> SUB_QAS
    DIR1 --> SUB_PRD
    DIR2 --> SUB_AI

    SUB_PRD --> CF_ORG
    CF_ORG --> SP_APP
    CF_ORG --> SP_INT
    SUB_PRD --> KYMA
    SUB_PRD --> ABAP
```

| Seviye | Sorumluluğu |
| :--- | :--- |
| **Global Account** | Şirketin SAP ile yaptığı ticari sözleşmeyi (CPEA / BTPEA veya Subscription) temsil eder. Tüm servis kotaları (**Entitlements**) buradan alt hesaplara dağıtılır. |
| **Directory** | Büyük kurumsal yapılarda Subaccount'ları iş birimine, bölgeye veya projeye göre gruplamak ve kota/yetki devri yapmak için kullanılır (opsiyonel). |
| **Subaccount** | Teknik izolasyonun ana birimidir. Her Subaccount belirli bir **Hyperscaler & Region** (AWS, Azure, GCP) seçer; kendi kullanıcıları, **Destination**'ları, **XSUAA** güvenliği ve **Cloud Connector** bağlantısı vardır. Genellikle DEV, QAS, PRD ayrı Subaccount olarak açılır. |
| **Space / Namespace** | Subaccount içindeki çalışma zamanı (Runtime) alt bölmeleridir. Cloud Foundry'de **Space**, Kyma'da Kubernetes **Namespace** olarak adlandırılır; uygulama dağıtımı ve servis instance'ları burada yaşar. |

---

## 2. BTP Runtime Ortamları: Cloud Foundry vs. Kyma vs. ABAP Environment

BTP tek bir çalışma zamanı dayatmaz; ekibin yetkinliğine ve iş yükünün doğasına göre üç temel runtime sunar:

| Özellik | Cloud Foundry (CF) | Kyma Runtime (Kubernetes) | ABAP Environment (Steampunk) |
| :--- | :--- | :--- | :--- |
| **Altyapı & Paradigma** | PaaS — `cf push` / MTA ile hızlı uygulama dağıtımı | Yönetilen Kubernetes + Istio Service Mesh + Eventing + Serverless | Bulut tabanlı ABAP Cloud (SAP RAP) çalışma zamanı |
| **Desteklenen Diller** | Node.js, TypeScript, Java, Python, Go, .NET (Buildpacks) | Container (Docker/OCI) içinde çalışan **her dil** | Yalnızca **ABAP Cloud** (Strict/Released API'ler) |
| **Ölçekleme & Operasyon** | Düşük operasyonel yük, otomatik scaling | Tam K8s kontrolü (Helm, HPA, CronJob, GPU/AI iş yükleri) | SAP tarafından tam yönetilen (zero-basis) ABAP PaaS |
| **İdeal Kullanım Alanı** | Standart SAP CAP uygulamaları, Fiori HTML5 hosting, hızlı kurumsal uzantılar | Yüksek trafikli mikroservisler, event-driven serverless fonksiyonlar, karmaşık container orkestrasyonu | Mevcut ABAP ekiplerinin S/4HANA'dan izole (side-by-side) RAP uygulamaları ve ortak bulut servisleri yazması |

---

## 3. SAP CAP (Cloud Application Programming Model)

**SAP CAP**, BTP üzerinde kurumsal bulut uygulamaları ve servisleri geliştirmek için SAP'nin resmi, kanıtlanmış framework'üdür. **Node.js / TypeScript** ve **Java (Spring Boot)** sürümleri bulunur.

### CAP'nin Mühendislik Felsefesi

1. **CDS (Core Data Services) Merkezli:** Veri modeli (`db/schema.cds`), servis tanımları (`srv/cat-service.cds`) ve Fiori UI annotation'ları tek bir bildirimsel (declarative) dil olan CDS ile yazılır.
2. **Out-of-the-Box Kurumsal Özellikler:** OData V4/V2, REST, GraphQL, Draft Handling, Localization (`localized`), Multi-Tenancy (SaaS), XSUAA yetkilendirme (`@restrict`) ve Optimistic Locking (`@odata.etag`) sıfır boilerplate ile hazır gelir.
3. **Veritabanı Bağımsızlığı (Local First):** Geliştirme aşamasında bilgisayarınızda `cds watch` ile saniyeler içinde **SQLite** (in-memory) üzerinde çalışır; üretimde tek bir konfigürasyonla **SAP HANA Cloud** veya PostgreSQL'e dağıtılır.

### Standart CAP Proje Yapısı

```text
siparis-cap-app/
├── db/
│   ├── schema.cds          # Veri modeli (Entities, Compositions, Types)
│   └── data/               # Lokal geliştirme için CSV başlangıç verileri
├── srv/
│   ├── cat-service.cds     # OData V4 servis tanımı + Fiori UI Annotations
│   └── cat-service.ts      # Custom Business Logic (before / on / after handlers)
├── app/                    # Fiori Elements veya Freestyle SAPUI5 uygulaması
├── xs-security.json        # XSUAA Scope ve Role Template tanımları
├── mta.yaml                # Multi-Target Application dağıtım tanımı
└── package.json            # Bağımlılıklar ve CDS konfigürasyonu
```

> **Örnek Dosyalar:** Bu repodaki tam CDS örneklerini inceleyin:
> - Veri Modeli: [examples/schema.cds](./examples/schema.cds)
> - Servis + Fiori Annotations: [examples/cat-service.cds](./examples/cat-service.cds)

### Custom Event Handler Örneği (`srv/cat-service.ts`)

CAP'de standart CRUD işlemleri framework tarafından otomatik yürütülür; geliştirici yalnızca iş kuralları (`before` doğrulama, `on` özel aksiyon, `after` veri zenginleştirme) için handler yazar:

```typescript
import cds from '@sap/cds';

export class CatalogService extends cds.ApplicationService {
  async init() {
    const { Orders } = this.entities;

    // 1. BEFORE Hook: Kayıt oluşturulmadan önce iş kuralı doğrulaması
    this.before('CREATE', Orders, async (req) => {
      const { items } = req.data;
      if (!items || items.length === 0) {
        req.error(400, 'Sipariş en az bir ürün kalemi içermelidir.');
      }
      // Toplam tutarı sunucu tarafında güvenli şekilde hesapla
      req.data.totalAmount = items.reduce(
        (sum: number, item: any) => sum + item.quantity * item.unitPrice,
        0
      );
    });

    // 2. ON Hook: Bound Action (approveOrder) ve S/4HANA Entegrasyonu
    this.on('approveOrder', Orders, async (req) => {
      const orderId = req.params[0];
      const order = await SELECT.one.from(Orders).where({ ID: orderId });

      if (!order) return req.reject(404, 'Sipariş bulunamadı.');
      if (order.status_code === 'A') {
        return req.reject(409, 'Bu sipariş zaten onaylanmış.');
      }

      // Destination Service üzerinden S/4HANA API_SALES_ORDER_SRV çağrısı
      const s4SalesOrderApi = await cds.connect.to('API_SALES_ORDER_SRV');
      const s4Result = await s4SalesOrderApi.send('POST', '/A_SalesOrder', {
        SalesOrderType: 'OR',
        SoldToParty: '1000001',
        PurchaseOrderByCustomer: order.orderNumber
      });

      await UPDATE(Orders)
        .set({ status_code: 'A', s4SalesOrder: s4Result.SalesOrder })
        .where({ ID: orderId });

      return SELECT.one.from(Orders).where({ ID: orderId });
    });

    await super.init();
  }
}
```

---

## 4. BTP Entegrasyon, Bağlantı ve Olay Güdümlü Mimari

Bulut üzerindeki bir BTP uygulamasının şirket içindeki (On-Premise) veya özel buluttaki (RISE) S/4HANA sistemiyle güvenli konuşması için BTP'nin çekirdek servisleri birlikte çalışır:

```mermaid
flowchart LR
    USER["Son Kullanıcı\n(Tarayıcı / Fiori)"]
    IAS["SAP Cloud Identity\n(IAS - SAML / OIDC)"]

    subgraph BTP["SAP BTP Subaccount"]
        AR["AppRouter\n(OAuth 2.0 / JWT)"]
        XSUAA["XSUAA Service\n(Scopes & Roles)"]
        CAP["SAP CAP App\n(Node.js / Java)"]
        DEST["Destination Service"]
        CONN["Connectivity Service"]
        EM["SAP Event Mesh\n(Topics & Queues)"]
    end

    subgraph ONPREM["Kurumsal Ağ (On-Premise / Private Cloud)"]
        SCC["SAP Cloud Connector\n(Reverse TLS Tunnel)"]
        S4["SAP S/4HANA\n(OData API & Business Events)"]
    end

    USER -->|"1. Login"| IAS
    IAS -->|"2. Token"| AR
    AR <-->|"3. JWT Doğrulama"| XSUAA
    AR -->|"4. Forward + JWT"| CAP
    CAP -->|"5. Hedef Bilgisi"| DEST
    CAP -->|"6. Principal Propagation"| CONN
    CONN <==>|"7. Şifreli Tünel (Outbound)"| SCC
    SCC -->|"8. RFC / HTTPS"| S4
    S4 -->|"Async Event (SalesOrder.Created)"| EM
    EM -->|"Event Subscription"| CAP
```

### Temel BTP Entegrasyon ve Güvenlik Servisleri

| Servis | Görevi ve Mühendislik Önemi |
| :--- | :--- |
| **SAP Integration Suite** | Kurumsal iPaaS çözümüdür. **Cloud Integration (CPI / iFlows)** ile sistemler arası veri dönüşümü (XML/JSON/IDoc/EDI), **API Management** ile rate-limiting/API Gateway ve **Integration Advisor** ile B2B standart eşleştirmeleri sağlar. |
| **SAP Event Mesh / Advanced Event Mesh** | Asenkron, olay güdümlü (Event-Driven) mimari katmanıdır. S/4HANA'da bir iş olayı gerçekleştiğinde (ör. `sap.s4.beh.salesorder.v1.SalesOrder.Created.v1`) mesaj kuyruğa düşer; BTP'deki CAP veya Kyma servisleri S/4HANA'yı yormadan bu olayı tüketir. |
| **Destination Service** | Dış sistemlerin (S/4HANA, SuccessFactors, 3. parti REST API) URL, kimlik doğrulama tipi (`OAuth2ClientCredentials`, `PrincipalPropagation`, `BasicAuthentication`) ve proxy bilgilerini koddan izole biçimde merkezi olarak saklar. |
| **Connectivity Service & Cloud Connector (SCC)** | Kurumsal güvenlik duvarında (firewall) **gelen (inbound) port açmadan** On-Premise S/4HANA'ya bağlanmayı sağlar. Şirket içine kurulan **Cloud Connector**, BTP'ye doğru kalıcı ve şifreli bir **Reverse Invoke TLS tüneli** açar. **Principal Propagation** ile BTP'de oturum açan kullanıcının kimliği (ör. `ahmet.yilmaz@sirket.com`) S/4HANA'ya güvenli sertifika ile taşınır ve S/4HANA kendi `SU01` yetkilerini uygular. |
| **IAS (Identity Authentication Service)** | Kimlik doğrulama (**Authentication — AuthN**) katmanıdır. Kurumsal Azure AD / Okta / Active Directory ile entegre olarak SAML 2.0 / OIDC tabanlı Single Sign-On (SSO) sağlar. |
| **XSUAA (Extended Services for UAA)** | Yetkilendirme (**Authorization — AuthZ**) katmanıdır. Uygulamanın `xs-security.json` dosyasında tanımlı **Scope** ve **Role Template**'lerini OAuth 2.0 **JWT (JSON Web Token)** içine gömer. CAP katmanındaki `@restrict` kuralları bu JWT'yi doğrular. |

---

## 5. SAP AI Core, Generative AI Hub ve SAP Joule

Modern SAP BTP mimarisinin en hızlı büyüyen katmanı **SAP Business AI** ekosistemidir:

- **SAP AI Core & AI Launchpad:** Makine öğrenmesi (ML) modellerinin eğitimi, ölçeklenebilir Docker container'lar üzerinde barındırılması (serving) ve yaşam döngüsü yönetimi için Kubernetes tabanlı BTP servisidir.
- **Generative AI Hub (AI Core içinde):** Kurumsal gizlilik ve uyumluluk garantisiyle farklı büyük dil modellerine (LLM — Gemini, OpenAI GPT, Claude, Mistral vb.) tek bir güvenli API üzerinden erişim sağlar. **SAP HANA Cloud Vector Engine** ile birleştirildiğinde, kurumsal belgeler ve S/4HANA verileri üzerinde **RAG (Retrieval-Augmented Generation)** senaryoları doğrudan BTP içinde geliştirilir.
- **SAP Joule:** SAP'nin tüm bulut portföyüne (S/4HANA Cloud, SuccessFactors, BTP, Build) gömülü **üretken yapay zeka yardımcı pilotudur (AI Copilot)**. Kullanıcılar doğal dille *"Son 30 günde teslimatı geciken 100.000 TL üzeri siparişleri listele ve tedarikçilere hatırlatma taslağı hazırla"* gibi karmaşık iş akışlarını tetikleyebilir; geliştiriciler ise **Joule Studio** ile kendi CAP/RAP servislerini özel **Joule Skill** ve **AI Agent** olarak yayınlayabilir.

---

## 🔗 İlgili Örnek Dosyalar

- **[examples/schema.cds](./examples/schema.cds)** — `@sap/cds/common`, `Composition`, `Association` ve hesaplanan sütun içeren CAP veri modeli.
- **[examples/cat-service.cds](./examples/cat-service.cds)** — Draft, XSUAA `@restrict`, Bound Action ve Fiori Elements UI Annotation'ları içeren CAP servis tanımı.

---

| ⬅️ Önceki Konu | ⬆️ Alt Modül | ➡️ Sonraki Modül |
| :--- | :---: | ---: |
| [01 — SAP Fiori ve SAPUI5](./01-sap-fiori-ve-ui5.md) | [02-BTP-ve-Fiori README](./README.md) | [06 — Uçtan Uca Senaryolar](../../06-Uctan-Uca-Senaryolar/README.md) |
