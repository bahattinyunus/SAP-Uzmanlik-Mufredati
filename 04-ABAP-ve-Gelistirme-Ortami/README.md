# 04 — ABAP ve Geliştirme Ortamı

Bu modül, modern **SAP S/4HANA** ve **ABAP Cloud** ekosisteminde geliştirme yapabilmek için gerekli araçları, modern **OO-ABAP (7.50+)** yazım standartlarını, **Core Data Services (CDS View Entity)** modellemesini ve **AMDP (ABAP Managed Database Procedures)** ile veritabanına kod itme (*Code Pushdown*) mimarisini uygulamalı kod örnekleriyle kapsar.

> **Hedef Kitle:** Klasik SAP GUI (`SE38`/`SE80`) alışkanlıklarından modern Eclipse ADT, Clean ABAP, TDD (ABAP Unit) ve HANA odaklı geliştirme kültürüne geçiş yapmak isteyen ABAP geliştiricileri ve SAP teknik danışmanları.

---

## Modül Konu Dizini

| Sıra | Doküman | Kapsam |
| :---: | :--- | :--- |
| 01 | [ADT (Eclipse), abapGit, ATC ve ABAP Unit](./01-adt-eclipse-ve-abapgit.md) | Eclipse ADT kurulumu ve kısayolları, `SE80`/`SE38` vs ADT karşılaştırması, abapGit ile GitHub versiyon kontrolü, ATC statik kod analizi ve ABAP Unit ile TDD |
| 02 | [Modern OO-ABAP Rehberi](./02-modern-oo-abap-rehberi.md) | Inline Declarations (`DATA`, `FINAL`), Constructor Expressions (`VALUE`, `NEW`, `CORRESPONDING`, `CONV`, `COND`, `SWITCH`), `FILTER`, `REDUCE`, `FOR`, String Templates, OO-ABAP, Class-based Exceptions ve Eski vs Yeni ABAP tablosu |
| 03 | [CDS View Entity ve AMDP Derinlemesine](./03-cds-ve-amdp-derinlemesine.md) | `define view entity`, Associations, Virtual Data Model (VDM: Basic/Composite/Consumption), Annotations, DCL Access Control, AMDP ve SQLScript |

---

## Uygulamalı Kod Örnekleri (`examples/`)

Tüm kod örnekleri **ABAP 7.50+ / ABAP Cloud (Clean ABAP)** standartlarına uygun, açıklamalı ve doğrudan Eclipse ADT üzerinde incelenebilir yapıda hazırlanmıştır.

| Dosya | Teknoloji | Açıklama |
| :--- | :--- | :--- |
| [`examples/zcl_invoice_calculator.abap`](./examples/zcl_invoice_calculator.abap) | Modern OO-ABAP + ABAP Unit | Fatura kalemleri, kademeli iskonto ve KDV hesaplama sınıfı; özel exception sınıfı ve kapsamlı ABAP Unit (TDD) test metotları içerir |
| [`examples/zcl_modern_abap_patterns.abap`](./examples/zcl_modern_abap_patterns.abap) | ABAP 7.50+ / Modern ABAP SQL | `VALUE`, `REDUCE`, `FILTER`, `CORRESPONDING`, `FOR ... GROUP BY`, String Templates ve Modern ABAP SQL (`@`, virgüllü alan listesi, `CASE`, `CAST`) örnekleri |
| [`examples/zi_sales_order_analytics.asddls`](./examples/zi_sales_order_analytics.asddls) | CDS View Entity | `define view entity` tabanlı satış siparişi analitik VDM Interface View; associations, semantik anotasyonlar (`@Semantics.amount.currencyCode`) ve hesaplanmış alanlar |
| [`examples/zcl_amdp_stock_analysis.abap`](./examples/zcl_amdp_stock_analysis.abap) | AMDP / HANA SQLScript | `IF_AMDP_MARKER_HDB` implemente eden, stok devir hızı ve kritik stok analizi yapan SQLScript tabanlı AMDP sınıfı |

---

## Öğrenme Hedefleri

Bu modülü tamamladığınızda:
- Eclipse ADT ortamını etkin şekilde kullanarak klasik SAP GUI bağımlılığını ortadan kaldırabilecek,
- **abapGit** ile ABAP kodlarınızı GitHub üzerinde versiyonlayabilecek ve **ATC + ABAP Unit** ile kalite kapıları oluşturabilecek,
- Clean ABAP prensiplerine uygun, okunabilir ve test edilebilir **Modern OO-ABAP** sınıfları yazabilecek,
- **Code Pushdown** yaklaşımıyla veri yoğun işlemleri **CDS View Entity** ve **AMDP (SQLScript)** katmanına taşıyabileceksiniz.

---

## Navigasyon

| Önceki Modül | Ana Dizin | Sonraki Modül |
| :--- | :---: | ---: |
| [← 03 — Temel Modüller ve Süreç Entegrasyonu](../03-Temel-Moduller-ve-Surec-Entegrasyonu/README.md) | [Müfredat Ana Sayfası](../README.md) | [05 — Modern SAP: RAP, BTP ve Fiori →](../05-Modern-SAP-RAP-BTP-Fiori/README.md) |
