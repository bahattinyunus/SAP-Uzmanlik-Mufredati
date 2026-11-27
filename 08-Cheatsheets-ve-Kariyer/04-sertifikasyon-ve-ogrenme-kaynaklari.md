# 04 - SAP Sertifikasyon, Ücretsiz Pratik Ortamları ve Kariyer Yol Haritası

SAP ekosisteminde öğrenmenin en büyük engeli genellikle "pratik yapacak canlı sistem bulamamak" olarak görülür. Ancak günümüzde SAP, **ABAP Cloud, RAP, Fiori ve BTP** öğrenmek isteyen herkes için tamamen **ücretsiz resmi ortamlar ve öğrenme platformları** sunmaktadır.

---

## 1. Ücretsiz SAP Pratik Ortamları (Hands-On Lab Kurulumu)

### A. SAP BTP Free Tier / Trial Hesabı (En Hızlı Başlangıç)
- **Ne Sunar?** SAP BTP Cockpit, **ABAP Environment Trial (Steampunk)**, SAP Business Application Studio (BAS — CAP & Fiori/UI5 geliştirme), SAP Build Apps/Process Automation ve HANA Cloud deneme ortamları.
- **Süre:** 90 gün (süre bitiminde uzatılabilir veya Free Tier ile süresiz kısıtlı kota kullanılabilir).
- **Nasıl Başlanır?**
  1. [account.hanatrial.ondemand.com](https://account.hanatrial.ondemand.com) adresinden ücretsiz SAP hesabı oluşturun.
  2. BTP Cockpit'te **Boosters → Prepare an Account for ABAP Trial** sihirbazını çalıştırarak 5 dakikada bulut tabanlı ABAP Cloud sisteminizi ayağa kaldırın.
  3. Bilgisayarınıza **Eclipse IDE + ABAP Development Tools (ADT)** eklentisini ([tools.hana.ondemand.com](https://tools.hana.ondemand.com)) kurup Service Key ile buluttaki ABAP sistemine bağlanın.

### B. SAP ABAP Platform Trial — Docker Kurulumu (Kendi Bilgisayarınızda Tam Sistem)
Kendi bilgisayarınızda (lokalde) tam yetkili bir ABAP Platform (S/4HANA çekirdeği, Fiori Launchpad, SAP GUI, ADT, RAP) çalıştırmak için SAP'nin resmi Docker imajını kullanabilirsiniz.

- **Minimum Sistem Gereksinimleri:** 16 GB RAM (önerilen 32 GB), ~100-150 GB boş SSD alanı, 4+ CPU çekirdeği, Docker Desktop (Windows'ta WSL2 backend ile).
- **Kurulum Adımları:**
  1. Docker Hub'dan resmi `sapse/abap-cloud-developer-trial` imajını çekin:
     ```bash
     docker pull sapse/abap-cloud-developer-trial:ABAPTRIAL_2022_SP01
     ```
  2. Konteyneri başlatın (portlar: `3200` SAP GUI, `3300` RFC, `8443` HTTPS/ADT, `50000` HTTP):
     ```bash
     docker run --stop-timeout 3600 -i --name a4h -h vhcala4hci \
       -p 3200:3200 -p 3300:3300 -p 8443:8443 -p 30213:30213 -p 50000:50000 -p 50001:50001 \
       sapse/abap-cloud-developer-trial:ABAPTRIAL_2022_SP01 -skip-limits-check
     ```
  3. İlk açılış (veritabanı ve lisans kurulumu) yaklaşık 15-30 dakika sürer. Hazır olduğunda `DEVELOPER` kullanıcısı ile hem **SAP GUI** hem **Eclipse ADT** üzerinden bağlanabilirsiniz.
  4. *İpucu:* Deneme lisansı 90 gün geçerlidir; süre dolduğunda [minisap.sap.com](https://go.support.sap.com/minisap/) üzerinden `A4H` için ücretsiz yeni lisans dosyası indirip `SLICENSE` ile yenileyebilirsiniz.

### C. Resmi Ücretsiz Öğrenme Platformları
| Platform | Adres | Neden Önemli? |
| :--- | :--- | :--- |
| **SAP Learning** | `learning.sap.com` | **Tamamen ücretsiz** resmi Learning Journey'ler (ABAP Cloud, RAP, BTP, S/4HANA FI/MM/SD). Sertifika sınavlarına doğrudan buradan hazırlanılır. |
| **SAP Developers** | `developers.sap.com` | Adım adım kodlu **Tutorial Mission**'lar (BTP Trial üzerinde RAP, Fiori Elements, CAP, Integration Suite uygulamaları). |
| **SAP Community** | `community.sap.com` | SAP ürün yöneticileri ve uzmanlarının güncel blogları, Q&A forumları ve S/4HANA sürüm yenilikleri. |
| **SAP Fiori Apps Library** | `fioriappslibrary.hana.ondemand.com` | Tüm S/4HANA Fiori uygulamalarının App ID, OData servisi, teknik katalog ve rol bilgilerinin resmi kataloğu. |
| **SAP Business Accelerator Hub** | `api.sap.com` | Tüm S/4HANA ve BTP standart OData/REST/SOAP API'lerini, Event'leri ve Released CDS View'ları inceleme ve canlı test etme portalı. |

---

## 2. Resmi SAP Sertifikasyon Yol Haritası (Role-Based, Güncel)

SAP, klasik sürüm bazlı sınavları bırakarak **Rol Bazlı (Role-Based)** ve sürekli güncel tutulan (yıllık kısa değerlendirme ile yenilenen) sertifikasyon modeline geçmiştir.

### A. Teknik / Geliştirme Sertifikaları

| Sertifika Adı | Sınav Kodu | Odak Alanları | Hedef Profil |
| :--- | :--- | :--- | :--- |
| **SAP Certified Associate - Back-End Developer - ABAP Cloud** | `C_ABAPD` | Core ABAP, OO-ABAP, ABAP SQL, CDS View Entities, **RAP**, Clean Core | ABAP Geliştiriciler (En kritik başlangıç sertifikası) |
| **SAP Certified Associate - Backend Developer - SAP Cloud Application Programming Model** | `C_CPE` | SAP BTP, **CAP** (Node.js/Java), CDS, SAP HANA Cloud, Cloud Foundry | Full-Stack / BTP Geliştiriciler |
| **SAP Certified Associate - SAP Fiori Application Developer** | `C_FIORD` | SAPUI5, Fiori Elements, OData V2/V4, SAP Business Application Studio | Frontend / Fiori Geliştiriciler |
| **SAP Certified Associate - Integration Developer** | `C_CPI` | SAP Integration Suite, Cloud Integration (iFlow), API Management, Event Mesh | Entegrasyon Uzmanları |
| **SAP Certified Professional - Solution Architect - SAP BTP** | `P_BTPA` | BTP kurumsal mimari, güvenlik, Clean Core, çoklu sistem tasarımı | Senior / Solution Architect |

### B. Fonksiyonel (S/4HANA) ve Basis Sertifikaları

| Sertifika Adı | Sınav Kodu | Odak Alanları | Hedef Profil |
| :--- | :--- | :--- | :--- |
| **SAP Certified Associate - Implementation Consultant - SAP S/4HANA Cloud Public Edition (Finance)** | `C_S4CFI` / `C_TS4FI` | Universal Journal (`ACDOCA`), G/L, AP/AR, Asset Accounting, Dönem Kapanışı | FI Danışmanları |
| **SAP Certified Associate - SAP S/4HANA Sourcing and Procurement** | `C_TS452` / `C_S4CPR` | P2P, Satınalma, Stok Yönetimi (`MATDOC`), Lojistik Fatura Doğrulama | MM Danışmanları |
| **SAP Certified Associate - SAP S/4HANA Sales** | `C_TS462` / `C_S4CS` | O2C, Fiyatlandırma (`PRCD_ELEMENTS`), Teslimat, Faturalama, Kredi Yönetimi | SD Danışmanları |
| **SAP Certified Associate - SAP S/4HANA System Administration** | `C_TADM` | SAP HANA & S/4HANA kurulum, Transport (TMS), Kullanıcı/Yetki, Performans | Basis / Sistem Yöneticileri |

---

## 3. SAP Kariyer Rolleri Karşılaştırması

SAP dünyasında tek bir "SAP Uzmanı" rolü yoktur; kariyerinizi güçlü yönlerinize göre 4 ana kulvardan birinde derinleştirebilirsiniz:

| Kriter | Fonksiyonel Danışman (FI/MM/SD/PP) | Teknik Danışman (ABAP / Fiori / BTP) | Basis / Sistem & Bulut Yöneticisi | Çözüm Mimarı (Enterprise / Solution Architect) |
| :--- | :--- | :--- | :--- | :--- |
| **Ana Sorumluluk** | İş süreçlerini analiz etme, SPRO/CBC uyarlama, fonksiyonel tasarım (FS), kullanıcı eğitimi | Özel geliştirme (RAP, CDS, UI5, CAP), entegrasyon, performans optimizasyonu | Sistem kurulumu, yükseltme (Upgrade), HANA yönetimi, güvenlik/yetki, yüksek erişilebilirlik | Uçtan uca mimari tasarım, Clean Core yönetişimi, BTP + S/4HANA stratejisi |
| **Kodlama Yoğunluğu** | Düşük (Debug okuma & SQL/CDS temel bilgisi artı değerdir) | **Çok Yüksek** (ABAP Cloud, TypeScript/JS, SQL, CDS) | Orta-Düşük (Linux shell, otomasyon, Terraform/Ansible) | Orta (PoC geliştirme, kod/mimari gözden geçirme) |
| **İş Birimi İletişimi** | **Çok Yüksek** (CFO, tedarik zinciri, satış yöneticileriyle birebir) | Orta (Fonksiyonel danışman ve teknik ekip ile) | Düşük-Orta (BT altyapı, güvenlik ve proje yöneticileri) | **Çok Yüksek** (C-Level yöneticiler ve tüm teknik/fonksiyonel ekipler) |
| **İdeal Başlangıç Altyapısı** | Endüstri Müh., İşletme, İktisat, Maliye, Lojistik | Bilgisayar/Yazılım Müh., Yönetim Bilişim Sistemleri (YBS) | Sistem/Ağ Mühendisliği, Linux/DB/Cloud altyapı deneyimi | 5+ yıl Fonksiyonel veya Teknik SAP proje tecrübesi |

---

## 4. Önerilen 90 Günlük Kişisel Gelişim Planı

1. **Gün 1-30 (Temel & Ortam):** `learning.sap.com` hesabı açın, BTP Trial + Eclipse ADT kurun. ERP süreçlerini (O2C, P2P) ve S/4HANA veri modelini (`ACDOCA`, `MATDOC`, `BUT000`) kavrayın.
2. **Gün 31-60 (Derinleşme & Pratik):** Seçtiğiniz kulvara göre (ABAP Cloud + CDS + RAP veya FI/MM/SD Fiori süreçleri) `developers.sap.com` üzerinden en az 3 uçtan uca uygulamalı proje (ör. RAP ile Fiori Elements uygulaması) geliştirin ve GitHub portföyünüze ekleyin.
3. **Gün 61-90 (Mülakat & Sertifika):** [03 - Mülakat Soruları](./03-mulakat-sorulari-ve-cevaplari.md) rehberiyle teknik tekrar yapın, `learning.sap.com` deneme sorularını çözün ve hedef sertifika sınavına (`C_ABAPD`, `C_TS4FI`, `C_TS452` vb.) girin.

---

## Navigasyon

- ⬅️ **Önceki Rehber:** [03 - Teknik Mülakat Soruları ve Cevapları](./03-mulakat-sorulari-ve-cevaplari.md)
- 🏠 **Modül Ana Sayfası:** [08 - Cheatsheets ve Kariyer](./README.md)
- 🏠 **Ana Müfredat:** [SAP Uzmanlık Müfredatı Ana Sayfa](../README.md)
