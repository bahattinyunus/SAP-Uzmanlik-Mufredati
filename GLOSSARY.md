# SAP & Kurumsal Mimari Terimler Sözlüğü (Glossary)

Bu sözlük, **SAP Uzmanlık Müfredatı** boyunca karşılaşacağınız temel ERP, SAP S/4HANA, ABAP Cloud, RAP, Fiori/UI5 ve SAP BTP terimlerini A'dan Z'ye tek bir hızlı başvuru kaynağında toplar.

---

### Hızlı Alfabe Navigasyonu

[A](#a) | [B](#b) | [C](#c) | [D](#d) | [E](#e) | [F](#f) | [G](#g) | [H](#h) | [I](#i) | [K](#k) | [L](#l) | [M](#m) | [O](#o) | [P](#p) | [R](#r) | [S](#s) | [T](#t) | [U](#u) | [V](#v) | [W](#w) | [X](#x)

---

## A

### ABAP (Advanced Business Application Programming)
SAP'nin kurumsal iş uygulamaları geliştirmek için oluşturduğu yüksek seviyeli, nesne yönelimli (OO-ABAP) programlama dilidir. S/4HANA ve SAP BTP ABAP Environment üzerinde modern **ABAP Cloud** modeliyle evrimleşmiştir.

### ABAP Cloud
SAP S/4HANA (Public/Private Cloud ve On-Premise 2022+) ile SAP BTP için tasarlanmış, yalnızca SAP tarafından serbest bırakılmış (released) API'lere izin veren, **Clean Core** uyumlu modern ABAP geliştirme modelidir.

### ACDOCA (Universal Journal Entry Line Items)
SAP S/4HANA'nın finansal çekirdeğini oluşturan **Universal Journal** tablosudur. Klasik R/3/ECC'deki `BSEG`, `FAGLFLEXA`, `COEP`, `ANEP` ve `MLIT` gibi çok sayıda FI/CO/AA tablosunu tek bir sütun bazlı (columnar) gerçeklik kaynağında birleştirir.

### ADT (ABAP Development Tools)
Eclipse tabanlı modern ABAP geliştirme ortamıdır. Klasik SAP GUI'deki `SE80`/`SE38` işlemlerinin yerini alır; CDS View, RAP, AMDP ve ABAP Cloud geliştirmeleri yalnızca ADT üzerinden yapılabilir.

### ALV (ABAP List Viewer / SAP List Viewer)
SAP içinde tablo formatındaki raporları sıralama, filtreleme, alt toplam alma ve Excel'e aktarma gibi standart özelliklerle sunan yerleşik raporlama bileşenidir (`CL_SALV_TABLE`, IDA ALV).

### AMDP (ABAP Managed Database Procedures)
SAP HANA veritabanında çalışan SQLScript prosedürlerini doğrudan ABAP sınıfları içinde yazmayı, yönetmeyi ve taşımayı (transport) sağlayan **Code Pushdown** mekanizmasıdır.

### ATP (Available-to-Promise)
Satış siparişi girildiğinde bir malzemenin istenen tarihte ve miktarda teslim edilip edilemeyeceğini mevcut stok, açık satınalma ve üretim siparişlerine bakarak gerçek zamanlı kontrol eden mekanizmadır (S/4HANA'da **aATP**).

---

## B

### BAdI (Business Add-In)
SAP standart kodunu değiştirmeden (modification yapmadan) belirli genişletme noktalarına özel iş mantığı eklemeyi sağlayan nesne yönelimli genişletme (enhancement) mekanizmasıdır.

### BAPI (Business Application Programming Interface)
SAP iş nesnelerine (örn. Satınalma Siparişi oluşturma: `BAPI_PO_CREATE1`) standart, kararlı ve RFC üzerinden çağrılabilir erişim sunan fonksiyon modülleridir. Modern S/4HANA'da yerini ağırlıklı olarak OData/RAP API'lerine bırakmaktadır.

### BDEF (Behavior Definition)
RAP (ABAP RESTful Application Programming Model) mimarisinde bir iş nesnesinin CRUD (Create, Read, Update, Delete), validation, determination ve action davranışlarını tanımlayan geliştirme nesnesidir.

### BOM (Bill of Materials - Ürün Ağacı)
Bir bitmiş ürünün veya yarı mamulün üretilmesi için gereken tüm bileşenlerin ve miktarlarının hiyerarşik listesidir (PP modülünün temel ana verilerindendir).

### BP (Business Partner - İş Ortağı)
SAP S/4HANA'da klasik Müşteri (`KNA1`) ve Satıcı (`LFA1`) ana verilerini tek bir çatı altında birleştiren zorunlu ana veri modelidir (`BUT000` tablosu, `BP` T-Code).

### BTP (SAP Business Technology Platform)
SAP'nin bulut tabanlı inovasyon ve entegrasyon platformudur. Uygulama geliştirme (CAP, ABAP Environment, Build), entegrasyon (Integration Suite), veri/analitik (Datasphere, SAC) ve yapay zeka servislerini barındırır.

---

## C

### CAP (SAP Cloud Application Programming Model)
SAP BTP üzerinde Node.js (JavaScript/TypeScript) veya Java kullanarak kurumsal bulut uygulamaları ve Side-by-Side eklentileri geliştirmek için kullanılan, CDS tabanlı resmi SAP framework'üdür.

### CDS (Core Data Services)
Hem SAP S/4HANA (ABAP CDS) hem de SAP BTP (CAP CDS) tarafında kullanılan, veritabanı seviyesinde semantik olarak zengin veri modelleri, görünümler (views), ilişkiler (associations) ve yetkilendirmeler tanımlamaya yarayan altyapıdır.

### Clean Core
SAP S/4HANA çekirdeğini standart ve yükseltmeye hazır (upgrade-safe) tutma stratejisidir. Standart SAP nesnelerini doğrudan değiştirmek yerine serbest bırakılmış API'ler, In-App (ABAP Cloud) ve Side-by-Side (SAP BTP) genişletme modellerini esas alır.

### Client (Mandant)
Bir SAP sistemindeki en üst düzey mantıksal ve ticari izolasyon birimidir (örn. `100`, `200`, `300`). Veritabanı tablolarının çoğunda ilk anahtar alan (`MANDT`) olarak yer alır ve verileri otomatik olarak izole eder.

### COGS (Cost of Goods Sold - Satılan Malın Maliyeti)
Müşteriye sevk edilen (Goods Issue) ürünlerin üretim veya tedarik maliyetini ifade eden finansal kalemdir; SD teslimat hareketiyle birlikte FI/CO modülüne otomatik olarak yansır.

### Customizing
SAP sisteminin kod yazmadan, kurumsal iş süreçlerine göre uyarlanması işlemidir. `SPRO` işlem kodu üzerinden yapılır ve Customizing Transport Request'leri ile DEV → QAS → PRD sistemlerine taşınır.

---

## D

### DCL (Data Control Language)
ABAP CDS View'lar için satır bazlı erişim kontrolü (Access Control) tanımlayan dildir. Kullanıcının sahip olduğu SAP yetki nesnelerine (PFCG) göre sorgu sonuçlarını veritabanı seviyesinde otomatik filtreler.

### DDIC (ABAP Data Dictionary)
SAP sistemindeki tüm tablo, yapı (structure), veri öğesi (data element), domain, arama yardımı (search help) ve kilit nesnelerinin merkezi olarak tanımlandığı veri sözlüğüdür (`SE11` / ADT).

### Delta Merge
SAP HANA'nın sütun bazlı (columnar) depolama mimarisinde, yazma işlemleri için optimize edilmiş **Delta Storage** içindeki verilerin, okuma ve sıkıştırma için optimize edilmiş **Main Storage** alanına asenkron olarak birleştirilmesi sürecidir.

### Destination Service
SAP BTP üzerinde harici sistemlere (S/4HANA, 3. parti REST API'ler vb.) ait bağlantı URL'lerini, kimlik doğrulama bilgilerini ve protokol ayarlarını güvenli şekilde yöneten servistir.

---

## E

### EML (Entity Manipulation Language)
RAP iş nesnelerini (Business Objects) ABAP kodu içerisinden tip-güvenli (type-safe) olarak okumak (`READ ENTITIES`) ve değiştirmek (`MODIFY ENTITIES`) için kullanılan ABAP dil uzantısıdır.

### ERP (Enterprise Resource Planning - Kurumsal Kaynak Planlama)
Bir işletmenin finans, satınalma, üretim, satış, lojistik ve insan kaynakları gibi tüm temel iş süreçlerini tek bir entegre veritabanı ve yazılım çatısı altında yöneten kurumsal sistemdir.

### Event Mesh (SAP Event Mesh)
SAP S/4HANA ile SAP BTP veya harici uygulamalar arasında olay güdümlü (event-driven) ve gevşek bağlı (loosely coupled) asenkron mesajlaşma sağlayan bulut servisidir.

---

## F

### FI / CO (Financial Accounting & Controlling)
SAP'nin finansal çekirdek modülleridir. **FI** dış raporlama (yasal defterler, bilanço, gelir tablosu, müşteri/satıcı hesapları), **CO** ise iç yönetim muhasebesi (masraf yerleri, kâr merkezleri, ürün maliyetlendirme) süreçlerini yönetir.

### Fiori (SAP Fiori)
SAP'nin rol tabanlı, duyarlı (responsive), tutarlı ve modern kullanıcı deneyimi (UX) tasarım sistemidir. Klasik karmaşık SAP GUI ekranları yerine görev odaklı web uygulamaları sunar.

### Fiori Elements
CDS anotasyonları (`@UI`) ve OData metadata bilgileri kullanılarak neredeyse hiç ön yüz (JavaScript) kodu yazmadan standart kurumsal arayüzler (List Report, Object Page, Overview Page) üreten SAPUI5 framework yaklaşımıdır.

---

## G

### GR/IR (Goods Receipt / Invoice Receipt)
Satınalma sürecinde (P2P) mal girişi (MIGO) ile satıcı faturası (MIRO) arasındaki zaman ve tutar farkını geçici olarak takip eden ara mahsuplaşma hesabıdır.

### GROW with SAP
Özellikle orta ölçekli ve hızlı büyüyen şirketlerin **SAP S/4HANA Cloud Public Edition**'ı hazır en iyi uygulamalarla (Best Practices) hızlı şekilde devreye almasını hedefleyen SAP paketidir.

---

## H

### HANA (High-Performance Analytic Appliance)
SAP'nin bellek içi (In-Memory), sütun bazlı (Columnar), yüksek sıkıştırma oranlı ve çoklu model (graph, spatial, JSON, vector) destekli yeni nesil ilişkisel veritabanı platformudur.

### HTAP (Hybrid Transactional and Analytical Processing)
İşlemsel (OLTP) ve analitik (OLAP) iş yüklerinin ayrı bir veri ambarına ETL beklemeden, aynı anda ve gerçek zamanlı olarak tek bir veritabanında (SAP HANA) çalıştırılabilmesi mimarisidir.

---

## I

### IDoc (Intermediate Document)
SAP sistemleri arasında veya SAP ile harici sistemler (EDI vb.) arasında asenkron veri alışverişi yapmak için kullanılan standart, hiyerarşik SAP belge formatıdır.

### In-App Extensibility
SAP S/4HANA sisteminin kendi içinde (Key User araçları veya ABAP Cloud / Developer Extensibility kullanarak) Clean Core kurallarına uygun şekilde yapılan genişletmelerdir.

### Internal Table
ABAP programları içinde çalışma zamanında (RAM'de) çok satırlı veri kümelerini tutmak ve işlemek için kullanılan dinamik veri yapısıdır (Standard, Sorted ve Hashed tipleri bulunur).

---

## K

### Key User Extensibility
Kod yazmadan (Low-Code / No-Code) doğrudan Fiori uygulamaları üzerinden özel alan (Custom Field), özel iş mantığı veya arayüz uyarlaması yapılmasını sağlayan S/4HANA yeteneğidir.

---

## L

### Launchpad (SAP Fiori Launchpad - FLP)
Kullanıcıların rollerine göre yetkilendirildikleri tüm SAP Fiori ve klasik uygulamalara tek bir web portalından (kutucuklar/tiles ve alanlar/spaces aracılığıyla) eriştikleri merkezi giriş noktasıdır.

### LUW (Logical Unit of Work)
Veritabanı bütünlüğünü korumak için ya hep birlikte onaylanan (`COMMIT WORK`) ya da bir hata durumunda tamamen geri alınan (`ROLLBACK WORK`) mantıksal işlem bütünüdür.

---

## M

### Master Data (Ana Veri)
İş süreçlerinde tekrar tekrar kullanılan, nispeten nadir değişen temel kayıtlardır (örn. Malzeme Ana Verisi, İş Ortağı / Müşteri / Satıcı, Hesap Planı, Ürün Ağacı).

### MATDOC (Material Documents)
SAP S/4HANA'da tüm stok ve malzeme hareketlerini tek bir tabloda toplayan yeni nesil malzeme belgesi tablosudur. Klasik `MKPF` ve `MSEG` tablolarının yerini almıştır.

### MM (Materials Management - Malzeme Yönetimi)
Satınalma, tedarikçi yönetimi, malzeme ana verisi, stok/envanter yönetimi ve lojistik fatura kontrolü süreçlerini yöneten temel SAP lojistik modülüdür.

### MRP (Material Requirements Planning - Malzeme İhtiyaç Planlaması)
Mevcut stok, müşteri siparişleri ve tahminlere göre hangi malzemeden ne zaman ve ne kadar üretileceğini veya satın alınacağını otomatik hesaplayan planlama motorudur (S/4HANA'da **MRP Live**).

### MTA (Multi-Target Application)
SAP BTP'de birbirine bağlı birden fazla modülü (örn. CAP backend, UI5 frontend, HANA HDI container) tek bir dağıtılabilir arşiv (`.mtar`) ve yaşam döngüsü altında paketleyen mimari standarttır (`mta.yaml`).

---

## O

### O2C (Order-to-Cash - Siparişten Tahsilata)
Müşteri siparişinin alınmasından sevkiyat, mal çıkışı, faturalama ve finansal tahsilata kadar uzanan uçtan uca satış sürecidir (SD + MM/WM + FI/CO entegrasyonu).

### OData (Open Data Protocol)
REST prensiplerine dayanan, SAP Fiori uygulamaları ile S/4HANA ve BTP servisleri arasındaki standart veri ve aksiyon iletişim protokolüdür (güncel sürüm: **OData V4**).

### Open SQL / ABAP SQL
ABAP kodunda alttaki veritabanından bağımsız olarak çalışan, SAP uygulama sunucusu tarafından ilgili veritabanının doğal SQL'ine çevrilen veri erişim dilidir. Modern S/4HANA'da **ABAP SQL** olarak adlandırılır.

---

## P

### P2P (Procure-to-Pay - Satınalmadan Ödemeye)
Satınalma talebi (PR), satınalma siparişi (PO), mal girişi (GR), fatura girişi (IR) ve satıcı ödemesine kadar uzanan uçtan uca tedarik sürecidir (MM + FI/CO entegrasyonu).

### PP (Production Planning - Üretim Planlama)
Üretim süreçlerini, ürün ağaçlarını (BOM), iş yerlerini (Work Center), rotaları (Routing), kapasite planlamayı ve üretim siparişlerini yöneten SAP modülüdür.

### PRCD_ELEMENTS
SAP S/4HANA'da satış ve satınalma fiyatlandırma koşullarını (pricing conditions) tutan yeni nesil tablodur; klasik ECC'deki `KONV` cluster tablosunun yerini almıştır.

---

## R

### RAP (ABAP RESTful Application Programming Model)
SAP S/4HANA ve SAP BTP ABAP Environment üzerinde buluta hazır (cloud-ready), OData V2/V4 servisleri ve Fiori uygulamaları geliştirmek için kullanılan resmi, modern ABAP mimarisidir.

### RFC (Remote Function Call)
SAP sistemleri arasında veya SAP ile harici sistemler arasında fonksiyon modüllerini uzaktan çağırmak için kullanılan standart SAP iletişim protokolüdür (sRFC, aRFC, tRFC, qRFC, bgRFC).

### RISE with SAP
Müşterilerin mevcut ERP sistemlerini yönetilen özel bulut (SAP S/4HANA Cloud Private Edition) ortamına taşımasını, iş süreçlerini dönüştürmesini ve tek sözleşme altında yönetmesini sağlayan dönüşüm paketidir.

---

## S

### S/4HANA (SAP Business Suite 4 SAP HANA)
Yalnızca SAP HANA veritabanı üzerinde çalışmak üzere sıfırdan sadeleştirilmiş veri modeli, Fiori kullanıcı deneyimi ve gerçek zamanlı analitik yetenekleriyle geliştirilmiş dördüncü nesil SAP ERP paketidir.

### SAP GUI (Graphical User Interface)
SAP sistemlerine bağlanmak için uzun yıllardır kullanılan klasik masaüstü istemcisidir. S/4HANA'da yerini ağırlıklı olarak web tabanlı **SAP Fiori Launchpad**'e bırakmaktadır.

### SD (Sales and Distribution - Satış ve Dağıtım)
Teklif, satış siparişi, fiyatlandırma, sevkıyat, nakliye ve müşteri faturalama süreçlerini yöneten temel SAP lojistik modülüdür.

### Side-by-Side Extensibility
SAP S/4HANA çekirdeğine dokunmadan, özel uygulamaların ve iş mantığının **SAP BTP** üzerinde (CAP, ABAP Environment vb.) geliştirilip API'ler ve event'ler aracılığıyla S/4HANA'ya bağlandığı Clean Core genişletme yaklaşımıdır.

### SPRO (SAP Project Reference Object)
SAP sisteminde tüm modül uyarlama (Customizing) ayarlarına erişilen ana işlem kodudur (IMG — Implementation Guide).

### STMS (SAP Transport Management System)
Geliştirme (DEV) sisteminde yapılan kod ve uyarlama değişikliklerinin kontrollü olarak Test (QAS) ve Canlı (PRD) sistemlere taşınmasını yöneten sistem yönetimi aracıdır.

---

## T

### T-Code (Transaction Code)
SAP GUI'de belirli bir ekranı, programı veya uyarlama aracını doğrudan açmak için kullanılan kısa alfanümerik komutlardır (örn. `MM03`, `VA01`, `ME21N`, `FB03`, `SE80`, `ST22`).

### Transport Request (TR)
SAP sisteminde yapılan geliştirme (Workbench) veya uyarlama (Customizing) değişikliklerini paketleyerek diğer sistemlere (DEV → QAS → PRD) aktarmayı sağlayan taşıma birimidir.

---

## U

### UI5 (SAPUI5 / OpenUI5)
SAP Fiori uygulamalarının geliştirildiği kurumsal HTML5 / JavaScript / TypeScript ön yüz (frontend) framework'üdür. MVC mimarisi, iki yönlü veri bağlama (data binding) ve OData entegrasyonu sunar.

### Universal Journal
Bkz. [ACDOCA](#acdoca-universal-journal-entry-line-items). Finansal muhasebe (FI), kontrol (CO), duran varlık (AA) ve malzeme defteri (ML) kayıtlarının tek bir birleşik tabloda tutulması konseptidir.

---

## V

### VDM (Virtual Data Model)
SAP S/4HANA'da ham veritabanı tablolarının üzerinde yer alan, iş anlamı kazandırılmış standart CDS View katmanıdır. **Basic (Interface)**, **Composite** ve **Consumption** görünüm katmanlarından oluşur.

---

## W

### Workflow (SAP Business Workflow / SAP Build Process Automation)
Satınalma onayı, fatura onayı veya ana veri oluşturma gibi çok adımlı kurumsal onay ve iş akışı süreçlerini otomatize eden mekanizmadır.

---

## X

### XSUAA (Extended Services for User Account and Authentication)
SAP BTP Cloud Foundry ortamında kimlik doğrulama (OAuth 2.0 / JWT) ve rol bazlı yetkilendirme (Role Collections, Scopes) süreçlerini yöneten temel güvenlik servisidir.

---

> [!TIP]
> Sözlükte eksik olduğunu düşündüğünüz bir SAP terimi mi var? [CONTRIBUTING.md](./CONTRIBUTING.md) rehberini inceleyerek kolayca katkıda bulunabilirsiniz!
