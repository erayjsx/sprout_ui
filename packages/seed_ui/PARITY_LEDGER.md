# Sprout UI Parity Ledger

- **Tek durum kaynağı:** Bu dosya. Token eşleşmeleri, bileşen parity durumu ve kalan işler yalnızca burada tutulur.
- **Kaynak:** `upstream-design-system` (`packages/rootage` token tanımları ve `packages/css` recipe çıktıları; klon commit `dfbc15f`).
- **Hedef paket:** `packages/seed_ui` (`package:seed_ui/seed_ui.dart`).
- **Son güncelleme:** 2026-12-20
- **Genel durum:** Faz 0–3 ve Faz 4 kuyruğu tamamlandı. Ek bileşen turlarında 57 widget dosyasındaki tüm design system bileşen aileleri tamamlandı: `SeedDivider`, `SeedAvatar`, `SeedSwitch`, `SeedCheckbox`, `SeedProgressCircle`, `SeedRadio`, `SeedCallout`, `SeedSnackbar`, `SeedMenuSheet`, `SeedAppBar` ve kalan 39 bileşen ailesi (5.20–5.58).

## Durum Lejantı

| Durum | Anlamı |
| :--- | :--- |
| `Eşleşti` | Kaynak değer birebir Flutter token/API karşılığına aktarıldı ve testle doğrulandı. |
| `Eşleşti (deprecated)` | Kaynakta deprecated işaretli; geriye uyumluluk için değer birebir korundu. |
| `Eşleşti (uyarlama)` | Kaynak davranış Flutter kısıtlarına göre uyarlanarak sağlandı; fark bu satırda açıklandı. |
| `Kısmi` | Ana davranış eşleşti; belirtilen alt ayrıntı kaynaktan farklı veya ertelendi. |
| `Ertelendi` | Opsiyonel Faz 4 veya gelişmiş ek kapsamda; bu teslimatta uygulanmadı. |
| `TBD` | Kaynakta bulunamayan veya kararı verilmemiş değer. Bu teslimatta açık TBD yoktur. |

## Sabit Mimari Sözleşmeler

| Sözleşme | Uygulama | Durum |
| :--- | :--- | :--- |
| Paket yolu | `packages/seed_ui` | `Eşleşti` |
| Public export | `lib/seed_ui.dart` tüm token ve widget API'sini export eder | `Eşleşti` |
| Tema uzantıları | `SeedColors`, `SeedPalette`, `SeedRadii`, `SeedTypography` (`ThemeExtension`) | `Eşleşti` |
| Hareket sabitleri | `SeedMotion.pressScale`, `pressDown`, `pressRelease`, `pressCurve`, `releaseCurve` | `Eşleşti` |
| Etkileşim yüzeyi | `SeedPressSurface`; `NoSplash.splashFactory`, dinamik basma ölçeklenmesi ve eğri fiziği | `Eşleşti` |
| Çekirdek bileşenler | `SeedButton`, `SeedCard`, `showSeedBottomSheet` | `Eşleşti` |
| Tema kurulumu | `SeedTheme.light()`, `SeedTheme.dark()`, `SeedTheme.fromBrightness()`; `ThemeData.splashFactory = NoSplash.splashFactory` | `Eşleşti` |
| Yorum yasağı | `lib`, `test` ve `example/lib` altındaki tüm Dart dosyalarında `//`, `/* */`, `///` yok | `Eşleşti` |
| Değer uydurma yasağı | Tüm token değerleri kaynaktan alındı; şablon dışı ek değerler kaynak referansıyla belgelendi | `Eşleşti` |

## 1. Renk Tokenları

Kaynak CSS hex biçimi `#RRGGBBAA` (alfa sonda), Flutter `Color` biçimi `0xAARRGGBB` (alfa başta) kullanır. Aşağıdaki tablolarda Flutter ARGB hex değerleri `#AARRGGBB` olarak gösterilir.

### 1.1 Semantic Colors (`fg`, `bg`, `stroke`, `manner-temp`, `banner`)

Toplam **113** semantic renk tokenı `SeedColors.light` ve `SeedColors.dark` içinde birebir eşleşti. Plan sözleşmesi gereği `$color.bg.layer-default` alanı `SeedColors.bgLayer` adını taşır; ayrıca `bgLayerDefault` getter alias'ı vardır.

| Kategori | Kaynak Token (`design-system`) | Flutter Karşılığı (`seed_ui`) | Light (`#AARRGGBB`) | Dark (`#AARRGGBB`) | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Color / fg | `$color.fg.brand` | `SeedColors.fgBrand` | `#FFFF6600` | `#FFFF6600` | `Eşleşti` |
| Color / fg | `$color.fg.brand-contrast` | `SeedColors.fgBrandContrast` | `#FFE14D00` | `#FFFF6600` | `Eşleşti` |
| Color / fg | `$color.fg.critical` | `SeedColors.fgCritical` | `#FFFA342C` | `#FFFF6E60` | `Eşleşti` |
| Color / fg | `$color.fg.critical-contrast` | `SeedColors.fgCriticalContrast` | `#FF921708` | `#FFF8C5C3` | `Eşleşti` |
| Color / fg | `$color.fg.disabled` | `SeedColors.fgDisabled` | `#FFD1D3D8` | `#FF5B606A` | `Eşleşti` |
| Color / fg | `$color.fg.informative` | `SeedColors.fgInformative` | `#FF217CF9` | `#FF41A2F9` | `Eşleşti` |
| Color / fg | `$color.fg.informative-contrast` | `SeedColors.fgInformativeContrast` | `#FF0B4596` | `#FFB9D7FB` | `Eşleşti` |
| Color / fg | `$color.fg.neutral` | `SeedColors.fgNeutral` | `#FF1A1C20` | `#FFF3F4F5` | `Eşleşti` |
| Color / fg | `$color.fg.neutral-inverted` | `SeedColors.fgNeutralInverted` | `#FFFFFFFF` | `#FF16171B` | `Eşleşti (deprecated)` |
| Color / fg | `$color.fg.neutral-muted` | `SeedColors.fgNeutralMuted` | `#FF555D6D` | `#FFDCDEE3` | `Eşleşti` |
| Color / fg | `$color.fg.neutral-subtle` | `SeedColors.fgNeutralSubtle` | `#FF868B94` | `#FFB0B3BA` | `Eşleşti` |
| Color / fg | `$color.fg.on-brand-solid` | `SeedColors.fgOnBrandSolid` | `#FFFFFFFF` | `#FFFFFFFF` | `Eşleşti` |
| Color / fg | `$color.fg.on-critical-solid` | `SeedColors.fgOnCriticalSolid` | `#FFFFFFFF` | `#FFFFFFFF` | `Eşleşti` |
| Color / fg | `$color.fg.on-informative-solid` | `SeedColors.fgOnInformativeSolid` | `#FFFFFFFF` | `#FFFFFFFF` | `Eşleşti` |
| Color / fg | `$color.fg.on-neutral-solid` | `SeedColors.fgOnNeutralSolid` | `#FFFFFFFF` | `#FF16171B` | `Eşleşti` |
| Color / fg | `$color.fg.on-positive-solid` | `SeedColors.fgOnPositiveSolid` | `#FFFFFFFF` | `#FFFFFFFF` | `Eşleşti` |
| Color / fg | `$color.fg.on-warning-solid` | `SeedColors.fgOnWarningSolid` | `#D0000000` | `#D0000000` | `Eşleşti` |
| Color / fg | `$color.fg.placeholder` | `SeedColors.fgPlaceholder` | `#FFB0B3BA` | `#FF868B94` | `Eşleşti` |
| Color / fg | `$color.fg.positive` | `SeedColors.fgPositive` | `#FF079171` | `#FF22B27F` | `Eşleşti` |
| Color / fg | `$color.fg.positive-contrast` | `SeedColors.fgPositiveContrast` | `#FF075445` | `#FF93E5C0` | `Eşleşti` |
| Color / fg | `$color.fg.warning` | `SeedColors.fgWarning` | `#FF9B7821` | `#FFCA901C` | `Eşleşti` |
| Color / fg | `$color.fg.warning-contrast` | `SeedColors.fgWarningContrast` | `#FF4F3E1F` | `#FFE5D49B` | `Eşleşti` |
| Color / bg | `$color.bg.brand-solid` | `SeedColors.bgBrandSolid` | `#FFFF6600` | `#FFFF6600` | `Eşleşti` |
| Color / bg | `$color.bg.brand-solid-pressed` | `SeedColors.bgBrandSolidPressed` | `#FFE14D00` | `#FFFF9E65` | `Eşleşti` |
| Color / bg | `$color.bg.brand-weak` | `SeedColors.bgBrandWeak` | `#FFFFF2EC` | `#FF31241F` | `Eşleşti` |
| Color / bg | `$color.bg.brand-weak-pressed` | `SeedColors.bgBrandWeakPressed` | `#FFFFE8DB` | `#FF4B291C` | `Eşleşti` |
| Color / bg | `$color.bg.critical-solid` | `SeedColors.bgCriticalSolid` | `#FFFA342C` | `#FFF73526` | `Eşleşti` |
| Color / bg | `$color.bg.critical-solid-pressed` | `SeedColors.bgCriticalSolidPressed` | `#FFCA1D13` | `#FFFF6E60` | `Eşleşti` |
| Color / bg | `$color.bg.critical-weak` | `SeedColors.bgCriticalWeak` | `#FFFDF0F0` | `#FF322323` | `Eşleşti` |
| Color / bg | `$color.bg.critical-weak-pressed` | `SeedColors.bgCriticalWeakPressed` | `#FFFDE7E7` | `#FF4F2624` | `Eşleşti` |
| Color / bg | `$color.bg.disabled` | `SeedColors.bgDisabled` | `#FFF3F4F5` | `#FF2B2E35` | `Eşleşti` |
| Color / bg | `$color.bg.informative-solid` | `SeedColors.bgInformativeSolid` | `#FF217CF9` | `#FF1E82EB` | `Eşleşti` |
| Color / bg | `$color.bg.informative-solid-pressed` | `SeedColors.bgInformativeSolidPressed` | `#FF135FCD` | `#FF41A2F9` | `Eşleşti` |
| Color / bg | `$color.bg.informative-weak` | `SeedColors.bgInformativeWeak` | `#FFEFF6FF` | `#FF202742` | `Eşleşti` |
| Color / bg | `$color.bg.informative-weak-pressed` | `SeedColors.bgInformativeWeakPressed` | `#FFE2EDFC` | `#FF1E3352` | `Eşleşti` |
| Color / bg | `$color.bg.layer-basement` | `SeedColors.bgLayerBasement` | `#FFF3F4F5` | `#FF000000` | `Eşleşti` |
| Color / bg | `$color.bg.layer-default` | `SeedColors.bgLayer` (alias: `SeedColors.bgLayerDefault`) | `#FFFFFFFF` | `#FF16171B` | `Eşleşti` |
| Color / bg | `$color.bg.layer-default-pressed` | `SeedColors.bgLayerDefaultPressed` | `#FFF7F8F9` | `#FF2B2E35` | `Eşleşti` |
| Color / bg | `$color.bg.layer-floating` | `SeedColors.bgLayerFloating` | `#FFFFFFFF` | `#FF1D2025` | `Eşleşti` |
| Color / bg | `$color.bg.layer-floating-pressed` | `SeedColors.bgLayerFloatingPressed` | `#FFF7F8F9` | `#FF2B2E35` | `Eşleşti` |
| Color / bg | `$color.bg.magic-weak` | `SeedColors.bgMagicWeak` | `#FFF9F2EE` | `#FF201F1F` | `Eşleşti` |
| Color / bg | `$color.bg.neutral-inverted` | `SeedColors.bgNeutralInverted` | `#FF2A3038` | `#FFF3F4F5` | `Eşleşti (deprecated)` |
| Color / bg | `$color.bg.neutral-inverted-pressed` | `SeedColors.bgNeutralInvertedPressed` | `#FF555D6D` | `#FFDCDEE3` | `Eşleşti (deprecated)` |
| Color / bg | `$color.bg.neutral-muted` | `SeedColors.bgNeutralMuted` | `#FFF7F8F9` | `#FF1D2025` | `Eşleşti` |
| Color / bg | `$color.bg.neutral-solid` | `SeedColors.bgNeutralSolid` | `#FF2A3038` | `#FFF3F4F5` | `Eşleşti` |
| Color / bg | `$color.bg.neutral-solid-pressed` | `SeedColors.bgNeutralSolidPressed` | `#FF555D6D` | `#FFDCDEE3` | `Eşleşti` |
| Color / bg | `$color.bg.neutral-solid-muted` | `SeedColors.bgNeutralSolidMuted` | `#FF555D6D` | `#FF393D46` | `Eşleşti (deprecated)` |
| Color / bg | `$color.bg.neutral-solid-muted-pressed` | `SeedColors.bgNeutralSolidMutedPressed` | `#FF2A3038` | `#FF5B606A` | `Eşleşti (deprecated)` |
| Color / bg | `$color.bg.neutral-subtle` | `SeedColors.bgNeutralSubtle` | `#FFFFFFFF` | `#FF16171B` | `Eşleşti` |
| Color / bg | `$color.bg.neutral-weak` | `SeedColors.bgNeutralWeak` | `#FFF3F4F5` | `#FF2B2E35` | `Eşleşti` |
| Color / bg | `$color.bg.neutral-weak-alpha` | `SeedColors.bgNeutralWeakAlpha` | `#0D14273B` | `#25C8DDFF` | `Eşleşti` |
| Color / bg | `$color.bg.neutral-weak-alpha-pressed` | `SeedColors.bgNeutralWeakAlphaPressed` | `#11000F2D` | `#35CFDDFF` | `Eşleşti` |
| Color / bg | `$color.bg.neutral-weak-pressed` | `SeedColors.bgNeutralWeakPressed` | `#FFEEEFF1` | `#FF393D46` | `Eşleşti` |
| Color / bg | `$color.bg.overlay` | `SeedColors.bgOverlay` | `#74000000` | `#74000000` | `Eşleşti` |
| Color / bg | `$color.bg.overlay-muted` | `SeedColors.bgOverlayMuted` | `#2C000000` | `#2C000000` | `Eşleşti` |
| Color / bg | `$color.bg.positive-solid` | `SeedColors.bgPositiveSolid` | `#FF079171` | `#FF117956` | `Eşleşti` |
| Color / bg | `$color.bg.positive-solid-pressed` | `SeedColors.bgPositiveSolidPressed` | `#FF00745F` | `#FF1B946D` | `Eşleşti` |
| Color / bg | `$color.bg.positive-weak` | `SeedColors.bgPositiveWeak` | `#FFEDFAF6` | `#FF202926` | `Eşleşti` |
| Color / bg | `$color.bg.positive-weak-pressed` | `SeedColors.bgPositiveWeakPressed` | `#FFD9F6E9` | `#FF20362E` | `Eşleşti` |
| Color / bg | `$color.bg.transparent` | `SeedColors.bgTransparent` | `#00000000` | `#00FFFFFF` | `Eşleşti` |
| Color / bg | `$color.bg.transparent-pressed` | `SeedColors.bgTransparentPressed` | `#07000000` | `#0DFFFFFF` | `Eşleşti` |
| Color / bg | `$color.bg.transparent-selected` | `SeedColors.bgTransparentSelected` | `#0C000000` | `#17FFFFFF` | `Eşleşti` |
| Color / bg | `$color.bg.transparent-selected-pressed` | `SeedColors.bgTransparentSelectedPressed` | `#10000000` | `#20FFFFFF` | `Eşleşti` |
| Color / bg | `$color.bg.warning-solid` | `SeedColors.bgWarningSolid` | `#FFFBDC65` | `#FFDAB156` | `Eşleşti` |
| Color / bg | `$color.bg.warning-solid-pressed` | `SeedColors.bgWarningSolidPressed` | `#FFE9C647` | `#FFE5D49B` | `Eşleşti` |
| Color / bg | `$color.bg.warning-weak` | `SeedColors.bgWarningWeak` | `#FFFFF7DE` | `#FF302819` | `Eşleşti` |
| Color / bg | `$color.bg.warning-weak-pressed` | `SeedColors.bgWarningWeakPressed` | `#FFFDEFB9` | `#FF413218` | `Eşleşti` |
| Color / stroke | `$color.stroke.brand-solid` | `SeedColors.strokeBrandSolid` | `#FFE14D00` | `#FFFF6600` | `Eşleşti` |
| Color / stroke | `$color.stroke.brand-weak` | `SeedColors.strokeBrandWeak` | `#FFFFD5C0` | `#FF6B311C` | `Eşleşti` |
| Color / stroke | `$color.stroke.critical-solid` | `SeedColors.strokeCriticalSolid` | `#FFFA342C` | `#FFFF6E60` | `Eşleşti` |
| Color / stroke | `$color.stroke.critical-weak` | `SeedColors.strokeCriticalWeak` | `#FFFED4D2` | `#FF742826` | `Eşleşti` |
| Color / stroke | `$color.stroke.focus-ring` | `SeedColors.strokeFocusRing` | `#FF5E98FE` | `#FF1E82EB` | `Eşleşti` |
| Color / stroke | `$color.stroke.informative-solid` | `SeedColors.strokeInformativeSolid` | `#FF217CF9` | `#FF41A2F9` | `Eşleşti` |
| Color / stroke | `$color.stroke.informative-weak` | `SeedColors.strokeInformativeWeak` | `#FFCBDFFA` | `#FF1A4275` | `Eşleşti` |
| Color / stroke | `$color.stroke.neutral-contrast` | `SeedColors.strokeNeutralContrast` | `#FF1A1C20` | `#FFF3F4F5` | `Eşleşti` |
| Color / stroke | `$color.stroke.neutral-muted` | `SeedColors.strokeNeutralMuted` | `#10000000` | `#17FFFFFF` | `Eşleşti` |
| Color / stroke | `$color.stroke.neutral-solid` | `SeedColors.strokeNeutralSolid` | `#FF555D6D` | `#FFDCDEE3` | `Eşleşti` |
| Color / stroke | `$color.stroke.neutral-subtle` | `SeedColors.strokeNeutralSubtle` | `#0C000000` | `#0DFFFFFF` | `Eşleşti` |
| Color / stroke | `$color.stroke.neutral-weak` | `SeedColors.strokeNeutralWeak` | `#23000F33` | `#46D0DEFF` | `Eşleşti` |
| Color / stroke | `$color.stroke.positive-solid` | `SeedColors.strokePositiveSolid` | `#FF079171` | `#FF22B27F` | `Eşleşti` |
| Color / stroke | `$color.stroke.positive-weak` | `SeedColors.strokePositiveWeak` | `#FFB9E9D2` | `#FF20493B` | `Eşleşti` |
| Color / stroke | `$color.stroke.warning-solid` | `SeedColors.strokeWarningSolid` | `#FF9B7821` | `#FFCA901C` | `Eşleşti` |
| Color / stroke | `$color.stroke.warning-weak` | `SeedColors.strokeWarningWeak` | `#FFFBDC65` | `#FF543E15` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l1.bg` | `SeedColors.mannerTempL1Bg` | `#FFF1F2F3` | `#FF292929` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l1.text` | `SeedColors.mannerTempL1Text` | `#FF757B85` | `#FFB8B8B9` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l10.bg` | `SeedColors.mannerTempL10Bg` | `#FFFFEBEE` | `#FF34040A` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l10.text` | `SeedColors.mannerTempL10Text` | `#FFCB0123` | `#FFFB6F82` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l2.bg` | `SeedColors.mannerTempL2Bg` | `#FFF8F4EC` | `#FF332605` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l2.text` | `SeedColors.mannerTempL2Text` | `#FFAB863F` | `#FFF5DB97` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l3.bg` | `SeedColors.mannerTempL3Bg` | `#FFFFF5E5` | `#FF372B01` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l3.text` | `SeedColors.mannerTempL3Text` | `#FFE08A00` | `#FFFDDA65` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l4.bg` | `SeedColors.mannerTempL4Bg` | `#FFFFF3E5` | `#FF372301` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l4.text` | `SeedColors.mannerTempL4Text` | `#FFF57E00` | `#FFFBBE55` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l5.bg` | `SeedColors.mannerTempL5Bg` | `#FFFFF1E5` | `#FF371F01` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l5.text` | `SeedColors.mannerTempL5Text` | `#FFFF7300` | `#FFFAAC4B` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l6.bg` | `SeedColors.mannerTempL6Bg` | `#FFFFF0E5` | `#FF351B03` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l6.text` | `SeedColors.mannerTempL6Text` | `#FFFF6600` | `#FFFC9855` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l7.bg` | `SeedColors.mannerTempL7Bg` | `#FFFFEFE5` | `#FF371701` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l7.text` | `SeedColors.mannerTempL7Text` | `#FFFF5100` | `#FFF97A25` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l8.bg` | `SeedColors.mannerTempL8Bg` | `#FFFFEEE5` | `#FF380F00` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l8.text` | `SeedColors.mannerTempL8Text` | `#FFFF3300` | `#FFFE6A34` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l9.bg` | `SeedColors.mannerTempL9Bg` | `#FFFDEDED` | `#FF380500` | `Eşleşti` |
| Color / manner-temp | `$color.manner-temp.l9.text` | `SeedColors.mannerTempL9Text` | `#FFE82C45` | `#FFFE6A5D` | `Eşleşti` |
| Color / banner | `$color.banner.blue` | `SeedColors.bannerBlue` | `#FFE1F7FF` | `#FF0D2A3A` | `Eşleşti` |
| Color / banner | `$color.banner.cool-gray` | `SeedColors.bannerCoolGray` | `#FFEBF1F5` | `#FF242C33` | `Eşleşti` |
| Color / banner | `$color.banner.green` | `SeedColors.bannerGreen` | `#FFF0FBE5` | `#FF1E361C` | `Eşleşti` |
| Color / banner | `$color.banner.orange` | `SeedColors.bannerOrange` | `#FFFFF2E1` | `#FF42230A` | `Eşleşti` |
| Color / banner | `$color.banner.pink` | `SeedColors.bannerPink` | `#FFFFEBF1` | `#FF3B172C` | `Eşleşti` |
| Color / banner | `$color.banner.purple` | `SeedColors.bannerPurple` | `#FFF5ECFF` | `#FF2E1E45` | `Eşleşti` |
| Color / banner | `$color.banner.red` | `SeedColors.bannerRed` | `#FFFFECEE` | `#FF3A0F15` | `Eşleşti` |
| Color / banner | `$color.banner.teal` | `SeedColors.bannerTeal` | `#FFE6FAF6` | `#FF143633` | `Eşleşti` |
| Color / banner | `$color.banner.warm-gray` | `SeedColors.bannerWarmGray` | `#FFF2F0EE` | `#FF2F2B27` | `Eşleşti` |
| Color / banner | `$color.banner.yellow` | `SeedColors.bannerYellow` | `#FFFFFAE1` | `#FF3E2B00` | `Eşleşti` |

