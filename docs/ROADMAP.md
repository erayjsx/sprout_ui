# Sprout UI — Dokümantasyon, LLM, Skill, MCP ve Kalite Yol Haritası

Bu belge; `packages/sprout_ui` etrafında web dokümantasyon sitesi, LLM tarafından okunabilir içerik, ajan skill’i, MCP sunucusu, performans ve sürekli geliştirme sistemini tek bir doğruluk kaynağı üzerinden planlar.

## 1. Hedef ve İlkeler

1. **Tek doğruluk kaynağı (SSOT):** Token değerleri, bileşen API’leri, örnekler, parity durumu ve adaptasyon notları bir kez tanımlanır; doküman sitesi, `llms.txt`, skill, MCP sunucusu ve parity ledger bu kaynaktan üretilir.
2. **Statik-öncelikli hız:** Doküman sitesi mümkün olduğunca statik HTML olarak yayınlanır; runtime API veya ağır istemci JavaScript’i kullanılmaz. MCP sunucusu yerel çalışır ve bellek içi indeksle hızlı yanıt verir.
3. **Ajan-öncelikli deneyim:** LLM, skill ve MCP aynı bileşen kimliklerini, prop adlarını, kod örneklerini ve tasarım kurallarını paylaşır. Bir yerde öğrenilen bilgi diğer katmanlarda tekrar tanımlanmaz.
4. **Parity ve şeffaflık:** Upstream design system kaynağına bağlılık sürdürülür; her uyarlama ve ertelenen kapsam `PARITY_LEDGER.md` ve bileşen metadata’sında görünür olur.
5. **Test edilebilirlik:** Her örnek derlenir/çalışır, her üretilen çıktı CI’da güncellik kontrolünden geçer, her MCP aracı sözleşme ve gecikme testiyle korunur.
6. **Sürekli geliştirme:** Upstream değişiklikleri, performans bütçeleri, kapsam boşlukları ve kırılgan testler otomatik takip edilir.

## 2. Mevcut Durum Özeti

- `packages/sprout_ui`: 53 widget dosyası, token katalogu (`SeedColors`, `SeedRadii`, `SeedTypography`, `SeedMotion`, `SeedHaptics`), kapsamlı widget testleri ve `PARITY_LEDGER.md`.
- `packages/sprout_ui/example`: Açık/koyu temalı, tüm bileşenleri gösteren etkileşimli vitrin.
- Henüz yok: yapılandırılmış bileşen metadata’sı (`spec/`), dokümantasyon sitesi, `llms.txt`, MCP sunucusu, ajan skill’i, otomatik performans bütçeleri ve upstream drift CI’ı.

## 3. Hedef Mimari

```text
                         +-----------------------------+
                         |  specs/  (SSOT)             |
                         |  tokens + components +      |
                         |  patterns + examples        |
                         +--------------+--------------+
                                        |
                         +--------------v--------------+
                         |  tools/spec_builder         |
                         |  (şema doğrulama + üretim)  |
                         +--+------+------+------+-----+
                            |      |      |      |
              +-------------+      |      |      +--------------------+
              |                    |      |                           |
      +-------v-------+   +--------v---+  +v--------------+  +--------v--------+
      | apps/docs     |   | LLM bundle |  | skills/       |  | apps/mcp-server |
      | Astro/Starlight |  | llms.txt   |  | seed-flutter  |  | tools/resources |
      | statik site   |   | catalog.md |  | SKILL.md      |  | prompts         |
      | Pagefind      |   | .md pages  |  | references/   |  | JSON indeks     |
      +---------------+   +------------+  +---------------+  +-----------------+
              |                   |               |                    |
              +-------------------+---------------+--------------------+
                                  |
                       +----------v----------+
                       | packages/sprout_ui    |
                       | widget + token +    |
                       | test + example      |
                       +---------------------+
```

### Önerilen teknoloji seçimleri

