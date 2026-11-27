# 🧪 Lab 04: SAP BTP CAP & S/4HANA Business Partner Entegrasyonu (Node.js / TypeScript)

> **Zorluk:** 🔴 İleri | **Tahmini Süre:** 90–120 dk | **Odak:** SAP CAP, TypeScript, OData External Service (`API_BUSINESS_PARTNER`), Custom Handler, Side-by-Side Extension, Lokal Mock & Otomatik Test

---

## 🎯 Senaryo ve Mimari Hedef

**Clean Core** stratejisi gereği, SAP S/4HANA çekirdeğini değiştirmeden **SAP BTP** üzerinde **Side-by-Side Extension** geliştiriyorsunuz. Senaryomuz: Satış temsilcilerinin müşteriler için kredi limiti talebi oluşturduğu bir **Müşteri Kredi Kontrol (Customer Credit Check)** servisi.

Bu CAP servisi:
- Müşteri ana verilerini S/4HANA'nın standart **`API_BUSINESS_PARTNER`** OData servisinden (geliştirme aşamasında lokal mock, canlıda SAP BTP Destination üzerinden) okuyacak,
- Yeni bir kredi kontrol talebi geldiğinde müşterinin S/4HANA'da gerçekten var olduğunu doğrulayacak,
- `approveCreditLimit` custom action'ı ile kredi talebini onaylayacak.

```mermaid
flowchart LR
    CLIENT["HTTP Client / Fiori UI"] -->|OData V4| CAP["CAP Service<br/>(Node.js + TypeScript)"]
    CAP -->|Local DB| SQLITE["SQLite (Dev)<br/>SAP HANA (Prod)"]
    CAP -->|Remote OData / Mock| S4["S/4HANA<br/>API_BUSINESS_PARTNER"]
```

---

## 📝 Adım 1: TypeScript Destekli CAP Projesi Oluşturma

### Görev
Terminalinizde `@sap/cds-dk` kurulu olduğunu doğrulayın, yeni bir TypeScript CAP projesi başlatın ve gerekli bağımlılıkları yükleyin.

<details>
<summary>💡 İpuçları (Adım 1)</summary>

- `cds init` komutu `--add typescript` bayrağıyla `tsconfig.json` ve gerekli devDependencies paketlerini otomatik kurar.
- Remote OData çağrıları için `@sap-cloud-sdk/http-client` ve `@sap-cloud-sdk/resilience` paketleri CAP tarafından kullanılır.

</details>

<details>
<summary>✅ Tam Çözüm (Adım 1)</summary>

```bash
# 1. CAP CLI kurulumunu kontrol et (yoksa kur)
npm install -g @sap/cds-dk

# 2. Projeyi başlat
cds init s4-bp-credit-app --add typescript,sqlite
cd s4-bp-credit-app

# 3. Remote servis ve test bağımlılıklarını ekle
npm install @sap-cloud-sdk/http-client @sap-cloud-sdk/resilience
npm install -D @cap-js/cds-test jest ts-jest @types/jest
```

</details>

---

## 📝 Adım 2: Domain Modeli (`db/schema.cds`) ve External Service (`API_BUSINESS_PARTNER`)