### 1.2 Palette Colors (`SeedPalette`)

Toplam **104** palette tokenı `SeedPalette.light` ve `SeedPalette.dark` içinde birebir eşleşti.

| Kategori | Kaynak Token (`design-system`) | Flutter Karşılığı (`seed_ui`) | Light (`#AARRGGBB`) | Dark (`#AARRGGBB`) | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Color / palette | `$color.palette.gray-00` | `SeedPalette.gray00` | `#FFFFFFFF` | `#FF000000` | `Eşleşti` |
| Color / palette | `$color.palette.gray-100` | `SeedPalette.gray100` | `#FFF7F8F9` | `#FF16171B` | `Eşleşti` |
| Color / palette | `$color.palette.gray-200` | `SeedPalette.gray200` | `#FFF3F4F5` | `#FF1D2025` | `Eşleşti` |
| Color / palette | `$color.palette.gray-300` | `SeedPalette.gray300` | `#FFEEEFF1` | `#FF2B2E35` | `Eşleşti` |
| Color / palette | `$color.palette.gray-400` | `SeedPalette.gray400` | `#FFDCDEE3` | `#FF393D46` | `Eşleşti` |
| Color / palette | `$color.palette.gray-500` | `SeedPalette.gray500` | `#FFD1D3D8` | `#FF5B606A` | `Eşleşti` |
| Color / palette | `$color.palette.gray-600` | `SeedPalette.gray600` | `#FFB0B3BA` | `#FF868B94` | `Eşleşti` |
| Color / palette | `$color.palette.gray-700` | `SeedPalette.gray700` | `#FF868B94` | `#FFB0B3BA` | `Eşleşti` |
| Color / palette | `$color.palette.gray-800` | `SeedPalette.gray800` | `#FF555D6D` | `#FFDCDEE3` | `Eşleşti` |
| Color / palette | `$color.palette.gray-900` | `SeedPalette.gray900` | `#FF2A3038` | `#FFE9EAEC` | `Eşleşti` |
| Color / palette | `$color.palette.gray-1000` | `SeedPalette.gray1000` | `#FF1A1C20` | `#FFF3F4F5` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-100` | `SeedPalette.grayAlpha100` | `#08002040` | `#1BD0D9FF` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-200` | `SeedPalette.grayAlpha200` | `#0D14273B` | `#25C8DDFF` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-300` | `SeedPalette.grayAlpha300` | `#11000F2D` | `#35CFDDFF` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-400` | `SeedPalette.grayAlpha400` | `#23000F33` | `#46D0DEFF` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-500` | `SeedPalette.grayAlpha500` | `#2F05102B` | `#6ADBE7FF` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-600` | `SeedPalette.grayAlpha600` | `#4F000A20` | `#94E7EFFF` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-700` | `SeedPalette.grayAlpha700` | `#79000B1E` | `#BAF1F5FF` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-800` | `SeedPalette.grayAlpha800` | `#AB010D25` | `#E3F7F9FF` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-900` | `SeedPalette.grayAlpha900` | `#D5000711` | `#ECFCFDFF` | `Eşleşti` |
| Color / palette | `$color.palette.gray-alpha-1000` | `SeedPalette.grayAlpha1000` | `#E5000207` | `#F5FDFEFF` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-100` | `SeedPalette.carrot100` | `#FFFFF2EC` | `#FF31241F` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-200` | `SeedPalette.carrot200` | `#FFFFE8DB` | `#FF4B291C` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-300` | `SeedPalette.carrot300` | `#FFFFD5C0` | `#FF6B311C` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-400` | `SeedPalette.carrot400` | `#FFFFB999` | `#FF923600` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-500` | `SeedPalette.carrot500` | `#FFFF9364` | `#FFBD4201` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-600` | `SeedPalette.carrot600` | `#FFFF6600` | `#FFE65200` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-700` | `SeedPalette.carrot700` | `#FFE14D00` | `#FFFF6600` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-800` | `SeedPalette.carrot800` | `#FFB93901` | `#FFFF9E65` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-900` | `SeedPalette.carrot900` | `#FF862B00` | `#FFEECEBC` | `Eşleşti` |
| Color / palette | `$color.palette.carrot-1000` | `SeedPalette.carrot1000` | `#FF471601` | `#FFF4EEEA` | `Eşleşti` |
| Color / palette | `$color.palette.blue-100` | `SeedPalette.blue100` | `#FFEFF6FF` | `#FF202742` | `Eşleşti` |
| Color / palette | `$color.palette.blue-200` | `SeedPalette.blue200` | `#FFE2EDFC` | `#FF1E3352` | `Eşleşti` |
| Color / palette | `$color.palette.blue-300` | `SeedPalette.blue300` | `#FFCBDFFA` | `#FF1A4275` | `Eşleşti` |
| Color / palette | `$color.palette.blue-400` | `SeedPalette.blue400` | `#FFAACEFD` | `#FF0F559E` | `Eşleşti` |
| Color / palette | `$color.palette.blue-500` | `SeedPalette.blue500` | `#FF85B8FD` | `#FF1964D8` | `Eşleşti` |
| Color / palette | `$color.palette.blue-600` | `SeedPalette.blue600` | `#FF5E98FE` | `#FF1E82EB` | `Eşleşti` |
| Color / palette | `$color.palette.blue-700` | `SeedPalette.blue700` | `#FF217CF9` | `#FF41A2F9` | `Eşleşti` |
| Color / palette | `$color.palette.blue-800` | `SeedPalette.blue800` | `#FF135FCD` | `#FF83BCF9` | `Eşleşti` |
| Color / palette | `$color.palette.blue-900` | `SeedPalette.blue900` | `#FF0B4596` | `#FFB9D7FB` | `Eşleşti` |
| Color / palette | `$color.palette.blue-1000` | `SeedPalette.blue1000` | `#FF032451` | `#FFE5F0FE` | `Eşleşti` |
| Color / palette | `$color.palette.red-100` | `SeedPalette.red100` | `#FFFDF0F0` | `#FF322323` | `Eşleşti` |
| Color / palette | `$color.palette.red-200` | `SeedPalette.red200` | `#FFFDE7E7` | `#FF4F2624` | `Eşleşti` |
| Color / palette | `$color.palette.red-300` | `SeedPalette.red300` | `#FFFED4D2` | `#FF742826` | `Eşleşti` |
| Color / palette | `$color.palette.red-400` | `SeedPalette.red400` | `#FFFEB7B3` | `#FFA12621` | `Eşleşti` |
| Color / palette | `$color.palette.red-500` | `SeedPalette.red500` | `#FFFE928D` | `#FFCA2319` | `Eşleşti` |
| Color / palette | `$color.palette.red-600` | `SeedPalette.red600` | `#FFFC6A66` | `#FFF73526` | `Eşleşti` |
| Color / palette | `$color.palette.red-700` | `SeedPalette.red700` | `#FFFA342C` | `#FFFF6E60` | `Eşleşti` |
| Color / palette | `$color.palette.red-800` | `SeedPalette.red800` | `#FFCA1D13` | `#FFFFA299` | `Eşleşti` |
| Color / palette | `$color.palette.red-900` | `SeedPalette.red900` | `#FF921708` | `#FFF8C5C3` | `Eşleşti` |
| Color / palette | `$color.palette.red-1000` | `SeedPalette.red1000` | `#FF4A1209` | `#FFFDF2F2` | `Eşleşti` |
| Color / palette | `$color.palette.green-100` | `SeedPalette.green100` | `#FFEDFAF6` | `#FF202926` | `Eşleşti` |
| Color / palette | `$color.palette.green-200` | `SeedPalette.green200` | `#FFD9F6E9` | `#FF20362E` | `Eşleşti` |
| Color / palette | `$color.palette.green-300` | `SeedPalette.green300` | `#FFB9E9D2` | `#FF20493B` | `Eşleşti` |
| Color / palette | `$color.palette.green-400` | `SeedPalette.green400` | `#FF7DDCB3` | `#FF19604C` | `Eşleşti` |
| Color / palette | `$color.palette.green-500` | `SeedPalette.green500` | `#FF42C593` | `#FF117956` | `Eşleşti` |
| Color / palette | `$color.palette.green-600` | `SeedPalette.green600` | `#FF10AB7D` | `#FF1B946D` | `Eşleşti` |
| Color / palette | `$color.palette.green-700` | `SeedPalette.green700` | `#FF079171` | `#FF22B27F` | `Eşleşti` |
| Color / palette | `$color.palette.green-800` | `SeedPalette.green800` | `#FF00745F` | `#FF35CE9A` | `Eşleşti` |
| Color / palette | `$color.palette.green-900` | `SeedPalette.green900` | `#FF075445` | `#FF93E5C0` | `Eşleşti` |
| Color / palette | `$color.palette.green-1000` | `SeedPalette.green1000` | `#FF0A2B24` | `#FFD4F6EF` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-100` | `SeedPalette.yellow100` | `#FFFFF7DE` | `#FF302819` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-200` | `SeedPalette.yellow200` | `#FFFDEFB9` | `#FF413218` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-300` | `SeedPalette.yellow300` | `#FFFBDC65` | `#FF543E15` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-400` | `SeedPalette.yellow400` | `#FFE9C647` | `#FF714E15` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-500` | `SeedPalette.yellow500` | `#FFD4AB28` | `#FF91601B` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-600` | `SeedPalette.yellow600` | `#FFC49725` | `#FFB6720D` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-700` | `SeedPalette.yellow700` | `#FF9B7821` | `#FFCA901C` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-800` | `SeedPalette.yellow800` | `#FF755B22` | `#FFDAB156` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-900` | `SeedPalette.yellow900` | `#FF4F3E1F` | `#FFE5D49B` | `Eşleşti` |
| Color / palette | `$color.palette.yellow-1000` | `SeedPalette.yellow1000` | `#FF2C2512` | `#FFF7F0CD` | `Eşleşti` |
| Color / palette | `$color.palette.purple-100` | `SeedPalette.purple100` | `#FFF5F3FE` | `#FF28213B` | `Eşleşti` |
| Color / palette | `$color.palette.purple-200` | `SeedPalette.purple200` | `#FFEFEAFE` | `#FF3B2873` | `Eşleşti` |
| Color / palette | `$color.palette.purple-300` | `SeedPalette.purple300` | `#FFE1D8FF` | `#FF443081` | `Eşleşti` |
| Color / palette | `$color.palette.purple-400` | `SeedPalette.purple400` | `#FFD0C0FF` | `#FF5A3BB1` | `Eşleşti` |
| Color / palette | `$color.palette.purple-500` | `SeedPalette.purple500` | `#FFB8A1FF` | `#FF764FD9` | `Eşleşti` |
| Color / palette | `$color.palette.purple-600` | `SeedPalette.purple600` | `#FF9F84FB` | `#FF8E6BEE` | `Eşleşti` |
| Color / palette | `$color.palette.purple-700` | `SeedPalette.purple700` | `#FF8969EA` | `#FFA78DF0` | `Eşleşti` |
| Color / palette | `$color.palette.purple-800` | `SeedPalette.purple800` | `#FF6D50CB` | `#FFBEADF2` | `Eşleşti` |
| Color / palette | `$color.palette.purple-900` | `SeedPalette.purple900` | `#FF50379B` | `#FFD9CEFA` | `Eşleşti` |
| Color / palette | `$color.palette.purple-1000` | `SeedPalette.purple1000` | `#FF29175D` | `#FFF0EDFC` | `Eşleşti` |
| Color / palette | `$color.palette.static-black` | `SeedPalette.staticBlack` | `#FF000000` | `#FF000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-100` | `SeedPalette.staticBlackAlpha100` | `#07000000` | `#07000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-200` | `SeedPalette.staticBlackAlpha200` | `#0C000000` | `#0C000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-300` | `SeedPalette.staticBlackAlpha300` | `#10000000` | `#10000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-400` | `SeedPalette.staticBlackAlpha400` | `#21000000` | `#21000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-500` | `SeedPalette.staticBlackAlpha500` | `#2C000000` | `#2C000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-600` | `SeedPalette.staticBlackAlpha600` | `#4C000000` | `#4C000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-700` | `SeedPalette.staticBlackAlpha700` | `#74000000` | `#74000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-800` | `SeedPalette.staticBlackAlpha800` | `#A2000000` | `#A2000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-900` | `SeedPalette.staticBlackAlpha900` | `#D0000000` | `#D0000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-black-alpha-1000` | `SeedPalette.staticBlackAlpha1000` | `#E3000000` | `#E3000000` | `Eşleşti` |
| Color / palette | `$color.palette.static-white` | `SeedPalette.staticWhite` | `#FFFFFFFF` | `#FFFFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-50` | `SeedPalette.staticWhiteAlpha50` | `#0DFFFFFF` | `#0DFFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-100` | `SeedPalette.staticWhiteAlpha100` | `#17FFFFFF` | `#17FFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-200` | `SeedPalette.staticWhiteAlpha200` | `#20FFFFFF` | `#20FFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-300` | `SeedPalette.staticWhiteAlpha300` | `#2EFFFFFF` | `#2EFFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-400` | `SeedPalette.staticWhiteAlpha400` | `#3DFFFFFF` | `#3DFFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-500` | `SeedPalette.staticWhiteAlpha500` | `#60FFFFFF` | `#60FFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-600` | `SeedPalette.staticWhiteAlpha600` | `#8BFFFFFF` | `#8BFFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-700` | `SeedPalette.staticWhiteAlpha700` | `#B3FFFFFF` | `#B3FFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-800` | `SeedPalette.staticWhiteAlpha800` | `#DEFFFFFF` | `#DEFFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-900` | `SeedPalette.staticWhiteAlpha900` | `#EAFFFFFF` | `#EAFFFFFF` | `Eşleşti` |
| Color / palette | `$color.palette.static-white-alpha-1000` | `SeedPalette.staticWhiteAlpha1000` | `#F4FFFFFF` | `#F4FFFFFF` | `Eşleşti` |

### 1.3 Renk Notları

- `SeedColors`, `copyWith` ve `lerp` destekler; `lerp` hem semantic alanları hem `palette` alanını interpolate eder. Aynı davranış `SeedPalette` için de geçerlidir. Tüm tema uzantıları (`SeedColors`, `SeedPalette`, `SeedRadii`, `SeedTypography`) değer eşitliği (`==`) ve `hashCode` uygular.
- `SeedColors.of(context)`, `SeedPalette.of(context)` ve `context.seedColors` / `context.seedPalette` erişimleri tema uzantısını okur, yoksa parlaklığa göre `light`/`dark` döner.
- Deprecated kaynak tokenları (`fg.neutral-inverted`, `bg.neutral-inverted`, `bg.neutral-inverted-pressed`, `bg.neutral-solid-muted`, `bg.neutral-solid-muted-pressed`) kaldırılmadı; kaynak değerleriyle korunur ve `Eşleşti (deprecated)` olarak işaretlendi.
- `manner-temp` ve `banner` semantic tokenları da kaynak değerleriyle `SeedColors` içine dahil edildi.
- `SeedTheme`, Material `ColorScheme` alanlarını design system tokenlarından türetir (`primary = bg.brand-solid`, `surface = bg.layer-default`, `outline = stroke.neutral-weak`, `scrim = bg.overlay` vb.); bu bir yaklaşık Material eşlemesidir, design system tokenları tek doğruluk kaynağıdır.

## 2. Radius Tokenları

| Kategori | Kaynak Token (`design-system`) | Flutter Karşılığı (`seed_ui`) | Değer | Durum |
| :--- | :--- | :--- | :--- | :--- |
| Radius | `$radius.r0_5` | `SeedRadii.r05` | 2 px | `Eşleşti` |
| Radius | `$radius.r1` | `SeedRadii.r1` | 4 px | `Eşleşti` |
| Radius | `$radius.r1_5` | `SeedRadii.r15` | 6 px | `Eşleşti` |
| Radius | `$radius.r2` | `SeedRadii.r2` | 8 px | `Eşleşti` |
| Radius | `$radius.r2_5` | `SeedRadii.r25` | 10 px | `Eşleşti` |
| Radius | `$radius.r3` | `SeedRadii.r3` | 12 px | `Eşleşti` |
| Radius | `$radius.r3_5` | `SeedRadii.r35` | 14 px | `Eşleşti` |
| Radius | `$radius.r4` | `SeedRadii.r4` | 16 px | `Eşleşti` |
| Radius | `$radius.r5` | `SeedRadii.r5` | 20 px | `Eşleşti` |
| Radius | `$radius.r6` | `SeedRadii.r6` | 24 px | `Eşleşti` |
| Radius | `$radius.full` | `SeedRadii.full` | 9999 px | `Eşleşti` |
| Radius (plan alias) | `$radius.r3` (plan şablonu: `radius.r3`) | `SeedRadii.md` | 12 px | `Eşleşti` |

Ek alias getter'ları: `xxs = r05 (2)`, `xs = r1 (4)`, `sm = r2 (8)`, `md = r3 (12)`, `lg = r4 (16)`, `xl = r5 (20)`, `xxl = r6 (24)`. `SeedRadii.copyWith` ve `lerp` tüm kanonik alanları günceller; testlerde doğrulandı.

## 3. Typography Tokenları

### 3.1 Font Size ve Line Height Ölçeği (`t1`–`t14`)

`SeedTypography.fromScale(step, weight: ...)` kaynak `tN` font-size ve `line-height` tokenlarını Flutter `TextStyle(fontSize, height = lineHeight / fontSize, fontWeight)` değerine dönüştürür.

| Token | Font Size | Line Height | Flutter Karşılığı | Durum |
| :--- | :--- | :--- | :--- | :--- |
| `$font-size.t1` / `$line-height.t1` | 11 px | 15 px | `SeedTypography.fromScale(1)` | `Eşleşti` |
| `$font-size.t2` / `$line-height.t2` | 12 px | 16 px | `SeedTypography.fromScale(2)` | `Eşleşti` |
| `$font-size.t3` / `$line-height.t3` | 13 px | 18 px | `SeedTypography.fromScale(3)` | `Eşleşti` |
| `$font-size.t4` / `$line-height.t4` | 14 px | 19 px | `SeedTypography.fromScale(4)` | `Eşleşti` |
| `$font-size.t5` / `$line-height.t5` | 16 px | 22 px | `SeedTypography.fromScale(5)` | `Eşleşti` |
| `$font-size.t6` / `$line-height.t6` | 18 px | 24 px | `SeedTypography.fromScale(6)` | `Eşleşti` |
| `$font-size.t7` / `$line-height.t7` | 20 px | 27 px | `SeedTypography.fromScale(7)` | `Eşleşti` |
| `$font-size.t8` / `$line-height.t8` | 22 px | 30 px | `SeedTypography.fromScale(8)` | `Eşleşti` |
| `$font-size.t9` / `$line-height.t9` | 24 px | 32 px | `SeedTypography.fromScale(9)` | `Eşleşti` |
| `$font-size.t10` / `$line-height.t10` | 26 px | 35 px | `SeedTypography.fromScale(10)` | `Eşleşti` |
| `$font-size.t11` / `$line-height.t11` | 28 px | 38 px | `SeedTypography.fromScale(11)` | `Eşleşti` |
| `$font-size.t12` / `$line-height.t12` | 32 px | 42 px | `SeedTypography.fromScale(12)` | `Eşleşti` |
| `$font-size.t13` / `$line-height.t13` | 40 px | 52 px | `SeedTypography.fromScale(13)` | `Eşleşti` |
| `$font-size.t14` / `$line-height.t14` | 48 px | 60 px | `SeedTypography.fromScale(14)` | `Eşleşti` |

Kaynak `tN-static` ve `line-height-tN-static` tokenları 1x ölçekte aynı px değerlerini taşır (11–48 px / 15–60 px); Flutter metin ölçeklemesini `MediaQuery` / `textScaler` yönettiği için ayrı bir static TextStyle alanı açılmadı. Bu ayrı API ihtiyacı `Ertelendi`, değerler bilinir durumdadır.

### 3.2 Font Weight Tokenları

| Kaynak Token | Değer | Flutter Karşılığı | Durum |
| :--- | :--- | :--- | :--- |
| `$font-weight.regular` | 400 | `SeedTypography.regular` (`FontWeight.w400`) | `Eşleşti` |
| `$font-weight.medium` | 500 | `SeedTypography.medium` (`FontWeight.w500`) | `Eşleşti` |
| `$font-weight.bold` | 700 | `SeedTypography.bold` (`FontWeight.w700`) | `Eşleşti` |

### 3.3 Semantic Text Style Eşleşmeleri

| Kaynak Kompozisyon | Flutter Karşılığı | Font Size / Line Height / Weight | Durum |
| :--- | :--- | :--- | :--- |
| `textStyle=screenTitle` (`t10` + `t10` + bold) | `SeedTypography.screenTitle` | 26 px / 35 px / 700 | `Eşleşti` |
| `t8Bold` (`t8` + `t8` + bold; bottom sheet title) | `SeedTypography.sectionTitle` | 22 px / 30 px / 700 | `Eşleşti` |
| `t5.bold` (`t5` + `t5` + bold; plan şablonu) | `SeedTypography.title` | 16 px / 22 px / 700 | `Eşleşti` |
| `textStyle=articleBody` (`t5` + `t6` + regular) | `SeedTypography.articleBody` | 16 px / 24 px / 400 | `Eşleşti` |
| `textStyle=articleNote` (`t4` + `t5` + regular) | `SeedTypography.articleNote` | 14 px / 22 px / 400 | `Eşleşti` |
| `t5Regular` (`t5` + `t5` + regular) | `SeedTypography.body` | 16 px / 22 px / 400 | `Eşleşti` |
| `t4Regular` (`t4` + `t4` + regular) | `SeedTypography.bodySmall` | 14 px / 19 px / 400 | `Eşleşti` |
| `t4Medium` (`t4` + `t4` + medium) | `SeedTypography.label` | 14 px / 19 px / 500 | `Eşleşti` |
| `t4Bold` (`t4` + `t4` + bold) | `SeedTypography.labelStrong` | 14 px / 19 px / 700 | `Eşleşti` |
| `t3Regular` (`t3` + `t3` + regular) | `SeedTypography.caption` | 13 px / 18 px / 400 | `Eşleşti` |
| `t6Bold` (`t6` + `t6` + bold; large button label) | `SeedTypography.buttonLarge` | 18 px / 24 px / 700 | `Eşleşti` |
| `t3Bold` (`t3` + `t3` + bold; xsmall button label) | `SeedTypography.buttonXSmall` | 13 px / 18 px / 700 | `Eşleşti` |

