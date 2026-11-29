import 'package:flutter/widgets.dart';
import 'package:fossui/fossui.dart';

void main() => runApp(const ExampleApp());

/// Entry point for the fossui example.
///
/// Runs on a bare [WidgetsApp]: the theme is registered through the [FossTheme]
/// scope, and every piece of chrome below it is built from fossui widgets and
/// `package:flutter/widgets.dart`. The header toggles between light and dark so
/// each component can be seen in both.
class ExampleApp extends StatefulWidget {
  /// Creates the example app.
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  bool _isDark = true;

  void _toggleTheme() => setState(() => _isDark = !_isDark);

  @override
  Widget build(BuildContext context) {
    final theme = _isDark ? FossThemeData.dark : FossThemeData.light;
    return FossTheme(
      data: theme,
      child: WidgetsApp(
        title: 'fossui example',
        color: theme.colors.background,
        textStyle: theme.typography.sm.copyWith(color: theme.colors.foreground),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: _Home(isDark: _isDark, onToggleTheme: _toggleTheme),
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({required this.isDark, required this.onToggleTheme});

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.fossTheme.colors.background,
      child: SafeArea(
        child: Column(
          children: [
            _Header(isDark: isDark, onToggleTheme: onToggleTheme),
            // A FossToaster ancestor is required for showFossToast to find a
            // host.
            const Expanded(
              child: FossToaster(
                // FossTabs sizes a horizontal panel to its content, so the
                // scroll lives above the tabs rather than inside a panel.
                child: SingleChildScrollView(
                  child: FossTabs(
                    initialValue: 'controls',
                    tabs: [
                      FossTab(
                        value: 'controls',
                        label: 'Controls',
                        content: _Controls(),
                      ),
                      FossTab(
                        value: 'inputs',
                        label: 'Inputs',
                        content: _Inputs(),
                      ),
                      FossTab(
                        value: 'feedback',
                        label: 'Feedback',
                        content: _Feedback(),
                      ),
                      FossTab(
                        value: 'layout',
                        label: 'Layout',
                        content: _Layout(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title row and the light/dark toggle that sits above the tabs.
class _Header extends StatelessWidget {
  const _Header({required this.isDark, required this.onToggleTheme});

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = context.fossTheme;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing(5),
        vertical: theme.spacing(3),
      ),
      child: Row(
        children: [
          Text('fossui', style: theme.typography.lg.semibold),
          const Spacer(),
          FossButton(
            variant: FossButtonVariant.ghost,
            size: FossButtonSize.sm,
            onPressed: onToggleTheme,
            child: Text(isDark ? 'Light' : 'Dark'),
          ),
        ],
      ),
    );
  }
}

/// Wraps a titled section: a muted label above its content.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.fossTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: t.typography.xs.medium.copyWith(
            color: t.colors.mutedForeground,
          ),
        ),
        SizedBox(height: t.spacing(3)),
        child,
      ],
    );
  }
}

/// A vertically scrolling list of sections with consistent padding and gaps.
class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final spacing = context.fossTheme.spacing;
    return Padding(
      padding: spacing.all(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in children) ...[
            child,
            SizedBox(height: spacing(6)),
          ],
        ],
      ),
    );
  }
}

class _Controls extends StatefulWidget {
  const _Controls();

  @override
  State<_Controls> createState() => _ControlsState();
}

class _ControlsState extends State<_Controls> {
  bool _notify = true;
  bool _terms = false;
  String _plan = 'pro';
  double _volume = 40;
  bool _bold = false;
  String? _align = 'left';
  final Set<String> _topics = {'design'};
  double _rating = 3.5;

