import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'action_preparation.dart';
import 'capacity_points.dart';
import 'capacity_slider.dart';
import 'l10n/app_localizations.dart';
import 'local_database.dart';
import 'mascot.dart';
import 'nuppu_welcome.dart';
import 'suggestion.dart';
import 'statistics_highlights.dart';
import 'action_statistics.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(NewLifeApp(database: LocalDatabase.open()));
}

class NewLifeApp extends StatefulWidget {
  const NewLifeApp({super.key, required this.database});

  final LocalDatabase database;

  @override
  State<NewLifeApp> createState() => _NewLifeAppState();
}

class _NewLifeAppState extends State<NewLifeApp> {
  static const _seed = Color(0xff486b56);
  static final _lightTheme = _withButtonStyles(
    ThemeData(colorSchemeSeed: _seed),
  );
  static final _darkTheme = _withButtonStyles(
    ThemeData(
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: _seed,
            brightness: Brightness.dark,
          ).copyWith(
            surface: const Color(0xff222222),
            surfaceContainerLow: const Color(0xff292929),
            surfaceContainer: const Color(0xff303030),
            surfaceContainerHigh: const Color(0xff383838),
            surfaceContainerHighest: const Color(0xff404040),
          ),
    ),
  );

  static ThemeData _withButtonStyles(ThemeData theme) {
    const buttonStyle = ButtonStyle(
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
      minimumSize: WidgetStatePropertyAll(Size(48, 48)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
    return theme.copyWith(
      filledButtonTheme: const FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: const OutlinedButtonThemeData(style: buttonStyle),
      textButtonTheme: const TextButtonThemeData(style: buttonStyle),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(shape: buttonStyle.shape),
      ),
    );
  }

  late final _appearance = widget.database.watchAppearance();

  @override
  Widget build(BuildContext context) => StreamBuilder<AppearancePreference?>(
    stream: _appearance,
    builder: (context, appearance) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: (appearance.data?.darkMode ?? defaultDarkMode)
          ? ThemeMode.dark
          : ThemeMode.light,
      home: _Today(
        database: widget.database,
        darkMode: appearance.connectionState == ConnectionState.waiting
            ? null
            : appearance.data?.darkMode ?? defaultDarkMode,
        showCapacityPoints: appearance.data?.showCapacityPoints ?? false,
      ),
    ),
  );
}

class _Today extends StatefulWidget {
  const _Today({
    required this.database,
    required this.darkMode,
    required this.showCapacityPoints,
  });

  final LocalDatabase database;
  final bool? darkMode;
  final bool showCapacityPoints;

  @override
  State<_Today> createState() => _TodayState();
}

typedef _OpenAction = ({String description, String planKey});
typedef _TrackedStep = ({int run, int visit});

class _TodayState extends State<_Today> {
  AppLocalizations get _strings => AppLocalizations.of(context);

  LocalDatabase get _database => widget.database;
  late Future<void> _loaded;
  late Timer _clock;
  String _day = _todayKey();
  int? _available;
  bool _quiet = false;
  bool _showActions = false;
  String? _actionGroup;
  bool _showPhaseSpending = false;
  bool _skipToCompletion = false;
  bool _resumeChoicePending = false;
  _OpenAction? _task;
  String? _preparationKey;
  bool _hidePreparation = false;
  final _preparationTrail =
      <
        ({
          _OpenAction task,
          ActionProgress progress,
          _TrackedStep? tracked,
          bool resumePending,
          String? preparationKey,
        })
      >[];
  late Future<ActionProgress> _progress;
  _TrackedStep? _trackedStep;
  int? _taskTarget;
  int _taskStart = 0;
  int _creditedRecovery = 0;
  var _actionCapacity = (spent: 0, restored: 0, hasRecordedAction: false);

  int _remaining = 0;
  int? get _currentHeartValue =>
      _available != null || _remaining > 0 ? _remaining : null;

  Future<NuppuWelcome>? _nuppuWelcome;
  bool _showNuppuWelcome = true;
  bool _busy = false;
  List<Activity> _activities = [];
  List<Reflection> _history = [];

  static String _todayKey() =>
      DateTime.now().toIso8601String().split('T').first;