`SeedTypography.copyWith` ve `lerp` tüm semantic stil alanlarını destekler; testlerde doğrulandı. `t5.bold` → `SeedTypography.title` plan sözleşmesidir. Tüm `SeedTypography` stilleri ve `fromScale` sonuçları `letterSpacing: 0` taşır; böylece Material varsayılan harf aralığı (ör. 0.25) miras alınmaz ve yazılar design system kaynağındaki gibi normal aralıkta durur.

## 4. Motion Tokenları

### 4.1 Duration Tokenları

| Kaynak Token | Değer | Flutter Karşılığı | Durum |
| :--- | :--- | :--- | :--- |
| `$duration.d1` | 50 ms | `SeedMotion.d1` | `Eşleşti` |
| `$duration.d2` | 100 ms | `SeedMotion.d2` | `Eşleşti` |
| `$duration.d3` | 150 ms | `SeedMotion.d3` | `Eşleşti` |
| `$duration.d4` | 200 ms | `SeedMotion.d4` | `Eşleşti` |
| `$duration.d5` | 250 ms | `SeedMotion.d5` | `Eşleşti` |
| `$duration.d6` | 300 ms | `SeedMotion.d6` | `Eşleşti` |
| `$duration.color-transition` | 150 ms (`d3`) | `SeedMotion.colorTransition` = `d3` | `Eşleşti` |
| `$duration.pressed-scale` | 150 ms (`d3`) | `SeedMotion.pressDown` = `pressRelease` = `d3` | `Eşleşti` |

Not: Kaynakta bastırma ve bırakma için tek bir `$duration.pressed-scale` tokenı vardır (CSS transition her iki yönde aynı süreyi kullanır). Plan API'si `pressDown` ve `pressRelease` adlarını istediği için ikisi de kaynak değer olan 150 ms'ye eşlendi; uydurma ayrı bir süre yoktur. Bottom sheet süreleri: `sheetEnter`/`backdropEnter` = `d6` (300 ms), `sheetExit`/`backdropExit` = `d4` (200 ms).

### 4.2 Timing Function Tokenları

| Kaynak Token | Cubic Bezier | Flutter Karşılığı | Durum |
| :--- | :--- | :--- | :--- |
| `$timing-function.linear` | cubic-bezier(0, 0, 1, 1) | `SeedMotion.linear` | `Eşleşti` |
| `$timing-function.easing` | cubic-bezier(0.35, 0, 0.35, 1) | `SeedMotion.easing` | `Eşleşti` |
| `$timing-function.enter` | cubic-bezier(0, 0, 0.15, 1) | `SeedMotion.enter` | `Eşleşti` |
| `$timing-function.exit` | cubic-bezier(0.35, 0, 1, 1) | `SeedMotion.exit` | `Eşleşti` |
| `$timing-function.enter-expressive` | cubic-bezier(0.03, 0.4, 0.1, 1) | `SeedMotion.enterExpressive` | `Eşleşti` |
| `$timing-function.exit-expressive` | cubic-bezier(0.35, 0, 0.95, 0.55) | `SeedMotion.exitExpressive` | `Eşleşti` |
| `$timing-function.pressed-scale` | cubic-bezier(0, 0, 0.15, 1) | `SeedMotion.pressCurve` = `releaseCurve` | `Eşleşti` |

Not: Kaynak `pressed-scale` transition'ı basma ve bırakmada aynı eğriyi kullanır; `pressCurve` ve `releaseCurve` ikisi de bu kaynak değere eşlendi. Bottom sheet `sheetAnimationStyle` için giriş `enterExpressive`, çıkış `exit` eğrilerini kullanır.

### 4.3 Scale ve Press Feedback Tokenları

| Kaynak / Kural | Değer | Flutter Karşılığı | Durum |
| :--- | :--- | :--- | :--- |
| `$scale.s95` (eski/legacy fallback; kaynak yorumunda kaldırılacak olarak işaretli) | 0.95 | `SeedMotion.pressScale` (fallback) | `Eşleşti` |
| `$scale.s97` (legacy) | 0.97 | `SeedMotion.legacyScale97` | `Eşleşti` |
| `$scale.s98` (legacy) | 0.98 | `SeedMotion.legacyScale98` | `Eşleşti` |
| Dinamik basma formülü: `basis = max(height, width / 4, 24)`, `scale = (basis - 2) / basis` | `scaleDepth = 2`, `widthDivisor = 4`, `minBasis = 24` | `SeedMotion.scaleForSize(Size)` / `scaleForDimensions(...)`; `SeedPressSurface` basma anında gerçek render boyutunu ölçer | `Eşleşti` |
| Azaltılmış hareket (`prefers-reduced-motion: reduce`) | Ölçek her zaman 1; renk geri bildirimi korunur | `MediaQuery.disableAnimationsOf(context)` true iken ölçek 1'e sabitlenir | `Eşleşti` |
| Plan şablonu `press.scale` | Kaynakta birebir bu adla token yok | `$scale.s95` + dinamik formül ile eşlendi; `SeedMotion.pressScale = 0.95` | `Eşleşti` |

### 4.4 Haptic Tokenları ve Dokunma Geri Bildirimi

Kaynak: `packages/rootage/haptic.yaml`, `docs/content/foundations/feedback/haptic.mdx`.

| Kaynak Token / Kural | Kaynak Değeri | Flutter Karşılığı | Durum |
| :--- | :--- | :--- | :--- |
| `$haptic.preset.selection` | `{ system: selection }` | `SeedHaptics.selection()` → `HapticFeedback.selectionClick()` | `Eşleşti` |
| `$haptic.preset.success` | `{ system: success }` | `SeedHaptics.success()` → `HapticFeedback.successNotification()` | `Eşleşti` |
| `$haptic.preset.error` | `{ system: error }` | `SeedHaptics.error()` → `HapticFeedback.errorNotification()` | `Eşleşti` |
| `$haptic.primitive.*` (9 sharpness/intensity kombinasyonu) | `sharpness` 0.15/0.50/0.90, `intensity` 0.30/0.60/1.00 | Flutter `HapticFeedback` özel sharpness/intensity API'si sunmaz; native özel motor gerektirir, sistem presetleri kullanıldı | `Ertelendi` |
| Tüm tıklamalara haptic (kullanıcı isteği) | Kaynak bileşenlerde zorunlu değil; foundation seçim/sonraki değer değişimi presetlerini tanımlar | `SeedPressSurface` tabanlı tüm buton/kart/chip/badge/menü/dialog/sheet/appbar/snackbar aksiyonları + callout linki + text field dokunuşu `SeedHaptics.tap()` (`HapticFeedback.lightImpact()`); checkbox, switch ve radio seçimleri `SeedHaptics.selection()` (`selectionClick`); disabled veya callback'siz kontroller sessiz; `SeedHaptics.enabled = false` global kapatma | `Eşleşti (uyarlama)` |

`SeedHaptics` API'si: `enabled` (varsayılan `true`), `tap()`, `selection()`, `success()`, `error()`. Testler: `test/seed_haptics_test.dart`.

## 5. Bileşen Parity Durumu

### 5.1 `SeedPressSurface`

| Özellik | Kaynak / Karar | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Ripple | Material varsayılan ripple yasak; `NoSplash.splashFactory` | `InkWell.splashFactory = NoSplash.splashFactory`, tüm splash/highlight/hover/focus/overlay renkleri şeffaf | `Eşleşti` |
| Basma ölçeği | Dinamik formül (2 px mesafe) | Basma anında `RenderBox.size` ölçülür, `scaleForSize` uygulanır; `pressedScale` ile override edilebilir; `Listener` pointer down ile CSS `:active` gibi beklemesiz başlar | `Eşleşti` |
| Basma / bırakma hareketi | `$duration.pressed-scale` 150 ms, `cubic-bezier(0,0,0.15,1)` | `SeedMotion.pressDown` / `pressRelease` + `pressCurve` / `releaseCurve`; pointer up/cancel veya gesture iptalinde bırakma animasyonu | `Eşleşti` |
| Renk geçişi | `$duration.color-transition` (`d3`, 150 ms), `$timing-function.easing` | `AnimatedContainer` 150 ms / `SeedMotion.easing` | `Eşleşti` |
| Kapalı / disabled | Ölçek ve tıklama yok | `enabled: false` veya callback yoksa `onTap` null, ölçek hedefi 1 | `Eşleşti` |
| Azaltılmış hareket | `disableAnimations` | Ölçek 1, basılı renk hedefi yine çalışır | `Eşleşti` |
| Odak halkası | `focus-visible`: 2 px `stroke.focus-ring`, 2 px offset | Odaklanınca `CustomPaint` ile 2 px `strokeFocusRing` halkası, 2 px dışa offset; blur olunca kaldırılır | `Eşleşti` |
| Basılı durum bildirimi | — | Opsiyonel `onPressStateChanged` callback'i ile üst bileşenlere basılı durum bildirilir (bottom sheet close button rengi için kullanılır) | `Eşleşti` |

### 5.2 `SeedButton` (Action Button Parity)

Kaynak: `packages/rootage/components/action-button.yaml` ve `packages/css/recipes/action-button.css`. Varsayılanlar: `variant = brandSolid`, `size = medium`, `layout = withText`.

| Boyut | Yükseklik / iconOnly min genişlik | Radius | withText padding (X/Y) | Gap | Prefix/suffix ikon | iconOnly ikon | Label stili | Spinner (boyut / kalınlık) | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `xsmall` | 32 px | full (9999) | 14 / 6 px | 4 px | 14 px | 14 px | t3 bold: 13/18 | 14 / 2 px | `Eşleşti` |
| `small` | 36 px | r2 (8) | 14 / 8 px | 4 px | 14 px | 16 px | t4 bold: 14/19 | 14 / 2 px | `Eşleşti` |
| `medium` | 40 px | r2 (8) | 16 / 10 px | 6 px | 16 px | 18 px | t4 bold: 14/19 | 16 / 2 px | `Eşleşti` |
| `large` | 52 px | r3 (12) | 20 / 14 px | 8 px | 22 px | 22 px | t6 bold: 18/24 | 18 / 2 px | `Eşleşti` |

| Variant | Enabled arka plan | Pressed arka plan | Loading arka plan | Disabled arka plan | İçerik (enabled / disabled) | Kenarlık | Spinner track / range | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `brandSolid` | `bg.brand-solid` | `bg.brand-solid-pressed` | `bg.brand-solid-pressed` | `bg.disabled` | `fg.on-brand-solid / fg.disabled` | yok | `palette.static-white-alpha-300 / fg.on-brand-solid` | `Eşleşti` |
| `neutralSolid` | `bg.neutral-solid` | `bg.neutral-solid-pressed` | `bg.neutral-solid-pressed` | `bg.disabled` | `fg.on-neutral-solid / fg.disabled` | yok | `palette.static-white-alpha-300 / fg.on-neutral-solid` | `Eşleşti` |
| `neutralWeak` | `bg.neutral-weak` | `bg.neutral-weak-pressed` | `bg.neutral-weak-pressed` | `bg.disabled` | `fg.neutral / fg.disabled` | yok | `palette.gray-500 / fg.neutral` | `Eşleşti` |
| `criticalSolid` | `bg.critical-solid` | `bg.critical-solid-pressed` | `bg.critical-solid-pressed` | `bg.disabled` | `fg.on-critical-solid / fg.disabled` | yok | `palette.static-white-alpha-300 / fg.on-critical-solid` | `Eşleşti` |
| `neutralOutline` | `bg.transparent` | `bg.transparent-pressed` | `bg.transparent` | `bg.transparent` | `fg.neutral / fg.disabled` | 1 px stroke.neutral-weak | `palette.gray-500 / fg.neutral` | `Eşleşti` |
| `brandOutline` | `bg.transparent` | `bg.transparent-pressed` | `bg.transparent` | `bg.transparent` | `fg.brand / fg.disabled` | 1 px stroke.neutral-weak | `palette.carrot-200 / bg.brand-solid` | `Eşleşti` |
| `ghost` | `bg.transparent` | `bg.transparent-pressed` | `bg.transparent-pressed` | `bg.transparent` | `fg.neutral / fg.disabled` | yok | `palette.gray-500 / fg.neutral` | `Eşleşti` |

Durum ve erişilebilirlik notları:

- Tüm varyantlarda label ağırlığı bold (700) kaynak varsayılanıdır; `fontWeight` parametresi açık override sağlar. Ghost varyantı kaynakta override izin verir.
- Basma anında tüm kök yüzey dinamik ölçeklenir; disabled düğmeler ölçeklenmez ve tıklanamaz.
- Loading durumu, kaynak registry wrapper'ındaki gibi mevcut içeriği `Opacity(0)` ile koruyup ortasına spinner koyar; böylece genişlik zıplamaz. Spinner `CircularProgressIndicator` ile belirsiz (`value: null`, `StrokeCap.round`) dönen halka olarak her boyutun spinner ölçüsü/kalınlığı ve varyant track/range renkleriyle çizilir; sabit bir yay oranı uydurulmadı. Kaynak ActionButton yalnızca `data-loading` işaretler; dokümanlardaki “Loading — ölçeklenmez / ek giriş alma” kuralı ve plan kapanış kriteri gereği yükleme sırasında etkileşim durdurulur, arka plan varyantın loading (pressed) rengidir. `enabled: false` + `isLoading: true` birlikteyken de spinner görünür kalır, yüzey/renkler disabled önceliğini kullanır; `onPressed: null` + loading durumunda loading görünümü ve spinner korunur.
- `SeedButtonLayout.iconOnly` için `semanticLabel` önerilir; `icon` dışında label/child verilmezse layout otomatik `iconOnly` seçilir.
- `prefixIcon` / `suffixIcon` ve `icon` alanları `IconTheme` ile içerik rengi ve boyutuna bağlanır; `label` yerine özel `child` da kabul edilir. Kaynak spec gereği `prefixIcon` ve `suffixIcon` birlikte verilemez (assert).
- Tıklama callback'i `onPressed`; `enabled: false`, `onPressed: null` veya `isLoading`/`loading: true` etkileşimi kapatır.
- Tüm bu davranışlar `test/seed_widgets_test.dart` içinde test edilir (varyantlar, boyutlar, layout, disabled, loading, basma ölçeği, tema geçişi).

### 5.3 `SeedCard`

Kaynakta ayrı bir Card bileşeni/component spec'i yoktur. Plan kapsamındaki `SeedCard`, design system token açıklamalarına ve doküman örneklerine dayanan kaynak destekli minimal bir yüzeydir:

| Özellik | Kaynak Referansı | Varsayılan | Durum |
| :--- | :--- | :--- | :--- |
| Yüzey | Kullanıcı geri bildirimi: kart zemini MenuSheet öğe/group zeminiyle aynı token'ı kullanır (`$color.bg.neutral-weak`) | `SeedColors.bgNeutralWeak` (light `#F3F4F5`, dark `#2B2E35`); sayfa zemini `bgLayerFloating` üzerinde kontrast oluşturur | `Eşleşti (uyarlama)` |
| Basılı yüzey | MenuSheet öğe basılı zemini (`$color.bg.neutral-weak-pressed`) | `SeedColors.bgNeutralWeakPressed` | `Eşleşti (uyarlama)` |
| Kenarlık (varsayılan) | Kullanıcı geri bildirimi: varsayılan kart border'ı fazla belirgin; outline varyantlar hariç kaldırıldı | `borderWidth = 0`, varsayılan border yok; yalnız `borderWidth > 0` verilirse `borderColor` (varsayılan `strokeNeutralWeak`) foreground katmanında çizilir | `Eşleşti (uyarlama)` |
| Köşe yarıçapı | `$radius.r4` (design system custom pressable card örneği `rounded-r4`) | 16 px | `Eşleşti` |
| İç boşluk | `$dimension.x4` (`spacing-x.global-gutter`) | 16 px | `Eşleşti` |
| Etkileşim | `SeedPressSurface`; `onTap`/`onLongPress` yoksa düz `Container` | Tıklanabilir kartta NoSplash, basılı renk, varsayılan ölçek açık (`scaleOnPress: true`, kapatılabilir) | `Eşleşti` |

Not: Kaynak `scale-feedback` dokümanı, içinde eş düzeyde ayrı eylemler barındıran kartlarda tüm kartın ölçeklenmemesi gerektiğini söyler. `SeedCard.scaleOnPress: false` bu senaryo için sağlanmıştır. Kullanıcı geri bildirimiyle varsayılan kart border'ı kaldırıldı; `outline` varyantları (`SeedButton`, `SeedBadge`, `SeedChip`, `SeedTextField` outline) border'larını korur, `SeedCard` ise yalnız açıkça `borderWidth > 0` verilirse border çizer. Kullanıcı geri bildirimiyle sayfa arkaplanı Sheet/MenuSheet yüzeyi olan `bgLayerFloating`, kart zemini ise MenuSheet öğe zemini olan `bgNeutralWeak` token'larına taşındı; böylece light tema `#FFFFFF` zemin + `#F3F4F5` kart, dark tema `#1D2025` zemin + `#2B2E35` kart kullanır.

### 5.4 `showSeedBottomSheet`

Kaynak: `packages/rootage/components/bottom-sheet.yaml`, `bottom-sheet-handle.yaml`, `bottom-sheet-close-button.yaml`, `packages/css/recipes/bottom-sheet.css` ve registry wrapper.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Backdrop | `bg.overlay` (`#00000074`), giriş `d6` + `enter`, çıkış `d4` + `exit` | `barrierColor = colors.bgOverlay`; süreler `d6`/`d4` eşleşir, ancak `showModalBottomSheet` barrier eğrisi Material varsayılanı `Curves.ease` kullanır; `enter`/`exit` eğri farkı Faz 4'e ertelendi | `Kısmi` |
| Yüzey | `bg.layer-floating`, üst köşe `r6 = 24 px` | `Material(color: colors.bgLayerFloating, shape: RoundedRectangleBorder(topRadius 24))` | `Eşleşti` |
| Maksimum genişlik / yükseklik | 480 px; `min(0.9 × yükseklik, yükseklik − üst güvenli alan)` | `constraints: BoxConstraints(maxWidth: 480)`, `ConstrainedBox(maxHeight: min(...))`; atribütler `maxWidth`, `maxHeightFraction` ile override edilebilir | `Eşleşti` |
| Giriş / çıkış hareketi | İçerik `d6` (300 ms) `enter-expressive`; çıkış `d4` (200 ms) `exit` | `AnimationStyle(duration: d6, reverseDuration: d4, curve: enterExpressive, reverseCurve: exit)` | `Eşleşti` |
| Header | Padding top 24, bottom 16; gap 8; sola hizalı veya ortalanmış | `Padding(top: 24, bottom: 16)`, `SizedBox(height: 8)`, `headerAlign`; header yoksa çakışmayı önlemek için kaynak ölçülerden türetilen üst boşluk (close için 24 + 28, handle için 16) | `Eşleşti` |
| Title | `fg.neutral`, `t8` bold (22/30/700); close button varsa yan padding 16/56 veya 56/56 | `typography.sectionTitle`, `colors.fgNeutral`, padding kuralları birebir | `Eşleşti` |
| Description | `fg.neutral-muted`, `t5` regular (16/22/400), yatay padding 16 | `typography.body`, `colors.fgNeutralMuted`, `EdgeInsets.symmetric(horizontal: 16)` | `Eşleşti` |
| Body / scroll | Dikey scroll, yatay padding 16 | Header + body + footer tek `SingleChildScrollView` içinde, `ConstrainedBox(maxHeight)` ile sınırlanır; içerik kısaysa sheet içeriğe göre boyutlanır. Böylece küçük yükseklik ve klavye insetinde RenderFlex taşması oluşmaz; kaynakta header/footer sabit kalırken burada gerektiğinde birlikte kayar | `Eşleşti (uyarlama)` |
| Footer | Yatay padding 16, top 12, bottom 16 | `Padding(fromLTRB(16, 12, 16, 16))` | `Eşleşti` |
| Handle | 36×4 px görsel, üstten 6 px, ortada, `palette.gray-400`; basılı/hover `palette.gray-500`, renk geçişi `d3`/`easing`; 44×44 hedef alan | 44×44 `Listener`/`MouseRegion` hedef alanı içinde üstten 6 px'te 36×4 `AnimatedContainer`; basılı/hover durumda `gray-500`, 150 ms `easing`; `showHandle` | `Eşleşti` |
| Close button | Görsel 28×28 circle, hedef 44×44, üst 24 / sağ 16, `bg.neutral-weak` → basılı `bg.neutral-weak-pressed`, ikon 14 `fg.neutral`, görsel 28 px üzerinden basma ölçeği (`26/28`) | 44×44 `SeedPressSurface` (`pressedScale = 26/28`) içinde 28×28 `AnimatedContainer`; `Positioned(top: 16, right: 8)` görsel konumu 24/16'ya denk gelir; `Icons.close(14)`; basılı renk `onPressStateChanged` ile sürülür | `Eşleşti` |
| Kapatma davranışları | Backdrop dokunuşu, aşağı sürükleme, Escape, close button | `isDismissible`, `enableDrag`, `showModalBottomSheet` route davranışları; `showCloseButton` | `Eşleşti` |
| Güvenli alanlar / klavye | Alt safe-area içerik altına eklenir; klavye açılınca yükseklik değişir | Alt `media.padding.bottom` yükseklik eklenir, `viewInsets.bottom` dış padding ve azaltılmış max yükseklik | `Eşleşti` |
| Snap point'ler / scroll fog | Gelişmiş opsiyonel davranışlar | Uygulanmadı | `Ertelendi` |

### 5.5 `SeedTheme`

| Özellik | Uygulama | Durum |
| :--- | :--- | :--- |
| `ThemeData.splashFactory` | `NoSplash.splashFactory` | `Eşleşti` |
| Splash / highlight / hover | Şeffaf | `Eşleşti` |
| ThemeExtension kaydı | `SeedColors`, `SeedPalette`, `SeedRadii`, `SeedTypography` | `Eşleşti` |
| TextTheme | design system semantic stillerinden türetilir, `fg.neutral` uygulanır | `Eşleşti` |
| ColorScheme | design system tokenlarından türetilir | `Eşleşti` |
| Scaffold zemini | Kullanıcı geri bildirimi: sayfa arkaplanı Sheet/MenuSheet yüzey token'ı `$color.bg.layer-floating` kullanır | `ThemeData.scaffoldBackgroundColor = SeedColors.bgLayerFloating` (light `#FFFFFF`, dark `#1D2025`); kart zemini `bgNeutralWeak` ile eşleşir | `Eşleşti (uyarlama)` |
| Açık / koyu tema | `SeedTheme.light()` / `SeedTheme.dark()`; `ThemeMode` geçişi example vitrininde | `Eşleşti` |

