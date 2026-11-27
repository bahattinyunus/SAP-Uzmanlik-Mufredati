# 🧪 Modül 07: Pratik Lablar ve Vaka Çalışmaları

Teorik bilgiyi gerçek dünya SAP geliştirme pratiğine dönüştürmek için tasarlanmış **uygulamalı (hands-on)** laboratuvar kataloğuna hoş geldiniz. Her laboratuvar; gerçekçi bir iş senaryosu, adım adım görevler, takıldığınızda açabileceğiniz ipuçları ve `<details>` blokları içine gizlenmiş açıklamalı tam çözümler içerir.

---

## 📋 Lab Kataloğu

| # | Laboratuvar | Odak Teknolojiler | Zorluk | Tahmini Süre | Ön Koşullar |
| :-: | :--- | :--- | :-: | :-: | :--- |
| **01** | [Sipariş Tablo Analizi (O2C SQL & CDS)](./lab-01-siparis-tablo-analizi.md) | Modern ABAP SQL, `VBAK`/`VBAP`/`KNA1`/`VBRK`/`ACDOCA`, CDS View Entity, Window Functions | 🟢 Başlangıç – Orta | 60–90 dk | Temel SQL ve ABAP veri tipleri bilgisi |
| **02** | [OO-ABAP İndirim Motoru](./lab-02-oo-abap-indirim-motoru.md) | OO-ABAP, Strategy Design Pattern, Exception Handling, ABAP Unit Test | 🟡 Orta | 75–90 dk | ABAP sınıfları, arayüzler (interface) ve temel OOP |
| **03** | [İlk RAP Servisin (Sipariş Onay Uygulaması)](./lab-03-ilk-rap-servisin.md) | ABAP RAP (Managed), CDS, BDEF, EML, OData V4, Fiori Elements Preview | 🟠 Orta – İleri | 90–120 dk | Eclipse ADT kurulumu, ABAP BTP Trial hesabı, Lab 01–02 |
| **04** | [SAP BTP CAP & S/4HANA Entegrasyonu](./lab-04-btp-cap-entegrasyon.md) | SAP CAP (Node.js / TypeScript), CDS, OData External Service (`API_BUSINESS_PARTNER`), Mock & Test | 🔴 İleri | 90–120 dk | Node.js (v18+), TypeScript temelleri, REST/OData bilgisi |

---

## 🎯 Laboratuvarlardan En Yüksek Verimi Alma Yöntemi

Her laboratuvarı aşağıdaki **4 adımlı disiplin** ile tamamlamanız önerilir:

1. **Senaryoyu ve Gereksinimleri Oku:** Çözüme bakmadan önce iş problemini, girdi tablolarını/verilerini ve beklenen çıktıyı netleştir.
2. **Önce Kendin Dene:** Kodunu kendi geliştirme ortamında (Eclipse ADT veya VS Code) sıfırdan yaz. Hata almak öğrenme sürecinin en değerli parçasıdır.
3. **İpuçlarını Kullan:** Takıldığın noktada doğrudan çözüme atlamak yerine önce `💡 İpuçları` bloğunu aç ve kendi çözümünü düzeltmeye çalış.
4. **Referans Çözümle Karşılaştır:** Kendi çözümün çalıştıktan sonra `✅ Tam Çözüm` bloğunu incele; Clean Core uyumluluğu, performans ve kod okunabilirliği açısından farkları not al.

---

## 🛠️ Geliştirme Ortamı Hazırlığı

Laboratuvarları uygulayabilmek için aşağıdaki ücretsiz geliştirme araçlarını hazır bulundurmanız yeterlidir:

- **Lab 01, 02 ve 03 (ABAP / RAP):**
  - [SAP BTP Trial](https://cockpit.hanatrial.ondemand.com/) üzerinde ücretsiz **ABAP Environment (Steampunk)** instance'ı
  - [Eclipse IDE](https://www.eclipse.org/downloads/) + **ABAP Development Tools (ADT)** eklentisi (`https://tools.hana.ondemand.com/latest`)
- **Lab 04 (BTP CAP):**
  - **Node.js** (LTS v18 veya v20+) ve `npm`
  - **SAP CAP CLI:** `npm install -g @sap/cds-dk`
  - **Visual Studio Code** + *SAP CDS Language Support* & *REST Client* eklentileri

> [!TIP]
> SAP BTP ABAP Trial ortamında klasik SAP ERP tabloları (`VBAK`, `KNA1` vb.) doğrudan bulunmayabilir. **Lab 01** içindeki sorgular hem gerçek S/4HANA sistemlerinde doğrudan çalışacak şekilde tasarlanmıştır hem de CDS/SQL mantığını kendi test tablolarınızla pratik edebileceğiniz temiz bir mimari sunar. **Lab 02** ve **Lab 03** ise %100 ABAP Cloud (Steampunk / BTP Trial) uyumludur.

---

## 🧭 Navigasyon

| ⬅️ Önceki Modül | 🏠 Ana Müfredat | Sonraki Modül ➡️ |
| :--- | :---: | ---: |
| [06 - Uçtan Uca Senaryolar](../06-Uctan-Uca-Senaryolar/README.md) | [Ana Sayfa](../README.md) | [08 - Cheatsheets ve Kariyer](../08-Cheatsheets-ve-Kariyer/README.md) |