| Alan | Öneri | Gerekçe |
| :--- | :--- | :--- |
| Doküman sitesi | **Astro + Starlight** | Statik çıktı, düşük JS, MDX, i18n, Pagefind entegrasyonu, yüksek Lighthouse skoru |
| Spec doğrulama/üretim | **Dart CLI (`tools/spec_builder`)** | Flutter/Dart deposuyla aynı dil, ek runtime bağımlılığı yok, hızlı |
| MCP sunucusu | **TypeScript + Node 22 + resmi MCP SDK** | Olgun SDK, `npx` ile kolay dağıtım, docs/node ekosistemiyle ortak toolchain |
| Paket yöneticisi (JS) | **pnpm workspace** | Hızlı kurulum, disk tasarrufu, deterministic lockfile |
| Kod örneği doğrulama | **Dart analyzer + `flutter test` doctest runner** | Doküman ve skill kod örneklerinin gerçekten derlenmesi |
| Görsel testler | **Flutter golden test + üretilmiş örnek ekran görüntüleri** | Aynı kaynaktan docs görselleri ve regresyon kontrolü |

## 4. Önerilen Depo Yapısı

```text
.
├── specs/
│   ├── schema/
│   │   ├── component.schema.json
│   │   ├── token.schema.json
│   │   └── pattern.schema.json
│   ├── components/
│   │   ├── seed_button.yaml
│   │   └── ...
│   ├── tokens/
│   │   ├── colors.yaml
│   │   ├── typography.yaml
│   │   └── ...
│   └── patterns/
│       ├── settings-form.yaml
│       └── date-picker-sheet.yaml
├── tools/
│   ├── spec_builder/
│   └── checks/
├── apps/
│   ├── docs/
│   └── mcp-server/
├── skills/
│   └── seed-flutter/
│       ├── SKILL.md
│       └── references/
├── packages/
│   └── sprout_ui/
├── docs/
│   ├── ROADMAP.md
│   └── adr/
└── .github/workflows/
```

## 5. SSOT: Spec Katmanı

### 5.1 Bileşen spec alanları

Her bileşen için `specs/components/<id>.yaml`:

```yaml
id: seed_button
name: Button
category: action
status: matched
summary: Kullanıcıyı bir sonraki adıma götüren temel aksiyon butonu.
since: 0.1.0
source:
  rootage: packages/rootage/components/action-button.yaml
  css: packages/css/recipes/action-button.css
  docs: docs/content/components/action-button.mdx
props:
  - name: label
    type: String?
    defaultValue: null
    description: Buton metni.
variants: [brandSolid, neutralSolid, neutralWeak, neutralOutline, brandOutline, criticalSolid, ghost]
sizes: [xsmall, small, medium, large]
states: [default, pressed, focused, disabled, loading]
slots: [prefixIcon, suffixIcon, icon]
tokens: [...]
accessibility:
  role: button
  notes: ...
haptics: tap
examples:
  - id: basic
    title: Temel kullanım
    code: examples/button_basic.dart
adaptations: []
deferred: []
related: [seed_input_button, seed_chip]
tags: [action, cta, button]
```

### 5.2 Üretilen çıktılar

`dart run tools/spec_builder generate` komutu şunları üretir:

- `apps/docs/src/content/docs/components/*.mdx` ve `.../components/*.md`
- `apps/docs/public/llms.txt`, `llms-full.txt`, `catalog.json`
- `apps/docs/public/examples/<id>/index.json`
- `apps/mcp-server/data/catalog.json`
- `skills/seed-flutter/references/components/*.md`
- `packages/sprout_ui/PARITY_LEDGER.md` (mevcut generator bunun altına taşınır)

`dart run tools/spec_builder check`:
- JSON Schema doğrulaması
- Eksik alan/örnek/test referansı kontrolü
- Tüm kod örneklerini doctest olarak derleme
- Üretilen dosyaların repodaki kopyayla aynı olduğunu doğrulama
- `sprout_ui.dart` export listesi ile spec kimliklerinin birebir eşleşmesi

## 6. Web Dokümantasyon Sitesi

### 6.1 Bilgi mimarisi

