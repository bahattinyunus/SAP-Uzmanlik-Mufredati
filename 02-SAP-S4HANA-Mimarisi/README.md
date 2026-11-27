# Modül 02: SAP S/4HANA Mimarisi

> **Modül Özeti:** SAP S/4HANA, yalnızca klasik SAP ECC'nin yeni bir sürümü değil; donanım (çok çekirdekli işlemciler, yüksek kapasiteli RAM) ile yazılımın (sütun bazlı bellek içi veritabanı, Code Pushdown, sadeleştirilmiş veri modeli ve Clean Core genişletilebilirliği) sıfırdan yeniden tasarlandığı köklü bir mimari paradigma değişimidir.

![SAP S/4HANA Mimarisi](../assets/images/s4hana-architecture.png)

---

## Öğrenme Hedefleri

Bu modülü tamamladığınızda aşağıdaki mühendislik yetkinliklerini kazanmış olacaksınız:

1. **In-Memory & Columnar Mimari:** SAP HANA'nın satır bazlı (Row Store) ve sütun bazlı (Columnar Store) depolama farklarını, Dictionary Encoding sıkıştırmasını, Delta Merge mekanizmasını ve disk kalıcılığını (Savepoints & Redo Logs) düşük seviyede açıklayabilmek.
2. **HTAP (OLTP + OLAP):** Tek bir veritabanı motorunda hem yüksek hacimli operasyonel işlemleri hem de gerçek zamanlı analitik sorguları gecikmesiz yürütmenin mimari temelini kavramak.
3. **Code-to-Data (Code Pushdown):** Klasik ABAP veri işleme desenlerinden Modern ABAP SQL, ABAP CDS View Entity ve AMDP (SQLScript) araçlarına geçiş stratejisini doğru seçebilmek.
4. **Veri Modeli Sadeleştirmesi:** `ACDOCA` (Universal Journal), `MATDOC` ve `PRCD_ELEMENTS` tablolarının eski ECC veri modellerini nasıl konsolide ettiğini ve Compatibility Views mekanizmasını analiz edebilmek.
5. **Clean Core & Bulut Dönüşümü:** SAP 3-Tier Extensibility modelini (Tier 1/2/3), In-App vs Side-by-Side genişletme kararlarını ve On-Premise, **RISE with SAP** (Private Cloud) ile **GROW with SAP** (Public Cloud) farklarını kurumsal mimari perspektifiyle değerlendirebilmek.

---

## Mimari Büyük Resim

SAP S/4HANA'nın katmanlı mimarisi; modern kullanıcı deneyimini (Fiori), bulut uyumlu uygulama/genişletme katmanını (ABAP Cloud, RAP, BTP) ve sadeleştirilmiş bellek içi veri katmanını (SAP HANA) tek bir bütünleşik yapıda birleştirir:

```mermaid
flowchart TD
    subgraph Pres["Sunum Katmanı (Presentation Layer)"]
        Fiori["SAP Fiori Launchpad / SAPUI5"]
        ExtUI["BTP Side-by-Side Uygulamalar (CAP / Custom UI)"]
    end

    subgraph App["Uygulama ve Genişletme Katmanı (Application Layer)"]
        Gateway["SAP Gateway / OData V2 & V4"]
        RAP["ABAP RESTful Application Programming (RAP)"]
        CDS["ABAP CDS Views & Access Control (DCL)"]
        ABAP["Modern ABAP SQL & ABAP Cloud (Tier 1/2)"]
        BTP["SAP BTP (Side-by-Side / Event Mesh / Integration Suite)"]
    end

    subgraph DB["Veri Katmanı (SAP HANA In-Memory Database)"]
        Engine["HANA Calculation & SQLScript Engine (Code Pushdown)"]
        ColStore["Columnar Store (Main + Delta Storage)"]
        Model["Sadeleştirilmiş Veri Modeli (ACDOCA, MATDOC, PRCD_ELEMENTS)"]
        Persist["Persistence Layer (Savepoints + Redo Logs)"]
    end

    Fiori --> Gateway
    ExtUI --> BTP
    BTP --> Gateway
    Gateway --> RAP
    RAP --> CDS
    CDS --> Engine
    ABAP --> Engine
    Engine --> ColStore
    ColStore --> Model
    ColStore --> Persist
```

---

## Modül Konu Dizini

| Sıra | Doküman | Odak Alanları | Tahmini Süre |
| :---: | :--- | :--- | :---: |
| **01** | [HANA In-Memory ve Columnar Mimarisi](./01-hana-in-memory-ve-columnar.md) | R/3 vs S/4HANA, Row vs Columnar Store, Dictionary Encoding, Main/Delta Storage & Delta Merge, Savepoints & Redo Logs, HTAP | 35 dk |
| **02** | [Code-to-Data Paradigması, CDS ve Veri Sadeleştirmesi](./02-code-to-data-ve-cds.md) | Data-to-Code vs Code Pushdown, Open SQL vs Modern ABAP SQL vs CDS vs AMDP, `ACDOCA`, `MATDOC`, `PRCD_ELEMENTS`, Compatibility Views | 40 dk |
| **03** | [Clean Core Stratejisi, Extensibility ve RISE/GROW](./03-clean-core-ve-rise.md) | Clean Core, 3-Tier Extensibility Modeli, In-App vs Side-by-Side, On-Premise vs RISE with SAP vs GROW with SAP | 35 dk |

---

## Ön Koşullar ve Çalışma Önerisi

- **Ön Koşul:** [Modül 01: ERP ve SAP Temelleri](../01-ERP-ve-SAP-Temelleri/README.md) içinde ele alınan istemci-sunucu yapısı, veri türleri ve organizasyonel hiyerarşi kavramlarına hakim olmanız önerilir.
- **Çalışma Sırası:** Konular aşağıdan yukarıya (donanım/veritabanı → sorgu/veri modeli → kurumsal genişletilebilirlik/bulut stratejisi) doğru inşa edilmiştir. Sırayla ilerlemeniz mimari neden-sonuç ilişkilerini netleştirir.

---

## Navigasyon

| Önceki Modül | Ana Dizin | Sonraki Modül |
| :--- | :---: | ---: |
| [← 01: ERP ve SAP Temelleri](../01-ERP-ve-SAP-Temelleri/README.md) | [Müfredat Ana Sayfası](../README.md) | [03: Temel Modüller ve Süreç Entegrasyonu →](../03-Temel-Moduller-ve-Surec-Entegrasyonu/README.md) |
