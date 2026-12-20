import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

String _dateLabel(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}.$month.$day';
}

List<Widget> moreComponentSections(BuildContext context) {
  String bottomNavigationValue = 'home';
  String menuAction = 'None';
  DateTime? selectedDate;
  SeedDateRange? selectedRange;
  return <Widget>[
    _MoreCard(
      title: 'List',
      child: SeedList(
        children: <Widget>[
          const SeedListHeader(title: 'Neighborhood'),
          SeedListItem(
            title: 'Gangnam-gu',
            description: 'Seoul',
            prefix: const Icon(Icons.location_on_outlined),
            suffix: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const SeedListItem(
            title: 'Selected item',
            description: 'Highlighted row',
            prefix: Icon(Icons.check_circle_outline),
            selected: true,
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Bottom navigation',
      child: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(context.seedRadii.r4),
            child: SeedBottomNavigation(
              semanticLabel: 'Bottom navigation',
              items: <SeedBottomNavigationItem>[
                const SeedBottomNavigationItem(
                  value: 'home',
                  label: 'Home',
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                ),
                SeedBottomNavigationItem(
                  value: 'inbox',
                  label: 'Inbox',
                  icon: const Icon(Icons.inbox_outlined),
                  selectedIcon: const Icon(Icons.inbox),
                  badge: const SeedBottomNavigationBadge.large(count: 3),
                ),
                const SeedBottomNavigationItem(
                  value: 'me',
                  label: 'Me',
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                ),
              ],
              selectedValue: bottomNavigationValue,
              onValueChange: (String value) {
                setState(() {
                  bottomNavigationValue = value;
                });
              },
            ),
          );
        },
      ),
    ),
    _MoreCard(
      title: 'Tabs',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.seedRadii.r4),
        child: SeedTabs(
          defaultValue: 'home',
          onValueChange: (String value) {},
          children: <Widget>[
            SeedTabList(
              tabs: const <SeedTab>[
                SeedTab(value: 'home', label: 'Home'),
                SeedTab(value: 'saved', label: 'Saved', notification: true),
                SeedTab(value: 'settings', label: 'Settings'),
              ],
            ),
          ],
        ),
      ),
    ),
    const _MoreCard(
      title: 'Accordion',
      child: SeedAccordion(
        defaultValues: <String>['one'],
        children: <Widget>[
          const SeedAccordionItem(
            value: 'one',
            title: 'What is Sprout UI?',
            description: 'Design system overview',
            content: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                  'Sprout UI provides tokens and components for products.'),
            ),
          ),
          const SeedAccordionItem(
            value: 'two',
            title: 'How do I theme it?',
            content: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Use SeedTheme.light or SeedTheme.dark.'),
            ),
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Tag group',
      child: SeedTagGroup(
        children: <Widget>[
          const SeedTagGroupItem(label: 'Seoul'),
          const SeedTagGroupItem(
            label: 'Verified',
            prefixIcon: Icon(Icons.verified_outlined),
          ),
          SeedTagGroupItem(
            label: 'Selected',
            tone: SeedTagGroupTone.brand,
            selected: true,
            onTap: () {},
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Alert dialog',
      child: Builder(
        builder: (BuildContext context) {
          return SeedButton(
            label: 'Show alert dialog',
            variant: SeedButtonVariant.criticalSolid,
            onPressed: () async {
              await showSeedAlertDialog<void>(
                context: context,
                title: 'Delete item?',
                description: 'This action cannot be undone.',
                actions: <Widget>[
                  SeedButton(
                    label: 'Cancel',
                    variant: SeedButtonVariant.neutralWeak,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  SeedButton(
                    label: 'Delete',
                    variant: SeedButtonVariant.criticalSolid,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              );
            },
          );
        },
      ),
    ),
    _MoreCard(
      title: 'Help bubble',
      child: Align(
        alignment: Alignment.centerLeft,
        child: SeedHelpBubble(
          placement: SeedHelpBubblePlacement.bottom,
          title: 'Help title',
          description: 'Tap the anchor to open this bubble.',
          showCloseButton: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: context.seedColors.bgNeutralWeakPressed,
              borderRadius: BorderRadius.circular(context.seedRadii.r3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.help_outline,
                  size: 18,
                  color: context.seedColors.fgBrand,
                ),
                const SizedBox(width: 6),
                Text(
                  'Help anchor',
                  style: context.seedTypography.body.copyWith(
                    color: context.seedColors.fgBrand,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    _MoreCard(
      title: 'Menu',
      child: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SeedMenu(
                trigger: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: context.seedColors.bgNeutralWeakPressed,
                    borderRadius: BorderRadius.circular(context.seedRadii.r3),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.more_horiz,
                        size: 18,
                        color: context.seedColors.fgNeutral,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Open menu',
                        style: context.seedTypography.body.copyWith(
                          color: context.seedColors.fgNeutral,
                        ),
                      ),
                    ],
                  ),
                ),
                groups: <Widget>[
                  SeedMenuGroup(
                    label: 'Actions',
                    children: <Widget>[
                      SeedMenuItem(
                        label: 'Add to library',
                        description: 'Save for later',
                        prefixIcon: const Icon(Icons.add),
                        onTap: () {
                          setState(() {
                            menuAction = 'Add';
                          });
                        },
                      ),
                      SeedMenuItem(
                        label: 'Delete',
                        prefixIcon: const Icon(Icons.delete_outline),
                        onTap: () {
                          setState(() {
                            menuAction = 'Delete';
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Last action: $menuAction',
                style: context.seedTypography.caption.copyWith(
                  color: context.seedColors.fgNeutralMuted,
                ),
              ),
            ],
          );
        },
      ),
    ),
    _MoreCard(
      title: 'Notification badge',
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: const <Widget>[
          SeedNotificationBadge(size: SeedNotificationBadgeSize.small),
          SeedNotificationBadge(count: 12),
          SeedNotificationBadge(label: 'N'),
        ],
      ),
    ),
    const _MoreCard(
      title: 'Field',
      child: SeedField(
        label: 'Email',
        indicator: 'Required',
        showRequiredIndicator: true,
        description: 'We never share your address.',
        child: SeedTextField(placeholder: 'name@example.com'),
      ),
    ),
    _MoreCard(
      title: 'Input button',
      child: SeedInputButton(
        value: '2026.12.20',
        prefixIcon: const Icon(Icons.calendar_today_outlined),
        showClearButton: true,
        clearButtonLabel: 'Clear',
        onClear: () {},
        onPressed: () {},
      ),
    ),
    _MoreCard(
      title: 'Search bar',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.seedRadii.r4),
        child: SeedSearchBar(
          placeholder: 'Search components',
          semanticLabel: 'Search components',
          closeLabel: 'Close',
          onChanged: (String value) {},
          onSubmitted: (String value) {},
        ),
      ),
    ),
    _MoreCard(
      title: 'Select',
      child: SeedSelect(
        defaultValue: 'apple',
        placeholder: 'Select fruit',
        onValueChange: (String value) {},
        items: const <SeedSelectItem>[
          SeedSelectItem(value: 'apple', label: 'Apple'),
          SeedSelectItem(value: 'banana', label: 'Banana'),
          SeedSelectItem(value: 'cherry', label: 'Cherry'),
        ],
      ),
    ),
    _MoreCard(
      title: 'Select box',
      child: const SeedSelectBoxGroup(
        defaultValue: 'standard',
        columns: 1,
        children: <Widget>[
          SeedSelectBox(
            value: 'standard',
            title: 'Standard delivery',
            description: 'Arrives in 3-5 days',
          ),
          SeedSelectBox(
            value: 'express',
            title: 'Express delivery',
            description: 'Arrives in 1-2 days',
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Segmented control',
      child: SeedSegmentedControl(
        defaultValue: 'home',
        onValueChange: (String value) {},
        items: const <SeedSegmentedControlItem>[
          SeedSegmentedControlItem(value: 'home', label: 'Home'),
          SeedSegmentedControlItem(value: 'work', label: 'Work'),
          SeedSegmentedControlItem(value: 'other', label: 'Other'),
        ],
      ),
    ),
    _MoreCard(
      title: 'Segmented text input',
      child: SeedSegmentedTextInput(
        label: 'Gift card code',
        description: 'Enter the 8-digit gift card code.',
        children: const <Widget>[
          SeedSegmentedTextInputSegment(
            length: 4,
            placeholder: '0000',
            semanticLabel: 'First four digits',
          ),
          SeedSegmentedTextInputSeparator(text: '-'),
          SeedSegmentedTextInputSegment(
            length: 4,
            placeholder: '0000',
            semanticLabel: 'Last four digits',
          ),
        ],
      ),
    ),
    const _MoreCard(
      title: 'Verification code',
      child: _OtpVerificationDemo(),
    ),
    _MoreCard(
      title: 'Slider',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: SeedSlider(
          min: 0,
          max: 100,
          defaultValues: const <double>[40],
          onValuesChange: (List<double> values) {},
        ),
      ),
    ),
    _MoreCard(
      title: 'Quantity picker',
      child: SeedQuantityPicker(
        min: 0,
        max: 9,
        defaultValue: 2,
        onValueChange: (int value) {},
      ),
    ),
    _MoreCard(
      title: 'Date picker',
      child: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SeedInputButton(
                value: selectedDate == null ? null : _dateLabel(selectedDate!),
                placeholder: 'Select a date',
                prefixIcon: const Icon(Icons.calendar_today_outlined),
                onPressed: () async {
                  final DateTime? result = await showSeedDatePickerSheet(
                    context: context,
                    title: 'Select date',
                    description: 'Choose a date to continue.',
                    initialViewDate: DateTime(2026, 12, 1),
                    initialDate: selectedDate,
                    today: DateTime(2026, 12, 20),
                    locale: 'en-US',
                    confirmLabel: 'Select',
                    cancelLabel: 'Cancel',
                  );
                  if (!context.mounted || result == null) {
                    return;
                  }
                  setState(() {
                    selectedDate = result;
                  });
                },
              ),
              const SizedBox(height: 8),
              SeedInputButton(
                value: selectedRange == null
                    ? null
                    : '${_dateLabel(selectedRange!.start)} - '
                        '${_dateLabel(selectedRange!.end!)}',
                placeholder: 'Select a date range',
                prefixIcon: const Icon(Icons.date_range_outlined),
                onPressed: () async {
                  final SeedDateRange? result =
                      await showSeedDateRangePickerSheet(
                    context: context,
                    title: 'Select date range',
                    description: 'Choose check-in and check-out dates.',
                    initialViewDate: DateTime(2026, 12, 1),
                    initialRange: selectedRange,
                    today: DateTime(2026, 12, 20),
                    locale: 'en-US',
                    confirmLabel: 'Select',
                    cancelLabel: 'Cancel',
                  );
                  if (!context.mounted || result == null) {
                    return;
                  }
                  setState(() {
                    selectedRange = result;
                  });
                },
              ),
            ],
          );
        },
      ),
    ),
    _MoreCard(
      title: 'Time picker',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.seedRadii.r4),
        child: SeedTimePicker(
          defaultValue: const TimeOfDay(hour: 10, minute: 30),
          width: 280,
          onValueChange: (TimeOfDay value) {},
        ),
      ),
    ),
    _MoreCard(
      title: 'Wheel picker',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.seedRadii.r4),
        child: SeedWheelPicker(
          options: const <SeedWheelPickerOption>[
            SeedWheelPickerOption(value: 'a', label: 'Alpha'),
            SeedWheelPickerOption(value: 'b', label: 'Bravo'),
            SeedWheelPickerOption(value: 'c', label: 'Charlie'),
            SeedWheelPickerOption(value: 'd', label: 'Delta'),
          ],
          defaultValue: 'b',
          width: 220,
          height: 180,
          onValueChange: (String value) {},
        ),
      ),
    ),
    _MoreCard(
      title: 'Attachment input',
      child: SeedAttachmentInput(
        maxCount: 2,
        onAdd: () {},
        children: const <Widget>[
          SeedAttachmentInputItem(name: 'resume.pdf', meta: '120 KB'),
        ],
      ),
    ),
    _MoreCard(
      title: 'Page banner',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SeedPageBanner(
            title: 'New feature available',
            description: 'Try the refreshed home screen.',
            actionLabel: 'View',
            onAction: () {},
          ),
          const SizedBox(height: 8),
          const SeedPageBanner(
            title: 'Action required',
            description: 'Verify your account to continue.',
            tone: SeedPageBannerTone.critical,
            variant: SeedPageBannerVariant.solid,
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Reaction button',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          SeedReactionButton(
            label: 'Like',
            prefixIcon: const Icon(Icons.favorite_border, size: 16),
            count: '12',
            onPressed: () {},
          ),
          SeedReactionButton(
            label: 'Love',
            prefixIcon: const Icon(Icons.favorite, size: 16),
            count: '3',
            defaultPressed: true,
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Image frame',
      child: SizedBox(
        width: 220,
        child: SeedImageFrame(
          ratio: 16 / 9,
          stroke: true,
          fallback: const Center(child: Icon(Icons.image_outlined)),
          overlays: const <Widget>[
            SeedImageFrameFloater(
              placement: SeedImageFrameFloaterPlacement.topStart,
              child: SeedImageFrameIndicator(label: '1/5'),
            ),
            SeedImageFrameFloater(
              placement: SeedImageFrameFloaterPlacement.bottomEnd,
              child: SeedImageFrameReactionButton(defaultPressed: true),
            ),
          ],
        ),
      ),
    ),
    _MoreCard(
      title: 'Side navigation',
      child: SizedBox(
        height: 300,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SeedSideNavigation(
              semanticLabel: 'Side navigation',
              header: const SeedSideNavigationHeader(
                child: Text('SPROUT'),
              ),
              footer: SeedSideNavigationFooter(
                child: SeedSideNavigationTrigger(onTap: () {}),
              ),
              child: SeedSideNavigationContent(
                children: <Widget>[
                  SeedSideNavigationGroup(
                    label: 'General',
                    children: <Widget>[
                      SeedSideNavigationItem(
                        label: 'Home',
                        prefixIcon: const Icon(Icons.home_outlined, size: 20),
                        selected: true,
                        onTap: () {},
                      ),
                      SeedSideNavigationCollapsible(
                        label: 'More',
                        prefixIcon: const Icon(Icons.folder_outlined, size: 20),
                        children: <SeedSideNavigationItem>[
                          SeedSideNavigationItem(
                            label: 'Settings',
                            onTap: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SeedSideNavigationInset(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Content area',
                  style: context.seedTypography.body.copyWith(
                    color: context.seedColors.fgNeutral,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    _MoreCard(
      title: 'Side panel',
      child: Builder(
        builder: (BuildContext context) {
          return SeedButton(
            label: 'Open side panel',
            onPressed: () async {
              await showSeedSidePanel<void>(
                context: context,
                title: 'Filters',
                description: 'Refine the list of results.',
                body: const Text('Panel body content'),
                actions: <Widget>[
                  Builder(
                    builder: (BuildContext actionContext) {
                      return SeedButton(
                        label: 'Apply',
                        onPressed: () => Navigator.of(actionContext).pop(),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    ),
    _MoreCard(
      title: 'Contextual floating button',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          SeedContextualFloatingButton(
            label: 'Quick action',
            prefixIcon: const Icon(Icons.bolt_outlined),
            onPressed: () {},
          ),
          SeedContextualFloatingButton(
            icon: const Icon(Icons.add),
            layout: SeedContextualFloatingButtonLayout.iconOnly,
            variant: SeedContextualFloatingButtonVariant.layer,
            semanticLabel: 'Add item',
            onPressed: () {},
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Floating action buttons',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          SeedFab(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {},
          ),
          SeedExtendedFab(
            label: 'Compose',
            prefixIcon: const Icon(Icons.edit_outlined),
            onPressed: () {},
          ),
          SeedFloatingActionButton(
            icon: const Icon(Icons.add),
            label: 'New item',
            onPressed: () {},
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Pagination',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SeedPagination(
          semanticLabel: 'Pagination',
          totalPages: 10,
          defaultPage: 4,
          onPageChange: (int page) {},
        ),
      ),
    ),
    _MoreCard(
      title: 'Table pagination',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SeedTablePagination(
          semanticLabel: 'Table pagination',
          totalItems: 42,
          defaultValue: const SeedTablePaginationValue(page: 1, pageSize: 10),
          pageSizeSuffix: 'per page',
          pageSizeLabelBuilder: (int pageSize) => '$pageSize',
          pageRangeLabelBuilder: (int start, int end) => '$start-$end',
          totalLabelBuilder: (int totalItems) => '/ $totalItems',
          onValueChange: (SeedTablePaginationValue value) {},
        ),
      ),
    ),
    _MoreCard(
      title: 'Skeleton',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: const <Widget>[
          SeedSkeleton(width: 120, height: 16),
          SeedSkeleton(width: 180, height: 12),
          SeedSkeleton(
            width: 48,
            height: 48,
            radius: SeedSkeletonRadius.full,
            tone: SeedSkeletonTone.magic,
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Content placeholder',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: const <Widget>[
          SeedContentPlaceholder(
            type: SeedContentPlaceholderType.defaultType,
            width: 120,
            height: 100,
          ),
          SeedContentPlaceholder(
            type: SeedContentPlaceholderType.food,
            width: 120,
            height: 100,
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Identity placeholder',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: const <Widget>[
          SeedIdentityPlaceholder(
            identity: SeedIdentityPlaceholderIdentity.person,
            width: 96,
            height: 96,
          ),
          SeedIdentityPlaceholder(
            identity: SeedIdentityPlaceholderIdentity.business,
            width: 96,
            height: 96,
          ),
        ],
      ),
    ),
    _MoreCard(
      title: 'Scroll fog',
      child: SizedBox(
        height: 140,
        child: SeedScrollFog(
          hideScrollBar: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List<Widget>.generate(
              12,
              (int index) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Scrollable row ${index + 1}',
                  style: context.seedTypography.body.copyWith(
                    color: context.seedColors.fgNeutral,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ];
}

class _OtpVerificationDemo extends StatefulWidget {
  const _OtpVerificationDemo();

  @override
  State<_OtpVerificationDemo> createState() => _OtpVerificationDemoState();
}

class _OtpVerificationDemoState extends State<_OtpVerificationDemo> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _code = '';

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleChanged(String raw) {
    final String digits = raw.replaceAll(RegExp(r'\D'), '');
    final String next = digits.length > 6 ? digits.substring(0, 6) : digits;
    if (next != raw) {
      _controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
    if (next != _code) {
      final bool completed = next.length == 6;
      setState(() {
        _code = next;
      });
      if (completed) {
        SeedHaptics.selection();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = context.seedColors;
    final SeedRadii radii = context.seedRadii;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final TextStyle labelStyle = SeedTypography.fromScale(
      5,
      weight: SeedTypography.medium,
    ).copyWith(color: colors.fgNeutral);
    final TextStyle helperStyle = SeedTypography.fromScale(
      4,
      weight: SeedTypography.regular,
    ).copyWith(color: colors.fgNeutralSubtle);
    final TextStyle digitStyle = SeedTypography.fromScale(
      6,
      weight: SeedTypography.bold,
    ).copyWith(color: colors.fgNeutral);
    final int activeIndex = _code.length >= 6 ? 5 : _code.length;
    final List<Widget> boxes = <Widget>[];
    for (int index = 0; index < 6; index++) {
      if (index > 0) {
        boxes.add(const SizedBox(width: 8));
      }
      final bool filled = index < _code.length;
      final bool active = _focusNode.hasFocus && index == activeIndex;
      final Color borderColor = active
          ? colors.strokeNeutralContrast
          : filled
              ? colors.strokeNeutralMuted
              : colors.strokeNeutralWeak;
      boxes.add(
        Expanded(
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
            curve: SeedMotion.easing,
            height: 54,
            decoration: BoxDecoration(
              color: colors.bgLayerFloating,
              borderRadius: BorderRadius.circular(radii.r3),
              border: Border.all(
                color: borderColor,
                width: active ? 2 : 1,
              ),
            ),
            child: Center(
              child: filled
                  ? Text(_code[index], style: digitStyle)
                  : active
                      ? Container(
                          width: 1.5,
                          height: 22,
                          decoration: BoxDecoration(
                            color: colors.fgNeutral,
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        )
                      : const SizedBox.shrink(),
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: <Widget>[
        Text('Verification code', style: labelStyle),
        Semantics(
          label: 'Six digit verification code',
          value: _code.isEmpty ? null : _code,
          child: Stack(
            children: <Widget>[
              Row(children: boxes),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    showCursor: false,
                    autocorrect: false,
                    enableSuggestions: false,
                    maxLines: 1,
                    style: const TextStyle(color: Colors.transparent),
                    cursorColor: Colors.transparent,
                    onChanged: _handleChanged,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                      counterText: '',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          _code.length == 6
              ? 'Code entered. You can continue.'
              : 'Enter the 6-digit code we sent to you.',
          style: helperStyle,
        ),
      ],
    );
  }
}

class _MoreCard extends StatelessWidget {
  const _MoreCard({required this.title, required this.child});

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
          Text(
            title,
            style: typography.title.copyWith(color: colors.fgNeutral),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