- `/` — Genel bakış, hızlı başlangıç, tema önizlemesi, vitrin bağlantısı
- `/getting-started/installation`, `/getting-started/theming`
- `/tokens/colors`, `/tokens/typography`, `/tokens/radius`, `/tokens/motion`, `/tokens/haptics`
- `/components/<id>` — props tablosu, varyantlar, durumlar, erişilebilirlik, örnekler, “kaynakta farklı olanlar”
- `/patterns/<id>` — form, result section, date picker sheet, bottom sheet akışları
- `/guides/<konu>` — performans, test, migration, erişilebilirlik
- `/llm` — `llms.txt`, `catalog.json`, per-component `.md` bağlantıları
- `/changelog`, `/versions/<v>`

### 6.2 İçerik ve etkileşim

- Her bileşen sayfası `specs/` ve test/golden çıktılarından otomatik üretilir; manuel yazılan içerik yalnızca ek rehberlerde olur.
- Kod blokları kopyalanabilir; her örnek CI’da derlenir ve `dart format` edilmiş haldedir.
- Etkileşimli vitrin, ana doküman sayfasına gömülmez; ayrı route/iframe içinde lazily uygulanır veya yalnızca görsel + kod gösterilir.
- Arama: **Pagefind** (statik indeks), klavye erişimi, `⌘K`.
- Tema: açık/koyu; örnek görseller açık ve koyu temadan ayrı olarak üretilir.
- Her sayfa `rel=canonical`, sitemap, OpenGraph image ve `.md` alternatif linki yayınlar.

### 6.3 Performans bütçeleri

| Metrik | Bütçe |
| :--- | :--- |
| Lighthouse Performance (mobil) | >= 95 |
| LCP | <= 1.5 sn |
| INP | <= 200 ms |
| CLS | <= 0.05 |
| İlk yüklemedeki JS (gzip) | <= 50 KB |
| Görsel formatı | AVIF/WebP, responsive `srcset`, lazy loading |
| Font | Sistem fontu; web font zorunluysa subset + `font-display: swap` |
| Build | Tam statik build hedefi <= 60 sn |

CI’da Lighthouse CI ve bundle-size bütçe kontrolü zorunlu olur.

## 7. LLM Katmanı

### 7.1 Çıktılar

- `/llms.txt`: kısa indeks (sayfa adları, bağlantılar, bileşen kimlikleri, kurallar).
- `/llms-full.txt`: doküman içeriklerinin düzleştirilmiş, kararlı başlıklı hali.
- `/components/<id>.md`: tek bileşen için kompakt, makine dostu açıklama + props + örnek.
- `/catalog.json`: tüm bileşen kimlikleri, kategoriler, özetler, etiketler; hafif arama için.
- `/tokens.json`: light/dark token değerleri ve kullanım amaçları.

### 7.2 LLM kalite değerlendirmesi (eval harness)

- `evals/prompts.yaml` içinde hedef görevler: form oluşturma, doğru button hiyerarşisi seçme, bottom sheet/date picker sheet kullanma, empty/result state, tema kurma, erişilebilirlik.
- Her prompt için deterministik retriever testi (doğru bileşen/örnek bulundu mu?) ve opsiyonel model testi:
  - üretilen Dart kodu `dart analyze` + `flutter test` ile derleniyor mu?
  - `package:sprout_ui/sprout_ui.dart` dışından import var mı?
  - ham renk/typography kullanımı, yanlış bileşen, erişilebilirlik eksiği gibi ihlaller var mı?
- CI’da model gerektirmeyen retriever/validator testleri çalışır; gerçek model eval’i gece veya manuel tetiklenir ve raporlanır.

## 8. Skill Katmanı

`skills/seed-flutter/`:

- `SKILL.md`: ne zaman kullanılacağı, kısa iş akışı, bileşen seçim karar ağacı, doğru/yanlış kullanım örnekleri, tema ve test kuralları.
- `references/`: ağır bilgiyi parçalara bölerek ihtiyaç anında yüklenen dosyalar:
  - `components/<id>.md` (spec’ten üretilir)
  - `tokens.md`
  - `patterns/*.md`
  - `accessibility.md`, `testing.md`
