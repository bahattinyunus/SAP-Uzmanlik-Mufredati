# 01 - T-Code ve SAP Fiori App Sözlüğü (S/4HANA Uyumlu)

Bu sözlük, SAP projelerinde en sık kullanılan **70+ işlem kodunu (T-Code)** modül bazında özetler ve her birinin **SAP S/4HANA Fiori Launchpad** karşılığını (App Adı ve Fiori App ID) sunar.

> **Not:** SAP S/4HANA'da bazı klasik T-Code'lar tamamen kaldırılmış (obsolete) veya yerini tekil bir işleme (örneğin `BP`) bırakmıştır. Bu durumlar tabloda **`[S/4HANA Değişikliği]`** notuyla belirtilmiştir. Geliştirme tarafında ise **SAP GUI (`SE80`, `SE38`, `SE11`)** yerine **Eclipse ADT (ABAP Development Tools)** standart hale gelmiştir.

---

## 1. FI / CO (Finansal Muhasebe ve Maliyet Muhasebesi)

| T-Code | Açıklama | S/4HANA Fiori App Adı | Fiori App ID | S/4HANA Notu |
| :--- | :--- | :--- | :--- | :--- |
| `FB50` | Defter-i Kebir (G/L) Belgesi Kaydetme | Post General Journal Entries | `F0718` | `ACDOCA` tablosuna yazar |
| `FB01` | Genel Muhasebe Belgesi Kaydetme | Post General Journal Entries | `F0718` | Tüm kayıt anahtarlarıyla giriş |
| `FB03` | Muhasebe Belgesi Görüntüleme | Manage Journal Entries | `F0717` | Evrensel yevmiye (Universal Journal) |
| `FB60` | Satıcı Faturası Girişi (MM'siz / FI) | Create Incoming Invoices | `FB60` (GUI) / `F0859` | FI kaynaklı doğrudan fatura |
| `FB70` | Müşteri Faturası Girişi (SD'siz / FI) | Create Outgoing Invoices | `FB70` (GUI) / `F0798` | FI kaynaklı doğrudan fatura |
| `FBL1N` | Satıcı Kalemleri Görüntüleme | Manage Supplier Line Items | `F0712` | Hızlı filtreleme ve dışa aktarım |
| `FBL3N` | Ana Hesap (G/L) Kalemleri Görüntüleme | Display Line Items in General Ledger | `F2217` | S/4HANA'da `FAGLL03H` / Fiori önerilir |
| `FBL5N` | Müşteri Kalemleri Görüntüleme | Manage Customer Line Items | `F0711` | Açık/denkleştirilmiş kalem takibi |
| `FAGLL03` | Yeni G/L Kalemleri Görüntüleme | Display Line Items in General Ledger | `F2217` | `ACDOCA` tabanlı gelişmiş rapor |
| `F110` | Otomatik Ödeme Programı | Manage Automatic Payments | `F0770` | Toplu satıcı/müşteri ödemeleri |
| `F-28` | Müşteri Tahsilatı Kaydı | Post Incoming Payments | `F1345` | Açık kalem denkleştirme |
| `F-53` | Satıcı Ödemesi Kaydı | Post Outgoing Payments | `F1612` | Manuel ödeme çıkışı |
| `FS00` | Ana Hesap (G/L) Ana Verisi Yönetimi | Manage G/L Account Master Data | `F0731A` | Maliyet öğeleri artık `FS00`'da yaratılır |
| `F.01` | Bilanço ve Gelir Tablosu (Finansal Tablo) | Balance Sheet / Income Statement | `F0708` | Gerçek zamanlı mali raporlama |
| `AS01` / `AS03` | Duran Varlık (Asset) Yaratma / Görüntüleme | Manage Fixed Assets | `F3425` | Yeni Duran Varlık Muhasebesi (New AA) |
| `KS01` / `KS03` | Masraf Yeri (Cost Center) Yaratma / Görüntüleme | Manage Cost Centers | `F1443A` | CO organizasyon ana verisi |
| `KE51` / `KE53` | Kâr Merkezi (Profit Center) Yaratma / Görüntüleme | Manage Profit Centers | `F1444A` | Segment raporlaması için temel |
| `KOB1` | İç Sipariş Fiili Kalem Raporu | Display Line Items - Cost Accounting | `F4023` | `ACDOCA` üzerinden gerçek zamanlı |
| `BP` | İş Ortağı (Business Partner) Yönetimi | Manage Business Partner Master Data | `F3163` | **[S/4HANA]** `FK01`, `FD01`, `XK01`, `XD01` yerine zorunlu |

---

## 2. MM (Malzeme Yönetimi ve Satınalma)

| T-Code | Açıklama | S/4HANA Fiori App Adı | Fiori App ID | S/4HANA Notu |
| :--- | :--- | :--- | :--- | :--- |
| `MM01` / `MM02` / `MM03` | Malzeme Ana Verisi Yaratma / Değiştirme / Görüntüleme | Manage Product Master Data | `F1602` | Malzeme no 40 karaktere kadar desteklenir |
| `ME51N` / `ME53N` | Satınalma Talebi (SAT) Yaratma / Görüntüleme | Manage Purchase Requisitions - Professional | `F2229` | Self-service talep için `F1643` |
| `ME21N` / `ME22N` / `ME23N` | Satınalma Siparişi (SAS) Yaratma / Değiştirme / Görüntüleme | Manage Purchase Orders | `F0842A` | S/4HANA'da en yaygın Fiori MM uygulaması |
| `ME29N` | Satınalma Siparişi Onaylama (Release) | My Inbox - All Items | `F0862` | Flexible Workflow ile mobil/web onay |
| `MIGO` | Mal Hareketleri (Mal Girişi, Mal Çıkışı, Transfer) | Post Goods Receipt for Purchasing Document | `F0843` | `MATDOC` tablosuna yazar; `MB01/MB1A` kalktı |
| `MIRO` | Satıcı Faturası Doğrulama (Lojistik Fatura) | Create Supplier Invoice | `F0859` | 3-Way Match (SAS - Mal Girişi - Fatura) |
| `MIR4` / `MIR7` | Lojistik Fatura Görüntüleme / Ön Kaydetme | Manage Supplier Invoices | `F1060A` | Taslak ve onay süreçleri |
| `MMBE` | Stok Genel Bakışı (Tek Malzeme) | Stock - Single Material | `F1076` | Üretim yeri / depo yeri bazlı anlık stok |
| `MB51` | Malzeme Belgesi Listesi | Material Documents Overview | `F1077` | `MATDOC` üzerinden yüksek performans |
| `MB52` | Depo Stokları Listesi | Stock - Multiple Materials | `F1595` | Toplu stok ve değerleme raporu |
| `ME2M` / `ME2N` | Malzeme / Belge No Bazında SAS Listesi | Monitor Purchase Order Items | `F2358` | Gelişmiş analitik filtreleme |
| `ME11` / `ME13` | Satınalma Bilgi Kaydı (Info Record) | Manage Purchasing Info Records | `F1982` | Satıcı-Malzeme fiyat/koşul eşleşmesi |
| `OBYC` | MM-FI Otomatik Hesap Belirleme (Uyarlama) | Configure Account Determination (CBC / SSCUI) | — | Mal hareketlerinde G/L hesap eşlemesi |
| `BP` | Satıcı Ana Verisi (`FLVN00` / `FLVN01` rolleri) | Manage Supplier Master Data | `F1053A` | **[S/4HANA]** `XK01` / `MK01` kaldırıldı |

---

## 3. SD (Satış ve Dağıtım)

| T-Code | Açıklama | S/4HANA Fiori App Adı | Fiori App ID | S/4HANA Notu |
| :--- | :--- | :--- | :--- | :--- |
| `VA01` / `VA02` / `VA03` | Müşteri Siparişi Yaratma / Değiştirme / Görüntüleme | Manage Sales Orders (Version 2) | `F3893` / `F1873` | `VBFA` ve basitleştirilmiş durum alanları |
| `VA21` / `VA23` | Satış Teklifi (Quotation) Yaratma / Görüntüleme | Manage Sales Quotations | `F1852` | Tekliften doğrudan siparişe dönüşüm |
| `VA05` | Müşteri Siparişleri Listesi | Sales Order Fulfillment Issues | `F0029A` | Darboğaz ve gecikme analizi ile birlikte |
| `VL01N` / `VL02N` / `VL03N` | Teslimat Yaratma / Değiştirme / Mal Çıkışı (PGI) | Manage Outbound Deliveries | `F0867A` | Toplama (Picking) ve Mal Çıkışı tek ekranda |
| `VL10A` | Teslimat İçin Bekleyen Siparişler | Create Outbound Deliveries - From Sales Orders | `F0869A` | Toplu teslimat oluşturma |
| `VF01` / `VF02` / `VF03` | Faturalama Belgesi Yaratma / Değiştirme / Görüntüleme | Manage Billing Documents | `F0797` | Fatura oluşturma için `F0798` |
| `VF04` | Faturalama İş Listesi (Billing Due List) | Create Billing Documents | `F0798` | Toplu faturalama çalıştırması |
| `VK11` / `VK12` / `VK13` | Fiyatlandırma Koşul Kayıtları (Pricing) | Manage Prices - Sales | `F4111` | `PRCD_ELEMENTS` tablosunu kullanır (`KONV` yerine) |
| `VKOA` | SD-FI Gelir Hesabı Belirleme (Uyarlama) | — (IMG / SSCUI) | — | Faturalama sırasında gelir hesabı eşlemesi |
| `BP` | Müşteri Ana Verisi (`FLCU00` / `FLCU01` rolleri) | Manage Customer Master Data | `F0850A` | **[S/4HANA]** `XD01` / `VD01` kaldırıldı |
| `UKM_BP` | Kredi Yönetimi Ana Verisi | Manage Credit Accounts | `F4596` | **[S/4HANA]** Klasik `FD32` yerine FSCM Credit Mgmt |

---

## 4. PP (Üretim Planlama)

| T-Code | Açıklama | S/4HANA Fiori App Adı | Fiori App ID | S/4HANA Notu |
| :--- | :--- | :--- | :--- | :--- |
| `CS01` / `CS02` / `CS03` | Ürün Ağacı (BOM) Yaratma / Değiştirme / Görüntüleme | Maintain Bill of Material | `F1813` | Çok seviyeli ürün ağacı yönetimi |
| `CR01` / `CR02` / `CR03` | İş Yeri (Work Center) Yaratma / Değiştirme | Manage Work Centers | `F2690` | Kapasite ve maliyet merkezi bağlantısı |
| `CA01` / `CA02` / `CA03` | İş Planı (Routing) Yaratma / Değiştirme | Manage Routings (GUI) | `CA01` | Üretim operasyon adımları |
| `MD01N` | MRP Live (HANA Optimize Malzeme İhtiyaç Planlaması) | Schedule MRP Runs | `F1339` | **[S/4HANA]** Klasik `MD01` yerine HANA içi çalışma |
| `MD04` | Stok / İhtiyaç Listesi (Stock/Requirements List) | Monitor Material Coverage - Net Segments | `F0247A` | Canlı arz-talep görünümü |
| `CO01` / `CO02` / `CO03` | Üretim Siparişi Yaratma / Değiştirme / Görüntüleme | Manage Production Orders | `F2336` | Eksik malzeme ve durum takibi |
| `CO11N` / `CO15` | Üretim Siparişi Operasyon / Başlık Teyidi | Confirm Production Operation | `F3069` | Fire, süre ve miktar bildirimi |
| `COOIS` | Üretim Siparişi Bilgi Sistemi | Monitor Production Orders | `F2336` | Toplu üretim analizi |
| `MD61` | Planlı Bağımsız İhtiyaç (PIR) Girişi | Maintain PIRs | `F3445` | Talep tahmini girişi |

---

## 5. ABAP / Geliştirme, Entegrasyon ve Analiz

| T-Code | Açıklama | Modern S/4HANA / Cloud Karşılığı | Kullanım Alanı |
| :--- | :--- | :--- | :--- |
| `SE80` | Object Navigator (Klasik IDE) | **Eclipse ADT (ABAP Development Tools)** | RAP, CDS, ABAP Cloud sadece ADT'de geliştirilir |
| `SE38` | ABAP Editor (Raporlar) | Eclipse ADT | Klasik rapor geliştirme ve çalıştırma |
| `SE24` | Class Builder (OO-ABAP) | Eclipse ADT | Sınıf, arayüz ve metod yönetimi |
| `SE37` | Function Builder (FM / RFC / BAPI) | Eclipse ADT | Fonksiyon modülleri ve BAPI testleri |
| `SE11` | ABAP Dictionary (Tablo, View, Data Element) | Eclipse ADT (DDIC & CDS Views) | Veri sözlüğü nesneleri |
| `SE16N` | Genel Tablo Görüntüleme | Data Preview (ADT) / View Browser (`F2170`) | Hızlı tablo verisi sorgulama |
| `SE93` | İşlem Kodu (T-Code) Yönetimi | Fiori Launchpad App Manager (`/UI2/FLPAM`) | Programı T-Code'a bağlama |
| `SE18` / `SE19` | BAdI Tanımlama ve Implementasyonu | Custom Logic App (`F1481` / `F6957`) + ADT | Key User & Developer Extensibility |
| `SE09` / `SE10` | Transport Organizer | Transport Organizer View (ADT) / gCTS | Değişiklikleri DEV → QAS → PRD taşıma |
| `SEGW` | SAP Gateway Service Builder (OData V2) | **RAP Service Definition & Binding (ADT)** | S/4HANA'da OData V2/V4 için RAP standarttır |
| `/IWFND/MAINT_SERVICE` | OData V2 Servis Aktivasyonu | `/IWFND/V4_ADMIN` (OData V4 için) | Gateway servis yayınlama ve test |
| `/IWFND/ERROR_LOG` | SAP Gateway Hata Günlüğü | Gateway Client (`/IWFND/GW_CLIENT`) | OData / Fiori backend hata ayıklama |
| `ST22` | ABAP Runtime Error (Short Dump) Analizi | Feed Reader (ADT) / ABAP Runtime Errors | Çalışma zamanı çökmelerini inceleme |
| `ST05` | Performans İzleme (SQL, RFC, Enqueue Trace) | SQL Trace (ADT) | Yavaş SQL ve indeks analizi |
| `SAT` | ABAP Runtime Analysis | ABAP Profiling (ADT) | Kod satırı bazlı performans ölçümü |
| `ATC` | ABAP Test Cockpit (Statik Kod Analizi) | ADT ATC Problems View | Clean Core, S/4HANA Readiness ve güvenlik kontrolü |
| `SLG1` | Uygulama Günlüğü (Application Log) | Application Logs (`F1487`) | Özel ve standart süreç logları |
| `WE02` / `WE05` | IDoc İzleme ve Hata İnceleme | Message Dashboard (`/AIF/ERR` / `F2950`) | EDI / ALE entegrasyon takibi |
| `WE19` / `BD87` | IDoc Test Aracı / Hatalı IDoc Yeniden İşleme | SAP Application Interface Framework (AIF) | Entegrasyon hata kurtarma |
| `SRT_MONI` | SOAP Web Servis Mesaj İzleme | Message Monitoring (`F2950`) | S/4HANA SOAP API logları |
| `LTMC` / `LTMOM` | S/4HANA Veri Göçü (Migration Cockpit) | **Migrate Your Data (`F3473`)** | **[S/4HANA]** Klasik `LSMW` yerine önerilen araç |

---

## 6. Basis / Sistem Yönetimi ve Güvenlik

| T-Code | Açıklama | S/4HANA Fiori App Adı | Fiori App ID | Kullanım Amacı |
| :--- | :--- | :--- | :--- | :--- |
| `SU01` | Kullanıcı Yönetimi | Maintain Business Users | `F1303` | Kullanıcı açma, şifre sıfırlama, rol atama |
| `PFCG` | Rol ve Yetki Profili Yönetimi | Maintain Business Roles | `F1492` | Fiori Katalog/Grup ve T-Code yetkileri |
| `SU53` | Son Yetki Hatasını Görüntüleme | — (Fiori'de `STAUTHTRACE` önerilir) | — | "Yetkiniz yok" hatalarını teşhis etme |
| `STAUTHTRACE` | Sistem Geneli Yetki İzleme (Auth Trace) | — | — | Fiori & RFC yetki eksikliği tespiti |
| `SM36` / `SM37` | Arka Plan İşi (Background Job) Planlama / İzleme | Application Jobs | `F1240` | Periyodik batch işlerinin yönetimi |
| `SM50` / `SM66` | Work Process İzleme (Lokal / Sistem Geneli) | — | — | Uzun süren veya kilitlenen işlemleri görme |
| `SM12` | Kilit Girişleri (Lock Entries) Yönetimi | — | — | Kullanıcı/tablo kilitlerini inceleme |
| `SM21` | Sistem Günlüğü (System Log) | — | — | Çekirdek (kernel), ağ ve DB sistem hataları |
| `SM59` | RFC Bağlantıları Yönetimi | Communication Arrangements (`F1763`) | `F1763` | Dış sistem / BTP / RFC entegrasyon tanımları |
| `STMS` | Transport Management System | Import Collection (`F2903` - Cloud) | `F2903` | Transport taleplerini ortamlar arası aktarma |
| `SICF` | HTTP / ICF Servis Aktivasyonu | — | — | Fiori UI5 ve Web servis uç noktalarını açma |
| `SOST` | E-Posta / Çıktı İletişim Kuyruğu | — | — | SAP'den gönderilen e-postaların durumu |
| `SNOTE` | SAP Note Uygulama Asistanı | — | — | SAP hata düzeltme notlarını (OSS Note) yükleme |
| `/UI2/FLP` | SAP Fiori Launchpad Açma | Fiori Launchpad | — | Tarayıcıda Fiori ana sayfasını başlatma |
| `/UI2/FLPCM_CUST` | Fiori Launchpad Content Manager | Launchpad Content Manager | — | Katalog, Target Mapping ve Tile yönetimi |

---

## Hızlı İpucu: SAP GUI Komut Satırı Kısayolları

| Komut | İşlevi |
| :--- | :--- |
| `/n<TCODE>` | Mevcut pencereyi kapatıp yeni T-Code açar (örn: `/nSE38`) |
| `/o<TCODE>` | Mevcut pencereyi koruyup **yeni bir oturumda** T-Code açar |
| `/n` | Mevcut işlemden çıkıp SAP Easy Access ana ekranına döner |
| `/nex` | Onay sormadan tüm SAP oturumlarını kapatır |
| `/h` | **ABAP Debugger**'ı aktif eder (mevcut ekranda bir sonraki aksiyonda durur) |
| `/i` | Sadece aktif pencereyi kapatır |

---

## Navigasyon

- ⬅️ [Modül Ana Sayfası](./README.md)
- ➡️ **Sonraki Rehber:** [02 - Kritik SAP Tabloları Haritası](./02-kritik-sap-tablolari-haritasi.md)