  Future<void> _confirmDelete() => showFossDialog<void>(
    context: context,
    builder: (context) => FossDialog(
      title: const Text('Delete project'),
      description: const Text('This cannot be undone.'),
      actions: [
        FossButton(
          variant: FossButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FossButton(
          variant: FossButtonVariant.destructive,
          onPressed: () => Navigator.pop(context),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  void _saved() => showFossToast(
    context,
    const FossToast(
      variant: FossToastVariant.success,
      title: Text('Changes saved'),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final spacing = context.fossTheme.spacing;
    return _Page(
      children: [
        _Section(
          label: 'Buttons',
          child: Wrap(
            spacing: spacing(3),
            runSpacing: spacing(3),
            children: [
              FossButton(onPressed: _saved, child: const Text('Primary')),
              FossButton(
                variant: FossButtonVariant.secondary,
                onPressed: () {},
                child: const Text('Secondary'),
              ),
              FossButton(
                variant: FossButtonVariant.outline,
                onPressed: () {},
                child: const Text('Outline'),
              ),
              FossButton(
                variant: FossButtonVariant.ghost,
                onPressed: () {},
                child: const Text('Ghost'),
              ),
              FossButton(
                variant: FossButtonVariant.destructive,
                onPressed: _confirmDelete,
                child: const Text('Delete'),
              ),
            ],
          ),
        ),
        _Section(
          label: 'Switch and checkbox',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  FossSwitch(
                    value: _notify,
                    onChanged: (v) => setState(() => _notify = v),
                  ),
                  SizedBox(width: spacing(3)),
                  const Text('Email notifications'),
                ],
              ),
              SizedBox(height: spacing(4)),
              FossCheckbox(
                value: _terms,
                label: 'Accept terms and conditions',
                description: 'You agree to the service agreement.',
                onChanged: (v) => setState(() => _terms = v),
              ),
            ],
          ),
        ),
        _Section(
          label: 'Radio group',
          child: FossRadioGroup<String>(
            groupValue: _plan,
            onChanged: (v) => setState(() => _plan = v),
            children: const [
              FossRadio(value: 'free', label: 'Free'),
              FossRadio(value: 'pro', label: 'Pro'),
              FossRadio(value: 'team', label: 'Team'),
            ],
          ),
        ),
        _Section(
          label: 'Slider',
          child: FossSlider(
            value: _volume,
            onChanged: (v) => setState(() => _volume = v),
          ),
        ),
        _Section(
          label: 'Toggle',
          child: FossToggle(
            pressed: _bold,
            onPressedChanged: (v) => setState(() => _bold = v),
            child: const Text('Bold'),
          ),
        ),
        _Section(
          label: 'Toggle group',
          child: FossToggleGroup.single(
            value: _align,
            onChanged: (v) => setState(() => _align = v),
            children: const [
              FossToggleGroupItem(value: 'left', child: Text('Left')),
              FossToggleGroupItem(value: 'center', child: Text('Center')),
              FossToggleGroupItem(value: 'right', child: Text('Right')),
            ],
          ),
        ),
        _Section(
          label: 'Chips',
          child: Wrap(
            spacing: spacing(2),
            runSpacing: spacing(2),
            children: [
              for (final topic in const ['design', 'motion', 'type'])
                FossChip(
                  label: Text(topic),
                  selected: _topics.contains(topic),
                  onSelected: (on) => setState(
                    () => on ? _topics.add(topic) : _topics.remove(topic),
                  ),
                ),
            ],
          ),
        ),
        _Section(
          label: 'Rating',
          child: FossRating(
            value: _rating,
            precision: FossRatingPrecision.half,
            semanticLabel: 'Rating',
            onChanged: (v) => setState(() => _rating = v),
          ),
        ),
      ],
    );
  }
}

class _Inputs extends StatefulWidget {
  const _Inputs();

  @override
  State<_Inputs> createState() => _InputsState();
}

class _InputsState extends State<_Inputs> {
  String? _plan;
  num? _quantity = 1;
  DateTime? _date;
  FossTimeOfDay? _time;
  String? _fruit;
  Set<String> _labels = {'design'};

  static const _fruits = <FossComboboxItem<String>>[
    FossComboboxItem(value: 'apple', label: 'Apple'),
    FossComboboxItem(value: 'banana', label: 'Banana'),
    FossComboboxItem(value: 'cherry', label: 'Cherry'),
    FossComboboxItem(value: 'mango', label: 'Mango'),
  ];

  static const _tags = <FossComboboxItem<String>>[
    FossComboboxItem(value: 'design', label: 'Design'),
    FossComboboxItem(value: 'eng', label: 'Engineering'),
    FossComboboxItem(value: 'ops', label: 'Operations'),
  ];

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        const _Section(
          label: 'Text field',
          child: FossTextField(
            label: 'Email',
            hintText: 'you@example.com',
            helperText: 'We never share it.',
          ),
        ),
        const _Section(
          label: 'Password',
          child: FossTextField(
            label: 'Password',
            hintText: 'Enter a password',
            obscureText: true,
          ),
        ),
        _Section(
          label: 'Select',
          child: FossSelect<String>(
            label: 'Plan',
            placeholder: 'Choose a plan',
            value: _plan,
            onChanged: (v) => setState(() => _plan = v),
            items: const [
              FossSelectItem(value: 'free', label: 'Free'),
              FossSelectItem(value: 'pro', label: 'Pro'),
              FossSelectItem(value: 'team', label: 'Team'),
            ],
          ),
        ),
        _Section(
          label: 'Number field',
          child: FossNumberField(
            value: _quantity,
            min: 0,
            max: 10,
            onChanged: (v) => setState(() => _quantity = v),
          ),
        ),
        _Section(
          label: 'Combobox',
          child: FossCombobox<String>(
            label: 'Fruit',
            hintText: 'Search fruit',
            value: _fruit,
            items: _fruits,
            onChanged: (v) => setState(() => _fruit = v),
          ),
        ),
        const _Section(
          label: 'Autocomplete',
          child: FossAutocomplete(
            label: 'Fruit',
            hintText: 'Type to search',
            items: ['Apple', 'Banana', 'Cherry', 'Mango'],
          ),
        ),
        _Section(
          label: 'Multi combobox',
          child: FossMultiCombobox<String>(
            label: 'Tags',
            hintText: 'Add tags',
            values: _labels,
            items: _tags,
            onChanged: (v) => setState(() => _labels = v),
          ),
        ),
        _Section(
          label: 'Multi select',
          child: FossMultiSelect<String>(
            label: 'Tags',
            placeholder: 'Choose tags',
            values: _labels,
            items: const [
              FossSelectItem(value: 'design', label: 'Design'),
              FossSelectItem(value: 'eng', label: 'Engineering'),
              FossSelectItem(value: 'ops', label: 'Operations'),
            ],
            onChanged: (v) => setState(() => _labels = v),
          ),
        ),
        _Section(
          label: 'Date picker',
          child: FossDatePicker.single(
            selected: _date,
            onSelected: (d) => setState(() => _date = d),
          ),
        ),
        _Section(
          label: 'Time picker',
          child: FossTimePicker(
            value: _time,
            onChanged: (t) => setState(() => _time = t),
          ),
        ),
        const _Section(label: 'One-time code', child: FossOtpField(length: 6)),
        const _Section(
          label: 'Validation',
          child: FossTextField(
            label: 'Email',
            errorText: 'Enter a valid email.',
          ),
        ),
      ],
    );
  }
}