- Boyut bütçesi: `SKILL.md` hedefi <= 8 KB; references dosyaları hedefi <= 6 KB; toplamda şişkin bağlam oluşturmamak için özet + yönlendirme.
- Doğrulama:
  - frontmatter/başlık/link kontrolü
  - referanstaki tüm bileşen kimliklerinin `sprout_ui.dart` export’larıyla eşleşmesi
  - kod örneklerinin doctest olarak derlenmesi
  - SKILL.md’nin yeni bir ajanla 3-5 senaryoda yönlendirme testi (manuel/otomatik rubrik)

## 9. MCP Sunucusu

`apps/mcp-server`, `@seed-ui/mcp`:

### Araçlar (tools)

| Tool | Açıklama | Çıktı sınırı |
| :--- | :--- | :--- |
| `search_components` | Bileşen/token/rehber araması; BM25 veya hafif fuzzy indeks | En iyi 5-8 sonuç, kompakt özet |
| `get_component` | Bir bileşenin props, varyantlar, durumlar, erişilebilirlik, örnek ve uyarlama notları | `detail: compact/full` |
| `get_tokens` | Tema token değerleri ve kullanım alanları | Grup/tema filtresi |
| `get_pattern` | Hazır ekran/form/overlay kalıpları ve kod örnekleri | Tam pattern veya referans listesi |
| `find_example` | Göreve göre çalışan Dart örneği | Kod + açıklama |
| `validate_usage` | Kod parçasında yanlış token/import/eksik tema gibi statik ihlaller | İhlal listesi + öneri |
| `version_info` | Paket, spec ve doküman sürümleri | Kısa JSON |

### Kaynaklar ve prompt’lar

- Resources: `seed://components`, `seed://components/{id}`, `seed://tokens`, `seed://patterns`, `seed://llms.txt`
- Prompts: `build_form`, `review_ui`, `migrate_to_sprout_ui`

### Performans ve sözleşme

- İndeks bellek içine bir kez yüklenir; soğuk başlangıç hedefi <= 250 ms, tool p95 <= 50 ms.
- Yanıtlar token/byte bütçesiyle sınırlıdır; tam doküman gerekirse kaynak linki verilir.
- State tutmaz, yazma işlemi yapmaz; offline çalışır.
- Sözleşme testleri: JSON schema snapshot, tool adı/argüman snapshot, golden yanıtlar, gecikme testi, sürüm uyumsuzluğu testi.
- Yerel `stdio` birincil hedef; istenirse aynı sunucu HTTP transportuyla da yayınlanabilir.

## 10. Tasarım Sisteminde Hız, Bütünlük ve Performans

### 10.1 Bütünlük kuralları

- Tüm bileşenler aynı API kalıplarını izler: `value`/`defaultValue`/`onValueChange`, `enabled`/`disabled`/`readOnly`, slot adları, `semanticLabel`, `SeedPressSurface` ve haptik kullanımı.
- Bileşenler doğrudan ham renk/font kullanmaz; token ve ortak primitive kullanır. `tools/checks/design_lint.dart` ham `Color(0x...)`, `TextStyle(...)` ve yasak importları yakalar.
- Her bileşenin spec’i, örneği, testi, parity kaydı ve export’u birbiriyle eşleşir; eksik olan CI’da hata verir.
- Token’lar ve tema `ThemeExtension`’ları `lerp`/`copyWith` sözleşmeleriyle test edilir; deprecated token kullanımı engellenir.
- Ortak davranışlar (odak halkası, reduced motion, RTL, klavye, semantik) tek primitive’te yaşar; bileşenler kopyalamaz.

### 10.2 Runtime performansı