  @override
  void initState() {
    super.initState();
    _loaded = _load();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!_busy && _day != _todayKey()) setState(() => _loaded = _load());
    });
  }

  Future<void> _load() async {
    final day = _todayKey();
    final daily = await _database.readDay(day);
    final actionCapacity = await _database.readActionCapacityTotals(day);
    final remaining = await _database.readCapacityBalance(day);
    final activities = await _database.readActivities();
    final history = await _database.readReflections();
    if (!mounted) return;
    if (_day != day) {
      _showActions = false;
      _actionGroup = null;
      _task = null;
      _preparationTrail.clear();
      _showPhaseSpending = false;
    }
    _day = day;
    _available = daily?.capacity;
    _remaining = remaining;
    _actionCapacity = actionCapacity;
    final spent = math.min(maxCapacityPoints, actionCapacity.spent);
    final produced = math.min(maxCapacityPoints, actionCapacity.restored);
    // Show the recovery reflected in the current balance, including for
    // older records whose reported gains exceeded the capacity ceiling.
    _creditedRecovery = math.min(
      produced,
      math.max(0, remaining + spent - (daily?.capacity ?? 0)),
    );
    _quiet = daily?.quiet ?? false;
    _activities = activities;
    _history = history;
  }

  Future<void> _change(Future<void> Function() action) async {
    if (!mounted || _busy) return;
    setState(() => _busy = true);
    try {
      await action();
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_strings.updateError)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Map<
    String,
    ({
      String key,
      IconData icon,
      String group,
      String Function(String) guidance,
    })
  >
  get _selfCareOptions => {
    _strings.selfCareWater: (
      group: _strings.actionGroupFood,
      guidance: _strings.selfCareWaterSteps,
      key: 'preset:water',
      icon: Icons.water_drop_outlined,
    ),
    _strings.selfCareTeeth: (
      group: _strings.actionGroupHygiene,
      guidance: _strings.selfCareTeethSteps,
      key: 'preset:teeth',
      icon: Icons.cleaning_services_outlined,
    ),
    _strings.selfCareShower: (
      group: _strings.actionGroupHygiene,
      guidance: _strings.selfCareShowerSteps,
      key: 'preset:shower',
      icon: Icons.shower_outlined,
    ),
    _strings.selfCareWashFace: (
      group: _strings.actionGroupHygiene,
      guidance: _strings.selfCareWashFaceSteps,
      key: 'preset:washFace',
      icon: Icons.wash_outlined,
    ),
    _strings.selfCareClothes: (
      group: _strings.actionGroupHygiene,
      guidance: _strings.selfCareClothesSteps,
      key: 'preset:clothes',
      icon: Icons.checkroom_outlined,
    ),
    _strings.selfCareSnack: (
      group: _strings.actionGroupFood,
      guidance: _strings.selfCareSnackSteps,
      key: 'preset:snack',
      icon: Icons.restaurant_outlined,
    ),
    _strings.selfCareRest: (
      group: _strings.actionGroupRest,
      guidance: _strings.selfCareRestSteps,
      key: 'preset:rest',
      icon: Icons.self_improvement_outlined,
    ),
    _strings.selfCareMeal: (
      group: _strings.actionGroupFood,
      guidance: _strings.selfCareMealSteps,
      key: 'preset:meal',
      icon: Icons.lunch_dining_outlined,
    ),
    _strings.selfCareToilet: (
      group: _strings.actionGroupHygiene,
      guidance: _strings.selfCareToiletSteps,
      key: 'preset:toilet',
      icon: Icons.wc_outlined,
    ),
    _strings.selfCareHands: (
      group: _strings.actionGroupHygiene,
      guidance: _strings.selfCareHandsSteps,
      key: 'preset:hands',
      icon: Icons.soap_outlined,
    ),
    _strings.selfCareMedication: (
      group: _strings.actionGroupSupport,
      guidance: _strings.selfCareMedicationSteps,
      key: 'preset:medication',
      icon: Icons.medication_outlined,
    ),
    _strings.selfCareLieDown: (
      group: _strings.actionGroupRest,
      guidance: _strings.selfCareLieDownSteps,
      key: 'preset:lieDown',
      icon: Icons.bed_outlined,
    ),
    _strings.selfCareSleep: (
      group: _strings.actionGroupRest,
      guidance: _strings.selfCareSleepSteps,
      key: 'preset:sleep',
      icon: Icons.bedtime_outlined,
    ),
    _strings.selfCarePosition: (
      group: _strings.actionGroupRest,
      guidance: _strings.selfCarePositionSteps,
      key: 'preset:position',
      icon: Icons.airline_seat_recline_normal,
    ),
    _strings.selfCareLight: (
      group: _strings.actionGroupEnvironment,
      guidance: _strings.selfCareLightSteps,
      key: 'preset:light',
      icon: Icons.lightbulb_outline,
    ),
    _strings.selfCareNoise: (
      group: _strings.actionGroupEnvironment,
      guidance: _strings.selfCareNoiseSteps,
      key: 'preset:noise',
      icon: Icons.volume_off_outlined,
    ),
    _strings.selfCareCurtains: (
      group: _strings.actionGroupEnvironment,
      guidance: _strings.selfCareCurtainsSteps,
      key: 'preset:curtains',
      icon: Icons.wb_sunny_outlined,
    ),
    _strings.selfCareFreshAir: (
      group: _strings.actionGroupEnvironment,
      guidance: _strings.selfCareFreshAirSteps,
      key: 'preset:freshAir',
      icon: Icons.air_outlined,
    ),
    _strings.selfCareScreenBreak: (
      group: _strings.actionGroupEnvironment,
      guidance: _strings.selfCareScreenBreakSteps,
      key: 'preset:screenBreak',
      icon: Icons.power_settings_new,
    ),
    _strings.selfCareContact: (
      group: _strings.actionGroupSupport,
      guidance: _strings.selfCareContactSteps,
      key: 'preset:contact',
      icon: Icons.message_outlined,
    ),
    _strings.selfCareAskHelp: (
      group: _strings.actionGroupSupport,
      guidance: _strings.selfCareAskHelpSteps,
      key: 'preset:askHelp',
      icon: Icons.volunteer_activism_outlined,
    ),
    _strings.selfCareTrash: (
      group: _strings.actionGroupEnvironment,
      guidance: _strings.selfCareTrashSteps,
      key: 'preset:trash',
      icon: Icons.delete_outline,
    ),
    _strings.selfCarePostpone: (
      group: _strings.actionGroupSupport,
      guidance: _strings.selfCarePostponeSteps,
      key: 'preset:postpone',
      icon: Icons.schedule_outlined,
    ),
  };

  Future<void> _erase() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        actionsAlignment: MainAxisAlignment.center,
        icon: const Icon(Icons.delete_outline),
        title: Text(_strings.eraseTitle),
        content: Text(_strings.eraseWarning, textAlign: TextAlign.center),
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
            tooltip: _strings.cancel,
          ),
          IconButton.filled(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete_outline),
            tooltip: _strings.erase,
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _change(() async {
        await _database.eraseLocalData();
        if (!mounted) return;
        setState(() {
          _nuppuWelcome = null;
          _showNuppuWelcome = true;
        });
      });
    }
  }

  Future<void> _setQuiet(bool quiet) => _change(
    () => _database.saveDay(_day, capacity: _available, quiet: quiet),
  );

  Widget _page(List<Widget> children) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: LayoutBuilder(
        builder: (context, viewport) {
          const padding = EdgeInsets.all(24);
          return SingleChildScrollView(
            primary: false,
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: math.max(0, viewport.maxWidth - padding.horizontal),
                minHeight: math.max(0, viewport.maxHeight - padding.vertical),
              ),
              child: DefaultTextStyle.merge(
                textAlign: TextAlign.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: children,
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  Future<void> _adjustCurrentCapacity() async {
    final day = _day;
    final start = _remaining;
    var selected = start;
    final confirmed = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          scrollable: true,
          actionsAlignment: MainAxisAlignment.center,
          icon: const Icon(Icons.monitor_heart_outlined),
          title: Text(
            _strings.currentCapacityPrompt,
            textAlign: TextAlign.center,
          ),
          content: SizedBox(
            width: 360,
            child: CapacityPointSlider(
              value: selected,
              maximum: maxCapacityPoints,
              baseline: start,
              absoluteScale: true,
              label: _strings.currentCapacityMarker,
              showPoints: widget.showCapacityPoints,
              onChanged: (value) => update(() => selected = value),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_strings.cancel),
            ),
            FilledButton(
              onPressed: selected == start
                  ? null
                  : () => Navigator.pop(context, selected),
              child: Text(_strings.confirmCurrentCapacity),
            ),
          ],
        ),
      ),
    );
    if (!mounted || confirmed == null) return;
    if (day != _todayKey()) {
      setState(() => _loaded = _load());
      return;
    }
    await _change(() => _database.updateCurrentCapacity(day, confirmed));
  }

  Future<void> _dismissNuppuWelcome(NuppuWelcome? welcome) async {
    if (welcome?.isIntroduction != true) {
      setState(() => _showNuppuWelcome = false);
      return;
    }
    await _change(() async {
      await _database.markNuppuIntroduced();
      if (mounted) setState(() => _showNuppuWelcome = false);
    });
  }

  Widget _dailyActionSummary() {
    final (:spent, :restored, :hasRecordedAction) = _actionCapacity;
    final start = _available ?? _remaining;
    final (recoveryComment, recoveryIcon) = switch (_remaining.compareTo(
      start,
    )) {
      > 0 => (_strings.dailyCapacityAboveStart, Icons.sentiment_very_satisfied),
      < 0 => (_strings.dailyCapacityBelowStart, Icons.volunteer_activism),
      _ when restored > 0 => (
        _strings.dailyActionsRestored,
        Icons.sentiment_satisfied_alt,
      ),
      _ when hasRecordedAction || spent > 0 => (
        _strings.dailyActionsOwnPace,
        Icons.self_improvement,
      ),
      _ => (_strings.dailyActionsQuiet, Icons.eco),
    };
    const substantial = maxCapacityPoints ~/ 4;
    final (
      activityComment,
      activityIcon,
    ) = spent >= substantial && restored >= substantial
        ? (_strings.dailyActionsActive, Icons.celebration)
        : (_strings.dailyActionsSmallSteps, Icons.favorite_rounded);

    final colors = Theme.of(context).colorScheme;
    return _SectionCard(
      children: [
        Semantics(
          header: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: const Size.square(20),
                painter: _QuillPainter(colors.primary),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _strings.dailySummaryTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        MascotConversation(
          messages: [
            MascotMessage(recoveryComment, icon: recoveryIcon),
            if (hasRecordedAction || spent > 0 || restored > 0)
              MascotMessage(activityComment, icon: activityIcon),
            if (_remaining >= maxCapacityPoints * 3 ~/ 4)
              MascotMessage(
                _strings.dailyOptionalEffort,
                icon: Icons.lightbulb_outline,
              ),
          ],
        ),
      ],
    );
  }

  Widget _checkIn() => _page([
    CapacitySlider(
      key: ValueKey(_day),
      capacity: _available,
      currentCapacity: _currentHeartValue,
      onAdjust: _busy ? null : _adjustCurrentCapacity,
      showPoints: widget.showCapacityPoints,
      onChanged: _busy
          ? null
          : (value) {
              if (_day != _todayKey()) {
                setState(() => _loaded = _load());
              } else if (_available == null && value != null) {
                _change(
                  () => _database.saveDay(_day, capacity: value, quiet: _quiet),
                );
              }
            },
    ),
    const SizedBox(height: 16),
    _dailyActionSummary(),
    const SizedBox(height: 16),
    FilledButton.icon(
      onPressed: _available == null || _busy
          ? null
          : () => setState(() {
              if (_day == _todayKey()) {
                _showActions = true;
              } else {
                _loaded = _load();
              }
            }),
      icon: const Icon(Icons.volunteer_activism_outlined),
      label: Text(_strings.openActions),
    ),
    const SizedBox(height: 8),
    Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: _busy ? null : _openStatistics,
          icon: const Icon(Icons.bar_chart_outlined),
          label: Text(_strings.statisticsTitle),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : _openHighlights,
          icon: const Icon(Icons.auto_awesome_outlined),
          label: Text(_strings.statisticsHighlightsTitle),
        ),
      ],
    ),
  ]);

  Widget _actions(BuildContext context) {
    final suggestion = chooseSuggestion(
      activities: _activities,
      reflections: _history,
      capacity: _available == null ? null : _remaining,
    );
    final latest = _history.firstOrNull;
    final latestActivity = _activities
        .where((activity) => activity.id == latest?.activityId)
        .firstOrNull;
    final presets = _selfCareOptions;
    final groupIcons = {
      _strings.actionGroupFood: Icons.restaurant_outlined,
      _strings.actionGroupHygiene: Icons.soap_outlined,
      _strings.actionGroupRest: Icons.bedtime_outlined,
      _strings.actionGroupEnvironment: Icons.air_outlined,
      _strings.actionGroupSupport: Icons.volunteer_activism_outlined,
    };
    final selectedGroup = _actionGroup;
    return _page([
      CapacityHeart(capacity: _currentHeartValue),
      const SizedBox(height: 24),
      if (widget.showCapacityPoints) ...[
        _SectionCard(
          children: [
            if (_currentHeartValue case final balance?)
              CapacityBudgetIndicator(
                produced: _creditedRecovery,
                remaining: balance,
              ),
            if (_available == null) Text(_strings.capacityBudgetUnset),
          ],
        ),
        const SizedBox(height: 12),
      ],
      _SectionCard(
        children: [
          if (selectedGroup == null)
            Align(
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: IntrinsicWidth(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    hint: Center(
                      child: Text(
                        _strings.selectSelfCare,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.volunteer_activism_outlined),
                      prefixIconConstraints: BoxConstraints(
                        minWidth: 24,
                        minHeight: 32,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                    ),
                    items: [
                      for (final group in groupIcons.entries)
                        DropdownMenuItem(
                          value: group.key,
                          child: _MenuLabel(
                            label: group.key,
                            icon: group.value,
                          ),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (group) => setState(() => _actionGroup = group),
                  ),
                ),
              ),
            )
          else ...[
            TextButton.icon(
              onPressed: () => setState(() => _actionGroup = null),
              icon: const Icon(Icons.arrow_back),
              label: Text(_strings.actionGroupBack),
            ),
            const SizedBox(height: 8),
            DefaultTextStyle.merge(
              style: Theme.of(context).textTheme.titleLarge,
              child: _MenuLabel(
                label: selectedGroup,
                icon: groupIcons[selectedGroup] ?? Icons.favorite_border,
              ),
            ),
            const SizedBox(height: 8),
            for (final action in presets.entries)
              if (action.value.group == selectedGroup)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _openTask(
                          action.key,
                          _activities
                              .where((item) => item.description == action.key)
                              .firstOrNull,
                        ),
                  child: _MenuLabel(label: action.key, icon: action.value.icon),
                ),
          ],
          if (_quiet || _activities.isNotEmpty) const Divider(height: 24),
          if (_quiet) ...[
            Text(_strings.suggestionsPaused),
            TextButton.icon(
              onPressed: _busy ? null : () => _setQuiet(false),
              icon: const Icon(Icons.play_circle_outline),
              label: Text(_strings.showSuggestion),
            ),
          ] else if (suggestion != null) ...[
            DefaultTextStyle.merge(
              style: Theme.of(context).textTheme.titleLarge,
              child: _MenuLabel(
                label: _strings.oneOption,
                icon: Icons.lightbulb_outline,
              ),
            ),
            const SizedBox(height: 8),
            Text(suggestion.description),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _openTask(suggestion.description, suggestion),
              icon: const Icon(Icons.assignment_turned_in_outlined),
              label: Text(_strings.triedThis),
            ),
            TextButton.icon(
              onPressed: _busy ? null : () => _setQuiet(true),
              icon: const Icon(Icons.event_busy_outlined),
              label: Text(_strings.leaveForToday),
            ),
          ] else if (_activities.isNotEmpty)
            Text(_strings.noSuggestion),
          if (latest != null &&
              latestActivity != null &&
              !latest.feltWorseLater)
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _reportLater(latest, latestActivity),
              icon: const Icon(Icons.sentiment_dissatisfied_outlined),
              label: Text(_strings.feltWorseLater),
            ),
        ],
      ),
    ]);
  }

  void _openTask(String description, Activity? activity) => setState(() {
    _preparationTrail.clear();
    _beginTask((
      description: description,
      planKey: _selfCareOptions[description]?.key ?? 'activity:${activity!.id}',
    ));
  });

  void _beginTask(_OpenAction task) {
    _task = task;
    _trackedStep = null;
    _preparationKey = null;
    _hidePreparation = false;
    _resumeChoicePending = true;
    _showPhaseSpending = false;
    _skipToCompletion = false;
    _taskTarget = null;
    _progress = _openTaskProgress();
  }

  Future<ActionProgress> _openTaskProgress() async {
    final task = _task!;
    final capacity = _remaining;
    final startedAt = DateTime.now();
    final progress = await _database.readActionProgress(task.planKey);
    final preparation = await _database.readPreparation(task.planKey);
    if (!mounted || _task != task) return progress;
    _preparationKey = preparation;
    if (progress.inProgress) return progress;
    final tracked = await _database.trackActionStep(
      actionKey: task.planKey,
      description: task.description,
      step: progress.step,
      startingCapacity: capacity,
      startedAt: startedAt,
    );
    if (mounted && _task == task) _trackedStep = tracked;
    return progress;
  }

  Future<void> _choosePreparation() async {
    final task = _task!;
    final strings = _strings;
    final original = await _database.readPreparations();
    if (!mounted || _task != task) return;
    final draft = Map.of(original);
    final active = _preparationTrail.map((entry) => entry.task.planKey).toSet();
    final labels = {
      for (final option in _selfCareOptions.entries)
        option.value.key: (name: option.key, icon: option.value.icon),
    };
    String name(String key) =>
        key == task.planKey ? task.description : labels[key]?.name ?? key;
    final suggestions = <String, Future<PreparationSuggestion?>>{};
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final chain = preparationPath(draft, task.planKey);
          final latest = chain.first;
          final blocked = {...active, ...chain};
          final candidates = {
            for (final key in labels.keys)
              if (!preparationPath(draft, key).any(blocked.contains)) key,
          };
          void add(String key) => update(() => draft[latest] = key);
          return AlertDialog(
            scrollable: true,
            title: Text(strings.preparationTitle),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Text(
                    chain.map(name).join(' → '),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(strings.preparationForAction(name(latest))),
                  if (candidates.isEmpty)
                    Text(strings.preparationNoOptions)
                  else ...[
                    FutureBuilder(
                      future: suggestions.putIfAbsent(
                        latest,
                        () => _database.suggestPreparation(
                          actionKey: latest,
                          capacity: _remaining,
                          now: DateTime.now(),
                          candidateKeys: candidates,
                        ),
                      ),
                      builder: (context, snapshot) {
                        final suggestion = snapshot.data;
                        if (suggestion == null ||
                            !candidates.contains(suggestion.key)) {
                          return const SizedBox.shrink();
                        }
                        return ListTile(
                          onTap: () => add(suggestion.key),
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.lightbulb_outline),
                          title: Text(name(suggestion.key)),
                          subtitle: Text(
                            suggestion.startSmall
                                ? strings.preparationPossibleLinkSmall
                                : strings.preparationPossibleLink,
                          ),
                        );
                      },
                    ),
                    DropdownButton<String>(
                      isExpanded: true,
                      menuMaxHeight: 360,
                      hint: Text(strings.preparationAdd),
                      items: [
                        for (final key in candidates)
                          DropdownMenuItem(
                            value: key,
                            child: _MenuLabel(
                              label: name(key),
                              icon: labels[key]!.icon,
                            ),
                          ),
                      ],
                      onChanged: (key) {
                        if (key != null) add(key);
                      },
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: chain.length == 1
                    ? null
                    : () => update(() {
                        suggestions.clear();
                        draft
                          ..clear()
                          ..addAll(original)
                          ..remove(task.planKey);
                      }),
                child: Text(strings.preparationReset),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(strings.preparationSave),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted || confirmed != true || _task != task) return;
    final changed = {
      for (final key in {...original.keys, ...draft.keys})
        if (original[key] != draft[key]) key: draft[key],
    };
    if (changed.isEmpty) return;
    await _change(() async {
      await _database.transaction(() async {
        for (final key in changed.keys) {
          if (original.containsKey(key)) {
            await _database.savePreparation(key, null);
          }
        }
        for (final entry in changed.entries) {
          if (entry.value != null) {
            await _database.savePreparation(entry.key, entry.value);
          }
        }
      });
      if (mounted && _task == task) {
        setState(() {
          _preparationKey = draft[task.planKey];
          _hidePreparation = false;
        });
      }
    });
  }

  List<Widget> _preparationControls(ActionProgress progress) {
    final option = _selfCareOptions.entries
        .where((entry) => entry.value.key == _preparationKey)
        .firstOrNull;
    final active = _preparationTrail.map((entry) => entry.task.planKey);
    return [
      const SizedBox(height: 8),
      if (option != null &&
          !_hidePreparation &&
          option.value.key != _task?.planKey &&
          !active.contains(option.value.key))
        _SectionCard(
          children: [
            Text(
              _strings.preparationOffer(option.key),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _preparationTrail.add((
                        task: _task!,
                        progress: progress,
                        tracked: _trackedStep,
                        resumePending: _resumeChoicePending,
                        preparationKey: _preparationKey,
                      ));
                      _beginTask((
                        description: option.key,
                        planKey: option.value.key,
                      ));
                    }),
              icon: Icon(option.value.icon),
              label: Text(_strings.preparationOpen),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() => _hidePreparation = true),
              child: Text(_strings.preparationSkip),
            ),
          ],
        ),
      TextButton.icon(
        onPressed: _busy ? null : _choosePreparation,
        icon: const Icon(Icons.link),
        label: Text(
          option == null ? _strings.preparationTitle : _strings.preparationEdit,
        ),
      ),
    ];
  }

  void _leaveTask() {
    final previous = _preparationTrail.isEmpty
        ? null
        : _preparationTrail.removeLast();
    _task = previous?.task;
    _trackedStep = previous?.tracked;
    if (previous != null) {
      _progress = Future.value(previous.progress);
      _resumeChoicePending = previous.resumePending;
      _preparationKey = previous.preparationKey;
      _hidePreparation = true;
      _taskTarget = null;
    }
  }

  Future<void> _openHighlights() async {
    final highlights = readStatisticsHighlights(_database, _todayKey());
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => StatisticsHighlightsPage(highlights: highlights),
      ),
    );
  }

  Future<void> _openStatistics() async {
    final results = _database.readActionStatistics();
    final dailyHistory = _database.readDailyCapacityHistory();
    final options = _selfCareOptions;
    final labels = {
      for (final option in options.entries) option.value.key: option.key,
      for (final activity in _activities)
        'activity:${activity.id}': activity.description,
    };
    final candidateKeys = {for (final option in options.values) option.key};
    final now = DateTime.now();
    final currentCapacity = _currentHeartValue;
    final preparations = _database.readPreparations().then((saved) async {
      final data = await results;
      final capacity =
          currentCapacity ?? (await dailyHistory).firstOrNull?.end ?? 50;
      final targets = {
        for (final run in data.runs)
          if (run.startedAtMillis != null &&
              !saved.containsKey(run.actionKey) &&
              labels.containsKey(run.actionKey))
            run.actionKey,
      };
      final matches = <String, PreparationSuggestion>{};
      for (final target in targets) {
        final suggestion = await _database.suggestPreparation(
          actionKey: target,
          capacity: capacity,
          now: now,
          candidateKeys: candidateKeys
              .where((key) => !createsPreparationCycle(saved, target, key))
              .toSet(),
        );
        if (suggestion != null) matches[target] = suggestion;
      }
      return (saved: saved, possible: matches);
    });
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => ActionStatisticsPage(
          results: results,
          dailyHistory: dailyHistory,
          today: _todayKey(),
          labelsByActionKey: labels,
          preparations: preparations,
          iconsByActionKey: {
            for (final option in options.values) option.key: option.icon,
          },
        ),
      ),
    );
  }

  void _openStepSpending({bool wholeTask = false}) => setState(() {
    _resumeChoicePending = false;
    _taskStart = _remaining;
    _taskTarget = null;
    _skipToCompletion = wholeTask;
    _showPhaseSpending = true;
  });

  List<({String instruction, IconData icon})> _steps(
    String description,
    ActionProgress progress,
  ) {
    final strings = _strings;
    final guidance =
        _selfCareOptions[description]?.guidance ??
        (phase) => strings.customActionSteps(phase, description);
    final steps = [
      (instruction: guidance('start'), icon: Icons.lightbulb_outline),
      (instruction: guidance('imagine'), icon: Icons.visibility_outlined),
      (instruction: guidance('tiny'), icon: Icons.adjust),
      (instruction: guidance('bigger'), icon: Icons.add_task),
      (instruction: guidance('full'), icon: Icons.task_alt),
    ];

    for (final entry in progress.editedSteps.entries) {
      final index = entry.key;
      steps[index] = (instruction: entry.value, icon: steps[index].icon);
    }
    return steps;
  }

  Future<void> _saveProgress(
    ActionProgress progress, {
    bool enterStep = false,
    bool restart = false,
  }) async {
    final task = _task;
    if (task == null) return;
    await _change(() async {
      final tracked = await _database.transaction(() async {
        await _database.saveActionProgress(task.planKey, progress);
        if (!enterStep) return _trackedStep;
        return _database.trackActionStep(
          actionKey: task.planKey,
          description: task.description,
          step: progress.step,
          runId: restart ? null : _trackedStep?.run,
          resume: !restart,
          startingCapacity: _remaining,
          startedAt: DateTime.now(),
        );
      });
      if (mounted && _task == task) {
        setState(() {
          _progress = Future.value(progress);
          _trackedStep = tracked;
          _resumeChoicePending = false;
          _taskTarget = null;
        });
      }
    });
  }

  Future<void> _editStep(ActionProgress progress, String instruction) async {
    final task = _task;
    final strings = _strings;
    var description = instruction;
    final step = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          actionsAlignment: MainAxisAlignment.center,
          icon: const Icon(Icons.edit_outlined),
          title: Text(strings.stageEdit),
          content: TextFormField(
            initialValue: instruction,
            maxLength: 300,
            enableIMEPersonalizedLearning: false,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.route_outlined),
              labelText: strings.stageDescription,
            ),
            onChanged: (value) => update(() => description = value.trim()),
          ),
          actions: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              tooltip: strings.cancel,
            ),
            IconButton.filled(
              onPressed: description.isEmpty || description == instruction
                  ? null
                  : () => Navigator.pop(context, description),
              icon: const Icon(Icons.save_outlined),
              tooltip: strings.stageSave,
            ),
          ],
        ),
      ),
    );
    if (!mounted || _task != task || step == null) return;
    await _saveProgress(
      ActionProgress(
        step: progress.step,
        legacyExtraSteps: progress.legacyExtraSteps,
        editedSteps: {...progress.editedSteps, progress.step: step},
        inProgress: progress.inProgress,
      ),
    );
  }

  Widget _taskView(BuildContext context, String description) =>
      FutureBuilder<ActionProgress>(
        future: _progress,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _page([
              TextButton.icon(
                onPressed: () =>
                    setState(() => _progress = _openTaskProgress()),
                icon: const Icon(Icons.refresh),
                label: Text(_strings.retryOpening),
              ),
            ]);
          }
          final progress = snapshot.data;
          if (progress == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_resumeChoicePending && progress.inProgress) {
            return _resumeTaskView(context, description, progress);
          }
          return KeyedSubtree(
            key: ValueKey(_showPhaseSpending),
            child: _taskContent(context, description, progress),
          );
        },
      );

  List<Widget> _taskHeader(BuildContext context, String description) => [
    Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          _selfCareOptions[description]?.icon ?? Icons.favorite_border,
          size: 28,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            description,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ],
    ),
    const SizedBox(height: 20),
    CapacityHeart(capacity: _currentHeartValue),
    const SizedBox(height: 24),
  ];

  Widget _resumeTaskView(
    BuildContext context,
    String description,
    ActionProgress progress,
  ) => _page([
    ..._taskHeader(context, description),
    _SectionCard(
      children: [
        Text(_strings.stageNumber(progress.step + 1, progress.totalSteps)),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy
              ? null
              : () => _saveProgress(progress, enterStep: true),
          icon: const Icon(Icons.play_arrow),
          label: Text(_strings.resumeStartedTask),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy
              ? null
              : () => _saveProgress(
                  ActionProgress(
                    legacyExtraSteps: progress.legacyExtraSteps,
                    editedSteps: progress.editedSteps,
                  ),
                  enterStep: true,
                  restart: true,
                ),
          icon: const Icon(Icons.restart_alt),
          label: Text(_strings.restartStartedTask),
        ),
      ],
    ),
    ..._preparationControls(progress),
  ]);

  Widget _taskContent(
    BuildContext context,
    String description,
    ActionProgress progress,
  ) {
    final stage = _steps(description, progress)[progress.step];
    final completesTask = progress.isFinal || _skipToCompletion;
    final target = _taskTarget;
    final colors = Theme.of(context).colorScheme;
    final canLog = !_busy && _available != null && target != null;
    return _page([
      ..._taskHeader(context, description),
      if (_showPhaseSpending)
        _SectionCard(
          children: [
            Icon(
              _skipToCompletion ? Icons.task_alt : stage.icon,
              color: colors.primary,
            ),
            if (_skipToCompletion) Text(_strings.alreadyCompletedTask),
            const SizedBox(height: 8),
            if (_available == null)
              Text(_strings.setCapacityForTask)
            else ...[
              Text(
                completesTask
                    ? _strings.taskEffortQuestion
                    : _strings.stageEffortQuestion,
              ),
              const SizedBox(height: 8),
              CapacityPointSlider(
                value: target,
                maximum: maxCapacityPoints,
                baseline: _taskStart,
                absoluteScale: true,
                label: _strings.taskPointsLabel,
                showPoints: widget.showCapacityPoints,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _taskTarget = value),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: canLog
                    ? () => _completeStep(
                        progress,
                        stage.instruction,
                        target: target,
                      )
                    : null,
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  completesTask ? _strings.logTask : _strings.stageLog,
                ),
              ),
            ],
            TextButton.icon(
              onPressed: _busy
                  ? null
                  : () => _completeStep(progress, stage.instruction),
              icon: const Icon(Icons.skip_next_outlined),
              label: Text(
                completesTask
                    ? _strings.stageFinishWithoutPoints
                    : _strings.stageSkipPoints,
              ),
            ),
          ],
        )
      else
        _SectionCard(
          children: [
            CircleAvatar(
              backgroundColor: colors.tertiaryContainer,
              foregroundColor: colors.onTertiaryContainer,
              child: Icon(stage.icon),
            ),
            const SizedBox(height: 6),
            Text(_strings.stageNumber(progress.step + 1, progress.totalSteps)),
            const SizedBox(height: 6),
            SizedBox(
              width: 112,
              child: ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: (progress.step + 1) / progress.totalSteps,
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(4),
                  color: colors.tertiary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              stage.instruction,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                if (progress.step > 0)
                  TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _saveProgress(
                            ActionProgress(
                              step: progress.step - 1,
                              legacyExtraSteps: progress.legacyExtraSteps,
                              editedSteps: progress.editedSteps,
                              inProgress: progress.inProgress,
                            ),
                            enterStep: true,
                          ),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(_strings.stagePrevious),
                  ),
                FilledButton.icon(
                  onPressed: _busy ? null : _openStepSpending,
                  icon: const Icon(Icons.check),
                  label: Text(_strings.stageNext),
                ),
              ],
            ),
            if (!progress.isFinal)
              TextButton.icon(
                onPressed: _busy
                    ? null
                    : () => _openStepSpending(wholeTask: true),
                icon: const Icon(Icons.task_alt),
                label: Text(_strings.alreadyCompletedTask),
              ),
            TextButton.icon(
              onPressed: _busy
                  ? null
                  : () => _editStep(progress, stage.instruction),
              icon: const Icon(Icons.edit_outlined),
              label: Text(_strings.stageEdit),
            ),
          ],
        ),
      if (!_showPhaseSpending) ..._preparationControls(progress),
    ]);
  }

  Future<void> _completeStep(
    ActionProgress progress,
    String instruction, {
    int? target,
  }) async {
    final task = _task;
    if (task == null) return;
    final day = _todayKey();
    if (_day != day) {
      setState(() {
        _showPhaseSpending = false;
        _skipToCompletion = false;
        _loaded = _load();
      });
      return;
    }

    final shortcut = _skipToCompletion;
    final completesTask = progress.isFinal || shortcut;
    final tracked = _trackedStep;
    if (tracked == null) return;
    final delta = target == null ? null : target - _taskStart;
    final updatedProgress = ActionProgress(
      step: completesTask ? progress.step : progress.step + 1,
      legacyExtraSteps: progress.legacyExtraSteps,
      editedSteps: progress.editedSteps,
      inProgress: !completesTask,
    );
    final entry = completesTask
        ? task.description
        : _strings.stageSpendingEntry(task.description, instruction);
    await _change(() async {
      final nextVisit = await _database.transaction(() async {
        if (target != null) {
          await _database.recordStepCapacity(
            day: day,
            description: entry,
            startingCapacity: _taskStart,
            targetCapacity: target,
          );
        } else if (completesTask) {
          await _database.recordActionWithoutCapacity(day, task.description);
        }
        await _database.saveActionProgress(task.planKey, updatedProgress);
        if (!shortcut) await _database.finishTrackedStep(tracked.visit, delta);
        if (completesTask) {
          final completedAt = DateTime.now();
          await _database.finishTrackedAction(
            tracked.run,
            shortcutDelta: shortcut ? delta : null,
            completedAt: completedAt,
          );
          if (_preparationTrail.lastOrNull case final original?
              when !original.progress.inProgress &&
                  original.progress.step == 0) {
            if (original.tracked case final originalStep?) {
              await _database.markStartedAfterPreparation(
                originalStep.run,
                completedAt,
              );
            }
          }
          return null;
        }
        return _database.trackStepVisit(tracked.run, updatedProgress.step);
      });
      if (mounted && _task == task) {
        setState(() {
          _showPhaseSpending = false;
          _skipToCompletion = false;
          if (nextVisit == null) {
            _leaveTask();
          } else {
            _trackedStep = (run: tracked.run, visit: nextVisit);
            _progress = Future.value(updatedProgress);
          }
        });
      }
    });
  }

  void _back() => setState(() {
    if (_showPhaseSpending) {
      _showPhaseSpending = false;
      _skipToCompletion = false;
    } else if (_task != null) {
      _leaveTask();
    } else if (_actionGroup != null) {
      _actionGroup = null;
    } else {
      _showActions = false;
    }
  });

  Future<void> _reportLater(Reflection reflection, Activity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        actionsAlignment: MainAxisAlignment.center,
        icon: const Icon(Icons.pause_circle_outline),
        title: Text(_strings.pauseOptionTitle),
        content: Text(
          _strings.pauseOptionBody(activity.description),
          textAlign: TextAlign.center,
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
            tooltip: _strings.cancel,
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.pause_circle_outline),
            label: Text(_strings.recordAndPause),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _change(
        () => _database.reportDelayedDifficulty(reflection.id, activity.id),
      );
    }
  }

  Widget _themeToggle() {
    final darkMode = widget.darkMode ?? defaultDarkMode;
    return IconButton(
      tooltip: darkMode ? _strings.useLightMode : _strings.useDarkMode,
      icon: Icon(
        darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      ),
      onPressed: _busy || widget.darkMode == null
          ? null
          : () => _change(() => _database.saveDarkMode(!darkMode)),
    );
  }

  @override
  void dispose() {
    _clock.cancel();
    unawaited(_database.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showNuppuWelcome) {
      return NuppuWelcomeView(
        welcome: _nuppuWelcome ??= readNuppuWelcome(_database),
        busy: _busy,
        onContinue: _dismissNuppuWelcome,
        themeToggle: _themeToggle(),
      );
    }
    return PopScope(
      canPop: !_showActions,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _showActions) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: _showActions ? BackButton(onPressed: _back) : null,
          actions: [
            _themeToggle(),
            if (_task == null)
              PopupMenuButton<Future<void> Function()>(
                enabled: !_busy,
                onSelected: (action) => unawaited(action()),
                itemBuilder: (context) => [
                  CheckedPopupMenuItem(
                    checked: widget.showCapacityPoints,
                    value: () => _change(
                      () => _database.saveCapacityVisibility(
                        !widget.showCapacityPoints,
                      ),
                    ),
                    child: Text(_strings.showCapacityPoints),
                  ),
                  if (_showActions)
                    PopupMenuItem(
                      value: _openStatistics,
                      child: _MenuLabel(
                        label: _strings.statisticsTitle,
                        icon: Icons.bar_chart_outlined,
                      ),
                    ),
                  if (!_showActions)
                    PopupMenuItem(
                      value: _erase,
                      child: _MenuLabel(
                        label: _strings.eraseLocalData,
                        icon: Icons.delete_outline,
                      ),
                    ),
                ],
              ),
          ],
        ),
        body: FutureBuilder<void>(
          future: _loaded,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: TextButton.icon(
                  onPressed: () => setState(() => _loaded = _load()),
                  icon: const Icon(Icons.refresh),
                  label: Text(_strings.retryOpening),
                ),
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            return IndexedStack(
              index: _task != null ? 2 : (_showActions ? 1 : 0),
              children: [
                TickerMode(enabled: !_showActions, child: _checkIn()),
                TickerMode(
                  enabled: _showActions && _task == null,
                  child: _actions(context),
                ),
                if (_task case final task?)
                  _taskView(context, task.description),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Card.outlined(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    ),
  );
}

class _QuillPainter extends CustomPainter {
  const _QuillPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 20, size.height / 20);
    final ink = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final feather = Path()
      ..moveTo(5, 15)
      ..cubicTo(3, 10, 8, 3, 17.5, 2)
      ..quadraticBezierTo(17, 7, 14, 10)
      ..lineTo(11.5, 10.4)
      ..lineTo(12.3, 12)
      ..quadraticBezierTo(9, 15.5, 5, 15)
      ..close();
    canvas.drawPath(feather, ink);
    canvas.drawLine(const Offset(2.5, 18), const Offset(13, 6), ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_QuillPainter oldDelegate) => oldDelegate.color != color;
}

class _MenuLabel extends StatelessWidget {
  const _MenuLabel({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 20),
      const SizedBox(width: 8),
      Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
    ],
  );
}