/// A button trigger wired to a [FossPopoverController]: the enabled button
/// consumes its own tap, so it drives the popover through the controller, which
/// also lets the content close itself.
class _PopoverDemo extends StatefulWidget {
  const _PopoverDemo();

  @override
  State<_PopoverDemo> createState() => _PopoverDemoState();
}

class _PopoverDemoState extends State<_PopoverDemo> {
  final _controller = FossPopoverController();

  @override
  Widget build(BuildContext context) {
    final theme = context.fossTheme;
    return FossPopover(
      controller: _controller,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dimensions', style: theme.typography.sm.medium),
          SizedBox(height: theme.spacing(1)),
          Text(
            'Set the width and height of the panel.',
            style: theme.typography.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          SizedBox(height: theme.spacing(3)),
          Align(
            alignment: Alignment.centerRight,
            child: FossButton(
              size: FossButtonSize.sm,
              onPressed: _controller.close,
              child: const Text('Done'),
            ),
          ),
        ],
      ),
      child: FossButton(
        onPressed: _controller.toggle,
        child: const Text('Open popover'),
      ),
    );
  }
}

/// A button that opens an action menu through a [FossMenuController].
class _MenuDemo extends StatefulWidget {
  const _MenuDemo();

  @override
  State<_MenuDemo> createState() => _MenuDemoState();
}

class _MenuDemoState extends State<_MenuDemo> {
  final _controller = FossMenuController();

  void _notify(String action) =>
      showFossToast(context, FossToast(title: Text(action)));