- Tüm public widget’larda `const` constructor’lar korunur; sık kullanılan token erişimleri ve stil çözümleri gereksiz allocation yapmaz.
- Ağır efektler (blur, shader, çoklu overlay) yalnızca gerekli olduğunda ve `RepaintBoundary`/`TickerMode` disipliniyle kullanılır.
- `flutter test` içinde benchmark/performans profili: büyük `SeedList`, `SeedTabs`, `SeedWheelPicker`, `SeedDatePicker` ve tema değiştirme senaryoları için build/raster süreleri izlenir.
- Profil modunda iOS/Android’de frame build/raster bütçeleri (60 Hz için 16 ms altı, jank oranı hedefi) düzenli ölçülür; regresyonlar PR’da raporlanır.
- Paket boyutu ve derlenmiş binary etkisi takip edilir; yeni bağımlılıklar gerekçe ve boyut kontrolüyle eklenir.

## 11. Test Stratejisi

| Katman | Kapsam | Araç / süre |
| :--- | :--- | :--- |
| Birim | Token eşitliği/hash/lerp, yardımcılar, metin/tarih biçimleme | `flutter test` |
| Widget davranışı | Tüm state’ler, klavye, odak, semantik, RTL, reduced motion, haptik, overlay geometrisi | `flutter test` |
| Golden görsel | Açık/koyu tema, textScale 1.0/1.3/2.0, yatay/dikey, focus/error/loading/disabled; kararlı font ve sabit surface | `flutter test --update-goldens`, ayrı CI job |
| Doküman/örnek | Her kod örneği derlenir + `flutter test`; docs build, link check, sitemap/llms/catalog tutarlılığı | `spec_builder check` + docs job |
| MCP sözleşmesi | Tool/resource şemaları, golden çıktılar, offline çalışma, p95 gecikme | Node test + CI |
| Skill | Frontmatter, linkler, kimlik doğrulama, kod bloklarının derlenmesi, rubrik testleri | `skill validate` |
| LLM eval | Retriever isabeti, üretilen kodun derlenmesi, tasarım kuralı ihlalleri | deterministik CI + opsiyonel gece model run |
| Performans | Sıcak/soğuk başlatma, tema değişimi, büyük liste/overlay senaryoları, frame süresi | benchmark + profil raporu |
| Entegrasyon | Showcase’in dar ekranda taşmadan tüm bölümlere kaydırılması, sheet/dialog açılışları | `seed_showcase_smoke_test.dart` |

### Kapsam hedefleri

- Tüm public widget’lar için en az bir davranış testi ve bir golden/görsel regresyon testi.
- Token/primitive katmanında satır kapsamı hedefi >= %90; paket genelinde >= %85.
- CI’da test süresi hedefi: hızlı birim/widget job’ı <= 3 dk; golden/performans ayrı job.
- Public API snapshot testi: export listesi ve önemli constructor imzaları kırıcı değişiklikte bilinçli güncelleme gerektirir.

## 12. CI, Sürekli Geliştirme ve Yayın Akışı

### Zorunlu CI kontrolleri

1. `dart format --output=none --set-exit-if-changed`
2. `dart analyze` + `dart analyze example`
3. `flutter test` (kapsam raporu)
4. Golden test job’ı (kararlı ortamda)
5. `spec_builder check` (spec şeması, doctest, generated drift, export eşleşmesi)
6. Design lint (ham renk/font/import yasağı, deprecated token)
7. Docs build + link check + Pagefind + Lighthouse/bundle bütçesi
8. MCP contract + latency testleri
9. Skill validation + snippet compilation
10. Haftalık upstream design system drift job’ı: pinli referans commit’i güncelleme önerisi/raporu

### Sürekli geliştirme döngüsü

