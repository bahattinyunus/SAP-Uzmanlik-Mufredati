# 01 — Eclipse ADT, abapGit, ATC ve ABAP Unit

Modern SAP geliştirme dünyasında (S/4HANA, SAP BTP ABAP Environment / Steampunk ve ABAP Cloud) geliştirme aracı artık klasik SAP GUI (`SE38`/`SE80`) değil, **Eclipse tabanlı ABAP Development Tools (ADT)** ortamıdır. CDS View Entity, RAP (RESTful Application Programming Model), Behavior Definition ve AMDP gibi modern nesneler yalnızca ADT üzerinden oluşturulabilir ve düzenlenebilir.

---

## 1. Eclipse ADT (ABAP Development Tools) Kurulumu

### Kurulum Adımları
1. **Eclipse IDE İndirme:** [eclipse.org](https://www.eclipse.org/downloads/) üzerinden **Eclipse IDE for Java Developers** (veya güncel LTS sürümü) indirilir.
2. **ADT Eklentisini Yükleme:**
   - Eclipse içinde `Help -> Install New Software...` menüsüne girilir.
   - **Work with:** alanına resmi SAP güncelleme adresi yazılır:
     ```text
     https://tools.hana.ondemand.com/latest
     ```
   - Listeden **ABAP Development Tools** seçilir, lisans sözleşmesi onaylanır ve kurulum tamamlandıktan sonra Eclipse yeniden başlatılır.
3. **ABAP Perspektifine Geçiş:**
   - Sağ üst köşeden `Open Perspective -> ABAP` seçilir.
4. **ABAP Projesi Oluşturma:**
   - **On-Premise / Private Cloud:** `File -> New -> ABAP Project` seçilerek SAP Logon (`SAPUILandscape.xml`) içindeki sistem bağlantısı eklenir.
   - **SAP BTP ABAP Environment / Trial:** `File -> New -> ABAP Cloud Project` seçilerek Service Key veya BTP URL ile OAuth girişi yapılır.

### En Kritik Eclipse ADT Kısayolları

ADT üretkenliğinin anahtarı klavye kısayollarıdır:

| Kısayol (Windows / Linux) | İşlev | Açıklama |
| :--- | :--- | :--- |
| `Ctrl + Shift + A` | **Open ABAP Development Object** | Program, sınıf, CDS, tablo veya fonksiyonu adıyla anında açar (`SE80` ağaç aramasının yerini alır) |
| `Ctrl + 1` | **Quick Fix** | Eksik metot oluşturma, kullanılmayan değişkeni silme, inline declaration önerisi, local test class üretme |
| `Ctrl + Space` | **Code Completion** | Akıllı kod tamamlama ve parametre şablonları |
| `Shift + F1` | **Pretty Printer (Format)** | Kodu sistemin belirlediği format kurallarına göre hizalar |
| `Ctrl + F3` | **Activate** | Aktif nesneyi derler ve etkinleştirir |
| `Ctrl + Shift + F3` | **Activate All** | Değiştirilen tüm pasif nesneleri tek seferde etkinleştirir |
| `F3` / `Ctrl + Click` | **Navigate To** | Değişken, sınıf, metot veya tablo tanımına gider |
| `F2` | **ABAP Element Info** | İmlecin üzerindeki nesnenin tipini, imzasını ve dokümantasyonunu popup olarak gösterir |
| `Ctrl + Shift + G` | **Where-Used List** | Nesnenin sistem genelinde nerelerde kullanıldığını bulur |
| `Ctrl + Shift + F10` | **Run ABAP Unit Tests** | Sınıf içindeki tüm ABAP Unit testlerini çalıştırır |
| `F9` | **Run as ABAP Application (Console)** | `IF_OO_ADT_CLASSRUN` implemente eden sınıfı doğrudan ADT konsolunda çalıştırır |
| `Ctrl + Shift + L` | **Shortcut List** | Tüm kısayolların listesini gösterir |

---

## 2. Klasik SAP GUI (`SE80` / `SE38`) vs Eclipse ADT Karşılaştırması

| Özellik | Klasik SAP GUI (`SE80` / `SE38` / `SE24`) | Eclipse ADT |
| :--- | :--- | :--- |
| **CDS View Entity & RAP** | Desteklenmez (sadeceSalt okunur veya hiç açılmaz) | Tam destek (DDL, DCL, BDEF, Service Definition/Binding) |
| **AMDP (SQLScript)** | Oluşturulamaz ve düzenlenemez | Tam sözdizimi renklendirme, doğrulama ve HANA debugger |
| **Çoklu Sistem / Sekme** | Her pencere ayrı SAP GUI oturumu | Tek IDE içinde birden fazla sistem ve sınırsız sekme |
| **Refactoring & Quick Fix** | Sınırlı yeniden adlandırma | `Ctrl + 1` ile metod çıkarma, arayüz implementasyonu, otomatik düzeltme |
| **Sınıf Görünümü** | Form tabanlı (Metotlar/Özellikler ayrı ekranlarda) | Tam kaynak kodu tabanlı (Source-code based class editor) |
| **ABAP Cloud / BTP** | Kullanılamaz | Tek resmi geliştirme ortamı |
| **Statik Analiz & TDD** | Manuel menü adımları | Anlık ATC entegrasyonu, tek tuşla ABAP Unit ve Coverage analizi |
| **Performans & Arama** | Yavaş ekran geçişleri | Hızlı global arama (`Ctrl + H`), anlık nesne açma (`Ctrl + Shift + A`) |

---

## 3. abapGit ile GitHub Entegrasyonu

SAP'nin yerleşik taşıma mekanizması (**CTS — Change and Transport System**) sistemler arası (`DEV -> QAS -> PRD`) geçişi yönetir ancak modern yazılım geliştirmedeki **branching, Pull Request, code review ve açık kaynak paylaşımı** için yeterli değildir. **abapGit**, ABAP geliştirme nesnelerini Git depolarıyla (GitHub, GitLab, Azure DevOps, Bitbucket) senkronize eden açık kaynaklı standart araçtır.

### Çalışma Mimarisi
1. **SAP Sistemine Kurulum:**
   - **Standalone sürüm:** Tek bir rapor (`ZABAPGIT_STANDALONE`) sisteme kopyalanır ve çalıştırılır.
   - **Developer sürüm:** `abapGit` kendi reposu üzerinden sisteme çekilir (güncel kalmak için önerilir).
   - **ADT Entegrasyonu:** Eclipse'e **abapGit Plugin for ADT** eklentisi (`https://eclipse.abapgit.org/updatesite/`) kurularak SAP GUI'ye hiç geçmeden doğrudan Eclipse içinden `Stage -> Commit -> Push / Pull` yapılabilir.
2. **Temel İş Akışı:**
   - SAP'de geliştirme nesneleri bir **Package** (ör. `ZFIN_INVOICE`) altında toplanır.
   - abapGit'te yeni bir **Online Repo** oluşturulur ve GitHub repo URL'si ile SAP paketi eşleştirilir.
   - ADT'de kod geliştirilip aktive edilir.
   - **abapGit Repositories** görünümünde değişen dosyalar (`*.clas.abap`, `*.ddls.asddls`, `*.tabl.xml` vb.) **Stage** edilir, commit mesajı yazılır ve GitHub'a **Push** edilir.
   - Takım arkadaşları veya CI/CD ortamı aynı repodan **Pull** ederek nesneleri kendi SAP sistemine alır.

> **Not (gCTS & ABAP Cloud):** Modern S/4HANA sürümlerinde SAP'nin yerleşik **gCTS (Git-Enabled Change and Transport System)** çözümü kurumsal transport yönetimini Git ile birleştirirken, açık kaynak kütüphane paylaşımı ve geliştirici iş akışlarında **abapGit** hâlâ endüstri standardıdır.

---

## 4. ATC (ABAP Test Cockpit) ile Statik Kod Kalitesi

**ATC (ABAP Test Cockpit)**, klasik Code Inspector (`SCI`) altyapısını genişleten, SAP'nin merkezi statik kod analizi ve kalite kapısı aracıdır.

### ATC Neleri Kontrol Eder?
- **Güvenlik Açıkları:** SQL Injection, otorizasyon kontrolü eksikleri (`AUTHORITY-CHECK`), güvenli olmayan dinamik çağrılar.
- **Performans Sorunları:** Döngü içinde `SELECT` (`SELECT` inside `LOOP`), `SELECT *` kullanımı, eksik `WHERE` koşulları, HANA üzerinde sıralama garantisi olmayan sorgular (`ORDER BY` olmadan `READ TABLE ... BINARY SEARCH`).
- **S/4HANA & ABAP Cloud Hazırlığı:** `S4HANA_READINESS` ve `ABAP_CLOUD_DEVELOPMENT_DEFAULT` kontrol varyantları ile kullanımdan kaldırılmış tablolar (`BSEG`, `KONV`, `VBUK` vb.) ve yasaklı API'ler (Released API kontrolü) tespit edilir.
- **Clean ABAP / Syntax:** Kullanılmayan değişkenler, ölü kod, eksik exception yönetimi.

### ADT Üzerinde Kullanım
- Paket, sınıf veya program üzerinde sağ tık -> `Run As -> ABAP Test Cockpit` (veya `Ctrl + Shift + F2`).
- **ATC Problems** görünümünde bulgular **Priority 1 (Error)**, **Priority 2 (Warning)**, **Priority 3 (Information)** olarak listelenir.
- Birçok bulgu doğrudan `Ctrl + 1` (Quick Fix) ile otomatik düzeltilebilir.
- Transport serbest bırakılırken (`SE09`/`SE10`) ATC kontrolü zorunlu hale getirilerek hatalı kodun QA/PRD sistemine çıkması engellenir.

---

## 5. ABAP Unit ve TDD (Test-Driven Development)

**ABAP Unit**, ABAP sınıflarının iş mantığını izole ve tekrarlanabilir şekilde doğrulamak için yerleşik xUnit tabanlı birim test çerçevesidir. Test kodları üretim ortamında çalıştırılmaz ve sınıfın **Test Classes** sekmesinde (`FOR TESTING`) tutulur.

### Temel Yapı ve Yaşam Döngüsü Metotları
- `CLASS ltcl_... DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.`
  - **DURATION:** `SHORT` (< 60 sn), `MEDIUM`, `LONG`
  - **RISK LEVEL:** `HARMLESS` (DB değişikliği yok), `DANGEROUS`, `CRITICAL`
- `setup` / `teardown`: Her test metodundan önce ve sonra çalışır.
- `class_setup` / `class_teardown`: Test sınıfı başlamadan ve bittikten sonra bir kez çalışır.
- `cl_abap_unit_assert`: Doğrulama (assertion) metodlarını barındırır:
  - `assert_equals( act = ... exp = ... )`
  - `assert_true( ... )` / `assert_false( ... )`
  - `assert_initial( ... )` / `assert_not_initial( ... )`
  - `fail( msg = ... )`

### Test Edilebilirlik ve İzolasyon (Test Doubles)
Gerçek veritabanına veya dış servislere bağımlı kodlar birim testini kırılgan yapar. Modern ABAP'ta izolasyon için:
1. **Dependency Injection (DI):** Bağımlılıklar `INTERFACE` üzerinden `constructor` parametresiyle alınır; test sırasında gerçek sınıf yerine sahte (Mock/Stub) implementasyon enjekte edilir.
2. **ABAP SQL Test Double Framework (`cl_osql_test_environment`):** Veritabanı tablolarını bellekte taklit ederek `SELECT` sorgularını gerçek DB'ye dokunmadan test eder.
3. **CDS Test Double Framework (`cl_cds_test_environment`):** CDS View'ları izole şekilde test etmek için kullanılır.

> **Uygulama:** Eksiksiz bir ABAP Unit test sınıfı ve exception testi örneği için [`examples/zcl_invoice_calculator.abap`](./examples/zcl_invoice_calculator.abap) dosyasını inceleyin.

---

## Özet Kontrol Listesi

- [ ] Eclipse ADT kurulu ve `Ctrl + Shift + A`, `Ctrl + 1`, `Ctrl + F3`, `Ctrl + Shift + F10` kısayollarına hakimim.
- [ ] Geliştirmelerimi abapGit ile GitHub üzerinde versiyonlayabiliyorum.
- [ ] Her transport öncesi ATC çalıştırıp Priority 1 & 2 bulgularını temizliyorum.
- [ ] İş mantığı sınıflarıma `cl_abap_unit_assert` ile ABAP Unit testleri yazıyorum.

---

**Sonraki Konu:** [02 — Modern OO-ABAP Rehberi →](./02-modern-oo-abap-rehberi.md)