### 5.6 `SeedTextField`

Kaynak: `packages/rootage/components/text-input.yaml`, `field.yaml`, `field-label.yaml`, `packages/css/recipes/text-input.css`, `field.css`, `field-label.css`, registry `text-field.tsx` ve headless `useTextField`/`useField`. Varsayılanlar: `variant = outline`, `size = large`, tek satır.

| Boyut / Varyant | Min yükseklik | Radius | Yatay padding | Dikey padding | Gap | Tipografi | İkon | Clear ikon | Stroke | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `outline` / `large` | 52 px (`x13`) | `r3` (12) | 16 px (`x4`) | 0 | 10 px (`x2_5`) | t5 16/22 regular | 20 px (`x5`) | 22 px | 1 px taban / 2 px overlay | `Eşleşti` |
| `outline` / `medium` | 40 px (`x10`) | `r2` (8) | 14 px (`x3_5`) | 0 | 8 px (`x2`) | t4 14/19 regular | 16 px (`x4`) | 18 px (`x4_5`) | 1 px taban / 2 px overlay | `Eşleşti` |
| `underline` / `large` | 40 px (`x10`) | yok | 0 | 8 px (`x2`) | 10 px (`x2_5`) | t6 18/24 regular | 24 px (`x6`) | 22 px | alt 1 px taban / 2 px overlay | `Eşleşti` |
| `underline` / `medium` | 34 px | yok | 0 | 6 px (`x1_5`) | 8 px (`x2`) | t5 16/22 regular | 20 px (`x5`) | 18 px (`x4_5`) | alt 1 px taban / 2 px overlay | `Eşleşti` |

Multiline (`type=multiline`) kaynak değerleri: `large` min yükseklik 94 px + dikey padding 14 px; `medium` min yükseklik 82 px + dikey padding 12 px. Doküman anlatısındaki 95/70 px ile rootage/CSS 94/82 px çelişkisinde rootage/CSS esas alındı.

| Alan / Durum | Kaynak Token | Flutter Karşılığı | Durum |
| :--- | :--- | :--- | :--- |
| Taban stroke | `stroke.neutral-weak` | `strokeNeutralWeak`; outline dört kenar 1 px, underline alt 1 px; foreground decoration ile çizilir, layout yüksekliğini değiştirmez | `Eşleşti` |
| Focus overlay | `stroke.neutral-contrast` | `strokeNeutralContrast`; enabled + readonly değilken 2 px overlay; renk geçişi `SeedMotion.d2` (100 ms) + `SeedMotion.easing` | `Eşleşti` |
| Invalid overlay / invalid+focus | `stroke.critical-solid` | `strokeCriticalSolid`; invalid her durumda önceliklidir; 2 px overlay | `Eşleşti` |
| Outline disabled/readonly arka planı | `bg.disabled` | `bgDisabled`; underline arka planı şeffaf kalır | `Eşleşti` |
| Value / placeholder | `fg.neutral` / `fg.placeholder` | `fgNeutral` / `fgPlaceholder`; disabled içerik `fgDisabled` | `Eşleşti` |
| Underline readonly value/placeholder | `fg.neutral-muted` | `fgNeutralMuted` | `Eşleşti` |
| Prefix/suffix metin | `fg.neutral-subtle` | `fgNeutralSubtle`; disabled `fgDisabled` | `Eşleşti` |
| Prefix/suffix ikon | `fg.neutral-muted` | `fgNeutralMuted`; disabled `fgDisabled`, boyut ölçü tablosundan | `Eşleşti` |
| Field kökü | `field.yaml`: column, gap 8 px | `Column` gap `x2` (8 px) | `Eşleşti` |
| Header | paddingX 2 px (`x0_5`), gap 10 px (`x2_5`), space-between; label t5 medium/bold `fg.neutral`; indicator t4 14/22 regular `fgNeutralSubtle` + 4 px sol boşluk; required ikon 6×6 `fgCritical` sol 2 / üst 4 | `seed_text_field.dart` header Row + `_SeedRequiredIndicator` (kaynak SVG path'i `CustomPainter` ile 6 px ölçekte çizer) | `Eşleşti` |
| Footer | paddingX 2 px, gap 8 px; açıklama/error t4 14/19 regular; açıklama `fgNeutralSubtle`, error `fgCritical`; 16 px error ikonu; error varken açıklama görsel olarak gizlenir | Footer Row; error öncelikli, description yalnız error yokken görünür; error ikonu `Icons.error` ile 16 px (design system SVG'si yerine Material yaklaşımı) | `Eşleşti (uyarlama)` |
| Karakter sayacı | t4 14/19 regular; mevcut `fgNeutral` (boşken `fgNeutralSubtle`), `/max` `fgNeutralSubtle`; invalid ikisi de `fgCritical`; `maxLength` varsa gösterilir | `Text.rich`, grapheme sayımı (`characters.length`), `hideCharacterCount`; `maxLength` aynı zamanda `LengthLimitingTextInputFormatter` ile sınırlar | `Eşleşti (uyarlama)` |
| Clear button | text-input recipe'sinde slot yok; headless clear primitive + input-button/field-button stilleri: 22/18 px, `fgNeutralSubtle`, full radius, basma ölçeği | Opsiyonel `showClearButton`; değer boş değilse ve enabled + !readOnly iken görünür; `SeedPressSurface` + `Icons.cancel` (design system SVG yerine Material yaklaşımı); `onClear` + `onChanged("")`; odak alanı korunur | `Eşleşti (uyarlama)` |
| Textarea otomatik büyüme | React'te JS `scrollHeight` ile; rootage/CSS'te ölçü yok | Flutter `TextField` varsayılan satır davranışı + `minLines`/`maxLines`; gelişmiş auto-grow ertelendi | `Ertelendi` |
| Responsive size / AI Loading | Responsive yalnız CSS/docs (1280 px breakpoint), AI Loading yalnız Figma/doküman | Rootage şemasında yok; eklenmedi | `Ertelendi` |

`SeedTextField` API'si: `controller`, `initialValue`, `focusNode`, `onChanged`, `onSubmitted`, `onEditingComplete`, `onTap`, `onTapOutside`, `onClear`, `label`, `labelWeight`, `required`, `showRequiredIndicator`, `indicator`, `description`, `errorMessage`, `invalid`, `enabled`, `readOnly`, `placeholder`, `prefixIcon`, `prefix`, `suffixIcon`, `suffix`, `showClearButton`, `maxLength`, `hideCharacterCount`, `multiline`, `minLines`, `maxLines`, `obscureText`, `keyboardType`, `textInputAction`, `textCapitalization`, `inputFormatters`, `autocorrect`, `enableSuggestions`, `autofillHints`, `variant`, `size`, `semanticsLabel`, `textAlign`, `cursorColor`, `scrollPhysics`, `style`. Testler: `test/seed_text_field_test.dart`.

### 5.7 `SeedBadge`

Kaynak: `packages/rootage/components/badge.yaml`, `packages/css/recipes/badge.css`, React `Badge.tsx`. Varyantlar: `solid`, `outline`, `weak`; tonlar: `neutral`, `brand`, `informative`, `positive`, `warning`, `critical`; boyutlar: `medium`, `large`.

| Boyut | Min yükseklik | Padding X / Y | Gap | Radius | Prefix/action ikon | Label | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `medium` | 20 px (`x5`) | 6 px (`x1_5`) / 2 px (`x0_5`) | 2 px (`x0_5`) | `r1` (4) | 12 px (`x3`) | t1 11/15 (`fromScale(1)`) | `Eşleşti` |
| `large` | 24 px (`x6`) | 8 px (`x2`) / 4 px (`x1`) | 2 px (`x0_5`) | `r1_5` (6) | 14 px (`x3_5`) | t2 12/16 (`fromScale(2)`) | `Eşleşti` |

| Varyant / Ton | Arka plan | İçerik | Kenarlık | Label ağırlığı | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `weak` (tüm tonlar) | `bg.<tone>-weak` | `fg.<tone>-contrast` | yok | medium (500) | `Eşleşti` |
| `solid` (neutral) | `palette.gray-800` | `fg.on-neutral-solid` | yok | bold (700) | `Eşleşti` |
| `solid` (diğer tonlar) | `bg.<tone>-solid` | `fg.on-<tone>-solid` | yok | bold (700) | `Eşleşti` |
| `outline` (neutral) | şeffaf | `fg.neutral-muted` | 1 px `stroke.neutral-weak` | bold (700) | `Eşleşti` |
| `outline` (diğer tonlar) | şeffaf | `fg.<tone>` | 1 px `stroke.<tone>-weak` | bold (700) | `Eşleşti` |

Notlar: Outline kenarlığı, kaynak CSS `box-shadow: inset` davranışına uygun olarak layout boyutunu değiştirmeyen `foregroundDecoration` ile çizilir. Prefix ve action slot'ları kaynak dokümandaki ayrı seçenekler olduğu için birlikte verilemez (assert). `action` yalnız `onAction` verildiğinde `SeedPressSurface` ile tıklanabilir olur (NoSplash + basma ölçeği). Kaynakta disabled durum tanımlı değildir. Prefix/action ikonlarına `IconThemeData.size` ile slot boyutu (12/14 px) verilir; varsayılan 24 px ikon taşması engellenir. Kök CSS `overflow: hidden` ayrıca uygulanmadı. Testler: `test/seed_badge_test.dart`.

### 5.8 `SeedChip`

Kaynak: `packages/rootage/components/chip.yaml`, `packages/css/recipes/chip.css`, React `Chip` kaynakları. Varyantlar: `solid`, `outlineStrong`, `outlineWeak`; boyutlar: `small`, `medium`, `large`; layout: `withText`, `iconOnly`.

| Boyut | Yükseklik | Root paddingX | Min genişlik (withText / iconOnly) | Prefix ikon | Suffix ikon | IconOnly ikon | Prefix avatar | Label | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `small` | 32 px (`x8`) | 6 px (`x1_5`) | 44 / 32 px | 14 px (`x3_5`) | 14 px (`x3_5`) | 14 px | 20 px (`x5`) | t4 14/19 medium (500) + yatay 6 px | `Eşleşti` |
| `medium` | 36 px (`x9`) | 8 px (`x2`) | 48 px (`x12`) / 36 px (`x9`) | 16 px (`x4`) | 14 px | 16 px | 24 px (`x6`) | t4 14/19 medium + yatay 6 px | `Eşleşti` |
| `large` | 40 px (`x10`) | 10 px (`x2_5`) | 52 px (`x13`) / 40 px (`x10`) | 16 px (`x4`) | 16 px | 16 px | 28 px (`x7`) | t4 14/19 medium + yatay 6 px | `Eşleşti` |

| Varyant | Durum | Arka plan | İçerik | Kenarlık | Opacity | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `solid` | enabled / unselected | `bg.neutral-weak-alpha` | `fg.neutral` | yok | 1 | `Eşleşti` |
| `solid` | pressed | `bg.neutral-weak-alpha-pressed` | değişmez | yok | 1 | `Eşleşti` |
| `solid` | selected | `bg.neutral-solid` | `fg.on-neutral-solid` | yok | 1 | `Eşleşti` |
| `solid` | selected + pressed | `bg.neutral-solid-pressed` | `fg.on-neutral-solid` | yok | 1 | `Eşleşti` |
| `outlineStrong` | enabled / unselected | `bg.transparent` | `fg.neutral` | 1 px `stroke.neutral-weak` | 1 | `Eşleşti` |
| `outlineStrong` | pressed | `bg.transparent-pressed` | değişmez | 1 px `stroke.neutral-weak` | 1 | `Eşleşti` |
| `outlineStrong` | selected | `bg.neutral-solid` | `fg.on-neutral-solid` | 1 px `stroke.neutral-weak` | 1 | `Eşleşti` |
| `outlineStrong` | selected + pressed | `bg.neutral-solid-pressed` | `fg.on-neutral-solid` | 1 px `stroke.neutral-weak` | 1 | `Eşleşti` |
| `outlineWeak` | enabled / unselected | `bg.transparent` | `fg.neutral` | 1 px `stroke.neutral-weak` | 1 | `Eşleşti` |
| `outlineWeak` | pressed | `bg.transparent-pressed` | değişmez | 1 px `stroke.neutral-weak` | 1 | `Eşleşti` |
| `outlineWeak` | selected | `bg.neutral-weak` | `fg.neutral` | 1 px `stroke.neutral-contrast` | 1 | `Eşleşti` |
| `outlineWeak` | selected + pressed | `bg.neutral-weak-pressed` | `fg.neutral` | 1 px `stroke.neutral-contrast` | 1 | `Eşleşti` |
| tüm varyantlar | disabled | enabled rengi korunur | enabled içerik | enabled kenarlık | 0.5 | `Eşleşti` |

Etkileşim: kök `SeedPressSurface` ile `NoSplash.splashFactory`, dinamik basma ölçeği (`scaleScope: self`), renk geçişi `d3`/`easing` ve odak halkası (2 px `stroke.focus-ring`, 2 px offset) kullanır; radius `full` (9999). Kenarlık `SeedPressSurface` foreground katmanında çizilir, layout boyutunu değiştirmez. `withText` ve `iconOnly` layout'ları otomatik seçilir; `label`/`child`, `prefixIcon`/`icon`, `prefixAvatar`, `suffixIcon` slot'ları desteklenir. `selected`, `enabled`, `onPressed`, `semanticLabel`, `focusNode`, `autofocus` API'si kaynak durumlarını karşılar. Testler: `test/seed_chip_test.dart`.

### 5.9 `SeedDialog`

Kaynak: `packages/rootage/components/dialog.yaml`, `dialog-close-button.yaml`, `packages/css/recipes/dialog.css`, registry `dialog.tsx` ve dialog örnekleri. Boyutlar: `medium` (480 px), `large` (800 px). Varsayılanlar: `size = medium`, `showCloseButton = false`.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Backdrop | `bg.overlay` (`#00000074`); giriş `d2` (100 ms) + `enter`, çıkış `d2` + `exit`; opacity 0→1→0 | `barrierColor = bgOverlay`; `_SeedDialogRoute` (`PopupRoute`) barrier'ı rota animasyonuyla (giriş `d4`, çıkış `d2`) ve `Curves.ease` ile solar; backdrop giriş süresi/eğrisi kaynaktan farklıdır | `Kısmi` |
| Yüzey | `bg.layer-floating`, `r5` (20 px), `maxWidth` 480/800 px, `widthFraction` 0.9, `maxHeightFraction` 0.8, `marginX` 20 px (md+) | `Material(color: bgLayerFloating, shape: RoundedRectangleBorder(radius 20))`; `>=768 px` sabit genişlik (maxWidth, safe alan − 40 px), `<768 px` safe genişliğin %90'ı; yükseklik `min(0.8 × yükseklik, yükseklik − 2 × max(üst,alt safe))` | `Eşleşti` |
| İçerik girişi | `d4` (200 ms), `enter-expressive`, opacity 0→1, scale 1.3→1 | `_SeedDialogRoute.transitionDuration = d4`, `CurvedAnimation(enterExpressive)` ile opacity ve scale 1.3→1 | `Eşleşti` |
| İçerik çıkışı | `d2` (100 ms), `exit`, opacity → 0, scale 1 | `reverseTransitionDuration = d2`, `reverseCurve = exit`; ters animasyonda scale 1 sabit, opacity solar | `Eşleşti` |
| Azaltılmış hareket | — | `MediaQuery.disableAnimationsOf` true iken transition builder doğrudan child döner | `Eşleşti` |
| Header | paddingX 24 px, top 24, bottom 16; gap 6 px; close button varsa sağ padding 24 + 22 + 6 = 52 px; title `t8` 22/30 bold `fg.neutral`; description `t5` 16/22 regular `fg.neutral-muted` | `Padding(only(left:24, top:24, right: close?52:24, bottom:16))`, `SizedBox(height:6)`, `typography.sectionTitle`/`typography.body` | `Eşleşti` |
| Body | Yatay padding 24 px; dikey scroll; header/footer sabit; scroll fog + scrolled üst divider (overflow durumunda) | `Flexible(fit: loose) + SingleChildScrollView(padding: horizontal 24)`; footer yoksa alt 24 px nefes alanı; scroll fog maskesi ve scrolled divider ertelendi | `Eşleşti (uyarlama)` |
| Footer | paddingX 24 px, top 16, bottom 24; `align-items: stretch`; eylemler `HStack gap x2` | `Padding(fromLTRB(24,16,24,24))`, `footer` özel widget stretch edilir, `actions` listesi sağa hizalı `Wrap(spacing: 8, runSpacing: 8)` olarak çizilir | `Eşleşti` |
| Close button | 52×52 hedef kutu, `r3` (12 px), şeffaf zemin → basılı `bg.transparent-pressed`, ikon 22 px `fg.neutral-subtle`, görsel konum üst 28 / sağ 24, `scaleScope: self`, focus ring 2 px offset 2 | `SeedPressSurface` (NoSplash, basma ölçeği, odak halkası) içinde 52×52 kutu; `Positioned(top: 13, right: 9)` görsel ikonu 28/24'e denk getirir; `Icons.close(22)`; kapatma `onClose` çağrısı + `Navigator.maybePop()` | `Eşleşti` |
| Kapatma davranışları | Backdrop tıklaması, Escape, close button | `_SeedDialogRoute` (`PopupRoute`) `barrierDismissible`; `barrierDismissible: false` backdrop tıklamasını engeller; close button `Navigator.maybePop` | `Eşleşti` |
| Erişilebilirlik | Dialog role/aria-modal, başlık ve açıklama | `Semantics(container: true, explicitChildNodes: true)`; başlık/açıklama Text düğümleri; close button `MaterialLocalizations.closeButtonTooltip` varsayılan etiketi | `Eşleşti` |

`SeedDialog` API'si: `title`, `description`, `content`/`child`, `footer`/`actions`, `showCloseButton`, `size`, `onClose`, `closeButtonSemanticLabel`, `maxHeightFraction`, `semanticLabel`. `showSeedDialog<T>` hem `builder` hem de doğrudan `title`/`description`/`content`/`footer`/`actions` argümanlarıyla çalışır; `barrierDismissible`, `barrierColor`, `barrierLabel`, `useRootNavigator`, `routeSettings` destekler. Testler: `test/seed_dialog_test.dart`.

Ertelenen dialog kapsamı: scroll fog maskesi, backdrop `enter`/`exit` eğri parity'si ve `ResponsiveDialog` (768 px altında otomatik bottom sheet'e dönüşüm); scrolled üst divider, responsive alt boşluk ve güvenli alan genişliği denetim turunda eklendi.

### 5.10 `SeedDivider`

Kaynak: `packages/rootage/components/divider.yaml`, `packages/react/src/components/Divider/Divider.tsx`, `docs/content/components/divider.mdx`.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Kalınlık | 1 px (`divider.yaml`) | `SeedDivider.thickness = 1` (override edilebilir, `>= 0`) | `Eşleşti` |
| Ton / renk | `stroke.neutral-muted` (varsayılan) / `stroke.neutral-subtle` | `SeedDividerTone.neutralMuted` → `strokeNeutralMuted`; `neutralSubtle` → `strokeNeutralSubtle`; `color` override | `Eşleşti` |
| Yön | horizontal / vertical | `SeedDividerOrientation.horizontal` (yükseklik = kalınlık) / `vertical` (genişlik = kalınlık); vertical sınırlı/yayılmış yükseklik ister | `Eşleşti` |
| Inset | React `Divider.tsx`: gutter 16 px | `inset: true` → horizontal sol/sağ 16 px, vertical üst/alt 16 px (`insetSpacing = 16`) | `Eşleşti` |
| Erişilebilirlik | Dekoratif kullanım / ayırıcı | Varsayılan `Semantics(container: true)`, `decorative: true` → `ExcludeSemantics`; Flutter'da separator rolü olmadığı için isteğe bağlı `semanticLabel` | `Eşleşti (uyarlama)` |

Testler: `test/seed_divider_test.dart`.

### 5.11 `SeedAvatar`

Kaynak: `packages/rootage/components/avatar.yaml`, `avatar-stack.yaml`, `packages/css/recipes/avatar.css`, React Avatar kaynakları ve `docs/content/components/avatar.mdx`.

| Boyut | Çap | Kök stroke | Badge mask (offset / size) | Badge (offset / size) | Stack gap | Stack stroke | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `s20` | 20 px | 1 px | yok px | yok px | -5 px | 1 px | `Eşleşti` |
| `s24` | 24 px | 1 px | 14 / 12 px | 15 / 10 px | -6 px | 1 px | `Eşleşti` |
| `s36` | 36 px | 1 px | 20 / 18 px | 22 / 14 px | -8 px | 2 px | `Eşleşti` |
| `s42` | 42 px | 1 px | 24 / 20 px | 26 / 16 px | -10 px | 2 px | `Eşleşti` |
| `s48` | 48 px | 1 px | 28 / 22 px | 30 / 18 px | -12 px | 2 px | `Eşleşti` |
| `s56` | 56 px | 1 px | 34 / 24 px | 36 / 20 px | -13 px | 3 px | `Eşleşti` |
| `s64` | 64 px | 1 px | 40 / 26 px | 42 / 22 px | -16 px | 3 px | `Eşleşti` |
| `s80` | 80 px | 1 px | 52 / 32 px | 54 / 28 px | -20 px | 4 px | `Eşleşti` |
| `s96` | 96 px | 1 px | 62 / 38 px | 65 / 32 px | -24 px | 5 px | `Eşleşti` |
| `s108` | 108 px | 1 px | 70 / 44 px | 74 / 36 px | -27 px | 5 px | `Eşleşti` |

Varsayılanlar: `SeedAvatar.size = s48` (stack içinde stack boyutu), köşe yarıçapı `full`, kök stroke rengi `stroke.neutral-subtle`; varsayılan fallback `identity-placeholder` kişi siluetidir (`palette.gray-500` zemin, `palette.static-white-alpha-800` figür). Badge yuvası `s20` boyutunda gizlenir. `badgeMask` circle/flower/shield kaynak SVG maskelerinin `CustomClipper` karşılıklarıdır (flower/shield yol yaklaşımı). `SeedAvatarStack`: çocuk avatarlarına boyut sağlar, kaynak negatif gap ve `bg.layer-default` renkli halka stroke'unu uygular. `SeedAvatar.size` kaynak değerleri: 20, 24, 36, 42, 48, 56, 64, 80, 96, 108 px. Testler: `test/seed_avatar_test.dart`.

### 5.12 `SeedSwitch`

Kaynak: `packages/rootage/components/switch.yaml`, `switchmark.yaml`, `packages/css/recipes/switch.css`, `switchmark.css`, React Switch/Switchmark kaynakları. Tonlar: `brand` (varsayılan), `neutral`; boyutlar: `size16`, `size24`, `size32` (varsayılan).

| Boyut | Track (G×Y) | Thumb | Track padding | Thumb translate | Checked thumb scale | Root min yükseklik / gap | Label (font / line-height / ağırlık) | Mark / label üst margin | Durum |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `size16` | 26×16 px | 12×12 px | 2 px | 10 px | 0.8 → 1.0 | 24 px / 6 px (`x1_5`) | t3 13/18, medium 500, `fg.neutral` | 4 px / 3 px | `Eşleşti` |
| `size24` | 38×24 px | 20×20 px | 2 px | 14 px | 0.8 → 1.0 | 24 px / 8 px (`x2`) | t4 14/19, medium 500, `fg.neutral` | 0 / 2.5 px | `Eşleşti` |
| `size32` | 52×32 px | 26×26 px | 3 px | 20 px | 0.8 → 1.0 | 32 px (`x8`) / 10 px (`x2_5`) | t5 16/22, medium 500, `fg.neutral` | 0 / 5 px | `Eşleşti` |

| Durum | Track | Thumb | Opacity | Durum |
| :--- | :--- | :--- | :--- | :--- |
| Unchecked (iki ton) | `palette.gray-600` | brand: `palette.static-white`; neutral: `fg.on-neutral-solid` | 1 | `Eşleşti` |
| Checked / brand | `bg.brand-solid` | `fg.on-brand-solid` (+ `palette.static-white` kaynak eşdeğeri) | 1 | `Eşleşti` |
| Checked / neutral | `bg.neutral-solid` | `fg.on-neutral-solid` | 1 | `Eşleşti` |
| Disabled / neutral | checked değilse `palette.gray-600`; checked ise `palette.gray-600` | `palette.static-black-alpha-700` | track `0.38`, label `0.58` | `Eşleşti` |
| Tetiklenmiş / pressed | renk değişmez | renk değişmez | tüm track dinamik basma ölçeği (`22/24`, `22/24`, `30/32`); `d3` + `pressed-scale` eğrisi; azaltılmış harekette ölçek yok | `Eşleşti` |

Hareket ve etkileşim: renk geçişi `d1` (50 ms) + 20 ms gecikme + `easing`; thumb scale/translate `d3` (150 ms) + `easing`; focus ring 2 px `stroke.focus-ring` offset 2 px `d3` geçişli; klavye Space/Enter aktivasyonu, pointer basma geri bildirimi tüm satırda, `Semantics` toggled/enabled/focused + etiket (`semanticLabel ?? label`), çocuk metin semantiği hariç tutulur; imleç click/forbidden. Disabled etiket opaklığı ilk karede `0.58` ile başlar (flash yok). `SeedSwitch` kontrollü (`checked` + `onCheckedChange`) ve kontrolsüz (`defaultChecked`) kullanımı destekler; `label`/`child`, `tone`, `size`, `disabled`, `semanticLabel`, `focusNode`, `autofocus` alanları vardır. `SeedSwitchMark` tek başına da kullanılabilir. Testler: `test/seed_switch_test.dart`.

Ertelenen switch kapsamı: React `required`/`invalid` prop'ları, gizli input event hook'ları ve CSS `--seed-switchmark-feedback-scale` override'ı.

### 5.13 `SeedCheckbox`

Kaynak: `packages/rootage/components/checkbox.yaml`, `checkmark.yaml`, `packages/css/recipes/checkbox.css`, `checkmark.css`, React Checkbox/Checkmark kaynakları. Varyantlar: `square`, `ghost`; tonlar: `brand` (varsayılan), `neutral`; boyutlar: `medium` (varsayılan), `large`; ağırlık: `regular` (varsayılan), `bold`.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Kök | gap 8 px (`x2`); min yükseklik medium 32 px (`x8`), large 36 px (`x9`) | `gap 8`, `minHeight 32/36`; etiket üst margin 6.5/7 px, checkmark üst margin 6 px | `Eşleşti` |
| Etiket | medium t4 14/19, large t5 16/22; regular 400 / bold 700; enabled `fg.neutral`, disabled `fg.disabled` | `SeedTypography.fromScale(4/5, weight: regular/bold)` + renk tokenları | `Eşleşti` |
| Checkmark kutusu | 20×20 medium (`x5`), 24×24 large (`x6`); radius `r1` (4); unselected square 1 px `stroke.neutral-weak`; selected square border 0 | `Container` + `BoxDecoration`; selected border kaldırılır; checkbox CSS inset border davranışı | `Eşleşti` |
| İkon boyutları | square 12/14 px; ghost 14/18 px; SVG checkmark/minus yolları 24×24 | `CustomPainter` kaynak SVG path'leri | `Eşleşti` |
| Square renkleri | selected brand `bg.brand-solid` → pressed `bg.brand-solid-pressed`, ikon `fg.on-brand-solid`; selected neutral `bg.neutral-solid` → pressed `bg.neutral-solid-pressed`, ikon `fg.on-neutral-solid`; unselected şeffaf → pressed/hover `bg.transparent-pressed` | token eşlemesi birebir | `Eşleşti` |
| Disabled square | zemin `bg.disabled`; seçili ikon `fg.disabled`; seçili değilse border `stroke.neutral-weak` | token eşlemesi | `Eşleşti` |
| Ghost renkleri | unselected ikon `fg.placeholder`; selected brand `fg.brand`, selected neutral `fg.neutral`; disabled ikon `fg.disabled`; selected pressed/hover brand `palette.carrot-200`, neutral `palette.gray-200`; unselected pressed/hover `bg.transparent-pressed` | token eşlemesi | `Eşleşti` |
| Basma / odak | dinamik basma ölçeği (22/24), `d3` 150 ms, renk `d3`/`easing`, basma `pressCurve`; focus ring 2 px `stroke.focus-ring` offset 2 | `SeedPressSurface` ile aynı fizik; `CustomPaint` focus ring; basılı/hover durumları | `Eşleşti` |
| İkon geçişi | Kaynak CSS yalnız arka plan/ikon rengini `d3` + `easing` ile geçirir; ikon görünürlüğü anlıktır | Kullanıcı isteğiyle uyarlama: square ikon `0 → 1` opaklık ve `0.6 → 1.0` ölçekle belirir/kaybolur; ghost ikon `0.85 → 1.0` ölçeklenir; renk ve boyut `d3`/`easing`; azaltılmış harekette süre sıfır | `Eşleşti (uyarlama)` |
| Erişilebilirlik | checkbox rolü, checked/mixed/disabled/invalid/required, klavye Space/Enter | `Semantics` checked, enabled, invalid, required; `FocusableActionDetector`; `onChanged` kontrollü/kontrolsüz; `indeterminate` | `Eşleşti` |

`SeedCheckbox` API'si: `checked`, `defaultChecked`, `indeterminate`, `onChanged`, `label`/`child`, `variant`, `tone`, `size`, `weight`, `enabled`, `invalid`, `required`, `focusNode`, `autofocus`, `semanticLabel`, `semanticHint`; bağımsız `SeedCheckmark` sunum bileşeni de dışa açılır. Not: focus ring her odakta gösterilir (`focus-visible` ayrımı yok); `invalid` yalnız semantik doğrulama sağlar (kaynak CSS'te görsel invalid kuralı yok). İkon belirme/kaybolma animasyonu kullanıcı isteğiyle eklenmiş bir uyarlamadır. Testler: `test/seed_checkbox_test.dart`.