- **Haftalık upstream senkronizasyonu:** `design-system-ref` commit’i güncellenir, token/component diff raporu üretilir; fark varsa ledger ve issue taslağı otomatik çıkar.
- **Aylık kalite incelemesi:** kapsam, flaky test, performans trendi, doküman eksikleri ve kullanılmayan/deferred kapsam gözden geçirilir.
- **Sürüm yönetimi:** `CHANGELOG.md`, semver, doküman sürümleme (`/versions/<v>`), deprecation politikası ve migration rehberi.
- **Karar kayıtları:** `docs/adr/` altında mimari kararlar (docs framework, MCP transport, spec şeması, golden stratejisi).
- **Tek komut geliştirme deneyimi:** `dart run tools/dev.dart check` format, analyze, test, spec check, design lint ve (varsa) docs/MCP kontrollerini sırayla çalıştırır.
- **Topluluk/geri bildirim:** issue template’leri (bug, parity gap, docs, MCP/skill), PR şablonunda test + docs + generated artefakt kontrol listesi.

## 13. Fazlar ve Teslimler

### Faz 0 — Stabilizasyon ve CI temeli (1-2 gün)

- Devam eden bileşen denetim düzeltmelerinin entegrasyonu ve tam test/analyze temizliği.
- Root `analysis_options.yaml`, `dart format`, CI iskeleti, `tools/dev.dart check`.
- `docs/adr/` ilk kararları.

**Kabul:** Tüm testler ve analyze yeşil; CI ilk kez zorunlu çalışıyor.

### Faz 1 — SSOT spec, LLM ve Skill (2-4 gün)

- `specs/schema` + 53 bileşenin ilk metadata’sı (mevcut ledger, widget ve testlerden üretilir).
- `tools/spec_builder` ile `catalog.json`, `llms.txt`, `catalog.md`, skill referansları ve ledger üretimi.
- `skills/seed-flutter/SKILL.md` + references; snippet doğrulama.
- `spec_builder check` CI’a bağlanır.

**Kabul:** Spec’ten üretilen `llms.txt`, skill ve ledger güncel; tüm örnek kodlar derleniyor; skill doğrulaması geçiyor.

### Faz 2 — Web dokümantasyon sitesi (3-5 gün)

- Astro/Starlight projesi, bileşen/token/pattern sayfalarının spec’ten üretimi.
- Pagefind arama, açık/koyu tema, kod kopyalama, `.md` ve `llms` endpointleri.
- Golden/örnek ekran görüntülerinin siteye bağlanması.
- Lighthouse ve bundle-size bütçeleri CI’a eklenir.

**Kabul:** Statik build başarılı; Lighthouse mobil >=95; tüm sayfalarda kırık link yok; llms endpointleri yayında.

### Faz 3 — MCP sunucusu (2-4 gün)

- `apps/mcp-server`: catalog indeksi, arama, component/token/pattern/example tool’ları, resources/prompts.
- Contract, snapshot ve gecikme testleri; yerel agent entegrasyon doğrulaması.
- Paketleme (`npx @seed-ui/mcp` veya binary) ve dokümantasyon.

**Kabul:** MCP istemcisiyle temel senaryolar çalışıyor; p95 hedefi karşılanıyor; offline testler yeşil.

### Faz 4 — Performans, golden matrisi ve LLM eval (3-5 gün)

- Golden test matrisi ve CI job’ı; benchmark senaryoları ve bütçe raporu.
- LLM retriever/code-validator eval harness’i; opsiyonel gece model raporu.
- Haftalık upstream drift job’ı ve issue/rapor otomasyonu.

**Kabul:** Golden ve performans bütçeleri CI’da; dokümanlanmış sürdürülebilir geliştirme döngüsü çalışıyor.

## 14. Öncelikli İlk 5 Adım

1. Devam eden bileşen düzeltmelerini kapatıp temiz bir commit ve tam test/analyze tabanı oluşturmak.
2. `specs/schema/component.schema.json` ve mevcut 53 bileşen için otomatik başlangıç metadata’sı üretmek.
3. `tools/spec_builder` ile `catalog.json`, `llms.txt` ve `PARITY_LEDGER.md` üretimini tek komuta bağlamak.
4. `skills/seed-flutter/SKILL.md` ve referans şablonlarını oluşturup doctest doğrulamasını eklemek.
5. Astro/Starlight doküman iskeletini açıp ilk 5 bileşen sayfasını spec’ten üretip Lighthouse bütçesini CI’a eklemek.
