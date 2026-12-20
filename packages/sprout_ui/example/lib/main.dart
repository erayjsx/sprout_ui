import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

import 'more_components.dart';

const Color _brandPrimary = Color(0xFF075FFF);
const Color _brandPrimaryPressed = Color(0xFF0052E0);
const Color _brandPrimaryContrast = Color(0xFF0044BD);
const Color _brandWeak = Color(0xFFEEF4FF);
const Color _brandWeakPressed = Color(0xFFDDE9FF);
const Color _brandStrokeWeak = Color(0xFFBFD5FF);
const Color _brandDarkFg = Color(0xFF4E8CFF);
const Color _brandDarkContrast = Color(0xFFB8D1FF);
const Color _brandDarkPressed = Color(0xFF2D77FF);
const Color _brandDarkWeak = Color(0xFF101C3D);
const Color _brandDarkWeakPressed = Color(0xFF152652);
const Color _brandDarkStrokeWeak = Color(0xFF1D3A78);

final SeedColors _blueLight = SeedColors.light.copyWith(
  fgBrand: _brandPrimary,
  fgBrandContrast: _brandPrimaryContrast,
  bgBrandSolid: _brandPrimary,
  bgBrandSolidPressed: _brandPrimaryPressed,
  bgBrandWeak: _brandWeak,
  bgBrandWeakPressed: _brandWeakPressed,
  strokeBrandSolid: _brandPrimaryPressed,
  strokeBrandWeak: _brandStrokeWeak,
);

final SeedColors _blueDark = SeedColors.dark.copyWith(
  fgBrand: _brandDarkFg,
  fgBrandContrast: _brandDarkContrast,
  bgBrandSolid: _brandPrimary,
  bgBrandSolidPressed: _brandDarkPressed,
  bgBrandWeak: _brandDarkWeak,
  bgBrandWeakPressed: _brandDarkWeakPressed,
  strokeBrandSolid: _brandDarkFg,
  strokeBrandWeak: _brandDarkStrokeWeak,
);

void main() {
  runApp(const SeedUiExampleApp());
}

class SeedUiExampleApp extends StatefulWidget {
  const SeedUiExampleApp({super.key});

  @override
  State<SeedUiExampleApp> createState() => _SeedUiExampleAppState();
}