### Görev
1. S/4HANA `API_BUSINESS_PARTNER` servisinin sadeleştirilmiş CDS arayüzünü `srv/external/API_BUSINESS_PARTNER.cds` dosyasına tanımlayın (gerçek projede SAP Business Accelerator Hub'dan indirilen `.edmx` dosyasını `cds import API_BUSINESS_PARTNER.edmx` ile içeri aktarabilirsiniz).
2. `srv/external/data/API_BUSINESS_PARTNER-A_BusinessPartner.csv` dosyasına lokal mock testler için 3 örnek müşteri verisi ekleyin.
3. `db/schema.cds` içinde `cuid` ve `managed` aspect'lerini kullanan `CustomerCreditChecks` tablosunu oluşturun.
4. `package.json` içindeki `cds.requires` bölümüne `API_BUSINESS_PARTNER` servisini ekleyin.

<details>
<summary>💡 İpuçları (Adım 2)</summary>

- CAP'te `cds.requires.API_BUSINESS_PARTNER.model` tanımı yapıldığında, `cds watch` çalıştırıldığında bu servis otomatik olarak **lokal mock OData servisi** gibi ayağa kalkar!
- CSV dosya adı `<Namespace>-<EntityName>.csv` formatında olmalıdır.

</details>

<details>
<summary>✅ Tam Çözüm (Adım 2)</summary>

**1. `srv/external/API_BUSINESS_PARTNER.cds`**
```cds
namespace API_BUSINESS_PARTNER;

entity A_BusinessPartner {
  key BusinessPartner          : String(10);
      BusinessPartnerFullName  : String(81);
      BusinessPartnerCategory  : String(1);
      Customer                 : String(10);
      BusinessPartnerIsBlocked : Boolean;
}
```

**2. `srv/external/data/API_BUSINESS_PARTNER-A_BusinessPartner.csv`**
```csv
BusinessPartner;BusinessPartnerFullName;BusinessPartnerCategory;Customer;BusinessPartnerIsBlocked
1000001;Anadolu Makina A.S.;2;0001000001;false
1000002;Ege Lojistik Ltd.;2;0001000002;false
1000003;Blokeli Musteri A.S.;2;0001000003;true
```

**3. `db/schema.cds`**
```cds
namespace sap.credit;

using { cuid, managed, Currency } from '@sap/cds/common';

entity CustomerCreditChecks : cuid, managed {
  businessPartner : String(10) not null;
  partnerName     : String(81);
  requestedLimit  : Decimal(15, 2) not null;
  currency        : Currency;
  status          : String(20) default 'PENDING' enum {
    PENDING;
    APPROVED;
    REJECTED;
  };
  riskScore       : Integer;
  notes           : String(250);
}
```

**4. `package.json` (`cds.requires` bölümü)**
```json
{
  "cds": {
    "requires": {
      "db": { "kind": "sqlite" },
      "API_BUSINESS_PARTNER": {
        "kind": "odata-v2",
        "model": "srv/external/API_BUSINESS_PARTNER",
        "[production]": {
          "credentials": {
            "destination": "S4HANA_BUPA",
            "path": "/sap/opu/odata/sap/API_BUSINESS_PARTNER"
          }
        }
      }
    }
  }
}
```

</details>

---

## 📝 Adım 3: CAP Servis Tanımı (`srv/credit-service.cds`)

### Görev
`CreditService` adında `/odata/v4/credit` yolundan yayınlanan bir servis tanımlayın:
- `CustomerCreditChecks` entity'sini projection olarak açın ve üzerine `approveCreditLimit(reason: String)` bound action ekleyin.
- S/4HANA'dan okunacak `BusinessPartners` entity'sini `@readonly` olarak açın.

<details>
<summary>💡 İpuçları (Adım 3)</summary>

- Bound action, ilgili entity'nin `actions { ... }` bloğunda tanımlanır ve OData V4'te `POST /odata/v4/credit/CustomerCreditChecks(<ID>)/CreditService.approveCreditLimit` olarak çağrılır.

</details>

<details>
<summary>✅ Tam Çözüm (Adım 3)</summary>

**`srv/credit-service.cds`**
```cds
using { sap.credit as db } from '../db/schema';
using { API_BUSINESS_PARTNER as bupa } from './external/API_BUSINESS_PARTNER';

service CreditService @(path: '/odata/v4/credit') {

  entity CustomerCreditChecks as projection on db.CustomerCreditChecks
    actions {
      action approveCreditLimit(reason: String) returns CustomerCreditChecks;
    };

  @readonly
  entity BusinessPartners as projection on bupa.A_BusinessPartner {
    key BusinessPartner,
        BusinessPartnerFullName as FullName,
        Customer,
        BusinessPartnerIsBlocked as IsBlocked
  };

}
```

</details>

---

## 📝 Adım 4: TypeScript Custom Handler (`srv/credit-service.ts`)

### Görev
Aşağıdaki 3 iş kuralını TypeScript ile `srv/credit-service.ts` içinde geliştirin:
1. **`ON READ BusinessPartners`:** Gelen OData sorgusunu (`req.query`) `API_BUSINESS_PARTNER` servisine delege edin (`bupaSrv.run(req.query)`).
2. **`BEFORE CREATE CustomerCreditChecks`:**
   - `requestedLimit <= 0` ise `req.reject(400, ...)` ile reddedin.
   - `API_BUSINESS_PARTNER` üzerinden ilgili `businessPartner` kaydını sorgulayın:
     - Kayıt yoksa `404` dönün.
     - `BusinessPartnerIsBlocked === true` ise `422` ("Blokeli müşteri için kredi talebi açılamaz") dönün.
     - Geçerliyse `req.data.partnerName` alanını S/4HANA'dan gelen tam ad ile otomatik doldurun ve basit bir `riskScore` hesaplayın (`requestedLimit > 100000 ? 75 : 25`).
3. **`ON approveCreditLimit`:** Kaydın durumunu `'APPROVED'` yapın, `notes` alanına gelen onay gerekçesini yazın ve güncel kaydı döndürün.

<details>
<summary>💡 İpuçları (Adım 4)</summary>

- `cds.ApplicationService` sınıfından kalıtım alarak `async init()` içinde `const bupa = await cds.connect.to('API_BUSINESS_PARTNER');` bağlantısını kurun.
- Handler sonunda `return super.init();` çağrısını unutmayın.
- Bound action içinde hedef kaydın anahtarına `req.params[0]` üzerinden erişebilirsiniz.

</details>

<details>
<summary>✅ Tam Çözüm (Adım 4)</summary>

**`srv/credit-service.ts`**
```ts
import cds, { Request } from '@sap/cds';

export class CreditService extends cds.ApplicationService {
  async init() {
    const bupa = await cds.connect.to('API_BUSINESS_PARTNER');
    const { CustomerCreditChecks, BusinessPartners } = this.entities;

    // 1. Remote / Mock S/4HANA Business Partner okuma delegasyonu
    this.on('READ', BusinessPartners, async (req: Request) => {
      return bupa.run(req.query);
    });

    // 2. Kredi talebi oluşturulmadan önce S/4HANA doğrulama ve zenginleştirme
    this.before('CREATE', CustomerCreditChecks, async (req: Request) => {
      const { businessPartner, requestedLimit } = req.data;

      if (!requestedLimit || Number(requestedLimit) <= 0) {
        return req.reject(400, 'Talep edilen kredi limiti 0’dan büyük olmalıdır.');
      }

      const partner = await bupa.run(
        SELECT.one
          .from('API_BUSINESS_PARTNER.A_BusinessPartner')
          .columns('BusinessPartner', 'BusinessPartnerFullName', 'BusinessPartnerIsBlocked')
          .where({ BusinessPartner: businessPartner })
      );

      if (!partner) {
        return req.reject(404, `S/4HANA sisteminde ${businessPartner} numaralı Business Partner bulunamadı.`);
      }

      if (partner.BusinessPartnerIsBlocked) {
        return req.reject(422, `${partner.BusinessPartnerFullName} blokeli olduğu için kredi talebi açılamaz.`);
      }

      // S/4HANA'dan gelen isimle veriyi zenginleştir
      req.data.partnerName = partner.BusinessPartnerFullName;
      req.data.status = 'PENDING';
      req.data.riskScore = Number(requestedLimit) > 100000 ? 75 : 25;
    });

    // 3. Custom Bound Action: Kredi Limiti Onayı
    this.on('approveCreditLimit', CustomerCreditChecks, async (req: Request) => {
      const id = (req.params[0] as { ID?: string })?.ID ?? req.params[0];
      const reason = req.data?.reason || 'Kredi komitesi tarafından onaylandı.';

      const existing = await SELECT.one.from(CustomerCreditChecks).where({ ID: id });
      if (!existing) {
        return req.reject(404, 'Kredi kontrol kaydı bulunamadı.');
      }
      if (existing.status === 'APPROVED') {
        return req.reject(409, 'Bu kredi talebi zaten onaylanmış.');
      }

      await UPDATE(CustomerCreditChecks)
        .set({ status: 'APPROVED', notes: reason })
        .where({ ID: id });

      return SELECT.one.from(CustomerCreditChecks).where({ ID: id });
    });

    return super.init();
  }
}
```

</details>

---

## 📝 Adım 5: Lokal Çalıştırma, HTTP Testleri ve Otomatik Test (`cds-test`)

### Görev
1. `cds watch` komutu ile uygulamayı lokalde ayağa kaldırın (hem `CreditService` hem de mock `API_BUSINESS_PARTNER` aynı anda çalışacaktır).
2. `test/requests.http` dosyası ile:
   - Mock S/4HANA müşterilerini listeleyin,
   - Geçerli müşteri (`1000001`) için kredi talebi oluşturun,
   - Blokeli müşteri (`1000003`) için `422` hatasını doğrulayın,
   - Oluşturulan kaydı `approveCreditLimit` ile onaylayın.
3. Opsiyonel olarak `@cap-js/cds-test` ile otomatik entegrasyon testi yazın.

<details>
<summary>✅ Tam Çözüm (Adım 5)</summary>

**1. Uygulamayı Başlatma**
```bash
cds watch
```

**2. `test/requests.http` (VS Code REST Client ile adım adım çalıştırın)**
```http
### 1. S/4HANA (Mock) Business Partner listesini getir
GET http://localhost:4004/odata/v4/credit/BusinessPartners

### 2. Geçerli müşteri (1000001) için kredi talebi oluştur
# @name createCheck
POST http://localhost:4004/odata/v4/credit/CustomerCreditChecks
Content-Type: application/json

{
  "businessPartner": "1000001",
  "requestedLimit": 150000.00,
  "currency_code": "TRY",
  "notes": "Yıllık çerçeve sözleşme artışı"
}

### 3. Blokeli müşteri (1000003) için 422 hatasını test et
POST http://localhost:4004/odata/v4/credit/CustomerCreditChecks
Content-Type: application/json

{
  "businessPartner": "1000003",
  "requestedLimit": 50000.00,
  "currency_code": "TRY"
}

### 4. Oluşturulan kredi talebini onayla
@checkId = {{createCheck.response.body.ID}}
POST http://localhost:4004/odata/v4/credit/CustomerCreditChecks({{checkId}})/CreditService.approveCreditLimit
Content-Type: application/json

{
  "reason": "Finans direktörü onayladı"
}
```

**3. `test/credit-service.test.ts` (Otomatik Entegrasyon Testi)**
```ts
import cds from '@sap/cds';

describe('CreditService Integration Tests', () => {
  const { GET, POST, expect } = cds.test(__dirname + '/..');

  it('should read mocked S/4HANA Business Partners', async () => {
    const { status, data } = await GET('/odata/v4/credit/BusinessPartners');
    expect(status).to.equal(200);
    expect(data.value.length).to.be.greaterThanOrEqual(3);
  });

  it('should create and approve a credit check for active partner', async () => {
    const createRes = await POST('/odata/v4/credit/CustomerCreditChecks', {
      businessPartner: '1000001',
      requestedLimit: 120000,
      currency_code: 'TRY',
    });
    expect(createRes.status).to.equal(201);
    expect(createRes.data.partnerName).to.equal('Anadolu Makina A.S.');
    expect(createRes.data.riskScore).to.equal(75);

    const approveRes = await POST(
      `/odata/v4/credit/CustomerCreditChecks(${createRes.data.ID})/CreditService.approveCreditLimit`,
      { reason: 'Otomatik test onayı' }
    );
    expect(approveRes.status).to.equal(200);
    expect(approveRes.data.status).to.equal('APPROVED');
  });

  it('should reject credit check for blocked partner (1000003)', async () => {
    await expect(
      POST('/odata/v4/credit/CustomerCreditChecks', {
        businessPartner: '1000003',
        requestedLimit: 50000,
        currency_code: 'TRY',
      })
    ).to.be.rejectedWith(/422/);
  });
});
```

</details>

---

## 🎉 Tebrikler!

Modül 07'deki tüm pratik laboratuvarları tamamladınız. Artık hem S/4HANA çekirdek analizleri (Modern ABAP SQL & CDS), hem sürdürülebilir OO-ABAP mimarisi, hem ABAP RAP (OData V4 + Fiori Elements), hem de SAP BTP CAP ile Side-by-Side entegrasyon geliştirme konusunda uçtan uca pratik deneyime sahipsiniz.

---

## 🧭 Navigasyon

| ⬅️ Önceki Lab | 🏠 Modül Ana Sayfası | Sonraki Modül ➡️ |
| :--- | :---: | ---: |
| [Lab 03: İlk RAP Servisin](./lab-03-ilk-rap-servisin.md) | [07 - Pratik Lablar](./README.md) | [08 - Cheatsheets ve Kariyer](../08-Cheatsheets-ve-Kariyer/README.md) |