### 5.14 `SeedProgressCircle`

Kaynak: `packages/rootage/components/progress-circle.yaml`, `packages/css/recipes/progress-circle.css`, React LoadingIndicator/ProgressCircle kaynakları ve `docs/content/components/progress-circle.mdx`.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Boyutlar | `size40` = 40 px / kalınlık 5 px (varsayılan); `size24` = 24 px / kalınlık 3 px | `SeedProgressCircleSize.size40`/`size24`, `CustomPainter` merkezli stroke yarıçapı `size / 2 - thickness / 2` | `Eşleşti` |
| Tonlar | neutral: track `bg.neutral-weak-alpha` + range `palette.gray-500`; brand: `palette.carrot-200` + `bg.brand-solid`; staticWhite: `palette.static-white-alpha-300` + `palette.static-white` | `SeedProgressCircleTone.neutral` (varsayılan) / `brand` / `staticWhite`; `trackColor`/`rangeColor` override | `Eşleşti` |
| Determinant değer | `value`, `minValue`, `maxValue`; yüzde 0–100 aralığına kenetlenir | `value != null`; yüzde `(value - min) / (max - min) * 100` clamp; `value == null` belirsiz mod | `Eşleşti` |
| Determinant hareket | `d6` (300 ms) + `enter` eğrisi; range üstten başlar saat yönünde dolar; `value == 0` iken range gizli | `TweenAnimationBuilder` 300 ms / `SeedMotion.enter`, `drawArc` `-π/2` başlangıç, `StrokeCap.round` | `Eşleşti` |
| Belirsiz hareket | 1.2 s sonsuz dönüş `cubic-bezier(0.35,0.25,0.65,0.75)`; head `cubic-bezier(0.35,0,0.65,1)`, tail `cubic-bezier(0.35,0,0.65,0.6)`, kaynak keyframe kırılımları | `AnimationController` repeat 1200 ms, `Transform.rotate` + `drawArc` head/tail eğrileri (1/3, 3/4 kırılımları) | `Eşleşti` |
| Erişilebilirlik | `aria-valuetext` eşdeğeri | `Semantics(label, value: "loading..." veya "<percent> percent")`; görsel `ExcludeSemantics` | `Eşleşti (uyarlama)` |

Not: `LoadingIndicator` kaynakta `ProgressCircle` üzerine kurulu ayrı bir kompozisyon sarmalayıcısıdır; bu turda yalnız `SeedProgressCircle` eklendi. Flutter semantiğinde ayrı progressbar rolü/min-max metadata'sı yoktur. Testler: `test/seed_progress_circle_test.dart`.

### 5.15 `SeedRadio` / `SeedRadioGroup`

Kaynak: `packages/rootage/components/radio-group.yaml`, `radio.yaml`, `radiomark.yaml`, `packages/css/recipes/radio-group.css`, `radio.css`, `radiomark.css`, React RadioGroup/Radio kaynakları. Tonlar: `brand` (varsayılan), `neutral`; boyutlar: `medium` (varsayılan), `large`; ağırlık: `regular` (varsayılan), `bold`.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Grup kökü | Dikey kolon, gap 4 px (`x1`) | `SeedRadioGroup` `Column(spacing: 4)`; kontrollü `value`/`onValueChange`, kontrolsüz `defaultValue`, `disabled`, `invalid`, `semanticLabel`; grup disabled'i çocuklara miras kalır | `Eşleşti` |
| Radio kökü | gap 8 px (`x2`); min yükseklik medium 32 px (`x8`), large 36 px (`x9`); mark üst margin 6 px | `SeedRadio` `Row` + `ConstrainedBox`; etiket üst margin 6.5/7 px | `Eşleşti` |
| Etiket | medium t4 14/19, large t5 16/22; regular 400 / bold 700; `fg.neutral`, disabled `fg.disabled` | `SeedTypography.fromScale(4/5, weight: ...)` + token renkleri | `Eşleşti` |
| Radiomark | 20×20 medium (`x5`), 24×24 large (`x6`); radius `full`; unselected 1 px `stroke.neutral-weak`; selected enabled border 0; ikon 8/10 px, disabled ikon 10/12 px; disabled unselected zemin `palette.gray-300`, disabled selected şeffaf + 1 px `palette.gray-300` | `SeedRadiomark` `CustomPainter`/decorated daire; ikon çapı boyut ve duruma göre | `Eşleşti` |
| Renkler | selected brand `bg.brand-solid` → pressed `bg.brand-solid-pressed`, ikon `fg.on-brand-solid`; neutral `bg.neutral-solid` → pressed `bg.neutral-solid-pressed`, ikon `fg.on-neutral-solid`; enabled unselected hover/active `bg.transparent-pressed`; disabled ikon/border `palette.gray-300` | token eşlemesi birebir | `Eşleşti` |
| Hareket / odak | renk `d3` (150 ms) + `easing`; basma ölçeği dinamik `22/24` (`0.9167`), `pressDown`/`pressCurve`; azaltılmış harekette ölçek yok; focus ring 2 px `stroke.focus-ring` offset 2 | radyo kökünde basma algılama, radiomark'ta `Transform.scale`; `CustomPaint` focus ring (renk geçişi anlık) | `Eşleşti (uyarlama)` |
| Erişilebilirlik | checked, inMutuallyExclusiveGroup, disabled, hint, Space/Enter | `Semantics(checked, inMutuallyExclusiveGroup, enabled, hint, onTap)`; `FocusableActionDetector`; klavye Space/Enter | `Eşleşti` |

`SeedRadioGroup` API'si: `value`, `defaultValue`, `onValueChange`, `disabled`, `invalid`, `semanticLabel`, `children`. `SeedRadio` API'si: grup içinde `value`; bağımsız `checked`/`onChanged` veya `defaultChecked`; `disabled`, `label`/`child`, `tone`, `size`, `weight`, `focusNode`, `autofocus`, `semanticLabel`, `semanticHint`; bağımsız `SeedRadiomark` sunum bileşeni. Testler: `test/seed_radio_test.dart`.

Ertelenen radyo kapsamı: gizli native form input/submission, form-field header/footer sarmalayıcısı, ok tuşlarıyla roving navigasyon/type-ahead ve focus ring renk animasyonu.

### 5.16 `SeedCallout`