class _SeedUiExampleAppState extends State<SeedUiExampleApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sprout UI Showcase',
      debugShowCheckedModeBanner: false,
      theme: SeedTheme.light(colors: _blueLight),
      darkTheme: SeedTheme.dark(colors: _blueDark),
      themeMode: _themeMode,
      home: ShowcasePage(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class ShowcasePage extends StatelessWidget {
  const ShowcasePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = context.seedColors;
    final SeedTypography typography = context.seedTypography;
    final SeedRadii radii = context.seedRadii;

    return Scaffold(
      appBar: SeedAppBar(
        title: 'SPROUT UI',
        actions: <Widget>[
          SeedAppBarIconButton(
            icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            semanticLabel:
                isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: onToggleTheme,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Text(
              'Design tokens and touch feedback for Flutter.',
              style: typography.body.copyWith(color: colors.fgNeutralMuted),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Action buttons',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  SeedButton(
                    label: 'Get started',
                    variant: SeedButtonVariant.brandSolid,
                    size: SeedButtonSize.large,
                    prefixIcon: const Icon(Icons.rocket_launch_outlined),
                    onPressed: () {},
                  ),
                  SeedButton(
                    label: 'Continue',
                    variant: SeedButtonVariant.neutralSolid,
                    onPressed: () {},
                  ),
                  SeedButton(
                    label: 'Cancel',
                    variant: SeedButtonVariant.neutralWeak,
                    onPressed: () {},
                  ),
                  SeedButton(
                    label: 'Delete',
                    variant: SeedButtonVariant.criticalSolid,
                    prefixIcon: const Icon(Icons.delete_outline),
                    onPressed: () {},
                  ),
                  SeedButton(
                    label: 'Outline',
                    variant: SeedButtonVariant.neutralOutline,
                    onPressed: () {},
                  ),
                  SeedButton(
                    label: 'Learn more',
                    variant: SeedButtonVariant.brandOutline,
                    suffixIcon: const Icon(Icons.arrow_forward),
                    onPressed: () {},
                  ),
                  SeedButton(
                    label: 'Skip',
                    variant: SeedButtonVariant.ghost,
                    onPressed: () {},
                  ),
                  const SeedButton(label: 'Disabled', onPressed: null),
                  const _LoadingButtonDemo(),
                  SeedButton(
                    label: 'Small',
                    size: SeedButtonSize.small,
                    variant: SeedButtonVariant.neutralWeak,
                    onPressed: () {},
                  ),
                  SeedButton(
                    label: 'XSmall',
                    size: SeedButtonSize.xsmall,
                    variant: SeedButtonVariant.neutralWeak,
                    onPressed: () {},
                  ),
                  SeedButton(
                    icon: const Icon(Icons.add),
                    layout: SeedButtonLayout.iconOnly,
                    semanticLabel: 'Add item',
                    variant: SeedButtonVariant.neutralWeak,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SeedCard(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Card pressed with dynamic scale feedback.')),
                );
              },
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Tappable card',
                            style: typography.title
                                .copyWith(color: colors.fgNeutral)),
                        const SizedBox(height: 4),
                        Text(
                          'Uses SeedPressSurface with NoSplash, pressed color tokens, and a 2px dynamic shrink.',
                          style: typography.bodySmall
                              .copyWith(color: colors.fgNeutralMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.chevron_right, color: colors.fgNeutralMuted),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Bottom sheet',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Header, scrollable body, footer, handle, and close button follow the bottom sheet spec.',
                    style: typography.bodySmall
                        .copyWith(color: colors.fgNeutralMuted),
                  ),
                  const SizedBox(height: 12),
                  SeedButton(
                    label: 'Open bottom sheet',
                    variant: SeedButtonVariant.neutralSolid,
                    onPressed: () {
                      showSeedBottomSheet<void>(
                        context: context,
                        title: 'Bottom sheet',
                        description:
                            'Titles use t8 bold, descriptions use t5 regular, and the floating surface uses r6.',
                        showHandle: true,
                        body: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'The body scrolls independently when content exceeds the available height.',
                              style: typography.body
                                  .copyWith(color: colors.fgNeutral),
                            ),
                            const SizedBox(height: 12),
                            SeedCard(
                              child: Text(
                                'Nested cards use the same neutral weak surface as sheet menu items.',
                                style: typography.bodySmall
                                    .copyWith(color: colors.fgNeutralMuted),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SeedCard(
                              child: Text(
                                'The sheet is capped at 480px wide and 90% of the viewport height.',
                                style: typography.bodySmall
                                    .copyWith(color: colors.fgNeutralMuted),
                              ),
                            ),
                          ],
                        ),
                        footer: Builder(
                          builder: (BuildContext footerContext) {
                            return SeedButton(
                              label: 'Confirm',
                              variant: SeedButtonVariant.brandSolid,
                              onPressed: () =>
                                  Navigator.of(footerContext).pop(),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Text field',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SeedTextField(
                    label: 'Nickname',
                    indicator: 'Optional',
                    placeholder: 'Enter a nickname',
                    description: 'Use 2–10 characters',
                    prefixIcon: const Icon(Icons.person_outline),
                    showClearButton: true,
                    maxLength: 10,
                    onChanged: (String value) {},
                  ),
                  const SizedBox(height: 20),
                  SeedTextField(
                    label: 'Email',
                    placeholder: 'name@example.com',
                    prefixIcon: const Icon(Icons.mail_outline),
                    showRequiredIndicator: true,
                    invalid: true,
                    errorMessage: 'Enter a valid email address',
                    onChanged: (String value) {},
                  ),
                  const SizedBox(height: 20),
                  SeedTextField(
                    variant: SeedTextFieldVariant.underline,
                    size: SeedTextFieldSize.medium,
                    label: 'Underline',
                    placeholder: 'Medium underline input',
                    showClearButton: true,
                    onChanged: (String value) {},
                  ),
                  const SizedBox(height: 20),
                  SeedTextField(
                    label: 'Note',
                    placeholder: 'Write a multiline note',
                    multiline: true,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 80,
                    onChanged: (String value) {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Avatars',
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  const SeedAvatar(size: SeedAvatarSize.s20),
                  SeedAvatar(
                    size: SeedAvatarSize.s36,
                    fallback: Text(
                      'A',
                      style: typography.caption.copyWith(
                        color: colors.fgNeutral,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SeedAvatar(
                    size: SeedAvatarSize.s48,
                    fallback: Text(
                      'B',
                      style: typography.label.copyWith(
                        color: colors.fgNeutral,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    badge: Container(
                      decoration: BoxDecoration(
                        color: colors.bgBrandSolid,
                        shape: BoxShape.circle,
                      ),
                    ),
                    badgeMask: SeedAvatarBadgeMask.circle,
                    semanticLabel: 'Avatar with a brand badge',
                  ),
                  SeedAvatarStack(
                    size: SeedAvatarSize.s36,
                    semanticLabel: 'Three members',
                    children: <Widget>[
                      const SeedAvatar(),
                      SeedAvatar(
                        fallback: Text(
                          'C',
                          style: typography.caption.copyWith(
                            color: colors.fgNeutral,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SeedAvatar(
                        fallback: Text(
                          'D',
                          style: typography.caption.copyWith(
                            color: colors.fgNeutral,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Dialog',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Medium and large dialogs use the floating layer, r5 corners, expressive enter motion, and an optional close button.',
                    style: typography.bodySmall
                        .copyWith(color: colors.fgNeutralMuted),
                  ),
                  const SizedBox(height: 12),
                  SeedButton(
                    label: 'Open dialog',
                    variant: SeedButtonVariant.brandSolid,
                    onPressed: () {
                      showSeedDialog<void>(
                        context: context,
                        builder: (BuildContext dialogContext) {
                          return SeedDialog(
                            title: 'Dialog title',
                            description:
                                'Review the details before continuing.',
                            showCloseButton: true,
                            content: Text(
                              'Dialog body content sits in a scrollable area, while the header and footer stay fixed.',
                              style: typography.body
                                  .copyWith(color: colors.fgNeutral),
                            ),
                            actions: <Widget>[
                              SeedButton(
                                label: 'Cancel',
                                variant: SeedButtonVariant.neutralWeak,
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(),
                              ),
                              SeedButton(
                                label: 'Confirm',
                                variant: SeedButtonVariant.neutralSolid,
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Badges',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  const SeedBadge(label: 'New'),
                  const SeedBadge(
                    label: 'Beta',
                    tone: SeedBadgeTone.brand,
                    variant: SeedBadgeVariant.weak,
                  ),
                  const SeedBadge(
                    label: 'Info',
                    tone: SeedBadgeTone.informative,
                    variant: SeedBadgeVariant.outline,
                  ),
                  const SeedBadge(
                    label: 'Done',
                    tone: SeedBadgeTone.positive,
                  ),
                  const SeedBadge(
                    label: 'Soon',
                    tone: SeedBadgeTone.warning,
                    variant: SeedBadgeVariant.weak,
                  ),
                  const SeedBadge(
                    label: 'Failed',
                    tone: SeedBadgeTone.critical,
                    variant: SeedBadgeVariant.outline,
                  ),
                  const SeedBadge(
                    label: 'Large',
                    size: SeedBadgeSize.large,
                    tone: SeedBadgeTone.brand,
                    variant: SeedBadgeVariant.weak,
                    prefix: Icon(Icons.star_outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Chips',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  SeedChip(
                    label: 'Chip',
                    onPressed: () {},
                  ),
                  SeedChip(
                    label: 'Selected',
                    selected: true,
                    onPressed: () {},
                  ),
                  SeedChip(
                    label: 'Outline',
                    variant: SeedChipVariant.outlineStrong,
                    onPressed: () {},
                  ),
                  SeedChip(
                    label: 'Filter',
                    variant: SeedChipVariant.outlineWeak,
                    selected: true,
                    prefixIcon: const Icon(Icons.check),
                    onPressed: () {},
                  ),
                  const SeedChip(label: 'Disabled', enabled: false),
                  SeedChip(
                    label: 'Large',
                    size: SeedChipSize.large,
                    prefixAvatar: const CircleAvatar(
                      child: Text('S', style: TextStyle(fontSize: 12)),
                    ),
                    onPressed: () {},
                  ),
                  SeedChip(
                    icon: const Icon(Icons.add),
                    layout: SeedChipLayout.iconOnly,
                    semanticLabel: 'Add chip',
                    variant: SeedChipVariant.outlineStrong,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Divider',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Full-width muted divider',
                    style: typography.bodySmall
                        .copyWith(color: colors.fgNeutralMuted),
                  ),
                  const SizedBox(height: 12),
                  const SeedDivider(),
                  const SizedBox(height: 12),
                  Text(
                    'Inset subtle divider',
                    style: typography.bodySmall
                        .copyWith(color: colors.fgNeutralMuted),
                  ),
                  const SizedBox(height: 12),
                  const SeedDivider(
                    tone: SeedDividerTone.neutralSubtle,
                    inset: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Switch',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SeedSwitch(
                    label: 'Notifications',
                    defaultChecked: true,
                  ),
                  const SizedBox(height: 12),
                  const SeedSwitch(
                    label: 'Neutral tone',
                    tone: SeedSwitchTone.neutral,
                    defaultChecked: true,
                  ),
                  const SizedBox(height: 12),
                  const SeedSwitch(
                    label: 'Disabled',
                    defaultChecked: true,
                    disabled: true,
                  ),
                  const SizedBox(height: 16),
                  const Wrap(
                    spacing: 20,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      SeedSwitch(
                        label: 'Medium 24',
                        size: SeedSwitchSize.size24,
                        defaultChecked: true,
                      ),
                      SeedSwitch(
                        label: 'Small 16',
                        size: SeedSwitchSize.size16,
                        defaultChecked: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Checkbox',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SeedCheckbox(
                    label: 'Agree to terms',
                    defaultChecked: true,
                  ),
                  const SizedBox(height: 12),
                  const SeedCheckbox(
                    label: 'Neutral brand',
                    tone: SeedCheckboxTone.neutral,
                    weight: SeedCheckboxWeight.bold,
                    size: SeedCheckboxSize.large,
                  ),
                  const SizedBox(height: 12),
                  const _TriStateCheckboxDemo(),
                  const SizedBox(height: 12),
                  const SeedCheckbox(
                    label: 'Ghost option',
                    variant: SeedCheckboxVariant.ghost,
                    defaultChecked: true,
                  ),
                  const SizedBox(height: 12),
                  const SeedCheckbox(
                    label: 'Disabled',
                    defaultChecked: true,
                    enabled: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Progress circle',
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: const <Widget>[
                  SeedProgressCircle(value: 0, semanticLabel: 'Zero progress'),
                  SeedProgressCircle(value: 35, semanticLabel: '35 percent'),
                  SeedProgressCircle(
                    value: 70,
                    tone: SeedProgressCircleTone.brand,
                    semanticLabel: '70 percent',
                  ),
                  SeedProgressCircle(
                    value: 100,
                    size: SeedProgressCircleSize.size24,
                    tone: SeedProgressCircleTone.brand,
                    semanticLabel: 'Complete',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Radio',
              child: const SeedRadioGroup(
                defaultValue: 'weekly',
                children: <Widget>[
                  SeedRadio(value: 'daily', label: 'Daily'),
                  SeedRadio(value: 'weekly', label: 'Weekly'),
                  SeedRadio(
                    value: 'monthly',
                    label: 'Monthly',
                    tone: SeedRadioTone.neutral,
                    size: SeedRadioSize.large,
                    weight: SeedRadioWeight.bold,
                  ),
                  SeedRadio(
                    value: 'never',
                    label: 'Never',
                    disabled: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Callouts',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SeedCallout(
                    tone: SeedCalloutTone.informative,
                    title: 'Heads up',
                    description:
                        'Use callouts to explain a status or next step.',
                    linkLabel: 'Learn more',
                    onLinkPressed: () {},
                  ),
                  const SizedBox(height: 12),
                  SeedCallout(
                    tone: SeedCalloutTone.positive,
                    variant: SeedCalloutVariant.actionable,
                    title: 'Profile completed',
                    description: 'Tap to review your profile.',
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  SeedCallout(
                    tone: SeedCalloutTone.critical,
                    variant: SeedCalloutVariant.dismissible,
                    title: 'Payment failed',
                    description: 'Update your card to continue.',
                    onDismiss: () {},
                  ),
                  const SizedBox(height: 12),
                  SeedCallout(
                    tone: SeedCalloutTone.magic,
                    title: 'Magic tone',
                    description: 'Gradient surface backed by source tokens.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Snackbar',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  SeedButton(
                    label: 'Show snackbar',
                    variant: SeedButtonVariant.neutralSolid,
                    onPressed: () {
                      showSeedSnackbar(
                        context: context,
                        message: 'Profile saved',
                        variant: SeedSnackbarVariant.positive,
                        actionLabel: 'Undo',
                        onAction: () {},
                      );
                    },
                  ),
                  SeedButton(
                    label: 'Show error',
                    variant: SeedButtonVariant.criticalSolid,
                    onPressed: () {
                      showSeedSnackbar(
                        context: context,
                        message: 'Could not update settings',
                        variant: SeedSnackbarVariant.critical,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Menu sheet',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SeedButton(
                    label: 'Open menu sheet',
                    variant: SeedButtonVariant.neutralSolid,
                    onPressed: () {
                      showSeedMenuSheet<void>(
                        context: context,
                        title: 'Menu sheet',
                        description: 'Choose an action from the list.',
                        showHandle: true,
                        closeButtonLabel: 'Close',
                        closeButtonSemanticLabel: 'Close menu',
                        groups: <Widget>[
                          SeedMenuSheetGroup(
                            children: <Widget>[
                              SeedMenuSheetItem(
                                label: 'Share',
                                description: 'Send this item to a friend',
                                prefixIcon: const Icon(Icons.ios_share),
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              SeedMenuSheetItem(
                                label: 'Copy link',
                                description: 'Copy the link to clipboard',
                                prefixIcon: const Icon(Icons.link),
                                onTap: () => Navigator.of(context).pop(),
                              ),
                            ],
                          ),
                          SeedMenuSheetGroup(
                            children: <Widget>[
                              SeedMenuSheetItem(
                                label: 'Delete',
                                description: 'Remove this item permanently',
                                prefixIcon: const Icon(Icons.delete_outline),
                                tone: SeedMenuSheetTone.critical,
                                onTap: () => Navigator.of(context).pop(),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Color tokens',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _ColorSwatch(label: 'bg.layer', color: colors.bgLayer),
                  _ColorSwatch(
                      label: 'basement', color: colors.bgLayerBasement),
                  _ColorSwatch(
                      label: 'floating', color: colors.bgLayerFloating),
                  _ColorSwatch(
                      label: 'brand.solid', color: colors.bgBrandSolid),
                  _ColorSwatch(
                      label: 'neutral.weak', color: colors.bgNeutralWeak),
                  _ColorSwatch(
                      label: 'critical', color: colors.bgCriticalSolid),
                  _ColorSwatch(label: 'fg.neutral', color: colors.fgNeutral),
                  _ColorSwatch(label: 'fg.muted', color: colors.fgNeutralMuted),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Radius and typography',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      _RadiusSample(label: 'r2', radius: radii.r2),
                      _RadiusSample(label: 'r3', radius: radii.r3),
                      _RadiusSample(label: 'r4', radius: radii.r4),
                      _RadiusSample(label: 'r6', radius: radii.r6),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Screen title',
                      style: typography.screenTitle
                          .copyWith(color: colors.fgNeutral)),
                  const SizedBox(height: 4),
                  Text('Section title',
                      style: typography.sectionTitle
                          .copyWith(color: colors.fgNeutral)),
                  const SizedBox(height: 4),
                  Text('Title',
                      style:
                          typography.title.copyWith(color: colors.fgNeutral)),
                  const SizedBox(height: 4),
                  Text('Body text',
                      style: typography.body.copyWith(color: colors.fgNeutral)),
                  const SizedBox(height: 4),
                  Text(
                    'Caption text',
                    style: typography.caption
                        .copyWith(color: colors.fgNeutralMuted),
                  ),
                ],
              ),
            ),
            ...moreComponentSections(context),
          ],
        ),
      ),
    );
  }
}

class _LoadingButtonDemo extends StatefulWidget {
  const _LoadingButtonDemo();

  @override
  State<_LoadingButtonDemo> createState() => _LoadingButtonDemoState();
}

class _LoadingButtonDemoState extends State<_LoadingButtonDemo> {
  bool _loading = false;

  Future<void> _start() async {
    if (_loading) {
      return;
    }
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SeedButton(
      label: _loading ? 'Saving' : 'Save',
      variant: SeedButtonVariant.neutralSolid,
      isLoading: _loading,
      onPressed: () {
        _start();
      },
    );
  }
}

class _TriStateCheckboxDemo extends StatefulWidget {
  const _TriStateCheckboxDemo();

  @override
  State<_TriStateCheckboxDemo> createState() => _TriStateCheckboxDemoState();
}

class _TriStateCheckboxDemoState extends State<_TriStateCheckboxDemo> {
  bool _checked = false;
  bool _indeterminate = true;

  @override
  Widget build(BuildContext context) {
    return SeedCheckbox(
      label: 'Partially selected',
      checked: _checked,
      indeterminate: _indeterminate,
      onChanged: (bool value) {
        setState(() {
          _checked = value;
          _indeterminate = false;
        });
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = context.seedColors;
    final SeedTypography typography = context.seedTypography;
    return SeedCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title,
              style: typography.title.copyWith(color: colors.fgNeutral)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = context.seedColors;
    final SeedTypography typography = context.seedTypography;
    return SizedBox(
      width: 76,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(context.seedRadii.r2),
              border: Border.all(color: colors.strokeNeutralWeak),
            ),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: typography.caption.copyWith(color: colors.fgNeutralMuted)),
        ],
      ),
    );
  }
}

class _RadiusSample extends StatelessWidget {
  const _RadiusSample({required this.label, required this.radius});

  final String label;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = context.seedColors;
    final SeedTypography typography = context.seedTypography;
    return Column(
      children: <Widget>[
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.bgNeutralWeak,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: colors.strokeNeutralWeak),
          ),
          child: Text(label,
              style: typography.caption.copyWith(color: colors.fgNeutral)),
        ),
        const SizedBox(height: 4),
        Text(radius.round().toString(),
            style: typography.caption.copyWith(color: colors.fgNeutralMuted)),
      ],
    );
  }
}
