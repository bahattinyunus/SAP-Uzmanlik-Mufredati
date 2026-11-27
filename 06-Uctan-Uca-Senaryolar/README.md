# 06 — Uçtan Uca Kurumsal SAP Süreçleri (End-to-End Business Scenarios)

> **Modül Odağı:** SAP dünyasında hiçbir modül izole çalışmaz. Gerçek bir SAP uzmanı yalnızca kendi modülünün T-Code'larını değil; bir satış siparişinin depoyu, muhasebeyi ve kontrolingi nasıl tetiklediğini; bir satınalma faturasının mal girişiyle nasıl eşleştiğini ve üretim emrinin dönem sonunda finansal tablolara nasıl yansıdığını uçtan uca (End-to-End) görebilen kişidir.

![O2C ve P2P Uçtan Uca Süreç Akışı](../assets/images/o2c-p2p-flow.png)

---

## 🎯 Neden Uçtan Uca (E2E) Süreç Yaklaşımı?

Modern **SAP S/4HANA** mimarisinde modüller arası duvarlar **Universal Journal (`ACDOCA`)** ve **Birleştirilmiş Malzeme Defteri (`MATDOC`)** ile büyük ölçüde ortadan kalkmıştır. Lojistikte (SD, MM, PP) atılan her hareket anlık olarak Finans (FI) ve Maliyet Muhasebesi (CO) tablolarına gerçek zamanlı yansır.

Bu modülde, kurumsal şirketlerin belkemiğini oluşturan **4 ana uçtan uca iş sürecini** gerçek veri akışları, SAP tabloları, klasik T-Code + Fiori App ID eşleşmeleri ve gerçek Borç/Alacak (Dr/Cr) muhasebe kayıtlarıyla derinlemesine inceleyeceğiz:

| Süreç Kodu | Süreç Adı | Kapsanan Modüller | Temel İş Amacı |
| :--- | :--- | :--- | :--- |
| **O2C** | **Order to Cash** (Siparişten Tahsilata) | SD → LE/WM → MM → FI → CO | Müşteri talebinden ürün teslimatına, faturalamaya ve nakit tahsilatına kadar gelir döngüsü. |
| **P2P** | **Procure to Pay** (Tedarikten Ödemeye) | MM → LE/WM → FI → CO | İhtiyaç tespitinden tedarikçi seçimine, mal kabulüne, 3'lü fatura eşleştirmeye ve ödemeye kadar gider döngüsü. |
| **R2R** | **Record to Report** (Kayıttan Raporlamaya) | FI → CO → AA → Consolidation | Günlük finansal kayıtların dönem sonu kapanış işlemleriyle yasal ve yönetsel mali tablolara dönüştürülmesi. |
| **P2M** | **Plan to Manufacture** (Planlamadan Üretime) | PP → MM → QM → CO → FI | Talep planlama (MRP), üretim emri yürütme, hammadde tüketimi, teyit, mamul girişi ve sapma mahsuplaştırma. |

---

## 📚 Modül İçeriği ve Senaryo Dizini

1. **[01 — O2C (Order to Cash / Siparişten Tahsilata)](./01-o2c-order-to-cash.md)**
   - Inquiry / Quotation → Sales Order (`VA01`) → Outbound Delivery & Picking (`VL01N`) → Post Goods Issue (`PGI`) → Billing (`VF01`) → Incoming Payment (`F-28`).
   - `VBAK`/`VBAP`, `LIKP`/`LIPS`, `MATDOC`, `VBRK`/`VBRP`, `ACDOCA` tablo dönüşümleri.
   - Gerçek COGS, Gelir, KDV ve Tahsilat yevmiye kayıtları.
   - İstisna senaryoları: ATP (Stok) yetersizliği ve FSCM Kredi Limiti aşımı.

