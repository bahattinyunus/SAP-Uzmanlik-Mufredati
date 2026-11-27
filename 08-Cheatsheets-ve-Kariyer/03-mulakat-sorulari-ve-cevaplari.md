# 03 - SAP Teknik Mülakat Soruları ve Cevapları (30 Soru)

Bu rehber; **Junior (Temel ERP & ABAP)**, **Mid-Level (OO-ABAP, CDS, OData, Performans)** ve **Senior / Architect (S/4HANA, RAP, Clean Core, BTP, Entegrasyon)** seviyelerinde gerçek mülakatlarda en sık sorulan **30 teknik soruyu** ve net, derinlikli cevaplarını içerir.

> **Çalışma Yöntemi:** Cevabı açmadan önce soruyu okuyun, kendi cevabınızı kurgulayın ve ardından `<details>` bloğunu açarak eksik kaldığınız anahtar kavramları kontrol edin.

---

## Bölüm 1: Junior Seviye (Temel ERP & ABAP) — 10 Soru

### 1. SAP'de `Client` (Mandant) kavramı nedir? Client-Dependent ve Client-Independent nesneler arasındaki fark nedir?
<details>
<summary>Cevabı Göster</summary>

- **Client (Mandant):** Bir SAP sistemi içindeki en üst ticari ve organizasyonel birimdir (`MANDT` alanı, örn. `100`, `200`, `300`). Aynı fiziksel veritabanında birbirinden tamamen izole şirket verileri ve uyarlamalar tutulmasını sağlar.
- **Client-Dependent (Mandant Bağımlı):** İlk primary key alanı `MANDT` (veya `CLIENT`) olan tablo verileridir (ör. uygulama verileri `VBAK`, `MARA`, kullanıcı ana verileri `USR02`, uyarlama tabloları). Yalnızca oluşturulduğu mandantta geçerlidir.
- **Client-Independent (Mandant Bağımsız):** Tüm mandantlarda ortak olan nesnelerdir. ABAP Repository nesneleri (programlar, sınıflar, CDS view'lar, fonksiyon modülleri, DDIC tanımları) mandant bağımsızdır; `100`'de değiştirilen bir ABAP programı `200`'de de anında değişir.

</details>

### 2. ABAP Dictionary'de (DDIC) `Domain` ve `Data Element` arasındaki fark nedir?
<details>
<summary>Cevabı Göster</summary>

- **Domain (Tanım Alanı):** Bir alanın **teknik özelliklerini** belirler: veri tipi (`CHAR`, `NUMC`, `DEC`), uzunluk, ondalık basamak, işaret durumu ve izin verilen değer aralığı (`Fixed Values` veya `Value Table`).
- **Data Element (Veri Öğesi):** Bir alanın **anlamsal (semantik) özelliklerini** belirler: ekran etiketleri (kısa/orta/uzun/başlık), F1 dokümantasyonu ve Search Help bağlantısı. Bir Data Element teknik özelliklerini bir Domain'den (veya doğrudan built-in tipten) alır.
- **Örnek:** Aynı `CHAR10` Domain'i hem "Müşteri No" (`KUNNR`) hem "Satıcı No" (`LIFNR`) Data Element'lerinde kullanılabilir, ancak ekranlarda farklı etiketlerle görünürler.

</details>

### 3. `Internal Table` türleri (`Standard`, `Sorted`, `Hashed`) nelerdir ve hangisi ne zaman seçilmelidir?
<details>
<summary>Cevabı Göster</summary>

| Tablo Türü | Erişim Yöntemi | Arama Maliyeti | Kullanım Senaryosu |
| :--- | :--- | :--- | :--- |
| **Standard** | Index veya doğrusal tarama | $O(n)$ (sıralıysa `BINARY SEARCH` ile $O(\log n)$) | Küçük tablolar, sıralamanın önemli olduğu veya `APPEND` ile doldurulan listeler |
| **Sorted** | Anahtar (Key) veya Index | $O(\log n)$ (otomatik ikili arama) | Kısmi anahtar (`partial key`) ile arama yapılacak veya sürekli sıralı kalması gereken tablolar |
| **Hashed** | Yalnızca Tam Benzersiz Anahtar (`UNIQUE KEY`) | $O(1)$ (sabit zaman) | Çok büyük lookup tablolarında tekil anahtar ile yüksek hızlı okuma (indeksle erişilemez) |

</details>

### 4. `SELECT ... FOR ALL ENTRIES` kullanırken dikkat edilmesi gereken kritik kurallar nelerdir?
<details>
<summary>Cevabı Göster</summary>

1. **Driver Tablo Boşluk Kontrolü (Kritik!):** `IF lt_driver IS NOT INITIAL.` kontrolü **mutlaka** yapılmalıdır. Driver tablo boşsa `WHERE` koşulu yok sayılır ve hedef tablodaki **tüm kayıtlar** çekilir (Full Table Scan & bellek taşması).
2. **Duplicate Temizliği:** Driver tablo kopyalanıp `SORT` + `DELETE ADJACENT DUPLICATES` yapılarak gereksiz tekrarlı DB sorguları önlenmelidir.
3. **Primary Key Dahil Etme:** `FOR ALL ENTRIES` sonuç kümesinde otomatik olarak duplicate satırları siler; bu yüzden `SELECT` listesine hedef tablonun tüm Primary Key alanları eklenmelidir (aksi halde tutar/miktar gibi satırlar sessizce kaybolur).
4. **S/4HANA Alternatifi:** Modern ABAP 7.52+ ve HANA'da `FOR ALL ENTRIES` yerine mümkünse `INNER JOIN` veya `SELECT ... FROM @lt_driver AS d INNER JOIN ...` (ABAP SQL CTE / Internal Table Join) tercih edilir.

</details>

### 5. `Transparent Table`, `Pooled Table` ve `Cluster Table` farkı nedir? S/4HANA'da durum nasıldır?
<details>
<summary>Cevabı Göster</summary>

- **Transparent Table (Şeffaf Tablo):** ABAP Dictionary'deki tanımı ile veritabanındaki fiziksel tablo arasında 1:1 eşleşme vardır. Doğrudan SQL ile sorgulanabilir.
- **Pooled / Cluster Table (Klasik ECC):** Birden fazla mantıksal SAP tablosunun veritabanında tek bir fiziksel tabloda (örn. `RFBLG` içinde `BSEG`) sıkıştırılmış/birleştirilmiş olarak saklanmasıydı. Native SQL ve JOIN desteklemezlerdi.
- **S/4HANA Durumu:** SAP HANA kolon bazlı (column-store) sıkıştırma yaptığı için Pooled ve Cluster tabloların avantajı kalmamıştır. `BSEG`, `KONV` (`PRCD_ELEMENTS`) gibi tüm kritik cluster/pooled tablolar S/4HANA'da **Transparent Table**'a dönüştürülmüştür.

</details>

### 6. `BAPI` ile standart `RFC Function Module` arasındaki fark nedir? `BAPI_TRANSACTION_COMMIT` neden önemlidir?
<details>
<summary>Cevabı Göster</summary>

- **RFC FM:** Uzaktan çağrılabilen (Remote-Enabled) herhangi bir fonksiyon modülüdür. Arayüzü garanti altında değildir ve SAP sürüm yükseltmelerinde değişebilir.
- **BAPI (Business Application Programming Interface):** BOR (Business Object Repository) üzerinde tanımlı, standartlaştırılmış, sürüm kararlılığı (release stability) garanti edilen ve dış dünyaya açık RFC fonksiyon modülüdür (örn. `BAPI_SALESORDER_CREATEFROMDAT2`). Hataları `RETURN` tablosunda döner, doğrudan `COMMIT WORK` atmaz.
- **`BAPI_TRANSACTION_COMMIT`:** BAPI çağrısı başarılı olduktan sonra veritabanı güncellemesini tamamlamak için mutlaka çağrılmalıdır (genellikle `WAIT = 'X'` ile senkron). Hata varsa `BAPI_TRANSACTION_ROLLBACK` çağrılarak bellek tamponları temizlenir.

</details>

### 7. SAP'de `Transport Request` (TR) türleri (`Workbench` vs `Customizing`) arasındaki fark nedir?
<details>
<summary>Cevabı Göster</summary>

- **Workbench Request:** Mandant bağımsız (client-independent) geliştirme nesnelerini taşır: ABAP programları, sınıflar, CDS view'lar, DDIC tabloları, RAP objeleri.
- **Customizing Request:** Mandant bağımlı (client-dependent) fonksiyonel uyarlama (IMG / SPRO) ayarlarını taşır: şirket kodu tanımları, belge türleri, hesap belirleme ayarları.

</details>

### 8. `SY-SUBRC` ve `SY-TABIX` sistem alanları ne işe yarar?
<details>
<summary>Cevabı Göster</summary>

- **`SY-SUBRC`:** Son çalıştırılan ABAP ifadesinin (`SELECT`, `READ TABLE`, `AUTHORITY-CHECK`, `CALL FUNCTION`) dönüş kodudur. `0` başarıyı, `0` dışı değerler (`4`, `8`, `12` vb.) kayıt bulunamadığını veya hata oluştuğunu gösterir.
- **`SY-TABIX`:** `LOOP AT` veya `READ TABLE` sırasında işlenen satırın Internal Table içindeki güncel indeks numarasını tutar (Hashed tablolarda anlamlı değildir).

</details>

### 9. SAP'de `O2C` (Order-to-Cash) ve `P2P` (Procure-to-Pay) temel süreç adımları ve modül entegrasyonları nelerdir?
<details>
<summary>Cevabı Göster</summary>

- **O2C (SD → MM → FI):** Müşteri Siparişi (`VA01`) → Teslimat & Mal Çıkışı (`VL01N`, stok düşer, SMM/Stok FI kaydı oluşur) → Faturalama (`VF01`, Müşteri/Gelir FI kaydı oluşur) → Tahsilat (`F-28`).
- **P2P (MM → FI):** Satınalma Talebi (`ME51N`) → Satınalma Siparişi (`ME21N`) → Mal Girişi (`MIGO`, stok artar, Stok/GR-IR FI kaydı oluşur) → Fatura Doğrulama (`MIRO`, GR-IR kapanır, Satıcı borcu oluşur) → Ödeme (`F110` / `F-53`).

</details>

### 10. ABAP'ta `CLEAR`, `REFRESH` ve `FREE` ifadeleri arasındaki fark nedir?
<details>
<summary>Cevabı Göster</summary>

- **`CLEAR itab`:** Internal table'ın içeriğini temizler (başlık satırı olmayan modern tablolarda tüm satırları siler, başlangıç belleğini korur).
- **`REFRESH itab`:** Eski (obsolete) sözdizimidir; `CLEAR itab[]` ile aynı işi yapar. Modern ABAP'ta kullanılmamalıdır.
- **`FREE itab`:** Tablonun içeriğini siler **ve** tahsis edilen belleği işletim sistemine/ABAP runtime'a geri iade eder. Çok büyük geçici tablolarla iş bittiğinde bellek yönetimi için tercih edilir.

</details>

---

## Bölüm 2: Mid-Level Seviye (OO-ABAP, CDS, OData, Performans) — 10 Soru

### 11. OO-ABAP'ta `Abstract Class` ile `Interface` arasındaki fark nedir? Ne zaman hangisi kullanılır?
<details>
<summary>Cevabı Göster</summary>

- **Interface (`INTERFACE`):** Yalnızca metod imzaları, sabitler ve tipler içerir; gövde (implementasyon) barındırmaz. Bir sınıf **birden fazla** interface implement edebilir (çoklu kalıtım benzeri yetenek). "Ne yapabilir?" (`can-do`) sözleşmesi için kullanılır.
- **Abstract Class (`CLASS ... ABSTRACT`):** Hem soyut (`ABSTRACT`) hem de gövdeli (somut) metodlar ve instance nitelikleri içerebilir. Doğrudan `NEW` ile örneklenemez; alt sınıflar tarafından `INHERITING FROM` ile miras alınır. ABAP'ta tekli kalıtım olduğu için bir sınıf yalnızca **bir** abstract class'tan türeyebilir. Ortak temel davranış (`is-a`) paylaşımı için kullanılır.

</details>

### 12. `CDS View` ile `CDS View Entity` (S/4HANA 2020+) arasındaki farklar nelerdir?
<details>
<summary>Cevabı Göster</summary>

- **Klasik DDIC-Based CDS View (`DEFINE VIEW`):** Arka planda ek bir DDIC SQL View (`@AbapCatalog.sqlViewName`) oluşturur. Aktivasyon daha yavaştır ve iki ayrı obje yönetilir. Artık SAP tarafından **deprecated (obsolete)** kabul edilmektedir.
- **CDS View Entity (`DEFINE VIEW ENTITY`):** Ek bir DDIC SQL View yaratmaz; doğrudan HANA veritabanında tek bir obje olarak aktive olur. Daha hızlı aktive edilir, katı sözdizimi ve tip güvenliği sunar, `@ClientHandling` otomatiktir ve **RAP / ABAP Cloud** projelerinde zorunlu standarttır.

</details>

### 13. CDS View'larda `Association` ile `JOIN` arasındaki temel fark nedir?
<details>
<summary>Cevabı Göster</summary>

- **`JOIN`:** Sorgu çalıştırıldığında her zaman veritabanında birleştirme (join) işlemini gerçekleştirir.
- **`Association` ("Join on Demand"):** İlişkiyi tanımlar ancak veritabanında birleştirme işlemini **yalnızca ilgili hedef alanlar sorgulandığında** (path expression ile örn. `_Customer.CustomerName` veya OData `$expand` çağrısında) yürütür. Gereksiz join maliyetini önler ve VDM (Virtual Data Model) yeniden kullanılabilirliğini sağlar.

</details>

### 14. `Code-to-Data` (Code Pushdown) paradigması nedir? Hangi teknolojilerle uygulanır?
<details>
<summary>Cevabı Göster</summary>

- Klasik ECC'de veriler veritabanından uygulama sunucusuna (Application Server) çekilip ABAP `LOOP` içinde filtrelenir ve toplanırdı (`Data-to-Code`).
- **Code-to-Data (Code Pushdown):** SAP HANA'nın in-memory ve paralel işlem gücünden yararlanmak için filtreleme, gruplama (`GROUP BY`), birleştirme (`JOIN`) ve hesaplamaların doğrudan **veritabanı katmanında** yapılmasıdır. Uygulama sunucusuna sadece gerekli sonuç seti döner.
- **Araçlar (Öncelik sırasıyla):**
  1. Modern Open SQL / ABAP SQL (`CASE`, `SUM`, `CAST`, CTE, Window Functions)
  2. Core Data Services (CDS View Entities)
  3. AMDP (ABAP Managed Database Procedures — SQLScript, sadece CDS/SQL yetmediğinde)

</details>

### 15. `AMDP` (ABAP Managed Database Procedures) nedir? Ne zaman CDS yerine AMDP tercih edilir?
<details>
<summary>Cevabı Göster</summary>

- **AMDP:** `IF_AMDP_MARKER_HDB` arayüzünü implement eden ABAP sınıfları içinde yazılan, yaşam döngüsü ABAP (ADT & Transport) tarafından yönetilen HANA SQLScript veritabanı prosedürleridir.
- **Ne Zaman Tercih Edilir?** CDS veya ABAP SQL ile ifade edilemeyen karmaşık prosedürel mantık (döngüler, geçici ara tablolar, çok adımlı algoritmalar, HANA Predictive Analysis Library / PAL çağrıları veya karmaşık CDS Table Functions) gerektiğinde kullanılır. **Dikkat:** AMDP veritabanına özgüdür (sadece HANA) ve otomatik client filtresi uygulamaz (`SESSION_CONTEXT('CLIENT')` geliştirici sorumluluğundadır).

</details>

### 16. OData V2 ile OData V4 arasındaki temel farklar nelerdir? S/4HANA'da hangisi tercih edilmelidir?
<details>
<summary>Cevabı Göster</summary>

| Özellik | OData V2 (`SEGW` / RAP) | OData V4 (RAP / CAP) |
| :--- | :--- | :--- |
| **Payload Formatı** | XML (Atom) varsayılan, JSON daha ağır | Hafif JSON (daha düşük ağ trafiği) |
| **Batch & Sorgular** | `$expand` sınırlı, iç içe filtreleme yok | `$expand` içinde `$filter`, `$orderby`, `$select` desteklenir |
| **Fiori Elements** | SAPUI5 V2 şablonları | Modern Fiori Elements V4 (Draft, inline edit, esnek uzantılar) |
| **Stratejik Durum** | Bakım modunda | **SAP'nin resmi hedef standardı** (RAP Service Binding ile doğrudan üretilir) |

</details>

### 17. Bir ABAP programının veya Fiori uygulamasının performans darboğazını nasıl analiz edersiniz?
<details>
<summary>Cevabı Göster</summary>

1. **Belirtiyi Ayır:** Sorun UI/Ağ katmanında mı (Chrome DevTools Network tab), Gateway/OData katmanında mı (`/IWFND/TRACES`), ABAP katmanında mı, yoksa HANA DB katmanında mı?
2. **`SAT` / ADT ABAP Profiling:** ABAP CPU süresi ile DB süresinin yüzdesel dağılımını görürüm.
3. **`ST05` (SQL Trace) / `ST12`:** En çok zaman alan veya `LOOP` içinde tekrar tekrar çalışan (N+1) SQL sorgularını tespit ederim. `EXPLAIN PLAN` ile HANA yürütme planını kontrol ederim.
4. **Sık Rastlanan Çözümler:** `SELECT *` yerine kolon listesi kullanma, `LOOP` içi `SELECT`'leri `JOIN`/CDS'e taşıma, `Hashed/Sorted` tablo kullanımı, gereksiz `ORDER BY` kaldırma ve `CDS` pushdown.

</details>

### 18. ABAP'ta `LUW` (Logical Unit of Work), `Update Function Module` (`IN UPDATE TASK`) ve `Enqueue/Dequeue` (Lock Object) nasıl birlikte çalışır?
<details>
<summary>Cevabı Göster</summary>

- **SAP LUW:** Bir iş işleminin (örn. sipariş kaydı) tutarlı bir bütün olarak ya tamamen kaydedilmesini (`COMMIT WORK`) ya da tamamen geri alınmasını (`ROLLBACK WORK`) sağlar.
- **Lock Object (`ENQUEUE_*` / `DEQUEUE_*`):** Veritabanı kilidi kısa sürdüğü için, kullanıcı ekranda düzenleme yaparken başka bir kullanıcının aynı belgeyi değiştirmesini önlemek üzere uygulama katmanında mantıksal kilit koyar (`SM12`).
- **`CALL FUNCTION ... IN UPDATE TASK`:** Veritabanı güncellemelerini anında çalıştırmaz; `VBLOG` tablosuna kaydeder. `COMMIT WORK` geldiğinde Update Work Process (V1/V2) tüm güncellemeleri tek bir DB LUW içinde atomik olarak işler ve ardından kilitleri otomatik serbest bırakır.

</details>

### 19. `User Exit`, `Customer Exit` (`CMOD`/`SMOD`), `BAdI` (Classic vs New) ve `Enhancement Framework` farkları nelerdir?
<details>
<summary>Cevabı Göster</summary>

- **User Exit (Çok Eski - SD):** SAP standart `INCLUDE` dosyaları (`MV45AFZZ`) içinde `FORM` rutinlerini doğrudan değiştirmektir (Modifikasyon sayılır, Access Key gerektirirdi).
- **Customer Exit (`SMOD`/`CMOD`):** SAP'nin önceden tanımladığı `CALL CUSTOMER-FUNCTION` noktalarına kod yazmaktır. Tek kullanımlıktır (çoklu implementasyon desteklemez).
- **New BAdI (`SE18`/`SE19` — Kernel-Based):** OO-ABAP tabanlıdır, filtre değerine göre çoklu implementasyon destekler ve yüksek performanslıdır.
- **Clean Core Notu:** S/4HANA Cloud ve Clean Core'da klasik Implicit Enhancement ve User Exit'ler **yasaktır**; yalnızca **Released Developer BAdI** veya **Key User Custom Logic** kullanılır.

</details>

### 20. `VDM` (Virtual Data Model) katmanları (`Basic`, `Composite`, `Consumption`) nelerdir ve neden bu ayrım yapılır?
<details>
<summary>Cevabı Göster</summary>

SAP S/4HANA'nın CDS mimarisi 3 katmanlı VDM üzerine kuruludur:
1. **Basic Interface Views (`I_*`):** Doğrudan fiziksel veritabanı tablolarından (`MARA`, `VBAK`, `ACDOCA`) okur. Ham teknik alan adlarını iş dostu isimlere çevirir ve temel association'ları tanımlar.
2. **Composite Interface Views (`I_*`):** Birden fazla Basic View'ı birleştirir, iş hesaplamaları ve agregasyonlar yapar.
3. **Consumption Views (`C_*`):** Son kullanıcıya (Fiori Elements UI, Analytics, OData) özel katmandır. UI anotasyonları (`@UI.lineItem`, `@UI.selectionField`) ve yetkilendirme kontrolleri burada yer alır.

**Neden?** Yeniden kullanılabilirlik, bakım kolaylığı ve yükseltme güvenliği sağlar.

</details>

---

## Bölüm 3: Senior / Architect Seviye (S/4HANA, RAP, Clean Core, BTP, Entegrasyon) — 10 Soru

### 21. `Clean Core` yaklaşımı nedir? 3-Tier (Üç Katmanlı) ABAP Cloud Extensibility Modeli nasıl çalışır?
<details>
<summary>Cevabı Göster</summary>

**Clean Core:** SAP S/4HANA çekirdeğini mümkün olduğunca standartta tutarak sistem yükseltmelerini (upgrade) hızlı, düşük maliyetli ve kesintisiz hale getirme stratejisidir. Standart kod modifikasyonu yapılmaz ve yalnızca SAP'nin resmi olarak yayınladığı (Released) API'ler kullanılır.

**3-Tier Extensibility Modeli:**
- **Tier 1 (Cloud Extensibility — Hedef Standart):** Yalnızca **ABAP Cloud** dili, Released API'ler (C1/C2), RAP, Key User Extensibility ve BTP Side-by-Side (CAP/RAP) kullanılır. %100 yükseltme güvenlidir.
- **Tier 2 (Cloud API Enablement):** İhtiyaç duyulan bir standart fonksiyon/tablo için henüz Released API yoksa, klasik ABAP ile ince bir **Wrapper** yazılır, C1 olarak release edilir ve Tier 1 kodu yalnızca bu wrapper'ı çağırır. SAP ileride resmi API çıkarınca wrapper kaldırılır.
- **Tier 3 (Legacy ABAP — Kontrol Altında Tutulmalı):** Mevcut klasik özel Z-kodlarıdır. Yeni geliştirme yapılmaz; zamanla Tier 1'e dönüştürülür veya emekliye ayrılır.

</details>

### 22. `SAP RAP` (ABAP RESTful Application Programming Model) mimarisinde `Managed` ve `Unmanaged` senaryolar arasındaki fark nedir?
<details>
<summary>Cevabı Göster</summary>

- **Managed Scenario (Greenfield / Yeni Uygulamalar):** CRUD (Create, Read, Update, Delete), kilitleme (locking), ETag ve Draft yönetimi **RAP Framework** tarafından otomatik sağlanır. Geliştirici sadece özel iş kurallarını (`Validations`, `Determinations`, `Actions`) Behavior Implementation sınıfında yazar.
- **Unmanaged Scenario (Brownfield / Mevcut İş Mantığı):** Sistemde zaten var olan karmaşık legacy BAPI/FM veya sınıflar varsa, CRUD ve `SAVE` aşamalarının tamamı geliştirici tarafından RAP Behavior Pool metodlarında manuel olarak bu eski kodlara bağlanır.
- **Managed with Unmanaged Save:** CRUD ve Draft'ı RAP yönetir, ancak veritabanına yazma (`save_modified`) aşamasında özel bir API/BAPI çağrılır.

</details>

### 23. RAP'ta `Behavior Definition` içindeki `Determination`, `Validation`, `Action` ve `Draft` kavramlarını açıklayın.
<details>
<summary>Cevabı Göster</summary>

- **Determination:** Belirli bir alan değiştiğinde veya kayıt sırasında otomatik tetiklenen ve veriyi türeten/güncelleyen mantıktır (ör. toplam tutar hesaplama, varsayılan durum atama).
- **Validation:** Verinin tutarlılığını kontrol eder ve hatalıysa kaydetmeyi engeller (`failed` + `reported` tablolarını doldurarak UI'a mesaj döner).
- **Action:** Standart CRUD dışındaki iş aksiyonlarıdır (ör. "Siparişi Onayla", "Fatura Oluştur"). UI'da buton olarak görünür.
- **Draft (Taslak):** Kullanıcının yarım bıraktığı bir formu veritabanındaki ayrı bir taslak tablosunda (`draft table`) güvenle saklamasını, cihaz değiştirse bile devam etmesini ve diğer kullanıcılarla çakışmayı önlemesini sağlar (Fiori Elements için kritik).

</details>

### 24. `EML` (Entity Manipulation Language) nedir? RAP içinde ve dışında ne amaçla kullanılır?
<details>
<summary>Cevabı Göster</summary>

- **EML:** RAP Business Object'lerine (BO) ABAP kodundan standart, tip güvenli ve Clean Core uyumlu şekilde erişmek için kullanılan dil uzantısıdır (`READ ENTITIES OF`, `MODIFY ENTITIES OF`, `COMMIT ENTITIES`).
- **Kullanım Alanları:**
  1. RAP Behavior Implementation içinde kendi veya ilişkili entity verilerini okumak/güncellemek (`IN LOCAL MODE` ile yetki ve salt-okunur kontrollerini atlayarak).
  2. Başka bir ABAP programından, BAdI'den veya API'den standart SAP BO'larını (örn. `I_SalesOrderTP`, `I_PurchaseOrderTP_2`) BAPI yerine modern yolla tetiklemek.

</details>

### 25. `On-Stack` (In-App / Developer) Extensibility ile `Side-by-Side` (SAP BTP) Extensibility arasında mimari kararı nasıl verirsiniz?
<details>
<summary>Cevabı Göster</summary>

- **On-Stack (S/4HANA içi — Key User veya ABAP Cloud / RAP):**
  - S/4HANA verisiyle **sıkı bağlı (tightly coupled)**, yüksek hacimli JOIN/okuma gerektiren, aynı veritabanı transaction'ı (LUW) içinde çalışması gereken veya mevcut Fiori uygulamasına özel alan/mantık ekleyen senaryolarda seçilir.
- **Side-by-Side (SAP BTP — CAP, Kyma, Cloud Foundry, Build Apps):**
  - S/4HANA ile **gevşek bağlı (loosely coupled)**, birden fazla sistemden (S/4HANA + SuccessFactors + 3. parti) veri toplayan, dış kullanıcıların (müşteri/tedarikçi portalı) erişeceği, AI/ML veya farklı programlama dilleri (Node.js, Java, Python) gerektiren yenilikçi uygulamalarda seçilir.

</details>

### 26. SAP S/4HANA'da `ACDOCA` (Universal Journal) mimarisinin finansal süreçlere ve raporlamaya getirdiği devrimsel değişiklikler nelerdir?
<details>
<summary>Cevabı Göster</summary>

1. **Tek Doğru Kaynak (Single Source of Truth):** FI (Genel Muhasebe), CO (Maliyet Muhasebesi), AA (Duran Varlık), ML (Malzeme Defteri) ve Account-Based CO-PA tek bir satır kalemi tablosunda (`ACDOCA`) birleşmiştir.
2. **Mutabakat (Reconciliation) İhtiyacının Kalkması:** Klasik ECC'de dönem sonlarında FI ve CO arasında yapılan mutabakat işlemleri artık gerekmez; her kayıt anlık olarak her iki boyutu da günceller.
3. **Toplam/İndeks Tablolarının Kalkması:** `GLT0`, `FAGLFLEXT`, `BSIS`, `COSS` gibi tablolar kaldırılarak veri ayak izi (footprint) küçültülmüş, HANA'da anlık (real-time) analitik raporlama ve hızlı dönem kapanışı (Soft Close) mümkün hale gelmiştir.

</details>

### 27. `SAP BTP` üzerinde bir `Side-by-Side` uygulamanın On-Premise S/4HANA'ya güvenli bağlantısı nasıl kurulur?
<details>
<summary>Cevabı Göster</summary>

1. **SAP Cloud Connector (SCC):** Müşteri ağı (DMZ/intranet) içine kurulur ve BTP Subaccount'a dışarıya doğru (outbound) şifreli bir TLS tüneli açar (firewall'da gelen port açmaya gerek kalmaz). Yalnızca izin verilen protokol (HTTP/RFC) ve URL path'leri beyaz listeye alınır.
2. **BTP Destination Service:** Hedef sistemin URL, proxy tipi (`OnPremise`) ve kimlik doğrulama yöntemi (`Principal Propagation`, `OAuth2SAMLBearerAssertion` veya `Basic`) tanımlanır.
3. **Connectivity Service:** BTP üzerindeki uygulama (CAP / Java / Node.js) bu iki servis üzerinden Cloud Connector tünelini kullanarak S/4HANA OData/REST API'lerini güvenli biçimde çağırır. **Principal Propagation** ile BTP kullanıcısının kimliği S/4HANA'ya aynen aktarılır ve S/4HANA yetkileri korunur.

</details>

### 28. `Greenfield`, `Brownfield` ve `Selective Data Transition` (Bluefield) S/4HANA geçiş yaklaşımları arasındaki farklar nelerdir?
<details>
<summary>Cevabı Göster</summary>

- **Greenfield (New Implementation):** Sıfırdan temiz bir S/4HANA kurulumu yapılır. Eski süreçler ve birikmiş teknik borç (Z-kodları) bırakılır; SAP Best Practices benimsenir. Yalnızca ana veriler ve açık bakiyeler taşınır (`Migration Cockpit`).
- **Brownfield (System Conversion):** Mevcut ECC sistemi teknik olarak (SUM / DMO araçlarıyla) S/4HANA'ya dönüştürülür. Tüm tarihsel veriler ve uyarlamalar korunur, ancak `Simplification List` ve `ATC` ile uyumsuz özel kodlar düzeltilmelidir.
- **Selective Data Transition (Bluefield / Hybrid):** Boş bir S/4HANA kabuğu (shell) oluşturulur; eski sistemden (veya birden fazla ERP'den) yalnızca seçilen şirket kodları, belirli yılların tarihsel verileri ve temizlenmiş uyarlamalar özel araçlarla taşınır.

</details>

### 29. Modern SAP Entegrasyon Mimarisi'nde (SAP Integration Suite) `Senkron (OData/REST)` vs `Asenkron (Event Mesh / IDoc)` seçimi nasıl yapılır?
<details>
<summary>Cevabı Göster</summary>

- **Senkron (OData V4 / REST / SOAP):** Kullanıcı anında yanıt bekliyorsa (ör. e-ticaret sitesinde anlık stok veya fiyat sorgulama, sipariş oluşturup belge numarasını hemen ekranda gösterme) tercih edilir. Dezavantajı: Hedef sistem kapalıysa çağrı başarısız olur (tight coupling).
- **Asenkron & Event-Driven (`SAP Event Mesh` / `Advanced Event Mesh` / `IDoc`):** Yüksek hacimli veri akışlarında veya hedef sistemin o an ayakta olmasının gerekmediği durumlarda (ör. S/4HANA'da `SalesOrder.Created` olayı yayınlandığında CRM, depo ve analitik sistemlerin birbirinden bağımsız haberdar olması) kullanılır. Sistemleri birbirinden yalıtır (decoupling), yeniden deneme (retry) ve ölçeklenebilirlik sağlar.

</details>

### 30. `SAP CAP` (Cloud Application Programming Model) ile `SAP RAP` arasındaki fark nedir? Bir projede hangisini ne zaman seçersiniz?
<details>
<summary>Cevabı Göster</summary>

| Kriter | SAP RAP (ABAP Cloud) | SAP CAP (Node.js / Java) |
| :--- | :--- | :--- |
| **Çalışma Ortamı** | S/4HANA (On-Stack) veya BTP ABAP Environment | SAP BTP Cloud Foundry / Kyma |
| **Dil & Ekip Yetkinliği** | Modern ABAP & CDS | JavaScript/TypeScript (Node.js) veya Java & CDS |
| **Veritabanı** | SAP HANA (S/4HANA çekirdeğine doğrudan erişim) | SAP HANA Cloud (veya PostgreSQL / SQLite) |
| **İdeal Kullanım** | S/4HANA çekirdek süreçlerini genişletme, mevcut ABAP ekibini değerlendirme | Çoklu sistem (S/4 + dış SaaS) birleştiren BTP SaaS/Portal uygulamaları, bulut-yerel (cloud-native) ekipler |

</details>

---

## Navigasyon

- ⬅️ **Önceki Rehber:** [02 - Kritik SAP Tabloları Haritası](./02-kritik-sap-tablolari-haritasi.md)
- ➡️ **Sonraki Rehber:** [04 - Sertifikasyon ve Öğrenme Kaynakları](./04-sertifikasyon-ve-ogrenme-kaynaklari.md)
