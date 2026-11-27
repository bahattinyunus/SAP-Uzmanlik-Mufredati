# Modül 03: Temel SAP Modülleri ve Süreç Entegrasyonu

![SAP Modülleri ve Entegrasyon Ekosistemi](../assets/images/sap-modules-ecosystem.png)

## 🎯 Modül Özeti ve Amacı

SAP S/4HANA'yı sıradan bir yazılımdan ayıran en temel güç, farklı iş birimlerinin (Finans, Satınalma, Satış, Üretim) birbirinden kopuk silolar halinde değil, **gerçek zamanlı (real-time) ve tek bir veri modeli** üzerinde bütünleşik çalışmasıdır. Bir depoda malzeme çıkışı yapıldığı milisaniyede mali muhasebede yevmiye kaydı oluşur, maliyet muhasebesinde ilgili masraf yeri güncellenir ve satış birimindeki stok (ATP) miktarı anında düşer.

Bu modülde kurumsal kaynak planlamasının (ERP) kalbini oluşturan dört ana fonksiyonel modülü (**FI/CO, MM, SD, PP**) teknik veri yapıları, temel tabloları, işlem kodları (T-Code) ve aralarındaki entegrasyon köprüleriyle derinlemesine inceleyeceğiz.

### 🎓 Öğrenme Hedefleri
- **FI & CO:** Universal Journal (`ACDOCA`) mimarisini, finansal ve yönetsel muhasebe nesnelerini, belge türlerini ve temel muhasebe akışlarını kavramak.
- **MM:** Malzeme ana verisini (`MARA`/`MARC`/`MARD`/`MBEW`), Business Partner yapısını, satınalma yaşam döngüsünü, `MATDOC` tablosu üzerinden stok hareketlerini ve `OBYC` otomatik hesap tayinini öğrenmek.
- **SD:** Satış organizasyon yapısını, Inquiry'den Billing'e kadar satış belge akışını, Condition Technique (`PRCD_ELEMENTS`) fiyatlandırma motorunu, ATP kontrolünü ve `VKOA` gelir muhasebesi entegrasyonunu anlamak.
- **PP:** BOM, Work Center ve Routing ana verilerini, S/4HANA MRP Live (`MD01N`) mantığını, üretim siparişi yaşam döngüsünü (`AFKO`/`AFPO`) ve üretim maliyetlerinin muhasebeleşmesini çözümlemek.

---

## 📚 Konu Dizini

| # | Konu | Kapsam ve Anahtar Kavramlar |
| :---: | :--- | :--- |
| **01** | [FI / CO — Finansal Muhasebe ve Maliyet Kontrolü](./01-fi-co-finans-maliyet.md) | GL, AP, AR, AA, Bank, Cost/Profit Center, Internal Order, Margin Analysis (CO-PA), `ACDOCA`, Chart of Accounts, Posting Keys, `FB50`/`FB60`/`FB70` |
| **02** | [MM — Malzeme Yönetimi ve Satınalma](./02-mm-malzeme-yonetimi.md) | Material Master (`MARA`/`MARC`/`MARD`/`MBEW`), Business Partner (`BUT000`), Satınalma (`EBAN`/`EKKO`/`EKPO`), `MATDOC`, Movement Types (`101`, `201`, `261`, `601`), `OBYC`, MRP |
| **03** | [SD — Satış ve Dağıtım](./03-sd-satis-dagitim.md) | SD Enterprise Structure, Sales Document Flow, Condition Technique (`PRCD_ELEMENTS`), ATP, `VKOA` Hesap Tayini, `VBAK`/`VBAP`, `LIKP`/`LIPS`, `VBRK`/`VBRP` |
| **04** | [PP — Üretim Planlama ve Kontrol](./04-pp-uretim-planlama.md) | BOM (`STKO`/`STPO`), Work Center (`CRHD`), Routing, MRP Live (`MD01N`/`MD04`), Production Order (`AFKO`/`AFPO`), PP-MM-CO Entegrasyonu |

---

## 🔗 Modüller Arası Entegrasyon Mimarisi

SAP'de modüller arası entegrasyon, arka planda çalışan **Otomatik Hesap Tayini (Automatic Account Determination)** ve **Ortak Ana Veri (Shared Master Data)** mekanizmalarıyla sağlanır.