2. **[02 — P2P (Procure to Pay / Tedarikten Ödemeye)](./02-p2p-procure-to-pay.md)**
   - Purchase Requisition (`ME51N`) → Purchase Order (`ME21N`) → Goods Receipt (`MIGO` 101) → Invoice Verification (`MIRO`, 3-Way Match) → Outgoing Payment (`F110` / `F-53`).
   - `EBAN`, `EKKO`/`EKPO`, `MATDOC`, `RBKP`/`RSEG`, `ACDOCA` tablo akışı.
   - GR/IR (Mal Girişi / Fatura Girişi) ara hesabının mantığı ve kapanışı.
   - İstisna senaryosu: 3-Way Match fiyat ve miktar farkı (Price/Quantity Variance) yönetimi.

3. **[03 — R2R (Record to Report) ve P2M (Plan to Manufacture)](./03-r2r-ve-p2m-senaryolari.md)**
   - **R2R:** Dönem sonu kapanış takvimi, Kur Değerlemesi (`FAGL_FCV`), Amortisman (`AFAB`), Tahakkuk/Reeskont, GR/IR yeniden sınıflandırma ve Bilanço/Gelir Tablosu (`F.01`).
   - **P2M:** Make-to-Stock (MTS) vs. Make-to-Order (MTO), MRP (`MD01N`), Planned Order → Production Order (`CO01`), Hammadde Çıkışı (`MIGO` 261), Üretim Teyidi (`CO11N`), Mamul Girişi (`MIGO` 101), WIP (`KKAX`), Sapma (`KKS2`) ve Mahsuplaştırma (`KO88`).

---

## 🧩 Modüller Arası Entegrasyon Haritası (Özet)

```mermaid
flowchart LR
    subgraph P2P["P2P: Tedarikten Ödemeye"]
        MM_PR["Satınalma Talebi<br/>ME51N"] --> MM_PO["Satınalma Siparişi<br/>ME21N"]
        MM_PO --> MM_GR["Mal Girişi 101<br/>MIGO"]
        MM_GR --> MM_IV["Fatura Kontrolü<br/>MIRO"]
        MM_IV --> FI_AP["Tedarikçi Ödemesi<br/>F110 / F-53"]
    end

    subgraph P2M["P2M: Planlamadan Üretime"]
        PP_MRP["MRP Çalıştırma<br/>MD01N"] --> PP_ORD["Üretim Emri<br/>CO01"]
        PP_ORD --> PP_GI["Bileşen Çıkışı 261<br/>MIGO"]
        PP_GI --> PP_CONF["Teyit & Mamul 101<br/>CO11N / MIGO"]
        PP_CONF --> CO_SET["Sapma & Mahsup<br/>KO88"]
    end

    subgraph O2C["O2C: Siparişten Tahsilata"]
        SD_SO["Satış Siparişi<br/>VA01"] --> SD_DLV["Teslimat & Çıkış 601<br/>VL01N / PGI"]
        SD_DLV --> SD_BIL["Faturalama<br/>VF01"]
        SD_BIL --> FI_AR["Müşteri Tahsilatı<br/>F-28"]
    end

    subgraph R2R["R2R: Kayıttan Raporlamaya"]
        ACDOCA[("Universal Journal<br/>ACDOCA")] --> CLOSE["Dönem Sonu Kapanışı<br/>FAGL_FCV / AFAB"]
        CLOSE --> REPORT["Mali Tablolar<br/>F.01 / Fiori"]
    end

    MM_GR -.->|"Hammadde Stoğu"| PP_GI
    PP_CONF -.->|"Mamul Stoğu"| SD_DLV
    FI_AP --> ACDOCA
    CO_SET --> ACDOCA
    FI_AR --> ACDOCA
```

---

## 🔗 Modül Navigasyonu

| ⬅️ Önceki Modül | 🏠 Ana Müfredat | ➡️ Sonraki Modül |
| :--- | :--- | :--- |
| [05 — Modern SAP (RAP, BTP, Fiori)](../05-Modern-SAP-RAP-BTP-Fiori/README.md) | [Ana Sayfa](../README.md) | [07 — Pratik Lablar ve Vaka Çalışmaları](../07-Pratik-Lablar-ve-Vaka-Calismalari/README.md) |