  @override
  Widget build(BuildContext context) {
    return FossMenu(
      controller: _controller,
      items: [
        const FossMenuItem.label('File'),
        FossMenuItem(
          label: 'Rename',
          shortcut: 'F2',
          onSelected: () => _notify('Renamed'),
        ),
        FossMenuItem(label: 'Duplicate', onSelected: () => _notify('Copied')),
        const FossMenuItem.separator(),
        FossMenuItem(
          label: 'Delete',
          destructive: true,
          onSelected: () => _notify('Deleted'),
        ),
      ],
      child: FossButton(
        variant: FossButtonVariant.outline,
        onPressed: _controller.toggle,
        child: const Text('Actions'),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback();

  @override
  Widget build(BuildContext context) {
    final spacing = context.fossTheme.spacing;
    return _Page(
      children: [
        _Section(
          label: 'Alerts',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FossAlert(
                variant: FossAlertVariant.info,
                title: Text('Heads up'),
                description: Text('A new version is available.'),
              ),
              SizedBox(height: spacing(3)),
              const FossAlert(
                variant: FossAlertVariant.success,
                title: Text('Payment received'),
                description: Text('Your subscription is now active.'),
              ),
            ],
          ),
        ),
        _Section(
          label: 'Badges',
          child: Wrap(
            spacing: spacing(2),
            runSpacing: spacing(2),
            children: const [
              FossBadge(label: Text('Primary')),
              FossBadge(
                label: Text('Success'),
                variant: FossBadgeVariant.success,
              ),
              FossBadge(
                label: Text('Warning'),
                variant: FossBadgeVariant.warning,
              ),
              FossBadge(label: Text('Error'), variant: FossBadgeVariant.error),
            ],
          ),
        ),
        const _Section(
          label: 'Progress',
          child: FossProgress(
            value: 0.72,
            label: 'Uploading',
            valueLabel: '72%',
          ),
        ),
        const _Section(
          label: 'Meter',
          child: FossMeter(value: 40, label: 'Storage'),
        ),
        _Section(
          label: 'Skeleton',
          child: Row(
            children: [
              const FossSkeleton.circle(size: 40),
              SizedBox(width: spacing(3)),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FossSkeleton(width: 160, height: 12),
                    SizedBox(height: 8),
                    FossSkeleton(width: 100, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Section(
          label: 'Avatar, spinner, tooltip',
          child: Row(
            children: [
              const FossAvatar(fallback: Text('AB')),
              SizedBox(width: spacing(4)),
              const FossSpinner(size: 22),
              SizedBox(width: spacing(4)),
              const FossTooltip(
                message: 'More information',
                child: Text('Hover me'),
              ),
            ],
          ),
        ),
        const _Section(label: 'Popover', child: _PopoverDemo()),
        const _Section(label: 'Menu', child: _MenuDemo()),
        _Section(
          label: 'Alert dialog',
          child: Align(
            alignment: Alignment.centerLeft,
            child: FossButton(
              variant: FossButtonVariant.outline,
              onPressed: () => showFossAlertDialog<void>(
                context: context,
                builder: (context) => FossAlertDialog(
                  title: const Text('Session expired'),
                  description: const Text('Sign in again to continue.'),
                  actions: [
                    FossButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Sign in'),
                    ),
                  ],
                ),
              ),
              child: const Text('Show alert'),
            ),
          ),
        ),
        _Section(
          label: 'Card',
          child: FossCard(
            title: const Text('Upgrade to Pro'),
            description: const Text('Unlock analytics and priority support.'),
            footer: Align(
              alignment: Alignment.centerRight,
              child: FossButton(onPressed: () {}, child: const Text('Upgrade')),
            ),
          ),
        ),
      ],
    );
  }
}

class _Layout extends StatefulWidget {
  const _Layout();

  @override
  State<_Layout> createState() => _LayoutState();
}

class _LayoutState extends State<_Layout> {
  DateTime? _day;
  bool _alerts = true;
  int _page = 1;
  String _section = 'home';

  Future<void> _openDrawer() => showFossDrawer<void>(
    context: context,
    builder: (context) => const FossDrawer(
      showHandle: true,
      title: Text('Details'),
      content: Text('A panel that slides up from the bottom edge.'),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        const _Section(
          label: 'Text',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FossText.title('Type scale'),
              SizedBox(height: 8),
              FossText.body('Body copy in the muted foreground role.'),
            ],
          ),
        ),
        const _Section(
          label: 'Separator',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Above'),
              SizedBox(height: 12),
              FossSeparator(),
              SizedBox(height: 12),
              Text('Below'),
            ],
          ),
        ),
        const _Section(
          label: 'Accordion',
          child: FossAccordion(
            initialValue: {'a'},
            children: [
              FossAccordionItem(
                value: 'a',
                title: Text('Is it accessible?'),
                child: Text('Yes. It follows the accessibility pattern.'),
              ),
              FossAccordionItem(
                value: 'b',
                title: Text('Is it themeable?'),
                child: Text('Yes. Colors and type come from the theme.'),
              ),
            ],
          ),
        ),
        _Section(
          label: 'List tile',
          child: FossListTile(
            title: const Text('Notifications'),
            subtitle: const Text('Push and email'),
            trailing: FossSwitch(
              value: _alerts,
              onChanged: (v) => setState(() => _alerts = v),
            ),
            onTap: () => setState(() => _alerts = !_alerts),
          ),
        ),
        _Section(
          label: 'Pagination',
          child: FossPagination(
            page: _page,
            pageCount: 10,
            onPageChanged: (p) => setState(() => _page = p),
          ),
        ),
        _Section(
          label: 'Bottom nav bar',
          child: FossBottomNavBar<String>(
            value: _section,
            onChanged: (v) => setState(() => _section = v),
            items: const [
              FossBottomNavItem(value: 'home', label: 'Home'),
              FossBottomNavItem(value: 'search', label: 'Search'),
              FossBottomNavItem(value: 'profile', label: 'Profile'),
            ],
          ),
        ),
        _Section(
          label: 'Calendar',
          child: FossCalendar.single(
            selected: _day,
            onSelected: (d) => setState(() => _day = d),
          ),
        ),
        _Section(
          label: 'Drawer',
          child: FossButton(
            variant: FossButtonVariant.outline,
            onPressed: _openDrawer,
            child: const Text('Open drawer'),
          ),
        ),
      ],
    );
  }
}