Kaynak: `packages/rootage/components/callout.yaml` (ve ilgili close button spec'i), `packages/css/recipes/callout.css`, React Callout kaynakları, `docs/content/components/callout.mdx`. Tonlar: `neutral`, `informative`, `positive`, `warning`, `critical`, `magic`; varyantlar: `display`, `actionable`, `dismissible`.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Kök | padding 14 px (`x3_5`), gap 12 px (`x3`), radius `r2_5` (10), min yükseklik 50 px, tam genişlik, border yok | `Padding(14)`, `Row` gap 12, `BoxDecoration` radius 10, `ConstrainedBox(minHeight: 50)` | `Eşleşti` |
| Tipografi | t4 14/19; başlık bold 700, açıklama/link regular 400 | `SeedTypography.fromScale(4, weight: bold/regular)`, tone içerik rengi | `Eşleşti` |
| İkonlar | prefix/suffix 16 px (`x4`), tone rengiyle `IconTheme`; close ikonu 16 px; close hedef kutusu 40×40 (`x10`), radius `r2` (8) | `IconTheme` + sabit 16 px slot; close `SeedPressSurface` 40×40, `bgTransparent` → `bgTransparentPressed`; görsel sağ inset 2 px | `Eşleşti` |
| Ton renkleri | neutral / informative / positive / warning / critical: `bg.<tone>-weak` → basılı `bg.<tone>-weak-pressed`; içerik `fg.neutral` / `fg.<tone>-contrast`; magic: `fg.neutral` + kaynak gradyan | token eşlemesi; magic gradyan 88° için `LinearGradient` yaklaşımı: light `#FEF6F7 → #FEF0E7 (80%) → #F9F7F5`, dark `#2D252D → #3A312B (80%) → #333232`, basılı karşılıklarıyla | `Eşleşti (uyarlama)` |
| Varyantlar | display statik; actionable tıklanabilir + chevron; dismissible close button ile kapanır | `SeedPressSurface` actionable/dismissible kökte; `onTap` display'i actionable'a, `onDismiss`/`onClose` dismissible'a yükseltir; dismissible kendi içinde gizlenir | `Eşleşti (uyarlama)` |
| Link / odak | link underline, radius `r1` (4), focus ring 2 px `stroke.focus-ring` offset 2; geçiş `d3`/`easing` | `TextButton`/`InkWell` link + `CustomPaint` focus ring; underline offset 2 px Flutter tarafından desteklenmediği için düz underline | `Eşleşti (uyarlama)` |

Not: `SeedCallout` kaynak slot'larını (`title`, `description`, `content`/`child`, `prefixIcon`, `linkLabel`, `suffixIcon`, close ikonu) ve tone/variant durumlarını destekler; hover→pressed renk geçişi kökte ayrıca uygulanmadı (basma durumu vardır), kontrollü açık/kapalı prop'u yoktur. Testler: `test/seed_callout_test.dart`.

### 5.17 `SeedSnackbar`

Kaynak: `packages/rootage/components/snackbar.yaml` (ve close button spec'i), `packages/css/recipes/snackbar.css`, React Snackbar kaynakları, `docs/content/components/snackbar.mdx`. Varyantlar: `default`, `positive`, `critical`; stratejiler: `immediate`, `queued`.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Kök | zemin `bg.neutral-solid`, radius `r2` (8), min yükseklik 44 px, max genişlik 464 px, paddingX 10 px; giriş opacity 0 / scale 0.8 / `d3` (150 ms) / `enter`; çıkış opacity 0 / scale 0.8 / `d2` (100 ms) / `exit` | `SeedSnackbar` `Material`/`Container` + `AnimationController` 150/100 ms, `SeedMotion.enter`/`exit`, scale 0.8→1 ve opacity; azaltılmış harekette animasyon atlanır | `Eşleşti` |
| İçerik | paddingX 6 px, gap 10 px; mesaj `fg.on-neutral-solid` 14/19 regular; aksiyon `fg.brand` 14/19 bold, hedef paddingX 8 px / min yükseklik 44 px, focus radius `r1` (4) | `Padding(horizontal: 6)`, `Row` gap 2 px + aksiyon hedef paddingX 8 px, `SeedTypography.fromScale(4, weight: regular/bold)`, aksiyon `SeedPressSurface`/`InkWell` 44 px hedef ve ortalanmış metin; kök `Material(type: transparency)` overlay içinde varsayılan metin stilini (altı çizili fallback yerine tema stili) sağlar | `Eşleşti` |
| Prefix ikon | 24×24 px, sağ padding 2 px; positive `fg.positive` + check; critical `fg.critical` + error; default özel slot veya gizli | `IconTheme` 24 px; `Icons.check_circle`/`Icons.error` (design system SVG karşılıklarına yaklaşım) | `Eşleşti (uyarlama)` |
| Bölge | safe-area uyumlu sol/sağ/alt + 8 px padding, alt merkez hizalama, offset geçişi `d4` (200 ms) `easing` | `SeedSnackbarRegion` `MediaQuery` safe-area + 8 px; `AnimatedSlide`/offset `d4` `easing` | `Eşleşti` |
| Zamanlama / etkileşim | otomatik kapanma varsayılan 4000 ms, remove delay 200 ms; hover/basılı tutma/odakta duraklama; aksiyon tıklaması kapatır; ekran okuyucu için gizli kapatma butonu (varsayılan `닫기`); live-region semantiği | `timeout`, `removeDelay`, `pauseOnInteraction`, `SeedSnackbarController.dismiss`, `SeedSnackbarStrategy`, `showSeedSnackbar` overlay yöneticisi, `Semantics(liveRegion: true)` | `Eşleşti` |

`SeedSnackbar` API'si: `message`, `variant`, `prefixIcon`, `actionLabel`, `onAction`, `timeout`, `removeDelay`, `pauseOnInteraction`, `closeButtonLabel`, `semanticLabel`, `onClose`, `controller`; `SeedSnackbarRegion` (`child`, `offset`); `showSeedSnackbar(...)` yardımcısı (`strategy`, `useRootOverlay`, `onClose`, `timeout` vb.). Ertelenen kapsam: `SnackbarAvoidOverlap` çakışma takibi (bölge açık `offset` ile konumlanır), React kalıcı sağlayıcı bağlamı ve ayrı `:focus-visible` sezgisi. Testler: `test/seed_snackbar_test.dart`.

### 5.18 `SeedMenuSheet`

Kaynak: `packages/rootage/components/menu-sheet.yaml`, `menu-sheet-item.yaml`, `menu-sheet-close-button.yaml` (ve drawer/menu-item ortak token'ları), `packages/css/recipes/menu-sheet.css`, `menu-sheet-item.css`, `menu-sheet-close-button.css`, React MenuSheet kaynakları ve `docs/content/components/menu-sheet.mdx`.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Backdrop | `bg.overlay` (`#00000074`); kaynak backdrop giriş/çıkış `d2`/`d2` | `showSeedMenuSheet` `showModalBottomSheet` barrier rengi `bgOverlay`; barrier ve sheet ortak rota animasyonu (`d6`/`d4`) kullanır; kaynak backdrop süresi farkı ertelendi | `Kısmi` |
| Yüzey | `bg.layer-floating`, max genişlik 480 px, max yükseklik `min(0.9 × yükseklik, yükseklik − üst inset − klavye inset)`, paddingX 16 px, paddingTop 24 px (`x6`), paddingBottom 16 px + alt safe alan, üst köşe `r5` (20 px) | `SeedMenuSheet` `Material(color: bgLayerFloating)` + dairesel üst köşe 20; `maxWidth`/`maxHeightFraction` override; `d6` 300 ms `enterExpressive` giriş, `d4` 200 ms `exit` çıkış | `Eşleşti` |
| Header | Ortalanmış; gap 4 px (`x1`), paddingBottom 16 px (`x4`); başlık `t6` 18/24 bold `fg.neutral`; açıklama `t4` 14/19 regular `fg.neutral-muted` | `Semantics(header: true)` başlık; `typography.buttonLarge`/`fromScale(3)` ve token renkleri; başlık/açıklama ortalı | `Eşleşti` |
| Gruplar / liste | Liste gap 10 px (`x2_5`); grup radius `r4` (16); öğe ayırıcı 1 px `stroke.neutral-muted` (son hariç); ilk/son öğe dış köşeleri `r4` | `SeedMenuSheetGroup` `ClipRRect(r4)` + `Column`; `SeedMenuSheetItem` aralarında `Divider` 1 px `strokeNeutralMuted`; ilk/son öğelerde köşe kırpma | `Eşleşti` |
| Öğe | Zemin `bg.neutral-weak` → basılı/hover `bg.neutral-weak-pressed`; min yükseklik 52 px; paddingX 16 px, paddingY 14 px; gap 14 px; içerik gap 2 px; prefix ikon 22 px tone rengi; başlık `t5` 16/22 regular (neutral `fg.neutral`, critical `fg.critical`); açıklama `t3` 13/18 medium `fg.neutral-subtle`; basma ölçeği yalnız içerikte (`scaleForSize`) | `SeedMenuSheetItem` `SeedPressSurface` + `scaleOnPress`/içerik ölçekleme; prefix ikon `IconTheme`; metin stilleri `t5`/`t3`; `tone` neutral/critical | `Eşleşti` |
| Close button | Footer paddingTop 10 px; zemin `bg.neutral-weak` → pressed/hover `bg.neutral-weak-pressed`; min yükseklik 52 px; paddingX 20 px, paddingY 14 px; radius `r3` (12); etiket `t5` 16/22 medium `fg.neutral`; varsayılan görünür etiket `닫기`; kendi üzerinde basma ölçeği | `_SeedMenuSheetCloseButton` `SeedPressSurface`; footer yoksa ve `showCloseButton` true ise otomatik footer; `closeButtonLabel`, `closeButtonSemanticLabel`, `onClose` | `Eşleşti` |
| Handle (opsiyonel) | `bottom-sheet-handle.yaml` (kullanıcı isteğiyle menu sheet'e eklendi): 36×4 px görsel, üstten 6 px, ortada, `palette.gray-400` → basılı/hover `palette.gray-500`, renk geçişi `d3`/`easing`; 44×44 px hedef alan | `showHandle: true` → `Stack` içinde üstte ortalanmış 44×44 `Listener`/`MouseRegion` hedef alanı + 36×4 px `AnimatedContainer`; varsayılan `false` | `Eşleşti (uyarlama)` |

`SeedMenuSheet` API'si: `title`, `description`, `groups`, `labelAlign` (`left`/`center`), `showHandle` (varsayılan false), `showCloseButton` (varsayılan true), `closeButtonLabel` (`닫기`), `closeButtonSemanticLabel`, `onClose`, `footer`, `semanticLabel`, `maxWidth` (480), `maxHeightFraction` (0.9), `backgroundColor`. `SeedMenuSheetGroup({children, labelAlign})`; `SeedMenuSheetItem({label, description, prefixIcon, tone, labelAlign, onTap, enabled, selected, semanticLabel, focusNode, autofocus})`; `showSeedMenuSheet<T>({context, builder, ...})` aynı slot argümanlarıyla veya builder ile açma sağlar; `showHandle: true` handle'ı gösterir. Testler: `test/seed_menu_sheet_test.dart`.

Ertelenen / uyarlama notları: `SeedMenuSheetItem` kaynak spec'inde suffix ikon veya görsel disabled/selected durumu tanımlı değildir; `enabled: false` `menu-item` içindeki `fgDisabled` token'ını kullanır, `selected` yalnız semantiktir. Öğe odak halkası `SeedPressSurface` ile 2 px dışarıda çizilir (kaynak inset 2 px outline yerine). design system SVG ikonları paketlenmedi; `prefixIcon` çağıran tarafından verilir. Header üst padding'i rootage/drawer CSS'ine göre 24 px'tir (drawer dışı CSS fallback 16 px).

### 5.19 `SeedAppBar`

Kaynak: `packages/rootage/components/top-navigation.yaml`, `top-navigation-icon-button.yaml`, `top-navigation-text-button.yaml`, `packages/qvism-preset/src/stackflow/app-bar.ts`, `packages/css/recipes/app-bar.css`, `app-bar-main.css`, `packages/stackflow/src/components/AppBar` ve `docs/content/lynx/components/app-bar.mdx`. kaynaktaki Top Navigation / App Bar bileşeninin Flutter `PreferredSizeWidget` karşılığıdır.

| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Kök / güvenli alan | Yükseklik 56 px + üst safe-area; yatay padding rootage `x1_5` (6 px) + sol/sağ safe-area; layer zemini kaynakta `bg.layer-default`; transparent zemin şeffaf | `PreferredSizeWidget` (`preferredSize.height` 56); gerçek yükseklik `MediaQuery.padding.top` eklenerek 56 + üst inset; yatay `safe-left/right + 6`; `Material(transparency)` + `Semantics(container)`; durum çubuğu `AnnotatedRegion<SystemUiOverlayStyle>` (layer açık/koyu parlaklıktan, transparent daima light); kullanıcı geri bildirimiyle layer zemini sayfa arkaplanıyla aynı `bgLayerFloating` token'ını kullanır | `Eşleşti (uyarlama)` |
| Tema / yerleşim | `cupertino`: başlık yatay ortada, `titleMinGap` `x2` (8 px); `android`: başlık solda, `main.paddingLeft` `x1_5` (6 px); sol/sağ slotlar | `SeedAppBarTheme?` verilmezse platforma göre seçilir (`TargetPlatform.android` → android, diğerleri cupertino); `CustomMultiChildLayout` başlığı cupertino'da `max(sol, sağ) + 8` simetrik alanla ortalar, android'de sol slot + 6 px sonrasına yaslar; title/subtitle/maxLines 1/ellipsis | `Eşleşti` |
| Tipografi | titleOnly `t6` 18/24 bold; withSubtitle `t5` 16/22 bold + alt başlık `t2` 12/16 regular; ölçek 1.0–1.2 clamp; layer başlık `fg.neutral`, alt başlık `fg.neutral-muted`; transparent ikisi `palette.static-white` | `SeedTypography.fromScale(6/5/2)` + `MediaQuery.withClampedTextScaling(1.0, 1.2)`; alt başlık varlığında otomatik withSubtitle; token renkleri | `Eşleşti` |
| Gradient | Yalnız `tone=transparent` ve `gradient=true`: `#00000059` → `#00000000`, `bleedBottom` `x5` (20 px) | `Stack(clipBehavior: Clip.none)` içinde bar yüksekliği + 20 px uzayan `LinearGradient`; `gradient=true` layer tonunda yok sayılır | `Eşleşti (uyarlama)` |
| Icon button | 44×44 px hedef, radius `r2` (8), şeffaf → pressed `bg.transparent-pressed`, ikon 24 px; layer `fg.neutral`, transparent `palette.static-white`; disabled `fg.disabled`; basma ölçeği kapsamı self | `SeedAppBarIconButton` `SeedPressSurface` 44×44 + `IconTheme` 24 px; disabled'da ölçek/tıklama ve basılı renk yok; `SeedPressSurface` dinamik 2 px ölçek formülü | `Eşleşti (uyarlama)` |
| Text button | Yükseklik 44 px, paddingX `x2_5` (10 px), radius `r2` (8), etiket `t5` 16/22 medium, ölçek clamp 1.0–1.2; cupertino `maxWidth` 96 px + ellipsis; pressed `bg.transparent-pressed`; layer `fg.neutral`, transparent `palette.static-white`, disabled `fg.disabled` | `SeedAppBarTextButton` `SeedPressSurface` + ortalanmış etiket; cupertino'da `ConstrainedBox(maxWidth: 96)`, android'de serbest; slotlarda `Flexible` ile taşma önlenir | `Eşleşti` |
| Geri / kapat butonları | Varsayılan ikonlar chevron-left ve close; varsayılan erişilebilirlik etiketleri `뒤로` / `닫기`; stackflow geri butonu navigasyon pop çağrısı yapar | `SeedAppBarBackButton` / `SeedAppBarCloseButton` `Icons.chevron_left` / `Icons.close`; `onPressed` verilmezse `Navigator.maybePop(context)` çağrılır; ikon ve etiket override edilebilir | `Eşleşti (uyarlama)` |

`SeedAppBar` API'si: `title`, `subtitle`, `leading`, `actions`, `theme`, `tone`, `gradient`, `height`, `backgroundColor`, `semanticLabel`, `systemOverlayStyle`; `SeedAppBarIconButton` (`icon`, `onPressed`, `enabled`, `semanticLabel`, `focusNode`, `autofocus`), `SeedAppBarTextButton` (`label`, `onPressed`, `enabled`, `semanticLabel`, `focusNode`, `autofocus`), `SeedAppBarBackButton` ve `SeedAppBarCloseButton` (`onPressed`, `enabled`, `icon`, `semanticLabel`, `focusNode`, `autofocus`). Testler: `test/seed_app_bar_test.dart`.

Uyarlama notları: Stackflow geçiş animasyonları / AppScreen katmanı bu widget'a dahil değildir; gradient 20 px alt taşması `Stack(clipBehavior: Clip.none)` ile çizilir, üst ebeveyn kırpıyorsa kırpılır. `SeedPressSurface` odak halkası kaynak app-bar CSS'indeki inset outline yerine 2 px dışarıda çizilir. design system monochrome SVG ikonları paketlenmedi; geri/kapat için Material yaklaşımı (`Icons.chevron_left`, `Icons.close`), özel ikonlar için `icon` slotu kullanılır. Geri ve kapat butonlarında `onPressed` verilmezse rotayı kapatmak için `Navigator.maybePop` çağrılır. Layer tonlu app bar zemini, sayfa arkaplanıyla kesintisiz uyum için `bgLayerFloating` kullanır (`backgroundColor` ile override edilebilir).


### 5.20 `SeedList` / `SeedListItem` / `SeedListHeader`
Kaynak: `packages/rootage/components/list.yaml`, `list-item.yaml`, `list-header.yaml`, `packages/css/recipes/list-item.css`, `list-header.css` ve React List kaynakları. API: `SeedList`, `SeedListItem`, `SeedListHeader`, `SeedListItemAlign`, `SeedListScaleScope`, `SeedListHeaderVariant`. Testler: `test/seed_list_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Başlık / öğe yapısı | `list-header` mediumWeak/boldSolid varyantları; öğede title, description, prefix/suffix, trailing, detail, tıklanabilir ve seçili durumlar; `content`/`root` ölçek kapsamı | `SeedListHeader` iki varyant ve slotlar; `SeedListItem` zengin metin/ikon/aksiyon slotları, `highlighted`/`selected`/`enabled`, `SeedPressSurface` basma ölçeği ve haptic | `Eşleşti` |
| Tipografi / renkler | t2–t6 ölçekleri, `fg.neutral`, `fg.neutral-muted`, `fg.neutral-subtle`, `bg.neutral-weak` etkileşimleri | `SeedTypography.fromScale` ve tema token renkleri; koyu/açık tema uyumlu | `Eşleşti` |
| Uyarlama | React liste öğeleri DOM tabanlıdır | Odak, semantik ve basma durumları Flutter `SeedPressSurface`/`Semantics` ile sağlandı; design system SVG ikonları paketlenmedi | `Eşleşti (uyarlama)` |

### 5.21 `SeedBottomNavigation`
Kaynak: `docs/content/components/bottom-navigation.mdx` ve örnekleri; referans `rootage`/`css` recipe listesinde bottom-navigation tanımı yok. API: `SeedBottomNavigation`, `SeedBottomNavigationItem`, `SeedBottomNavigationBadge`, `SeedBottomNavigationBadgeSize`. Testler: `test/seed_bottom_navigation_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Yerleşim | Doküman/örneklerden türetilen 56 px öğe yüksekliği, 24 px ikon, 4 px ikon-metin aralığı, 13/18 `t3` etiket, 480 px maksimum genişlik, üst `stroke.neutral-muted` ayırıcı | `SeedBottomNavigation`, güvenli alan, 480 px içerik sınırı, `bgLayer` + üst ayırıcı, seçili/seçilisiz ikon ve etiket | `Eşleşti (uyarlama)` |
| Etkileşim / rozet | Kontrollü/kontrolsüz seçim, disabled öğeler; küçük/büyük/özel rozetler, `99+` taşması ve sıfırda gizleme | `SeedBottomNavigationBadge`, `SeedPressSurface` odak halkası ve haptic, semantik etiket | `Eşleşti (uyarlama)` |
| Ertelenen | Kaydırmalı carousel içerikleri, global ortada compose butonu, gelişmiş panel entegrasyonları | Bu ailenin kapsamı dışında bırakıldı | `Ertelendi` |

### 5.22 `SeedTabs` / `SeedTabList` / `SeedTab`
Kaynak: `packages/rootage/components/tab.yaml`, `tablist.yaml`, `chip-tablist.yaml`, `chip.yaml`, `packages/css/recipes/tabs.css`, `chip-tabs.css` ve React Tabs kaynakları. API: `SeedTabs`, `SeedTabList`, `SeedTab`, `SeedTabsVariant`, `SeedTabsChipVariant`, `SeedTabsSize`, `SeedTabsTriggerLayout`, `SeedTabsTone`. Testler: `test/seed_tabs_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Varyantlar | line fill/hug, small/medium; chip medium/large, neutralSolid/neutralOutline | `SeedTabsVariant.line` ve `.chip`, boyut/yerleşim/ton enumları, `layer`/`transparent` ton | `Eşleşti` |
| Gösterge / hareket | Kaynak indicator ölçü ve renkleri; geçiş `SeedMotion.d4`, azaltılmış harekette anlık | `AnimationController` + `SeedMotion.d4`, seçili sekme otomatik kaydırma, yatay kaydırma | `Eşleşti` |
| Etkileşim | Sekme seçimi, disabled, rozet/nokta, klavye gezinme | Kontrollü/kontrolsüz değer, roving focus, ok/Home/End tuşları, semantik ve haptic | `Eşleşti` |

### 5.23 `SeedAccordion` / `SeedAccordionItem`
Kaynak: `packages/rootage/components/accordion.yaml`, `accordion-item.yaml`, `packages/css/recipes/accordion.css` ve React Accordion kaynakları. API: `SeedAccordion`, `SeedAccordionItem`, `SeedAccordionVariant`, `SeedAccordionSize`. Testler: `test/seed_accordion_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Varyant / boyut | inline ve separated; medium/large/responsive boyutları | Her iki varyant, üç boyut ve responsive breakpoint değerleri | `Eşleşti` |
| Açılma davranışı | Kontrollü/kontrolsüz değerler, tekli veya çoklu açılma, disabled öğeler | `values`/`defaultValues`, `multiple`, `onValuesChange`, disabled öğe filtreleme | `Eşleşti` |
| Erişilebilirlik | Başlık/öğe semantiği ve klavye ile açma-kapama | `Semantics(button/expanded)`, Enter/Space, odak halkası, azaltılmış hareket, haptic | `Eşleşti` |

### 5.24 `SeedTagGroup` / `SeedTagGroupItem`
Kaynak: `packages/rootage/components/tag-group.yaml`, `tag-group-item.yaml`, `packages/css/recipes/tag-group.css`, `tag-group-item.css` ve React TagGroup kaynakları. API: `SeedTagGroup`, `SeedTagGroupItem`, `SeedTagGroupSize`, `SeedTagGroupWeight`, `SeedTagGroupTone`. Testler: `test/seed_tag_group_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Ölçek / ton | t2/t3/t4 boyutları, regular/bold ağırlık, neutralSubtle/neutral/brand tonları, ayırıcı metin | Tüm enum kombinasyonları, `separator` ve `truncate`, `SeedTypography` ölçekleri | `Eşleşti` |
| Öğe etkileşimi | Prefix/suffix ikon, tıklama, kaldırma, seçili/disabled durumları | `SeedTagGroupItem` slotları, `onTap`/`onRemove`, semantik kaldırma etiketi | `Eşleşti` |
| Uyarlama | Metin ve ikon dizilimi CSS flex tabanlıdır | Flutter `Wrap`/`Flex` ve `TextOverflow.ellipsis`; design system SVG ikonları yerine çağıran ikon slotu | `Eşleşti (uyarlama)` |

### 5.25 `SeedAlertDialog` / `showSeedAlertDialog`
Kaynak: `packages/rootage/components/alert-dialog.yaml`, `packages/css/recipes/alert-dialog.css` ve React AlertDialog kaynakları. API: `SeedAlertDialog`, `SeedAlertDialogActionsLayout`, `showSeedAlertDialog`. Testler: `test/seed_alert_dialog_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Yüzey / ölçüler | Maksimum 272 px genişlik, x32/y64 kenar boşluğu, radius `r5`, header/footer kaynak padding/boşlukları, scrollable overflow | `showSeedAlertDialog` özel `PopupRoute` ve `SeedAlertDialog` ortalanmış yüzey + `SingleChildScrollView` | `Eşleşti` |
| Aksiyonlar | Otomatik yatay/çok satırlı dikey düzen; uzun etikette satır kırma; Escape ve barrier varsayılan kapalı | `SeedAlertDialogActionsLayout` auto/horizontal/vertical ve özel render layout; Escape kapatma, barrier dismiss varsayılan false | `Eşleşti (uyarlama)` |
| Erişilebilirlik / hareket | `alertDialog` rolü, skip/reduced motion, odak yönetimi | `Semantics(role: alertDialog)`, azaltılmış harekette animasyon atlama, ilk odak | `Eşleşti` |
| Uyarlama | `content`/`child` özel başlık-gövde içeriğidir; kaynak özel alert içeriğini önermez | Flutter `PopupRoute`, aksiyon ölçümünde test font toleransı ve özel layout delegate | `Eşleşti (uyarlama)` |

### 5.26 `SeedHelpBubble` / `SeedHelpBubbleController`
Kaynak: `packages/rootage/components/help-bubble.yaml`, `popover-close-button.yaml`, `packages/css/recipes/help-bubble.css` ve React HelpBubble kaynakları. API: `SeedHelpBubble`, `SeedHelpBubblePlacement`, `SeedHelpBubbleController`. Testler: `test/seed_help_bubble_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Konumlandırma | 12 yerleşim, tetik/çapa modu, ok (arrow) hizalama ve clamp, flip, maksimum genişlik 280 px | `OverlayEntry` + `MultiChildLayoutDelegate`, 12 placement, gutter/overflow padding, ok boyacısı | `Eşleşti` |
| Yüzey / içerik | Kaynak padding, tipografi, renkler ve 38×38 hedefli 14 px kapatma butonu | `SeedTypography`, tema token renkleri, `SeedPressSurface` kapatma butonu | `Eşleşti` |
| Açık/kapalı | Kontrollü/kontrolsüz/controller, dış tıklama, Escape, autofocus, giriş/çıkış animasyonu | `open`/`defaultOpen`/controller, dış tıklama ve Escape kapatma, `SeedMotion` + azaltılmış hareket, `dialog`/expanded semantik | `Eşleşti (uyarlama)` |
| Uyarlama | Kaynak deklaratif anchored bileşendir | Zorunlu `showSeedHelpBubble` yardımcısı eklenmedi; overlay tabanlı deklaratif kullanım | `Eşleşti (uyarlama)` |

### 5.27 `SeedMenu` / `SeedMenuGroup` / `SeedMenuItem` / `showSeedMenu`
Kaynak: `packages/rootage/components/menu-item.yaml`, `packages/css/recipes/menu-item.css`, React Menu kaynakları ve `docs/content/components/menu.mdx`. API: `SeedMenu`, `SeedMenuGroup`, `SeedMenuGroupLabel`, `SeedMenuItem`, `showSeedMenu`, `SeedMenuSize`, `SeedMenuTone`, `SeedMenuPlacement`, `SeedMenuOpenChangeReason`, `SeedMenuOpenChangeCallback`. Testler: `test/seed_menu_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Yerleşim / yüzey | small/medium/responsive (240/200 px, 1280 px breakpoint), grup etiketi/ayırıcı, neutral/critical tonlar, 8 px gutter ve 480 px maksimum yükseklik | `SeedMenu` paneli, grup/öğe yapısı, kaydırma, akıllı flip/shift | `Eşleşti (uyarlama)` |
| Etkileşim | Klavye ok/Home/End/Escape, dış tıklama/trigger kapatma, controlled/uncontrolled açık durum; `showSeedMenu<T>` değer döndürme | Tüm gezinme ve kapatma nedenleri, `SeedPressSurface` hover/press, odak semantiği, giriş/çıkış animasyonu ve azaltılmış hareket | `Eşleşti` |
| Kısmi / ertelenen | Typeahead eklendi; iç içe alt menü/cascade kapatma yok; `selected` yalnız semantik (kaynak recipe görsel seçili stil tanımlamaz) | Klavye/fare odak yönetimi, global Escape, diakritik-duyarsız typeahead ve `TapRegion` dış tıklama eklendi; `cascadeDismiss` neden enumunda korunur; iç içe alt menü ertelendi | `Kısmi` |

### 5.28 `SeedNotificationBadge`
Kaynak: `packages/rootage/components/notification-badge.yaml`, `packages/css/recipes/notification-badge.css` ve React NotificationBadge kaynakları. API: `SeedNotificationBadge`, `SeedNotificationBadgeSize`, `SeedNotificationBadgeTone`. Testler: `test/seed_notification_badge_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Ölçüler | 6 px nokta; büyük varyant minimum 18 px pill, marka renkleri, 11 px/15 px bold etiket | Küçük/büyük boyutlar, marka tonu, koyu/açık tema tokenları | `Eşleşti` |
| Metin / sayı | Kaynak açık etiket kabul eder; doküman kuralı 4 karakter (`.` dahil `+`), sıfırda gizleme | `count`/`maxCount` (varsayılan 999) biçimlendirmesi (`99+`, `999+`), özel etiket ve semantik | `Eşleşti (uyarlama)` |
| Ton | Kaynakta yalnız brand tonu tanımlıdır | Ek ton uydurulmadı; `SeedNotificationBadgeTone.brand` API tutarlılığı için sunuldu | `Eşleşti (uyarlama)` |

### 5.29 `SeedField` / `SeedFieldLabel`
Kaynak: `packages/rootage/components/field.yaml`, `field-label.yaml`, `packages/css/recipes/field.css`, `field-label.css` ve React Field kaynakları. API: `SeedField`, `SeedFieldLabel`. Testler: `test/seed_field_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Etiket / başlık | Label, isteğe bağlı zorunlu göstergesi, header suffix, açıklama ve ikon | `SeedFieldLabel` ve `SeedField` header slotları; `required`/`showRequiredIndicator` özel boyacı göstergesi | `Eşleşti` |
| Durumlar | Açıklama, hata mesajı, karakter sayacı, invalid/disabled/read-only durumları | `description`, `errorMessage`, `characterCount`/`maxCharacterCount`, `invalid`, `disabled`, `readOnly` token renkleri | `Eşleşti` |
| Erişilebilirlik | Etiket ve açıklama/hata ilişkisi; zorunlu alan semantiği | `Semantics` etiketleri, `labelSemanticLabel`, hata/açıklama görünür durumu | `Eşleşti` |

### 5.30 `SeedInputButton`
Kaynak: `packages/rootage/components/input-button.yaml`, `packages/css/recipes/input-button.css` ve React InputButton kaynakları. API: `SeedInputButton`, `SeedInputButtonSize`. Testler: `test/seed_input_button_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Varyant / ölçü | large, medium, responsive; kaynak input benzeri yüzey, yükseklik, padding, radius ve tipografi | `SeedInputButton` kaynak metrikleri, placeholder/value/child, prefix/suffix ikon ve slotlar | `Eşleşti` |
| Durumlar | enabled, readOnly, invalid, focus; temizleme butonu | `onPressed`, `onClear`, `showClearButton`, odak halkası, `SeedPressSurface` etkileşimi | `Eşleşti` |
| Uyarlama | DOM form/input değildir; değer ve aksiyon slot tabanlıdır | Değer metni/çocuk widget ile verilir, temizleme ayrı callback; design system ikonları çağıran slotundan | `Eşleşti (uyarlama)` |

### 5.31 `SeedSearchBar`
Kaynak: `packages/css/recipes/search-input.css` ve React SearchInput/SearchBar kaynakları, `docs/content/components/search-input.mdx`. API: `SeedSearchBar`. Testler: `test/seed_search_bar_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Alan / kontroller | Arama ikonu, placeholder, değer, geri kapatma/seçenekleri, temizleme, gönderme; controlled/uncontrolled değer | `controller`/`initialValue`, `onChanged`, `onSubmitted`, `onClear`, `showBackButton`, `onClose`, `enabled`/`readOnly` | `Eşleşti` |
| Etkileşim / erişilebilirlik | Odak, klavye `search` aksiyonu, temizleme ve geri butonu semantiği; blur-on-submit | `FocusNode`, `TextInputAction.search`, özel semantik etiketler, `onTapOutside`, `maxLength`, `inputFormatters` | `Eşleşti` |
| Uyarlama | Kaynak React input sarmalayıcısıdır | Flutter `TextField` tabanlı, `SeedTypography`/tema renkleri; design system SVG ikonları için Material yaklaşımı ve özel ikon slotları | `Eşleşti (uyarlama)` |

### 5.32 `SeedSelect` / `SeedSelectTrigger` / `SeedSelectItem`
Kaynak: `packages/rootage/components/select.yaml`, `select-trigger.yaml`, `select-item.yaml`, `packages/css/recipes/select.css`, `select-trigger.css`, `select-item.css` ve React Select kaynakları. API: `SeedSelect`, `SeedSelectTrigger`, `SeedSelectItem`, `SeedSelectGroup`, `SeedSelectSize`, `SeedSelectPlacement`. Testler: `test/seed_select_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Trigger | large/medium boyutlar; placeholder/değer/etiket/açıklama/hata, invalid, disabled, read-only; focus ring, radius ve `s3` gölge | `SeedSelectTrigger` tüm durumlar, `IconTheme`, `SeedTypography`, `SeedPressSurface` odak/press | `Eşleşti` |
| Açılır panel | Trigger genişliğinde overlay, 480 px max yükseklik, gutter, üst/alt flip, giriş/çıkış scale+opacity | Flutter `Overlay`/composited follower; güvenli alan clamp, flip, gölge, azaltılmış hareket; grup başlığı/ayırıcı | `Eşleşti (uyarlama)` |
| Seçim / klavye | Tekli/çoklu değer, controlled/uncontrolled açık ve değer; ok/Home/End/Enter/Space/Escape/Tab, typeahead, disabled öğe atlama | `values`/`onValuesChange`, `formatValue`, seçili checkmark, açık/kapalı typeahead, semantik expanded/selectable | `Eşleşti` |
| Uyarlama | Floating-ui konumlandırma ve gizli native `<select>` formu | Flutter overlay geometrisi kaynak ölçülerini korur; native form entegrasyonu uygulanabilir değil, arama/Combobox UI kaynakta yok | `Eşleşti (uyarlama)` |

### 5.33 `SeedSelectBox` / `SeedSelectBoxGroup`
Kaynak: `packages/rootage/components/select-box.yaml`, `select-box-group.yaml`, `select-box-checkmark.yaml`, `packages/css/recipes/select-box.css`, `select-box-group.css`, `select-box-checkmark.css`. API: `SeedSelectBox`, `SeedSelectBoxGroup`, `SeedSelectBoxCheckmark`, `SeedSelectBoxMode`, `SeedSelectBoxLayout`, `SeedSelectBoxControl`, `SeedSelectBoxFooterVisibility`. Testler: `test/seed_select_box_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Seçim modları | single, multiple, check; yatay/dikey yerleşim; checkmark/radiomark/none kontrolü | `SeedSelectBoxMode`, `layout`, `control`, `onSelectedChange`; `SeedSelectBoxCheckmark` özel boyacısı | `Eşleşti` |
| Grup / footer | Grup başlığı ve seçili/seçilisiz footer görünürlük kuralları | `SeedSelectBoxGroup` seçim durumu paylaşımı, `footerVisibility` ve footer slotu | `Eşleşti` |
| Erişilebilirlik | Seçim durumu ve disabled semantiği, klavye/odak davranışı | `Semantics(selected/checked/disabled)`, Enter/Space, odak halkası, haptic ve press durumu | `Eşleşti` |

### 5.34 `SeedSegmentedControl`
Kaynak: `packages/rootage/components/segmented-control.yaml`, `segmented-control-item.yaml`, `segmented-control-indicator.yaml`, `packages/css/recipes/segmented-control.css` ve React SegmentedControl kaynakları. API: `SeedSegmentedControl`, `SeedSegmentedControlItem`. Testler: `test/seed_segmented_control_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Yerleşim / ölçü | 34 px öğe yüksekliği, 86 px minimum segment genişliği, 16 px bold etiket, kaynak radius/renkleri (kaynakta ek boyut varyantı yok) | Tek kaynak ölçü; eşit genişlik, özel çocuk içeriği, disabled öğe | `Eşleşti` |
| Gösterge / hareket | Seçili indicator animasyonu `d4`, azaltılmış harekette anlık | `SeedMotion.d4` + `AnimationController`; indicator `ClipRRect` | `Eşleşti` |
| Etkileşim | Kontrollü/kontrolsüz değer, ok tuşu gezinme, Enter/Space, haptic ve semantik | `values`/`onValuesChange`, roving focus, `Semantics(selected/inMutuallyExclusiveGroup)` | `Eşleşti` |

### 5.35 `SeedSegmentedTextInput`
Kaynak: `packages/rootage/components/segmented-text-input.yaml`, `packages/css/recipes/segmented-text-input.css` ve React SegmentedTextInput kaynakları. API: `SeedSegmentedTextInput`, `SeedSegmentedTextInputSegment`, `SeedSegmentedTextInputSeparator`, `SeedSegmentedTextInputSuffix`, `SeedSegmentedTextInputDots`, `SeedSegmentedTextInputSize`, `SeedSegmentedTextInputSizing`, `SeedSegmentedTextInputAlign`. Testler: `test/seed_segmented_text_input_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Yapı / ölçü | large/medium ölçüler, fit/fill boyutlandırma, hizalama, statik segment/ayırıcı/suffix/dots slotları | Tüm slot widgetları, `SeedTypography` ve tema tokenları; maskeli nokta görünümü | `Eşleşti` |
| Değer / giriş | Controlled/uncontrolled `List<String>` değerler; rakam/özel normalizasyon, otomatik ilerleme, yapıştırma dağıtımı, doğum tarihi autofill normalize, backspace/ok gezinme, maskeli caret clamp | Değer listesi yönetimi, segment kayıt/odak sistemi, giriş filtreleri; statik segmentler değer ve semantikten hariç | `Eşleşti` |
| Form durumları | enabled/focused/invalid/disabled/read-only, başlık/alt metin, zorunlu göstergesi | `Semantics`, hata/açıklama slotları, özel zorunlu boyacı, `TextField` odak durumu | `Eşleşti (uyarlama)` |
| Uyarlama | React bileşik slot yapısı `SeedField` ortak widget'ına dayanır | Mevcut `SeedTextField` header/footer deseni kullanıldı; design system ikonları yok | `Eşleşti (uyarlama)` |

### 5.36 `SeedSlider`
Kaynak: `packages/rootage/components/slider.yaml`, `slider-thumb.yaml`, `slider-tick.yaml`, `packages/css/recipes/slider.css` ve React Slider kaynakları. API: `SeedSlider`, `SeedSliderMarker`, `SeedSliderTickWeight`, `SeedSliderValueIndicatorTrigger`, `SeedSliderMarkerAlign`. Testler: `test/seed_slider_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Değer / aralık | Tek ve çoklu thumb, min/max/step, `allowedValues`, minimum thumb aralığı, tik ve marker'lar | `values`/`defaultValues`, `minStepsBetweenThumbs`, `ticks`/`tickWeight`, `markers`/`markerAlign`, `onValuesCommit` | `Eşleşti` |
| Yerleşim / gösterge | Yatay track, fill, thumb ölçeği, değer balonu ve sticky clamp, RTL yönü | `SeedSlider` özel layout delegeleri, `Directionality`, balon tetikleyici `auto/hover/active`, `hideRange`/`hideValueIndicator` | `Eşleşti` |
| Etkileşim | Sürükleme, tap-jump, gecikmeli track sürükleme, klavye, semantik artır/azalt, haptic | `jumpMultiplier`, `dragStartDelayInMilliseconds`, ok/Page tuşları, `Semantics`, `SeedHaptics.selection`, azaltılmış hareket | `Eşleşti (uyarlama)` |
| Uyarlama | Custom indicator slotu React'ta etiket döndürür | `Widget Function(double value, int thumbIndex)`, RTL ortam `Directionality` ile | `Eşleşti (uyarlama)` |

### 5.37 `SeedQuantityPicker`
Kaynak: `packages/rootage/components/quantity-picker.yaml`, `quantity-picker-button.yaml`, `packages/css/recipes/quantity-picker.css` ve React QuantityPicker kaynakları. API: `SeedQuantityPicker`, `SeedQuantityPickerSize`, `SeedQuantityPickerLayout`. Testler: `test/seed_quantity_picker_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Ölçü / düzen | small/medium/large boyutlar, hug/fill yerleşim, min/max/step, değer metni | `SeedQuantityPicker` kaynak metrikleri, `getValueText`, azaltma/artırma butonları; `hug` sıkı kısıtlarda içerik genişliğinde kalır, `fill` doldurur | `Eşleşti` |
| Durumlar | disabled, invalid, read-only, loading, removable; ayrı decrement/increment loading | `loading`/`decrementLoading`/`incrementLoading`, `removable`/`onRemove`, disabled semantiği | `Eşleşti` |
| Etkileşim | Buton haptic/press durumu, odak ve klavye | `SeedPressSurface`, `SeedHaptics.selection`, odak node'ları, semantik etiket override | `Eşleşti (uyarlama)` |
| Uyarlama | Loading durumunda focus retention/aria-busy ayrıntısı React'a özgüdür | Flutter'da loading/decrement/increment durumları etkileşimi bloklar ve disabled semantiği verir | `Eşleşti (uyarlama)` |

### 5.38 `SeedDatePicker` / `SeedDateRangePicker`
Kaynak: `packages/rootage/components/date-picker.yaml`, `packages/css/recipes/date-picker.css` ve React DatePicker kaynakları. API: `SeedDatePicker`, `SeedDateRangePicker`, `SeedDateRange`, `SeedDatePickerCellData`, `SeedDatePickerLabels`, `SeedDatePickerVisibleRange`, `SeedDatePickerSelectionMode`, `showSeedDatePicker`, `showSeedDateRangePicker`, tarih yardımcıları (`seedDateOnly`, `seedDateKey`, `seedCompareDates`, `seedIsSameDate`, `seedDateOnOrAfter`, `seedDateOnOrBefore`, `seedExcludeDates`). Testler: `test/seed_date_picker_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Takvim / seçim | Tekli ve aralık seçimi, ay/iki ay/hafta/iki hafta görünümleri, min/max, devre dışı tarihler, `rangeStartReadOnly` | Kontrollü/kontrolsüz değer ve görünüm, `dateEnabled`, `disabled`/`readOnly`, ay/yıl wheel seçici, geçiş animasyonu | `Eşleşti` |
| Klavye / erişilebilirlik | Roving grid odağı, ok/Home/End/PageUp/PageDown/Enter/Space/Escape, semantik etiketler | Tüm gezinme tuşları, `Semantics`, `SeedHaptics.selection`, azaltılmış hareket, RTL ok/gezinme ikonları | `Eşleşti` |
| Dialog yardımcıları | Modal date picker/range dialog; onay geçerli seçim tamamlanana kadar kapalı | `showSeedDatePicker` / `showSeedDateRangePicker` `Dialog` tabanlı, onay butonu doğrulaması | `Eşleşti (uyarlama)` |
| Sheet yerleşimi | Mobil formda input alanından açılan alt sheet; sheet içi seçim butonuyla onay, başlık/açıklama, handle ve kapatma butonu | `showSeedDatePickerSheet` / `showSeedDateRangePickerSheet`; `showSeedBottomSheet` tabanlı `bgLayerFloating`, `r6` üst köşe, handle, kapatma, iptal/seç butonları ve eksik aralıkta devre dışı onay | `Eşleşti (uyarlama)` |
| Ertelenen | Çoklu seçim, `continuous` görünüm, popover sarmalayıcısı, aralık gün sayısı kısıt yardımcıları, tam RTL grid aynalama, wheel sürükle-tık seçimi | Kapsam dışı bırakıldı; ay/yıl wheel kaydırma ve tuşlarla çalışır | `Ertelendi` |

### 5.39 `SeedTimePicker`
Kaynak: `packages/rootage/components/time-picker.yaml`, `wheel-picker.yaml`, `packages/css/recipes/time-picker.css` ve React TimePicker kaynakları. API: `SeedTimePicker`. Testler: `test/seed_time_picker_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Değer / biçim | ÖÖ/ÖS, saat, dakika kolonları; 12 saatlik biçim, yerelleştirilmiş etiketler | Flutter `TimeOfDay` değeri, 12/24 saat formatı, yerel varsayılanlar (`ko`/`ja`/`en`), `minuteStep`, `minTime`/`maxTime` clamp | `Eşleşti (uyarlama)` |
| Yerleşim / etkileşim | Wheel seçim kolonları, seçim bandı, scroll fog, klavye/semantik artır-azalt, haptic | `SeedTimePicker` + `SeedWheelPicker`, 12 saat sınırında periyot geçişi, `Semantics`, selection haptic | `Eşleşti` |
| Uyarlama | React `TimePickerValue` tipi kullanır; trigger/popover/sheet yerleşimleri kompozisyon sorumluluğundadır | `TimeOfDay` tercih edildi; 24 saat ve min/max kısıtları kaynak dışı ek olarak eklendi | `Eşleşti (uyarlama)` |

### 5.40 `SeedWheelPicker`
Kaynak: `packages/rootage/components/wheel-picker.yaml`, `packages/css/recipes/wheel-picker.css` ve React WheelPicker kaynakları. API: `SeedWheelPicker`, `SeedWheelPickerController`, `SeedWheelPickerOption`, `SeedWheelPickerColumn`, `SeedWheelPickerSize`, `SeedWheelPickerValueChangeBehavior`, `SeedWheelPickerIndexChangeCallback`. Testler: `test/seed_wheel_picker_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Kolon / döngü | small/medium boyutlar, item yüksekliği, görünür öğe sayısı, döngü ve sanal döngü tamponu, seçim bandı ve fog | `SeedWheelPicker` / `columns`, `loop`, 12 görünüm tamponu, `ScrollFog` degrade, 160 ms hizalama | `Eşleşti (uyarlama)` |
| Değer / etkileşim | Controlled/uncontrolled değer, `auto`/`smooth` değer değişimi, disabled/read-only, klavye ve semantik | `SeedWheelPickerController`, `jumpToIndex`/`animateToValue`, ok/Home/End tuşları, artır-azalt semantiği, selection haptic, azaltılmış hareket | `Eşleşti` |
| Uyarlama | Web scroll snapping yerine Flutter scroll-end + hizalama zamanlayıcısı | Kaydırma sonu bildirimi ve kaynak 160 ms zaman kullanıldı | `Eşleşti (uyarlama)` |

### 5.41 `SeedAttachmentInput`
Kaynak: `packages/rootage/components/attachment-input.yaml`, `attachment-input-trigger.yaml`, `attachment-input-dropzone.yaml`, `attachment-input-item.yaml`, `attachment-input-item-action-button.yaml`, `attachment-input-item-remove-button.yaml`, `packages/css/recipes/attachment-input.css` ve React AttachmentInput kaynakları. API: `SeedAttachmentInput`, `SeedAttachmentInputTrigger`, `SeedAttachmentInputDropzone`, `SeedAttachmentInputItem`, `SeedAttachmentInputVariant`, `SeedAttachmentInputStatus`. Testler: `test/seed_attachment_input_test.dart`.
| Özellik | Kaynak Değeri | Uyarlama / Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Trigger / dropzone | file ve image varyantları; tetikleyici sayaç (`count`/`maxCount`), yükleme durumu; dropzone başlık/aksiyon, drag-over kenarlık | `SeedAttachmentInputTrigger` özel boyacı ve sayaç; `SeedAttachmentInputDropzone` özel border painter ve drag flag | `Eşleşti` |
| Öğe durumları | pending/uploading/success/error; thumbnail/image, süre, ilerleme, kaldırma/yeniden deneme, disabled/read-only/dragging | `SeedAttachmentInputItem` durum katmanları, `progress`, `loading`, `onRemove`/`onRetry`, semantik etiketler | `Eşleşti` |
| Yerleşim / uyarlama | Kaynak yatay öğe listesi ve kırpma şekli | Yatay kaydırma, `ClipPath`/özel clipper; design system ikonları çağıran slotundan, dosya seçimi callback ile | `Eşleşti (uyarlama)` |

### 5.42 `SeedPageBanner`
Kaynak: `packages/rootage/components/page-banner.yaml`, `page-banner-close-button.yaml`, `packages/css/recipes/page-banner.css` ve React PageBanner kaynakları. API: `SeedPageBanner`, `SeedPageBannerButton`, `SeedPageBannerTone`, `SeedPageBannerVariant`. Testler: `test/seed_page_banner_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Ton / varyant | neutral ve critical tonlar; weak ve solid varyantlar; prefix/suffix ikon, başlık/açıklama/içerik | `SeedPageBannerTone`, `SeedPageBannerVariant`, `SeedPageBannerButton`, kaynak renk paleti | `Eşleşti` |
| Kapatma / açık durum | Kontrollü/kontrolsüz açık durum, kapatma ve aksiyon butonu, disabled/focus | `open`/`defaultOpen`, `onClose`/`onDismiss`, `onAction`, `SeedPressSurface`, odak ve semantik | `Eşleşti` |
| Uyarlama | Kapatma butonu ve aksiyonlar React slotlarıdır | Flutter slot ve özel ikon desteği; design system SVG ikonları paketlenmedi | `Eşleşti (uyarlama)` |

### 5.43 `SeedResultSection`
Kaynak: `docs/content/components/result-section.mdx` ve React ResultSection kaynakları; referans rootage/css recipe listesinde result-section yok. API: `SeedResultSection`, `SeedResultSectionSize`. Testler: `test/seed_result_section_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Yerleşim | large/medium boyut; asset/ikon, başlık, açıklama, birincil/ikincil aksiyonlar | `SeedResultSection` dikey ortalanmış düzen, `asset` veya varsayılan görsel slot, aksiyon butonları | `Eşleşti (uyarlama)` |
| Etkileşim / erişilebilirlik | Aksiyon enabled/disabled; sonuç bölümü semantiği | `onPrimaryAction`/`onSecondaryAction`, `primaryActionEnabled`/`secondaryActionEnabled`, `Semantics` | `Eşleşti (uyarlama)` |
| Uyarlama | Kaynak düzeni doküman/örnek tabanlıdır | Kaynakta tanımlı olmayan rootage değerleri uydurulmadı; mevcut tokenlar ve `SeedButton` kullanıldı | `Eşleşti (uyarlama)` |

### 5.44 `SeedProgressBoard`
Kaynak: `docs/content/components/progress-board.mdx` ve React ProgressBoard kaynakları; referans rootage/css recipe listesinde progress-board yok. API: `SeedProgressBoard`, `SeedProgressBoardPlatform`, `SeedProgressBoardPlatformState`, `SeedProgressBoardComponent`, `SeedProgressBoardStatus`, `SeedProgressBoardUrlCallback`. Testler: `test/seed_progress_board_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Tablo / platformlar | figma, react, lynx, ios, android platform sütunları; bileşen başına durum, url ve not; durum renk/etiketleri | `SeedProgressBoard` platform başlıkları, satır/bağlantı hücreleri, durum stili extension'ları | `Eşleşti (uyarlama)` |
| Etkileşim | URL tıklama callback'i, boş veri mesajı, semantik | `onUrlTap`, `emptyMessage`, `SeedProgressBoardLink`, `Semantics`; bağlantı için Material `InkWell`/press davranışı | `Eşleşti (uyarlama)` |
| Uyarlama | Doküman tabanlı geliştirme takip panosu | Kaynak bileşen özel CSS içermez; `SeedTypography`/tokenlarla sade Flutter tablosu | `Eşleşti (uyarlama)` |

### 5.45 `SeedFooter`
Kaynak: `packages/css/recipes/footer.css`, React Footer kaynakları ve `docs/content/components/footer.mdx`; rootage'da footer yok. API: `SeedFooter`, `SeedFooterLinkItem`, `SeedFooterLinkText`, `SeedFooterLinkColumn`, `SeedFooterSocialButton`, `SeedFooterLinkTextSize`. Testler: `test/seed_footer_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Yerleşim | CSS footer düzeni: maksimum genişlik, yatay/dikey padding, gap | `SeedFooter` `maxWidth` (kaynak CSS değeri), `padding`, `gap` ile sarıcı; alt öğe sütunları | `Eşleşti` |
| Bağlantılar / sosyal | Link metni large/medium, harici ikon, link sütunu, sosyal buton | `SeedFooterLinkText` etkileşimli metin, `showExternalIcon`, `SeedFooterLinkColumn`, `SeedFooterSocialButton` | `Eşleşti (uyarlama)` |
| Uyarlama | React bileşimi DOM linklerine dayanır | Flutter odak/semantik/press `SeedPressSurface`/`Semantics` ile; dış bağlantı ikonu Material yaklaşımı | `Eşleşti (uyarlama)` |

### 5.46 `SeedMannerTemp` / `SeedMannerTempBadge`
Kaynak: `packages/rootage/components/manner-temp.yaml`, `manner-temp-badge.yaml`, `packages/css/recipes/manner-temp.css`, `manner-temp-badge.css` ve React kaynakları. API: `SeedMannerTemp`, `SeedMannerTempBadge`, `SeedMannerTempLevel`, `SeedMannerTempLevelColors`. Testler: `test/seed_manner_temp_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Seviye / renk | l1–l10 manner-temp renk tokenları, seviye hesaplama ve etiket | `SeedMannerTempLevelColors` uzantısı, sıcaklıktan seviye çözümü, koyu/açık tema renkleri | `Eşleşti` |
| Emote / rozet | Emote görünürlüğü ve badge varyantı | `showEmote`, `emote`, `SeedMannerTempBadge`; design system emote SVG'leri yerine seviyeye eşlenmiş Material duygu ikonları | `Eşleşti (uyarlama)` |

### 5.47 `SeedReactionButton`
Kaynak: `packages/rootage/components/reaction-button.yaml`, `packages/css/recipes/reaction-button.css` ve React ReactionButton kaynakları. API: `SeedReactionButton`, `SeedReactionButtonSize`. Testler: `test/seed_reaction_button_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Ölçü / durum | xsmall ve small boyutlar, pressed/defaultPressed, count, prefix ikon/çocuk, loading ve disabled | `SeedReactionButton` metrikleri, `onPressedChanged`, `isLoading`/`loading`, basma ölçeği ve haptic | `Eşleşti` |
| Etkileşim / erişilebilirlik | Toggle/reaksiyon semantiği, klavye ve odak | `Semantics(button/toggled)`, Enter/Space, `SeedPressSurface` odak halkası | `Eşleşti (uyarlama)` |
| Uyarlama | Kaynak React reaksiyon ikonu SVG'dir | `prefixIcon`/`child` slotu; varsayılan görsel çağıran tarafından veya Material ikonuyla verilir | `Eşleşti (uyarlama)` |

### 5.48 `SeedImageFrame`
Kaynak: `packages/rootage/components/image-frame.yaml`, `image-frame-floater.yaml`, `image-frame-indicator.yaml`, `image-frame-reaction-button.yaml`, `packages/css/recipes/image-frame.css` ve React kaynakları. API: `SeedImageFrame`, `SeedImageFrameFloater`, `SeedImageFrameIndicator`, `SeedImageFrameReactionButton`, `SeedImageFrameFloaterPlacement`. Testler: `test/seed_image_frame_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Çerçeve | Oran (`4:3`), radius, stroke, fit, image/child/fallback, loading/error builder, yükleme durumları | `SeedImageFrame` `Image`/`ImageProvider` ve fallback, `ratio`, `stroke`, yükleme/hata callback | `Eşleşti` |
| Kaplamalar | Floater 12 yerleşim + offset, indicator etiketi, reaksiyon butonu ile kalp animasyonu | `SeedImageFrameFloater` hizalama, `SeedImageFrameIndicator`, `SeedImageFrameReactionButton` + özel kalp boyacısı | `Eşleşti` |
| Uyarlama | Kaynak web image asset yükleyicisi kullanır | Flutter `ImageProvider`/widget; ağ yükleme ve cache Flutter'a bırakıldı | `Eşleşti (uyarlama)` |

### 5.49 `SeedSideNavigation`
Kaynak: `packages/css/recipes/side-navigation.css`, `side-navigation-menu-item.css`, `side-navigation-inset.css`, React SideNavigation kaynakları ve dokümanlar; rootage'da side-navigation yok. API: `SeedSideNavigation`, `SeedSideNavigationHeader`, `SeedSideNavigationContent`, `SeedSideNavigationFooter`, `SeedSideNavigationGroup`, `SeedSideNavigationTrigger`, `SeedSideNavigationItem`, `SeedSideNavigationCollapsible`, `SeedSideNavigationInset`, `SeedSideNavigationTone`. Testler: `test/seed_side_navigation_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Navigasyon / yerleşim | neutral/transparent ton, daraltılabilir panel, başlık/içerik/footer, gruplar, inset alanı | `SeedSideNavigation` düzen parçaları, `collapsed`/`defaultCollapsed`, `onCollapsedChanged`, `Inset` ana içerik sarmalayıcı | `Eşleşti (uyarlama)` |
| Öğe / etkileşim | Seçili/disabled öğe, ikon, rozet, suffix; collapsible grup; tetikleyici buton | `SeedSideNavigationItem`, `Collapsible`, `Trigger`, `SeedPressSurface`, odak/semantik, klavye | `Eşleşti (uyarlama)` |
| Uyarlama | Kaynakta rootage recipe yok; CSS/doküman değerleri kullanıldı | Ölçüler CSS fallback ve doküman örneklerinden; tam responsive otomatik daraltma yok | `Eşleşti (uyarlama)` |

### 5.50 `SeedSidePanel` / `showSeedSidePanel`
Kaynak: `packages/rootage/components/side-panel.yaml`, `side-panel-close-button.yaml`, `packages/css/recipes/side-panel.css` ve React SidePanel kaynakları. API: `SeedSidePanel`, `showSeedSidePanel`, `SeedSidePanelDirection`, `SeedSidePanelSize`, `SeedSidePanelType`. Testler: `test/seed_side_panel_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Panel | Sol/sağ yön, small/medium/large boyut, modal/persistent tip, başlık/açıklama/body/footer/aksiyonlar, kapatma butonu | `SeedSidePanel`/`showSeedSidePanel` özel `PopupRoute`; genişlik, safe-area, barrier, `SeedMotion` | `Eşleşti` |
| Etkileşim / erişilebilirlik | Dismissible, Escape, dış tıklama, autofocus, semantik etiket | `dismissible`, `closeOnEscape`, `closeOnInteractOutside`, close button semantics, odak yönetimi | `Eşleşti` |
| Uyarlama | Persistent panel DOM akışına katılır | Flutter'da `type` görünüm ve barrier davranışını belirler; ana sayfa içine gömme çağıranın düzenine bırakılır | `Eşleşti (uyarlama)` |

### 5.51 `SeedContextualFloatingButton`
Kaynak: `packages/rootage/components/contextual-floating-button.yaml`, `packages/css/recipes/contextual-floating-button.css` ve React kaynakları. API: `SeedContextualFloatingButton`, `SeedContextualFloatingButtonVariant`, `SeedContextualFloatingButtonLayout`. Testler: `test/seed_contextual_floating_button_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Varyant / düzen | solid ve layer varyantları; metinli ve ikon-only düzen; prefix ikon, yükleme, disabled | `SeedContextualFloatingButton` renk çözümü, `SeedPressSurface`, odak halkası, semantik | `Eşleşti` |
| Uyarlama | Kaynak yüzer konumlandırmanın kendisini değil butonu tanımlar | Konumlandırma çağıran `Stack`/`Positioned` düzenine bırakıldı | `Eşleşti (uyarlama)` |

### 5.52 `SeedFloatingActionButton` / `SeedFab` / `SeedExtendedFab`
Kaynak: `packages/rootage/components/floating-action-button.yaml`, `fab.yaml`, `extended-fab.yaml`, `packages/css/recipes/floating-action-button.css`, `extended-fab.css` ve React kaynakları. API: `SeedFloatingActionButton`, `SeedFab`, `SeedExtendedFab`, `SeedExtendedFabVariant`, `SeedExtendedFabSize`. Testler: `test/seed_floating_action_button_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| FAB / erişilebilirlik | Dairesel `fab`, ikon ve etiket alanı; disabled, semantic label, odak | `SeedFab` / `SeedFloatingActionButton`, `SeedPressSurface`, `Semantics`, odak halkası ve haptic | `Eşleşti` |
| Extended FAB | small/medium boyut, neutralSolid/layerFloating varyant, prefix ikon, basma ölçeği | `SeedExtendedFab` metrikleri, renk çözümü, `loading` yok kaynakta; enabled/disabled | `Eşleşti` |
| Uyarlama | Kaynak ikonları SVG'dir | `icon` zorunlu widget slotu; design system ikonları çağıran tarafından verilir | `Eşleşti (uyarlama)` |

### 5.53 `SeedPagination`
Kaynak: `packages/rootage/components/pagination-button.yaml`, `pagination-page-item.yaml`, `packages/css/recipes/pagination-button.css`, `pagination-page-item.css` ve React Pagination kaynakları. API: `SeedPagination`, `SeedPaginationButton`, `SeedPaginationPageItem`; `numberFormatter` ile görünür sayfa numarası biçimlendirme. Testler: `test/seed_pagination_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Sayfa listesi | Toplam sayfa, görünür öğe sayısı, ellipsis, önceki/sonraki, seçili sayfa | `SeedPagination` kontrollü/kontrolsüz sayfa, `visibleItemCount`, ellipsis yerleşimi | `Eşleşti` |
| Etkileşim / erişilebilirlik | Buton/page-item ölçü ve durumları, disabled tüm kontrol, semantik etiketler | `SeedPaginationButton` / `SeedPaginationPageItem`, `SeedPressSurface`, klavye, sayfa semantik builder | `Eşleşti` |

### 5.54 `SeedTablePagination`
Kaynak: `docs/content/components/table-pagination.mdx`, React TablePagination ve `select` recipe'leri; referans rootage'da table-pagination yok. API: `SeedTablePagination`, `SeedTablePaginationValue`; `pageSizeSuffix`, `numberFormatter`, `pageSizeLabelBuilder`, `pageRangeLabelBuilder`, `totalLabelBuilder` ile görünür etiket özelleştirme. Testler: `test/seed_table_pagination_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Değer / satır aralığı | Sayfa ve sayfa boyutu; sayfa aralığı seçenekleri, toplam öğe sayısına göre hesaplanan aralık | `SeedTablePaginationValue`, controlled/uncontrolled değer, `pageSizeOptions`, `pageOptions`, önceki/sonraki durumları | `Eşleşti (uyarlama)` |
| Seçim menüsü | Sayfa boyutu açılır menüsü; kaynak select görünümü | `_SeedTableSelect` özel `PopupRoute` + menü, `SeedSelect` stiliyle uyumlu seçili checkmark, klavye/Escape/dış tıklama | `Eşleşti (uyarlama)` |
| Erişilebilirlik | Sayfa aralığı/sayfa boyutu/sayfa gezinme semantik etiketleri | `SeedTablePagination` etiket override'ları, `Semantics`, odak halkası, basma haptic'i | `Eşleşti` |

### 5.55 `SeedSkeleton`
Kaynak: `packages/rootage/components/skeleton.yaml`, `packages/css/recipes/skeleton.css` ve React Skeleton kaynakları. API: `SeedSkeleton`, `SeedSkeletonTone`, `SeedSkeletonRadius`. Testler: `test/seed_skeleton_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Görünüm / hareket | neutral ve magic tonları, r0/r8/r16/full radius, shimmer/parlama hareketi | `SeedSkeleton` `AnimationController` shimmer degrade, tema token renkleri, azaltılmış harekette sabit görünüm | `Eşleşti` |
| Semantik | Dekoratif yükleme placeholder'ı; opsiyonel etiket | `semanticLabel` ve `Semantics`; varsayılan dekoratif davranış | `Eşleşti (uyarlama)` |

### 5.56 `SeedContentPlaceholder`
Kaynak: `packages/rootage/components/content-placeholder.yaml`, `packages/css/recipes/content-placeholder.css` ve React ContentPlaceholder kaynakları. API: `SeedContentPlaceholder`, `SeedContentPlaceholderType`. Testler: `test/seed_content_placeholder_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Tip / çizim | Kaynak placeholder tipleri ve SVG path tabanlı illüstrasyonlar | `SeedContentPlaceholderType` tüm tipleri, özel yol ayrıştırıcı/boyacı (`CustomPainter`), `width`/`height`/renk override | `Eşleşti (uyarlama)` |
| Uyarlama | Web bileşeni asset/ikon kaynağı kullanır | Flutter'da path tabanlı vektör çizim, arka plan ve asset rengi tema tokenlarından; dekoratif semantik | `Eşleşti (uyarlama)` |

### 5.57 `SeedIdentityPlaceholder`
Kaynak: `packages/rootage/components/identity-placeholder.yaml`, `packages/css/recipes/identity-placeholder.css` ve React IdentityPlaceholder kaynakları. API: `SeedIdentityPlaceholder`, `SeedIdentityPlaceholderIdentity`. Testler: `test/seed_identity_placeholder_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Kimlik / çizim | person ve business kimlikleri; SVG yolları, arka plan ve görsel renkleri | `SeedIdentityPlaceholder` path tabanlı `CustomPainter`, `decorative` ve semantik etiket, tema renk tokenları | `Eşleşti (uyarlama)` |
| Uyarlama | SVG asset'leri paketlenmedi | Kaynak path verileri parser/boyacı ile doğrudan çizildi | `Eşleşti (uyarlama)` |

### 5.58 `SeedScrollFog`
Kaynak: `packages/rootage/components/scroll-fog.yaml`, `packages/css/recipes/scroll-fog.css` ve React ScrollFog kaynakları. API: `SeedScrollFog`, `SeedScrollFogSizes`, `SeedScrollFogPlacement`. Testler: `test/seed_scroll_fog_test.dart`.
| Özellik | Kaynak Değeri | Uygulama | Durum |
| :--- | :--- | :--- | :--- |
| Kenar / boyut | top/bottom/left/right yerleşimleri, kaynak fog boyutu, ayrı kenar boyut override'ı | `SeedScrollFog` `Stack` + degrade katmanları, `size`/`sizes`, `placement`, `ScrollController` dinleme | `Eşleşti` |
| Kaydırma / erişilebilirlik | Dikey/yatay kaydırma, scrollbar gizleme, padding ve physics aktarımı | `scrollDirection`, `hideScrollBar`, `controller`, `physics`, `clipBehavior`, `Semantics` | `Eşleşti` |

### 5.59 Denetim turu (parity hardening)

2026-12-20 tarihli çoklu denetim turunda tüm yeni ve core bileşenler kaynak rootage/CSS/dokümanlarıyla karşılaştırıldı. Eklenen başlıca düzeltmeler:

| Alan | Düzeltmeler |
| :--- | :--- |
| Core input / feedback | `SeedSwitch`, `SeedCheckbox`, `SeedRadio` için controlled→uncontrolled fallback, text-scaler etiket boşluğu, tekrarlı tuş bastırma, reduced-motion, odak halkası geometrisi ve `MergeSemantics`; `SeedPressSurface` hover/basılı zemin ve odak geometrisi; `SeedTextField` zorunlu gösterge ölçeği; `SeedSnackbar` aksiyon zemini ve focus ring; `SeedCallout` magic hover gradyanı; `SeedBadge` odak halkası; `SeedDialog` scrolled divider/fade, responsive alt boşluk ve güvenli alan genişliği; `SeedBottomSheet` sabit header/footer + bağımsız scroll gövde |
| Form / seçim | `SeedQuantityPicker` hug/fill ve kaldırma ikonu önceliği; `SeedSearchBar` dışarı tıklama, clear odak ve `search` semantiği; `SeedField` required/invalid semantiği; `SeedSelect` çoklu seçim prefix ikonu, readOnly/invalid semantiği ve kapalı typeahead; `SeedSelectBox` içerik ölçekli basma ve açıklama semantiği; `SeedSegmentedControl` eşit satır yüksekliği; `SeedSegmentedTextInput` zorunlu gösterge/RTL/statik boşluk; `SeedSlider` RTL dikey oklar ve orta nokta yuvarlaması |
| Overlay / picker | `SeedAlertDialog` dikey inset; `SeedHelpBubble` kapatma hedefi ve klavye trigger; `SeedAttachmentInput` scroll içi kaldırma hedefi ve retry durumu; `SeedWheelPicker` özel etiket ölçümü + `itemTextStyle`; `SeedTimePicker` tabular numerals; `SeedMenu` fare/klavye odak yönetimi, Escape, typeahead ve `TapRegion` dış tıklama |
| İçerik | İkon slotlarının kaynak ölçüsüne kırpılması; `SeedList` reduced motion; `SeedAccordion` hover/separated/semantik; `SeedPageBanner` aksiyon sarma ve hover; `SeedProgressBoard` bağlantı semantiği + not tooltip/klavye; `SeedFooter` hover/ikon ayrımı; `SeedReactionButton` hover/loading; `SeedImageFrame` boyut ve kalp gradyanı; `SeedMannerTempBadge` hizalama |
| Navigasyon | `SeedBottomNavigation` büyük rozet inset’leri, iOS hairline ve kenardan kenara davranış; `SeedTabs` rozet konumu/indicator temizliği/chip hover; `SeedSideNavigation` 1280 px altı otomatik daralma; `SeedSidePanel` gömülü kapatma ve `barrierColor`; FAB hover ve genişlik sınırı; `SeedPagination`/`SeedTablePagination` semantik, kontrollü aralık callback’i, hover ve görünür etiket özelleştirme; `SeedContentPlaceholder` ikon boyutu |
| Bilinen kalan farklar | Dialog/AlertDialog backdrop eğri zamanlaması, HelpBubble focus-out kapatma, wheel scroll fog shader maskesi, `time-picker` ASCII dışı rakamlar, `ResultSection`/`NotificationBadge` değişikliği (kaynağa uygun), ertelenen gelişmiş kapsamlar |

2026-12-20 ikinci düzeltme turu: `SeedSelect` açılış animasyonu `FadeTransition`/`ScaleTransition` ile canlı güncelleniyor (menü görünürlüğü düzeltildi); `SeedSegmentedTextInput` placeholder overlay, boş alana tıklayınca ilk uygun segmente odaklanma ve masked caret hizası eklendi; vitrinde HelpBubble kompakt çapa ve alt yerleşimle, Accordion içerikleri kaynak örneklerindeki 16 px padding ile gösteriliyor.

## 6. Vitrin ve Doğrulama

| Öğe | Uygulama | Durum |
| :--- | :--- | :--- |
| Vitrin ekranı | `example/lib/main.dart` ve `example/lib/more_components.dart`: SeedAppBar üst çubuğu, açık/koyu tema anahtarı, tüm buton varyantları ve boyutları, disabled/loading, tıklanabilir kart, bottom sheet tetikleyicisi, SeedDialog, SeedTextField, SeedBadge, SeedChip, SeedDivider, SeedAvatar, SeedSwitch, SeedCheckbox, SeedProgressCircle, SeedRadio, SeedCallout, SeedSnackbar, SeedMenuSheet ve yeni 39 bileşen ailesinin etkileşimli örnekleri, renk/radius/tipografi örnekleri | `Eşleşti` |
| Token testleri | `test/seed_tokens_test.dart`: renk/palette/radius/tipografi/motion `copyWith` + `lerp`, tema uzantıları, `NoSplash`, dinamik ölçek formülü | `Eşleşti` |
| Widget testleri | `test/seed_widgets_test.dart`: `SeedPressSurface`, `SeedButton`, `SeedCard`, `showSeedBottomSheet`; `test/seed_text_field_test.dart`: `SeedTextField`; `test/seed_badge_test.dart`: `SeedBadge`; `test/seed_chip_test.dart`: `SeedChip`; `test/seed_dialog_test.dart`: `SeedDialog`/`showSeedDialog`; `test/seed_divider_test.dart`: `SeedDivider`; `test/seed_avatar_test.dart`: `SeedAvatar`/`SeedAvatarStack`; `test/seed_switch_test.dart`: `SeedSwitch`/`SeedSwitchMark`; `test/seed_checkbox_test.dart`: `SeedCheckbox`/`SeedCheckmark`; `test/seed_progress_circle_test.dart`: `SeedProgressCircle`; `test/seed_radio_test.dart`: `SeedRadio`/`SeedRadioGroup`/`SeedRadiomark`; `test/seed_callout_test.dart`: `SeedCallout`; `test/seed_snackbar_test.dart`: `SeedSnackbar`/`SeedSnackbarRegion`/`showSeedSnackbar`; `test/seed_menu_sheet_test.dart`: `SeedMenuSheet`/`SeedMenuSheetGroup`/`SeedMenuSheetItem`/`showSeedMenuSheet`; `test/seed_app_bar_test.dart`: `SeedAppBar`/`SeedAppBarIconButton`/`SeedAppBarTextButton`/`SeedAppBarBackButton`/`SeedAppBarCloseButton`; `test/seed_haptics_test.dart`: `SeedHaptics` ve tıklama/seçim haptic kablolaması; ayrıca 5.20–5.58 bölümlerinde listelenen 39 yeni bileşen ailesi için `test/seed_<bileşen>_test.dart` dosyaları | `Eşleşti` |
| Doğrulama komutları | `dart analyze` → `No issues found!`; `flutter test` → tüm testler yeşil; example analizi → hatasız | `Eşleşti` |
| Özel regresyon testleri | Token eşitliği/hashCode, odak halkası, disabled + loading spinner, küçük yükseklik + klavye insetinde taşma olmaması, handle/close basılı renkleri | `Eşleşti` |

## 7. Kalan Eksikler (TBD) ve Faz 4 Kuyruğu

| Öğe | Durum | Not |
| :--- | :--- | :--- |
| `SeedTextField` | `Eşleşti` | Faz 4 ilk bileşen; ayrıntılar 5.6'da. Responsive size, AI Loading, auto-grow ve design system SVG ikon birebirliği ertelendi. |
| `SeedBadge` | `Eşleşti` | Faz 4 ikinci bileşen; ayrıntılar 5.7'de. Kaynak doğrultusunda disabled durum yok. |
| `SeedChip` | `Eşleşti` | Faz 4 üçüncü bileşen; ayrıntılar 5.8'de. Kaynak doğrultusunda selected/disabled/pressed durumları ve üç layout boyutu tamam. |
| `SeedDialog` | `Eşleşti` | Faz 4 dördüncü bileşen; ayrıntılar 5.9'da. Scrolled divider/fade ve responsive boşluklar eklendi; scroll fog maskesi ve ResponsiveDialog ertelendi. |
| Dialog scroll fog / scrolled divider / backdrop eğrisi | `Kısmi` | Scrolled divider/fade ve responsive alt boşluk eklendi; scroll fog maskesi ve backdrop `enter`/`exit` eğri parity'si hâlâ ertelendi. |
| `SeedAlertDialog` / `ResponsiveDialog` | `Eşleşti` / `Ertelendi` | `SeedAlertDialog` ve `showSeedAlertDialog` 5.25'te tamamlandı; ayrı `ResponsiveDialog` bileşeni kapsam dışında bırakıldı. |
| Bottom sheet snap points / scroll fog | `Kısmi` | Sabit header/footer ve bağımsız scroll gövde eklendi; snap point’ler ve scroll fog opsiyonel kapsamda ertelendi. |
| Backdrop `enter`/`exit` eğri parity'si | `Ertelendi` | `showModalBottomSheet` barrier eğrisi Material `Curves.ease`; süreler `d6`/`d4` eşleşir. Kaynak eğrileri için özel route Faz 4'e bırakıldı. |
| Static typography ayrı API | `Ertelendi` | Kaynak static px değerleri tabloda bilinir; Flutter ölçeklemeyi `textScaler` ile yönettiği için ayrı alan açılmadı. |
| Açık `TBD` token değeri | Yok | Kaynakta bulunamayan değer uydurulmadı. Plan şablonundaki soyut `press.scale` adı, gerçek kaynak `$scale.s95` + dinamik formülle eşlendi. |