```mermaid
flowchart TB
    subgraph Lojistik["Lojistik Yürütme (Logistics Execution)"]
        MM["MM (Malzeme Yönetimi)<br/>Satınalma & Stok Yönetimi"]
        PP["PP (Üretim Planlama)<br/>MRP & Üretim Siparişleri"]
        SD["SD (Satış & Dağıtım)<br/>Sipariş, Sevkiyat & Faturalama"]
    end

    subgraph Finans["Finans ve Kontrol (Finance & Controlling)"]
        FI["FI (Mali Muhasebe)<br/>GL, AP, AR, AA, Bank"]
        CO["CO (Maliyet Muhasebesi)<br/>Cost Center, Profit Center, CO-PA"]
        ACDOCA[("ACDOCA<br/>Universal Journal<br/>(Single Source of Truth)")]
    end

    MM -->|"OBYC: Mal Girişi (101) / Çıkışı (201)<br/>Fatura Doğrulama (MIRO)"| FI
    MM -->|"Hammadde Tedariki<br/>Stok & Rezervasyon"| PP
    PP -->|"Mal Çıkışı (261) & Mal Girişi (101)<br/>Aktivite Teyidi (CO11N)"| MM
    PP -->|"WIP, Varyans & Hesaplaşma (KO88)"| CO
    SD -->|"Mal Çıkışı PGI (601) & ATP Kontrolü"| MM
    SD -->|"VKOA: Gelir, İndirim, KDV (VF01)"| FI
    SD -->|"Kârlılık Segmenti (CO-PA)"| CO
    FI <-->|"Gerçek Zamanlı Eşitlik"| CO
    FI --> ACDOCA
    CO --> ACDOCA
```

---

## 📊 FI/CO – MM – SD – PP Entegrasyon Matrisi

Aşağıdaki matris, bir modülde gerçekleşen iş olayının diğer modüllerde hangi tetiklemeleri ve veri kayıtlarını ürettiğini özetler:

| Kaynak Modül | Hedef Modül | Entegrasyon Noktası / Tetikleyici Olay | Konfigürasyon / Köprü | Üretilen Teknik Kayıt / Etki |
| :--- | :--- | :--- | :--- | :--- |
| **MM** | **FI** | Mal Girişi (`MIGO` 101), Mal Çıkışı (`201`/`261`), Satıcı Faturası (`MIRO`) | `OBYC` (Valuation Class + Transaction Key `BSX`, `WRX`, `GBB`, `PRD`) | `MATDOC` + `ACDOCA` (Stok Borç / GR-IR Alacak vb.) |
| **MM** | **CO** | Masraf yerine malzeme tüketimi (`MIGO` 201) veya doğrudan sarf PO'su | Account Assignment Category (`K`: Cost Center, `F`: Order) | `ACDOCA` üzerinde Cost Center / Internal Order maliyet yüklemesi |
| **SD** | **MM** | Satış siparişi oluşturma (`VA01`) ve Sevkiyat Mal Çıkışı (`VL02N` - PGI 601) | Schedule Line Category & Movement Type `601` | ATP stok kontrolü, `MATDOC` stok düşümü, `OBYC` (`GBB-VAX` / `BSX`) ile SMM (COGS) kaydı |
| **SD** | **FI** | Müşteri faturası kesilmesi (`VF01`) | `VKOA` (Account Assignment Group + Account Key `ERL`, `ERS`, `MWS`) | `VBRK`/`VBRP` + `ACDOCA` (Müşteri Cari Borç / Gelir & KDV Alacak) |
| **SD** | **CO** | Satış faturası ve PGI aşamasında kârlılık analizi | Account-Based CO-PA (Margin Analysis) | `ACDOCA` satırında Kârlılık Segmenti (Ürün, Müşteri, Satış Bölgesi bazlı kâr/zarar) |
| **PP** | **MM** | MRP çalıştırılması (`MD01N`), üretim için bileşen çekimi (`261`), mamul girişi (`101`) | BOM Patlatma, Rezervasyon (`RESB`), Movement Type `261` & `101` | Otomatik Satınalma Talebi (`EBAN`), hammadde stok düşümü ve mamul stok artışı |
| **PP** | **CO** | Üretim teyidi (`CO11N`) ve dönem sonu hesaplaşması (`KO88`) | Work Center ↔ Cost Center & Activity Type (`KP26`), Settlement Profile | Makine/işçilik maliyetinin siparişe aktarımı, WIP ve Üretim Sapması (Variance) kaydı |
| **FI** | **CO** | Gider hesaplarına kayıt atılması (`FB50`/`FB60`) | G/L Account Type (`P`: Primary Costs) + Cost Object | S/4HANA'da `ACDOCA` içinde FI belgesi ile CO maliyet kaydı aynı satırda tek seferde oluşur |

---

## 🧭 Modül Navigasyonu

| ⬅️ Önceki Modül | 🏠 Ana Sayfa | Sonraki Modül ➡️ |
| :--- | :---: | ---: |
| [02 - SAP S/4HANA Mimarisi](../02-SAP-S4HANA-Mimarisi/README.md) | [SAP Uzmanlık Müfredatı](../README.md) | [04 - ABAP ve Geliştirme Ortamı](../04-ABAP-ve-Gelistirme-Ortami/README.md) |
