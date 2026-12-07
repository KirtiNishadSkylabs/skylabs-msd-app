import 'package:flutter/material.dart';

/// Material 3 component showcase, one section per entry of
/// https://m3.material.io/components, built only from Flutter SDK widgets
/// (`package:flutter/material.dart`), styled by the app theme.
///
/// A few M3 components have no widget in the Flutter SDK yet (loading
/// indicator, button groups / split button, toolbars, side sheet). Those demos
/// are composed from SDK widgets and say so in their caption.
class M3ShowcasePage extends StatefulWidget {
  const M3ShowcasePage({super.key});

  @override
  State<M3ShowcasePage> createState() => _M3ShowcasePageState();
}

class _M3ShowcasePageState extends State<M3ShowcasePage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scrollFieldController = ScrollController();

  // Buttons
  Set<String> _segmentedSel = <String>{'day'};
  Set<String> _multiSegmentedSel = <String>{'a', 'c'};
  bool _toggleStandard = false;
  bool _toggleFilled = true;
  bool _toggleTonal = false;
  bool _toggleOutlined = true;

  // Navigation
  int _navBarIdx = 0;
  int _navRailIdx = 0;
  int _navDrawerIdx = 0;

  // Checkbox
  bool _cbx1 = true;
  bool _cbx2 = false;
  bool? _cbxTri;
  bool _cbxListTile = true;

  // Chips
  bool _filterChip = true;
  int _choiceChipVal = 0;
  bool _inputChipVisible = true;

  // Switch
  bool _switchVal = true;
  bool _switchListTile = true;

  // Radio
  int _radioVal = 0;

  // Sliders
  double _sliderVal = 0.5;
  double _discreteVal = 40;
  RangeValues _rangeVals = const RangeValues(0.2, 0.8);

  // Date & time pickers
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  DateTimeRange? _dateRange;

  // Menus
  String? _dropdownVal;
  String _popupVal = 'Newest';

  // Toolbars
  int _toolbarSel = 0;

  PersistentBottomSheetController? _persistentSheet;

  @override
  void dispose() {
    _scrollFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      // Side sheet demo (Scaffold.endDrawer is Flutter's side sheet).
      endDrawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                title: Text(
                  'Side sheet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.tune),
                title: Text('Filters'),
                subtitle: Text('Supplementary content on the side'),
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('M3 Component Showcase')),
          SliverList(
            delegate: SliverChildListDelegate([
              ..._appBarsSection(),
              ..._badgesSection(),
              ..._buttonsSection(),
              ..._cardsSection(),
              ..._carouselSection(),
              ..._checkboxSection(),
              ..._chipsSection(),
              ..._dateTimeSection(),
              ..._dialogsSection(),
              ..._dividerSection(),
              ..._listsSection(),
              ..._loadingSection(),
              ..._menusSection(),
              ..._navigationSection(),
              ..._radioSection(),
              ..._scrollFieldsSection(),
              ..._searchSection(),
              ..._sheetsSection(),
              ..._slidersSection(),
              ..._snackbarSection(),
              ..._switchSection(),
              ..._tabsSection(),
              ..._textFieldsSection(),
              ..._toolbarsSection(),
              ..._tooltipsSection(),
              ..._inkSection(),
              const SizedBox(height: 48),
            ]),
          ),
        ],
      ),
    );
  }

  // ─── 1. App bars ─────────────────────────────────────────────────────────────

  List<Widget> _appBarsSection() => [
    const _SectionHeader('App bars'),
    _Demo(
      'AppBar — small (the page header above is SliverAppBar.large)',
      child: _Frame(
        child: AppBar(
          title: const Text('Small app bar'),
          leading: const Icon(Icons.menu),
          actions: const [Icon(Icons.search), SizedBox(width: 8)],
        ),
      ),
    ),
    _Demo(
      'AppBar — center-aligned',
      child: _Frame(
        child: AppBar(
          centerTitle: true,
          title: const Text('Center-aligned'),
          leading: const Icon(Icons.menu),
          actions: const [Icon(Icons.more_vert), SizedBox(width: 8)],
        ),
      ),
    ),
    _Demo(
      'SliverAppBar.medium (scroll the box)',
      child: SizedBox(
        height: 220,
        child: _Frame(
          child: CustomScrollView(
            slivers: [
              const SliverAppBar.medium(
                title: Text('Medium app bar'),
                leading: Icon(Icons.arrow_back),
              ),
              SliverList.builder(
                itemCount: 12,
                itemBuilder: (_, i) => ListTile(title: Text('Row $i')),
              ),
            ],
          ),
        ),
      ),
    ),
    _Demo(
      'BottomAppBar',
      child: _Frame(
        child: BottomAppBar(
          child: Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.menu_outlined),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.search_outlined),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.favorite_outline),
              ),
              const Spacer(),
              FloatingActionButton.small(
                heroTag: 'fab-bab',
                onPressed: () {},
                child: const Icon(Icons.add),
              ),
            ],
          ),
        ),
      ),
    ),
  ];

  // ─── 2. Badges ───────────────────────────────────────────────────────────────

  List<Widget> _badgesSection() => [
    const _SectionHeader('Badges'),
    _Demo(
      'Badge — dot / label / Badge.count / large count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Labeled('Dot', Badge(child: Icon(Icons.email_outlined))),
          _Labeled(
            'Label',
            Badge(label: Text('4'), child: Icon(Icons.email_outlined)),
          ),
          _Labeled(
            'count: 7',
            Badge.count(count: 7, child: Icon(Icons.shopping_bag_outlined)),
          ),
          _Labeled(
            '999+',
            Badge.count(count: 1200, child: Icon(Icons.notifications_outlined)),
          ),
        ],
      ),
    ),
  ];

  // ─── 3. Buttons ──────────────────────────────────────────────────────────────

  List<Widget> _buttonsSection() => [
    const _SectionHeader('Buttons'),
    _Demo(
      'Common buttons — with and without icon',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ElevatedButton(onPressed: () {}, child: const Text('Elevated')),
          FilledButton(onPressed: () {}, child: const Text('Filled')),
          FilledButton.tonal(onPressed: () {}, child: const Text('Tonal')),
          OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
          TextButton(onPressed: () {}, child: const Text('Text')),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Elevated'),
          ),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Filled'),
          ),
          FilledButton.tonalIcon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Tonal'),
          ),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Outlined'),
          ),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Text'),
          ),
        ],
      ),
    ),
    const _Demo(
      'Disabled (onPressed: null)',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ElevatedButton(onPressed: null, child: Text('Elevated')),
          FilledButton(onPressed: null, child: Text('Filled')),
          OutlinedButton(onPressed: null, child: Text('Outlined')),
          TextButton(onPressed: null, child: Text('Text')),
        ],
      ),
    ),
    _Demo(
      'IconButton — Standard / Filled / Tonal / Outlined',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Labeled(
            'Standard',
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.search_outlined),
            ),
          ),
          _Labeled(
            'Filled',
            IconButton.filled(
              onPressed: () {},
              icon: const Icon(Icons.search_outlined),
            ),
          ),
          _Labeled(
            'Tonal',
            IconButton.filledTonal(
              onPressed: () {},
              icon: const Icon(Icons.search_outlined),
            ),
          ),
          _Labeled(
            'Outlined',
            IconButton.outlined(
              onPressed: () {},
              icon: const Icon(Icons.search_outlined),
            ),
          ),
        ],
      ),
    ),
    _Demo(
      'Icon toggle buttons (isSelected + selectedIcon)',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Labeled(
            'Standard',
            IconButton(
              isSelected: _toggleStandard,
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite),
              onPressed: () =>
                  setState(() => _toggleStandard = !_toggleStandard),
            ),
          ),
          _Labeled(
            'Filled',
            IconButton.filled(
              isSelected: _toggleFilled,
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite),
              onPressed: () => setState(() => _toggleFilled = !_toggleFilled),
            ),
          ),
          _Labeled(
            'Tonal',
            IconButton.filledTonal(
              isSelected: _toggleTonal,
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite),
              onPressed: () => setState(() => _toggleTonal = !_toggleTonal),
            ),
          ),
          _Labeled(
            'Outlined',
            IconButton.outlined(
              isSelected: _toggleOutlined,
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite),
              onPressed: () =>
                  setState(() => _toggleOutlined = !_toggleOutlined),
            ),
          ),
        ],
      ),
    ),
    _Demo(
      'FloatingActionButton — Small / Regular / Large / Extended',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FloatingActionButton.small(
            heroTag: 'fab-sm',
            onPressed: () {},
            child: const Icon(Icons.add),
          ),
          FloatingActionButton(
            heroTag: 'fab-md',
            onPressed: () {},
            child: const Icon(Icons.add),
          ),
          FloatingActionButton.large(
            heroTag: 'fab-lg',
            onPressed: () {},
            child: const Icon(Icons.add),
          ),
          FloatingActionButton.extended(
            heroTag: 'fab-ext',
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Extended'),
          ),
        ],
      ),
    ),
    _Demo(
      'SegmentedButton — single select',
      child: SegmentedButton<String>(
        segments: const [
          ButtonSegment(
            value: 'day',
            label: Text('Day'),
            icon: Icon(Icons.today_outlined),
          ),
          ButtonSegment(
            value: 'week',
            label: Text('Week'),
            icon: Icon(Icons.view_week_outlined),
          ),
          ButtonSegment(
            value: 'month',
            label: Text('Month'),
            icon: Icon(Icons.calendar_month_outlined),
          ),
        ],
        selected: _segmentedSel,
        onSelectionChanged: (val) => setState(() => _segmentedSel = val),
      ),
    ),
    _Demo(
      'SegmentedButton — multi select (button group look)',
      child: SegmentedButton<String>(
        multiSelectionEnabled: true,
        emptySelectionAllowed: true,
        segments: const [
          ButtonSegment(value: 'a', label: Text('A')),
          ButtonSegment(value: 'b', label: Text('B')),
          ButtonSegment(value: 'c', label: Text('C')),
        ],
        selected: _multiSegmentedSel,
        onSelectionChanged: (val) => setState(() => _multiSegmentedSel = val),
      ),
    ),
    const _Note(
      'Button groups and split buttons are M3 Expressive components that the '
      'Flutter SDK does not have yet; SegmentedButton is the closest widget.',
    ),
  ];

  // ─── 4. Cards ────────────────────────────────────────────────────────────────

  List<Widget> _cardsSection() => [
    const _SectionHeader('Cards'),
    const _Demo(
      'Card — elevated / filled / outlined',
      child: Column(
        children: [
          Card(
            child: ListTile(
              title: Text('Elevated card'),
              subtitle: Text('Card()'),
            ),
          ),
          SizedBox(height: 8),
          Card.filled(
            child: ListTile(
              title: Text('Filled card'),
              subtitle: Text('Card.filled()'),
            ),
          ),
          SizedBox(height: 8),
          Card.outlined(
            child: ListTile(
              title: Text('Outlined card'),
              subtitle: Text('Card.outlined()'),
            ),
          ),
        ],
      ),
    ),
    _Demo(
      'Card — interactive (InkWell inside, clipped)',
      child: Card.outlined(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {},
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.spa_outlined, size: 40),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tap me'),
                      Text('Cards that act as a single target'),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    ),
  ];

  // ─── 5. Carousel ─────────────────────────────────────────────────────────────

  List<Widget> _carouselSection() {
    // Carousel items shrink while scrolling; lay the content out at its full
    // width and clip it (the pattern the CarouselView docs recommend).
    Widget item(int i, IconData icon, double width) => ColoredBox(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: ClipRect(
        child: OverflowBox(
          minWidth: width,
          maxWidth: width,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Icon(icon, size: 36), Text('Item $i')],
          ),
        ),
      ),
    );
    const icons = [
      Icons.spa_outlined,
      Icons.content_cut,
      Icons.self_improvement_outlined,
      Icons.face_retouching_natural,
      Icons.favorite_border,
    ];

    return [
      const _SectionHeader('Carousel'),
      _Demo(
        'CarouselView — uncontained (fixed item extent)',
        child: SizedBox(
          height: 150,
          child: CarouselView(
            itemExtent: 140,
            shrinkExtent: 80,
            children: [for (var i = 0; i < 5; i++) item(i, icons[i], 140)],
          ),
        ),
      ),
      _Demo(
        'CarouselView.weighted — hero layout [1, 6, 1]',
        child: SizedBox(
          height: 170,
          child: CarouselView.weighted(
            flexWeights: const [1, 6, 1],
            itemSnapping: true,
            children: [for (var i = 0; i < 5; i++) item(i, icons[i], 300)],
          ),
        ),
      ),
    ];
  }

  // ─── 6. Checkbox ─────────────────────────────────────────────────────────────

  List<Widget> _checkboxSection() => [
    const _SectionHeader('Checkbox'),
    _Demo(
      'Checkbox — checked / unchecked / tristate / error / disabled',
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: 16,
        runSpacing: 12,
        children: [
          _Labeled(
            'Checked',
            Checkbox(
              value: _cbx1,
              onChanged: (v) => setState(() => _cbx1 = v!),
            ),
          ),
          _Labeled(
            'Unchecked',
            Checkbox(
              value: _cbx2,
              onChanged: (v) => setState(() => _cbx2 = v!),
            ),
          ),
          _Labeled(
            'Tristate',
            Checkbox(
              value: _cbxTri,
              tristate: true,
              onChanged: (v) => setState(() => _cbxTri = v),
            ),
          ),
          _Labeled(
            'Error',
            Checkbox(
              value: _cbx2,
              isError: true,
              onChanged: (v) => setState(() => _cbx2 = v!),
            ),
          ),
          const _Labeled('Disabled', Checkbox(value: true, onChanged: null)),
        ],
      ),
    ),
    _Demo(
      'CheckboxListTile',
      child: CheckboxListTile(
        title: const Text('Enable notifications'),
        subtitle: const Text('Get updates about your activity'),
        value: _cbxListTile,
        onChanged: (v) => setState(() => _cbxListTile = v!),
      ),
    ),
  ];

  // ─── 7. Chips ────────────────────────────────────────────────────────────────

  List<Widget> _chipsSection() => [
    const _SectionHeader('Chips'),
    _Demo(
      'Assist (ActionChip) / Filter / Suggestion (ChoiceChip) / Input',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ActionChip(
            avatar: const Icon(Icons.add),
            label: const Text('Assist'),
            onPressed: () {},
          ),
          FilterChip(
            label: const Text('Filter'),
            selected: _filterChip,
            onSelected: (v) => setState(() => _filterChip = v),
          ),
          ChoiceChip(
            label: const Text('Suggestion A'),
            selected: _choiceChipVal == 0,
            onSelected: (_) => setState(() => _choiceChipVal = 0),
          ),
          ChoiceChip(
            label: const Text('Suggestion B'),
            selected: _choiceChipVal == 1,
            onSelected: (_) => setState(() => _choiceChipVal = 1),
          ),
          if (_inputChipVisible)
            InputChip(
              avatar: const CircleAvatar(
                child: Text('A', style: TextStyle(fontSize: 12)),
              ),
              label: const Text('Input'),
              onDeleted: () => setState(() => _inputChipVisible = false),
            )
          else
            ActionChip(
              label: const Text('Restore input chip'),
              onPressed: () => setState(() => _inputChipVisible = true),
            ),
        ],
      ),
    ),
    const _Demo(
      'Disabled and elevated',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ActionChip(label: Text('Disabled'), onPressed: null),
          ActionChip(
            label: Text('Elevated'),
            elevation: 2,
            onPressed: null,
            avatar: Icon(Icons.bolt),
          ),
        ],
      ),
    ),
  ];

  // ─── 8. Date & time pickers ──────────────────────────────────────────────────

  List<Widget> _dateTimeSection() => [
    const _SectionHeader('Date & time pickers'),
    _Demo(
      'Modal date picker — showDatePicker',
      child: OutlinedButton.icon(
        icon: const Icon(Icons.calendar_today_outlined),
        onPressed: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _date,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (picked != null) setState(() => _date = picked);
        },
        label: Text(_ymd(_date)),
      ),
    ),
    _Demo(
      'Modal date picker — input entry mode',
      child: OutlinedButton.icon(
        icon: const Icon(Icons.edit_calendar_outlined),
        onPressed: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _date,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            initialEntryMode: DatePickerEntryMode.input,
          );
          if (picked != null) setState(() => _date = picked);
        },
        label: Text(_ymd(_date)),
      ),
    ),
    _Demo(
      'Date range picker — showDateRangePicker',
      child: OutlinedButton.icon(
        icon: const Icon(Icons.date_range_outlined),
        onPressed: () async {
          final picked = await showDateRangePicker(
            context: context,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            initialDateRange: _dateRange,
          );
          if (picked != null) setState(() => _dateRange = picked);
        },
        label: Text(
          _dateRange == null
              ? 'Select date range'
              : '${_ymd(_dateRange!.start)} → ${_ymd(_dateRange!.end)}',
        ),
      ),
    ),
    _Demo(
      'Docked date picker — CalendarDatePicker (inline)',
      child: Card.outlined(
        child: SizedBox(
          height: 340,
          child: CalendarDatePicker(
            initialDate: _date,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            onDateChanged: (d) => setState(() => _date = d),
          ),
        ),
      ),
    ),
    _Demo(
      'Date input field — InputDatePickerFormField',
      child: Form(
        child: InputDatePickerFormField(
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          initialDate: _date,
          onDateSubmitted: (d) => setState(() => _date = d),
        ),
      ),
    ),
    _Demo(
      'Time picker — dial and input entry modes',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final mode in [
            TimePickerEntryMode.dial,
            TimePickerEntryMode.input,
          ])
            OutlinedButton.icon(
              icon: Icon(
                mode == TimePickerEntryMode.dial
                    ? Icons.access_time_outlined
                    : Icons.keyboard_outlined,
              ),
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: _time,
                  initialEntryMode: mode,
                );
                if (picked != null) setState(() => _time = picked);
              },
              label: Text(
                '${mode == TimePickerEntryMode.dial ? 'Dial' : 'Input'} · '
                '${_time.hour.toString().padLeft(2, '0')}:'
                '${_time.minute.toString().padLeft(2, '0')}',
              ),
            ),
        ],
      ),
    ),
  ];

  // ─── 9. Dialogs ──────────────────────────────────────────────────────────────

  List<Widget> _dialogsSection() => [
    const _SectionHeader('Dialogs'),
    _Demo(
      'Basic dialog — AlertDialog (with icon)',
      child: FilledButton(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: const Icon(Icons.delete_outline),
            title: const Text('Delete item?'),
            content: const Text(
              'This demonstrates the M3 AlertDialog with an icon and two '
              'actions.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Delete'),
              ),
            ],
          ),
        ),
        child: const Text('Open AlertDialog'),
      ),
    ),
    _Demo(
      'SimpleDialog (list of choices)',
      child: FilledButton.tonal(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: const Text('Choose an option'),
            children: [
              for (final o in ['Option 1', 'Option 2', 'Option 3'])
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(o),
                ),
            ],
          ),
        ),
        child: const Text('Open SimpleDialog'),
      ),
    ),
    _Demo(
      'Full-screen dialog — Dialog.fullscreen',
      child: FilledButton(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (ctx) => Dialog.fullscreen(
            child: Scaffold(
              appBar: AppBar(
                title: const Text('Full-screen dialog'),
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Save'),
                  ),
                ],
              ),
              body: const Center(
                child: Text('Full-screen dialog content area'),
              ),
            ),
          ),
        ),
        child: const Text('Open full-screen dialog'),
      ),
    ),
  ];

  // ─── 10. Divider ─────────────────────────────────────────────────────────────

  List<Widget> _dividerSection() => [
    const _SectionHeader('Divider'),
    const _Demo(
      'Divider — full width / inset',
      child: Column(
        children: [
          ListTile(title: Text('Item above')),
          Divider(),
          ListTile(title: Text('Item in the middle')),
          Divider(indent: 16, endIndent: 16),
          ListTile(title: Text('Item below')),
        ],
      ),
    ),
    const _Demo(
      'VerticalDivider',
      child: SizedBox(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Left'),
            VerticalDivider(thickness: 1, indent: 8, endIndent: 8),
            Text('Right'),
          ],
        ),
      ),
    ),
  ];

  // ─── 11. Lists ───────────────────────────────────────────────────────────────

  List<Widget> _listsSection() => [
    const _SectionHeader('Lists'),
    _Demo(
      'ListTile — one / two / three lines',
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.account_circle_outlined),
            title: Text('One-line item'),
            trailing: Icon(Icons.chevron_right),
          ),
          const ListTile(
            leading: Icon(Icons.account_circle_outlined),
            title: Text('Two-line item'),
            subtitle: Text('Supporting text'),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            isThreeLine: true,
            leading: const CircleAvatar(child: Text('A')),
            title: const Text('Three-line item'),
            subtitle: const Text(
              'Supporting text that is long enough to wrap onto a second '
              'line of supporting content.',
            ),
            trailing: Text(
              '8 min',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ),
    ),
    const _Demo(
      'ExpansionTile',
      child: Card.outlined(
        child: ExpansionTile(
          title: Text('Expandable list item'),
          children: [
            ListTile(title: Text('Child 1')),
            ListTile(title: Text('Child 2')),
          ],
        ),
      ),
    ),
  ];

  // ─── 12. Loading & progress ──────────────────────────────────────────────────

  List<Widget> _loadingSection() => [
    const _SectionHeader('Loading & progress'),
    const _Demo(
      'CircularProgressIndicator — determinate & indeterminate (2024 spec)',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Labeled(
            '60%',
            CircularProgressIndicator(year2023: false, value: 0.6),
          ),
          _Labeled('Indeterminate', CircularProgressIndicator(year2023: false)),
        ],
      ),
    ),
    const _Demo(
      'LinearProgressIndicator — determinate & indeterminate (2024 spec)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Labeled('40%', LinearProgressIndicator(year2023: false, value: 0.4)),
          SizedBox(height: 12),
          _Labeled('Indeterminate', LinearProgressIndicator(year2023: false)),
        ],
      ),
    ),
    const _Note(
      'The M3 Expressive "loading indicator" has no Flutter SDK widget yet; '
      'the progress indicators above are the SDK equivalents. They set '
      'year2023: false to follow the current M3 spec (the app theme does not '
      'set this globally).',
    ),
  ];

  // ─── 13. Menus ───────────────────────────────────────────────────────────────

  List<Widget> _menusSection() => [
    const _SectionHeader('Menus'),
    _Demo(
      'DropdownMenu',
      child: DropdownMenu<String>(
        hintText: 'Select an option',
        initialSelection: _dropdownVal,
        onSelected: (v) => setState(() => _dropdownVal = v),
        dropdownMenuEntries: const [
          DropdownMenuEntry(value: 'option1', label: 'Option 1'),
          DropdownMenuEntry(value: 'option2', label: 'Option 2'),
          DropdownMenuEntry(value: 'option3', label: 'Option 3'),
        ],
      ),
    ),
    _Demo(
      'MenuAnchor',
      child: MenuAnchor(
        builder: (ctx, controller, _) => OutlinedButton.icon(
          icon: const Icon(Icons.more_vert),
          label: const Text('Open MenuAnchor'),
          onPressed: controller.isOpen ? controller.close : controller.open,
        ),
        menuChildren: [
          MenuItemButton(
            leadingIcon: const Icon(Icons.edit_outlined),
            onPressed: () {},
            child: const Text('Edit'),
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.share_outlined),
            onPressed: () {},
            child: const Text('Share'),
          ),
          const Divider(),
          MenuItemButton(
            leadingIcon: const Icon(Icons.delete_outline),
            onPressed: () {},
            child: const Text('Delete'),
          ),
        ],
      ),
    ),
    _Demo(
      'PopupMenuButton',
      child: Row(
        children: [
          PopupMenuButton<String>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            initialValue: _popupVal,
            onSelected: (v) => setState(() => _popupVal = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Newest', child: Text('Newest')),
              PopupMenuItem(value: 'Price', child: Text('Price')),
              PopupMenuItem(value: 'Distance', child: Text('Distance')),
            ],
          ),
          Text('Sorted by $_popupVal'),
        ],
      ),
    ),
    _Demo(
      'MenuBar with submenus',
      child: MenuBar(
        children: [
          SubmenuButton(
            menuChildren: [
              MenuItemButton(
                leadingIcon: const Icon(Icons.add),
                onPressed: () {},
                child: const Text('New'),
              ),
              MenuItemButton(
                leadingIcon: const Icon(Icons.folder_open_outlined),
                onPressed: () {},
                child: const Text('Open'),
              ),
              MenuItemButton(
                leadingIcon: const Icon(Icons.save_outlined),
                onPressed: () {},
                child: const Text('Save'),
              ),
            ],
            child: const Text('File'),
          ),
          SubmenuButton(
            menuChildren: [
              MenuItemButton(
                leadingIcon: const Icon(Icons.content_cut),
                onPressed: () {},
                child: const Text('Cut'),
              ),
              MenuItemButton(
                leadingIcon: const Icon(Icons.content_copy_outlined),
                onPressed: () {},
                child: const Text('Copy'),
              ),
              MenuItemButton(
                leadingIcon: const Icon(Icons.content_paste_outlined),
                onPressed: () {},
                child: const Text('Paste'),
              ),
            ],
            child: const Text('Edit'),
          ),
        ],
      ),
    ),
  ];

  // ─── 14. Navigation ──────────────────────────────────────────────────────────

  List<Widget> _navigationSection() => [
    const _SectionHeader('Navigation'),
    _Demo(
      'NavigationBar',
      child: _Frame(
        child: NavigationBar(
          selectedIndex: _navBarIdx,
          onDestinationSelected: (i) => setState(() => _navBarIdx = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Badge(child: Icon(Icons.explore_outlined)),
              selectedIcon: Badge(child: Icon(Icons.explore)),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    ),
    _Demo(
      'NavigationDrawer (inline demo)',
      child: SizedBox(
        height: 260,
        child: _Frame(
          child: NavigationDrawer(
            selectedIndex: _navDrawerIdx,
            onDestinationSelected: (i) => setState(() => _navDrawerIdx = i),
            children: const [
              Padding(
                padding: EdgeInsets.fromLTRB(28, 16, 16, 10),
                child: Text('Navigation drawer'),
              ),
              NavigationDrawerDestination(
                icon: Icon(Icons.message_outlined),
                selectedIcon: Icon(Icons.message),
                label: Text('Messages'),
              ),
              NavigationDrawerDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: Text('Profile'),
              ),
              NavigationDrawerDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: Text('Settings'),
              ),
            ],
          ),
        ),
      ),
    ),
    _Demo(
      'NavigationRail',
      child: SizedBox(
        height: 220,
        child: _Frame(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _navRailIdx,
                onDestinationSelected: (i) => setState(() => _navRailIdx = i),
                labelType: NavigationRailLabelType.selected,
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: Text('Home'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.search_outlined),
                    selectedIcon: Icon(Icons.search),
                    label: Text('Search'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.settings_outlined),
                    selectedIcon: Icon(Icons.settings),
                    label: Text('Settings'),
                  ),
                ],
              ),
              const VerticalDivider(thickness: 1, width: 1),
              Expanded(
                child: Center(child: Text('Content for tab $_navRailIdx')),
              ),
            ],
          ),
        ),
      ),
    ),
  ];

  // ─── 15. Radio button ────────────────────────────────────────────────────────

  List<Widget> _radioSection() => [
    const _SectionHeader('Radio button'),
    _Demo(
      'RadioGroup + Radio / RadioListTile',
      // RadioGroup owns the selection (the groupValue / onChanged on each
      // radio are deprecated).
      child: RadioGroup<int>(
        groupValue: _radioVal,
        onChanged: (v) => setState(() => _radioVal = v ?? _radioVal),
        child: Column(
          children: [
            for (var i = 0; i < 3; i++)
              RadioListTile<int>(title: Text('Option ${i + 1}'), value: i),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Labeled('Radio 3', Radio<int>(value: 3)),
                _Labeled('Radio 4', Radio<int>(value: 4)),
                _Labeled('Disabled', Radio<int>(value: 5, enabled: false)),
              ],
            ),
          ],
        ),
      ),
    ),
  ];

  // ─── 16. Scroll fields ───────────────────────────────────────────────────────

  List<Widget> _scrollFieldsSection() => [
    const _SectionHeader('Scroll fields'),
    _Demo(
      'Scrollbar around a scrollable list',
      child: SizedBox(
        height: 160,
        child: Card.outlined(
          child: Scrollbar(
            controller: _scrollFieldController,
            thumbVisibility: true,
            child: ListView.builder(
              controller: _scrollFieldController,
              itemCount: 20,
              itemBuilder: (_, i) =>
                  ListTile(dense: true, title: Text('Scrollable row $i')),
            ),
          ),
        ),
      ),
    ),
    const _Demo(
      'Scrollable text field (maxLines + counter)',
      child: TextField(
        maxLines: 3,
        maxLength: 200,
        decoration: InputDecoration(
          labelText: 'Notes',
          hintText: 'Type enough lines to make the field scroll',
          border: OutlineInputBorder(),
        ),
      ),
    ),
    const _Note(
      '"Scroll fields" is not a named M3 component; this section covers the '
      'scrolling pieces the SDK provides (Scrollbar and a multi-line field).',
    ),
  ];

  // ─── 17. Search ──────────────────────────────────────────────────────────────

  List<Widget> _searchSection() => [
    const _SectionHeader('Search'),
    _Demo(
      'SearchBar',
      child: SearchBar(
        hintText: 'Search…',
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16),
        ),
        leading: const Icon(Icons.search),
        trailing: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.mic_none_outlined),
          ),
        ],
      ),
    ),
    _Demo(
      'SearchAnchor — opens a full-screen search view with suggestions',
      child: SearchAnchor(
        builder: (context, controller) => SearchBar(
          controller: controller,
          hintText: 'Search with suggestions…',
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16),
          ),
          leading: const Icon(Icons.search),
          onTap: controller.openView,
          onChanged: (_) => controller.openView(),
        ),
        suggestionsBuilder: (context, controller) => [
          for (var i = 1; i <= 3; i++)
            ListTile(
              leading: const Icon(Icons.history),
              title: Text('Suggestion $i'),
              onTap: () => controller.closeView('Suggestion $i'),
            ),
        ],
      ),
    ),
    _Demo(
      'SearchAnchor.bar (docked view)',
      child: SearchAnchor.bar(
        barHintText: 'Search (docked)…',
        viewConstraints: const BoxConstraints(maxHeight: 220),
        isFullScreen: false,
        suggestionsBuilder: (context, controller) => [
          for (var i = 1; i <= 3; i++)
            ListTile(
              title: Text('Result $i'),
              onTap: () => controller.closeView('Result $i'),
            ),
        ],
      ),
    ),
  ];

  // ─── 18. Sheets ──────────────────────────────────────────────────────────────

  List<Widget> _sheetsSection() => [
    const _SectionHeader('Sheets'),
    _Demo(
      'Modal bottom sheet — showModalBottomSheet',
      child: FilledButton(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (ctx) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Modal bottom sheet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text('Drag the handle down or tap outside to dismiss.'),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Accept'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        child: const Text('Open modal bottom sheet'),
      ),
    ),
    _Demo(
      'Standard bottom sheet — Scaffold.showBottomSheet (stays interactive)',
      child: FilledButton.tonal(
        onPressed: () {
          _persistentSheet?.close();
          _persistentSheet = _scaffoldKey.currentState?.showBottomSheet(
            (ctx) => SizedBox(
              height: 160,
              width: double.infinity,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Text(
                    'Standard bottom sheet',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const Text('The page behind stays scrollable.'),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _persistentSheet?.close(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
            showDragHandle: true,
          );
        },
        child: const Text('Open standard bottom sheet'),
      ),
    ),
    _Demo(
      'Side sheet — Scaffold.endDrawer (SDK equivalent)',
      child: OutlinedButton(
        onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
        child: const Text('Open side sheet'),
      ),
    ),
  ];

  // ─── 19. Sliders ─────────────────────────────────────────────────────────────

  List<Widget> _slidersSection() => [
    const _SectionHeader('Sliders'),
    _Demo(
      'Slider — continuous (2024 spec)',
      child: Column(
        children: [
          Slider(
            year2023: false,
            value: _sliderVal,
            label: '${(_sliderVal * 100).round()}%',
            onChanged: (v) => setState(() => _sliderVal = v),
          ),
          Text(
            'Value: ${(_sliderVal * 100).round()}%',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
    _Demo(
      'Slider — discrete (divisions + value label)',
      child: Slider(
        year2023: false,
        value: _discreteVal,
        max: 100,
        divisions: 10,
        label: '${_discreteVal.round()}',
        onChanged: (v) => setState(() => _discreteVal = v),
      ),
    ),
    _Demo(
      'RangeSlider',
      child: Column(
        children: [
          RangeSlider(
            year2023: false,
            values: _rangeVals,
            divisions: 10,
            labels: RangeLabels(
              '${(_rangeVals.start * 100).round()}%',
              '${(_rangeVals.end * 100).round()}%',
            ),
            onChanged: (v) => setState(() => _rangeVals = v),
          ),
          Text(
            '${(_rangeVals.start * 100).round()}% – '
            '${(_rangeVals.end * 100).round()}%',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
    const _Demo(
      'Slider — disabled',
      child: Slider(year2023: false, value: 0.3, onChanged: null),
    ),
  ];

  // ─── 20. Snackbar ────────────────────────────────────────────────────────────

  List<Widget> _snackbarSection() => [
    const _SectionHeader('Snackbar'),
    _Demo(
      'SnackBar — message / with action',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.tonal(
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Single-line snackbar'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
            },
            child: const Text('Message'),
          ),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: const Text('Snackbar with an action and close'),
                    action: SnackBarAction(label: 'Undo', onPressed: () {}),
                    behavior: SnackBarBehavior.floating,
                    showCloseIcon: true,
                  ),
                );
            },
            child: const Text('With action'),
          ),
        ],
      ),
    ),
  ];

  // ─── 21. Switch ──────────────────────────────────────────────────────────────

  List<Widget> _switchSection() => [
    const _SectionHeader('Switch'),
    _Demo(
      'Switch — on / off / with icon / disabled',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Labeled(
            'On',
            Switch(
              value: _switchVal,
              onChanged: (v) => setState(() => _switchVal = v),
            ),
          ),
          _Labeled(
            'Off',
            Switch(
              value: !_switchVal,
              onChanged: (v) => setState(() => _switchVal = !v),
            ),
          ),
          _Labeled(
            'Icon',
            Switch(
              value: _switchVal,
              thumbIcon: WidgetStateProperty.resolveWith(
                (states) => Icon(
                  states.contains(WidgetState.selected)
                      ? Icons.check
                      : Icons.close,
                ),
              ),
              onChanged: (v) => setState(() => _switchVal = v),
            ),
          ),
          const _Labeled('Disabled', Switch(value: true, onChanged: null)),
        ],
      ),
    ),
    _Demo(
      'SwitchListTile',
      child: SwitchListTile(
        title: const Text('Enable dark mode'),
        subtitle: const Text('Applies to this device only'),
        value: _switchListTile,
        onChanged: (v) => setState(() => _switchListTile = v),
      ),
    ),
  ];

  // ─── 22. Tabs ────────────────────────────────────────────────────────────────

  List<Widget> _tabsSection() => [
    const _SectionHeader('Tabs'),
    const _Demo(
      'Primary tabs — TabBar',
      child: SizedBox(
        height: 120,
        child: DefaultTabController(
          length: 3,
          child: Column(
            children: [
              TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.flight), text: 'Flights'),
                  Tab(icon: Icon(Icons.hotel), text: 'Hotels'),
                  Tab(icon: Icon(Icons.directions_car), text: 'Cars'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    Center(child: Text('Content 1')),
                    Center(child: Text('Content 2')),
                    Center(child: Text('Content 3')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    const _Demo(
      'Secondary tabs — TabBar.secondary',
      child: SizedBox(
        height: 120,
        child: DefaultTabController(
          length: 3,
          child: Column(
            children: [
              TabBar.secondary(
                tabs: [
                  Tab(text: 'Overview'),
                  Tab(text: 'Specs'),
                  Tab(text: 'Reviews'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    Center(child: Text('Overview')),
                    Center(child: Text('Specs')),
                    Center(child: Text('Reviews')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    const _Demo(
      'Scrollable tabs — isScrollable',
      child: SizedBox(
        height: 56,
        child: DefaultTabController(
          length: 8,
          child: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Massage'),
              Tab(text: 'Spas & Retreats'),
              Tab(text: 'Skin & Beauty'),
              Tab(text: 'Hair & Nails'),
              Tab(text: 'Wellness'),
              Tab(text: 'Facials'),
              Tab(text: 'Waxing'),
              Tab(text: 'Yoga'),
            ],
          ),
        ),
      ),
    ),
  ];

  // ─── 23. Text fields ─────────────────────────────────────────────────────────

  List<Widget> _textFieldsSection() => [
    const _SectionHeader('Text fields'),
    const _Demo(
      'Filled text field',
      child: TextField(
        decoration: InputDecoration(
          filled: true,
          labelText: 'Label',
          hintText: 'Filled text field',
          helperText: 'Supporting text',
          prefixIcon: Icon(Icons.person_outline),
        ),
      ),
    ),
    const _Demo(
      'Outlined text field',
      child: TextField(
        decoration: InputDecoration(
          labelText: 'Label',
          hintText: 'Outlined text field',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.email_outlined),
          suffixIcon: Icon(Icons.clear),
        ),
      ),
    ),
    const _Demo(
      'Error state',
      child: TextField(
        obscureText: true,
        decoration: InputDecoration(
          labelText: 'Password',
          errorText: 'Password must be at least 8 characters',
          prefixIcon: Icon(Icons.lock_outline),
          border: OutlineInputBorder(),
        ),
      ),
    ),
    const _Demo(
      'Disabled',
      child: TextField(
        enabled: false,
        decoration: InputDecoration(
          labelText: 'Disabled',
          hintText: 'This field cannot be edited',
          prefixIcon: Icon(Icons.block),
          border: OutlineInputBorder(),
        ),
      ),
    ),
    const _Demo(
      'With prefix / suffix text and counter',
      child: TextField(
        maxLength: 10,
        keyboardType: TextInputType.phone,
        decoration: InputDecoration(
          labelText: 'Phone',
          prefixText: '+91 ',
          border: OutlineInputBorder(),
        ),
      ),
    ),
  ];

  // ─── 24. Toolbars ────────────────────────────────────────────────────────────

  List<Widget> _toolbarsSection() => [
    const _SectionHeader('Toolbars'),
    _Demo(
      'Docked toolbar — composed from Material + IconButton',
      child: _Frame(
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final (i, icon) in [
                  Icons.format_bold,
                  Icons.format_italic,
                  Icons.format_underlined,
                  Icons.link,
                ].indexed)
                  IconButton(
                    isSelected: _toolbarSel == i,
                    icon: Icon(icon),
                    onPressed: () => setState(() => _toolbarSel = i),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
    _Demo(
      'Floating toolbar — composed from Material (StadiumBorder) + buttons',
      child: Center(
        child: Material(
          elevation: 3,
          shape: const StadiumBorder(),
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.undo)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.redo)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.share)),
                const SizedBox(width: 4),
                FilledButton(onPressed: () {}, child: const Text('Save')),
              ],
            ),
          ),
        ),
      ),
    ),
    const _Note(
      'M3 Expressive docked and floating toolbars have no Flutter SDK '
      'widget yet, so these are built from SDK primitives.',
    ),
  ];

  // ─── 25. Tooltips ────────────────────────────────────────────────────────────

  List<Widget> _tooltipsSection() => [
    const _SectionHeader('Tooltips'),
    _Demo(
      'Plain tooltip — tap, hover or long-press',
      child: Tooltip(
        message: 'Add to favourites',
        triggerMode: TooltipTriggerMode.tap,
        child: IconButton(
          onPressed: () {},
          icon: const Icon(Icons.favorite_border),
        ),
      ),
    ),
    _Demo(
      'Rich tooltip — richMessage',
      child: Tooltip(
        triggerMode: TooltipTriggerMode.tap,
        showDuration: const Duration(seconds: 4),
        richMessage: TextSpan(
          children: [
            TextSpan(
              text: 'Rich tooltip\n',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: Colors.white),
            ),
            const TextSpan(
              text: 'Longer supporting text can sit under a bold subhead.',
            ),
          ],
        ),
        child: const Icon(Icons.info_outline, size: 32),
      ),
    ),
  ];

  // ─── Supporting: Ink & ripple ────────────────────────────────────────────────

  List<Widget> _inkSection() => [
    const _SectionHeader('Supporting — ink & ripple'),
    _Demo(
      'InkRipple',
      child: Theme(
        data: Theme.of(
          context,
        ).copyWith(splashFactory: InkRipple.splashFactory),
        child: const _InkBox('Tap — InkRipple splash'),
      ),
    ),
    _Demo(
      'InkSparkle',
      child: Theme(
        data: Theme.of(
          context,
        ).copyWith(splashFactory: InkSparkle.splashFactory),
        child: const _InkBox('Tap — InkSparkle splash'),
      ),
    ),
  ];

  static String _ymd(DateTime d) => d.toIso8601String().split('T').first;
}

// ─── Helper widgets ──────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: cs.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Divider(color: cs.outlineVariant),
        ],
      ),
    );
  }
}

class _Demo extends StatelessWidget {
  final String name;
  final Widget child;
  const _Demo(this.name, {required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

/// A caption that explains a limitation (e.g. no Flutter SDK widget).
class _Note extends StatelessWidget {
  final String text;
  const _Note(this.text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded, clipped frame around a component shown inline.
class _Frame extends StatelessWidget {
  final Widget child;
  const _Frame({required this.child});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.all(Radius.circular(12)),
    child: child,
  );
}

class _InkBox extends StatelessWidget {
  final String label;
  const _InkBox(this.label);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

/// Stacks a label below a widget — used inside demo rows.
class _Labeled extends StatelessWidget {
  final String label;
  final Widget child;
  const _Labeled(this.label, this.child);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
