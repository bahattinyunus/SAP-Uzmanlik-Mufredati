# Katkıda Bulunma Rehberi (Contributing Guide)

**SAP Uzmanlık Müfredatı** açık kaynak topluluğuna hoş geldiniz! Bu müfredatı daha kapsamlı, güncel ve mühendislik kalitesi yüksek bir kaynak haline getirmek için yapacağınız her türlü katkı (yeni ders notları, ABAP/RAP/CAP kod örnekleri, mimari diyagramlar, hata düzeltmeleri, mülakat soruları veya sözlük terimleri) çok değerlidir.

Katkıda bulunmadan önce lütfen [Davranış Kuralları (CODE_OF_CONDUCT.md)](./CODE_OF_CONDUCT.md) belgesini okuyun.

---

## İçindekiler

- [Nasıl Katkıda Bulunabilirsiniz?](#nasıl-katkıda-bulunabilirsiniz)
- [Geliştirme ve Katkı Akışı (Git Workflow)](#geliştirme-ve-katkı-akışı-git-workflow)
- [Branch İsimlendirme Kuralları](#branch-isimlendirme-kuralları)
- [Commit Mesajı Kuralları (Conventional Commits)](#commit-mesajı-kuralları-conventional-commits)
- [Markdown ve İçerik Stil Rehberi](#markdown-ve-içerik-stil-rehberi)
- [ABAP / CDS / CAP Kod Yazım Standartları](#abap--cds--cap-kod-yazım-standartları)
- [Pull Request (PR) Kontrol Listesi](#pull-request-pr-kontrol-listesi)

---

## Nasıl Katkıda Bulunabilirsiniz?

1. **Hata ve Yazım Düzeltmeleri:** Teknik yanlışlıklar, güncel olmayan S/4HANA bilgileri, kırık linkler veya imla hataları için [Hata Bildirimi](.github/ISSUE_TEMPLATE/hata-bildirimi.md) açabilir ya da doğrudan PR gönderebilirsiniz.
2. **Yeni Konu / Modül Önerisi:** Müfredatta eksik gördüğünüz bir SAP konusunu [Yeni Konu Önerisi](.github/ISSUE_TEMPLATE/yeni-konu-onerisi.md) şablonuyla tartışmaya açabilirsiniz.
3. **Pratik Laboratuvar & Kod Örnekleri:** ABAP Cloud, RAP, CDS, Fiori/UI5 veya SAP BTP CAP üzerine çalışan, temiz ve açıklamalı örnekler ekleyebilirsiniz.
4. **Sözlük (Glossary) ve Cheatsheet Genişletme:** [GLOSSARY.md](./GLOSSARY.md) dosyasına yeni terimler ekleyebilir veya T-Code/Fiori App eşleştirmelerini zenginleştirebilirsiniz.

---

## Geliştirme ve Katkı Akışı (Git Workflow)

1. **Repoyu Fork Edin:** Sağ üst köşedeki `Fork` butonuna tıklayarak reponun kendi hesabınızda bir kopyasını oluşturun.
2. **Lokal Ortama Klonlayın:**
   ```bash
   git clone https://github.com/<kullanici-adiniz>/SAP-Uzmanlik-Mufredati.git
   cd SAP-Uzmanlik-Mufredati
   ```
3. **Upstream Remote Ekleyin:** Ana repodaki güncellemeleri takip edebilmek için:
   ```bash
   git remote add upstream https://github.com/<ana-repo-sahibi>/SAP-Uzmanlik-Mufredati.git
   git fetch upstream
   ```
4. **Yeni Bir Branch Oluşturun:** `main` branch'i üzerinde doğrudan çalışmayın.
   ```bash
   git checkout -b docs/rap-behavior-definition-ekleme
   ```
5. **Değişikliklerinizi Yapın ve Commit Edin:** Değişiklikleri mantıklı ve küçük parçalara bölün.
6. **Push Edin ve Pull Request Açın:**
   ```bash
   git push origin docs/rap-behavior-definition-ekleme
   ```
   GitHub üzerinden `main` branch'ine yönelik bir Pull Request açın ve PR şablonunu eksiksiz doldurun.

---

## Branch İsimlendirme Kuralları

Branch adları küçük harf, İngilizce karakter ve tire (`-`) kullanılarak anlamlı öneklerle oluşturulmalıdır:

| Önek | Kullanım Amacı | Örnek |
| :--- | :--- | :--- |
| `docs/` | Yeni ders içeriği, modül güncellemesi, sözlük | `docs/add-clean-core-examples` |
| `feat/` | Yeni laboratuvar, büyük kapsamlı modül veya şablon | `feat/lab-05-event-mesh` |
| `fix/` | Teknik hata, kod düzeltmesi, kırık link giderme | `fix/cds-syntax-typo` |
| `refactor/` | Mevcut içeriğin yapısını/okunabilirliğini iyileştirme | `refactor/abap-oo-examples` |
| `chore/` | Repo ayarları, `.gitignore`, GitHub şablonları | `chore/update-pr-template` |

---

## Commit Mesajı Kuralları (Conventional Commits)

Bu repo [Conventional Commits 1.0.0](https://www.conventionalcommits.org/tr/v1.0.0/) standardını benimser.

**Format:**
```text
<tip>(<kapsam>): <kısa ve emir kipinde açıklama>

[isteğe bağlı detaylı gövde]

[isteğe bağlı footer: Closes #12]
```

**Geçerli Tipler:**
- `docs`: Dokümantasyon, müfredat dosyaları veya sözlük değişiklikleri
- `feat`: Yeni modül, yeni laboratuvar veya kapsamlı yeni bölüm ekleme
- `fix`: Yanlış bilgi, hatalı kod örneği veya bozuk link düzeltmesi
- `refactor`: Anlamı değiştirmeden metin veya kod yapısını iyileştirme
- `style`: Biçimlendirme, Markdown tablo hizalama, boşluk düzenlemeleri
- `chore`: Lisans, `.gitignore`, GitHub şablonları gibi bakım işleri

**İyi Örnekler:**
```text
docs(s4hana): ACDOCA ve MATDOC sadeleştirme tablosu eklendi
fix(abap): lab-02 içindeki ABAP Unit assert metodunu düzelt
docs(glossary): XSUAA ve VDM terimlerini ekle
chore(github): yeni konu önerisi issue şablonunu güncelle
```

---

## Markdown ve İçerik Stil Rehberi

- **Dil ve Üslup:** Anlatım dili açık, net ve mühendislik odaklı **Türkçe** olmalıdır. Evrensel teknik SAP terimleri (örn. *Universal Journal*, *Code Pushdown*, *Clean Core*, *Behavior Definition*) orijinal İngilizce karşılıklarıyla birlikte kullanılmalıdır.
- **Dosya İsimlendirme:** Küçük harf, ASCII karakterler ve tire (`-`) kullanın (örn. `01-hana-in-memory-ve-columnar.md`). Türkçe karakter (`ç, ğ, ı, ö, ş, ü`) ve boşluk kullanmayın.
- **Başlık Hiyerarşisi:** Her dosyada yalnızca bir adet `#` (H1) ana başlık bulunmalıdır. Alt başlıklar sırayla `##`, `###` olarak ilerlemelidir.
- **Diyagramlar:** Mimari, süreç akışı ve ER diyagramları için dışarıdan görsel yüklemek yerine mümkün olduğunca **Mermaid** (`flowchart`, `sequenceDiagram`, `erDiagram`, `classDiagram`) kullanın.
- **Linkler:** Repo içi bağlantılarda her zaman **göreceli yol (relative path)** kullanın (örn. `[Sözlük](GLOSSARY.md)`).
- **Bilgi Kutuları:** Kritik notlar için GitHub Flavored Markdown uyarı bloklarını (`> [!NOTE]`, `> [!TIP]`, `> [!WARNING]`, `> [!IMPORTANT]`) kullanın.

---

## ABAP / CDS / CAP Kod Yazım Standartları

Müfredattaki kod örnekleri modern **SAP S/4HANA** ve **Clean Core (ABAP Cloud)** standartlarına uygun olmalıdır:

- **Modern ABAP Syntax:** Eski `MOVE`, `COMPUTE`, `TABLES`, `OCCURS 0` veya header line içeren internal table yapıları yerine **7.40+ / ABAP Cloud** söz dizimini kullanın:
  - Inline deklarasyonlar (`DATA(lv_total) = ...`, `FINAL(lt_orders) = ...`)
  - Modern constructor operatörleri (`VALUE #(...)`, `CORRESPONDING #(...)`, `REDUCE`, `FILTER`, `COND`, `SWITCH`)
  - Yeni Open SQL / ABAP SQL (`@` host değişkenleri, virgülle ayrılmış alan listesi, `INTO TABLE @DATA(...)`)
- **Clean ABAP:** [SAP Clean ABAP Style Guide](https://github.com/SAP/styleguides/blob/main/clean-abap/CleanABAP.md) ilkelerine özen gösterin; okunabilir değişken ve metot isimleri tercih edin.
- **CDS & RAP:** Eski DDIC-based `@AbapCatalog.sqlViewName` kullanan CDS View'lar yerine mümkün olduğunca **CDS View Entity** (`define view entity`) sözdizimini tercih edin.
- **Kod Blokları:** Dil etiketlerini doğru belirtin (` ```abap `, ` ```sql `, ` ```cds `, ` ```javascript `, ` ```typescript `, ` ```yaml `, ` ```mermaid `).

---

## Pull Request (PR) Kontrol Listesi

PR göndermeden önce aşağıdaki maddeleri kontrol edin:

- [ ] Değişiklikler uygun klasörde ve dosya isimlendirme kurallarına göre yapıldı.
- [ ] Tüm kod örnekleri (ABAP, CDS, SQL, CAP, UI5) sözdizimi ve güncel S/4HANA/Clean Core standartları açısından gözden geçirildi.
- [ ] Mermaid diyagramları GitHub Markdown önizlemesinde hatasız render ediliyor.
- [ ] Eklenen tüm dahili/harici linkler test edildi ve çalışıyor.
- [ ] Yeni bir terim eklendiyse [GLOSSARY.md](./GLOSSARY.md) güncellendi (gerekliyse).
- [ ] Commit mesajları Conventional Commits formatına uygun.
- [ ] Telif hakkı ihlali oluşturacak (SAP resmi eğitim PDF'lerinden kopyalanmış vb.) materyal içermiyor.

Katkınız için şimdiden teşekkürler!
