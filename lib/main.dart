import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'capacity_slider.dart';
import 'l10n/app_localizations.dart';
import 'local_database.dart';
import 'suggestion.dart';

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
  static final _lightTheme = ThemeData(colorSchemeSeed: _seed);
  static final _darkTheme = ThemeData(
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
  );

  late final _darkMode = widget.database.watchDarkMode();

  @override
  Widget build(BuildContext context) => StreamBuilder<bool>(
    stream: _darkMode,
    builder: (context, appearance) => MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).wellbeingTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: appearance.data == true ? ThemeMode.dark : ThemeMode.light,
      home: _Today(database: widget.database, darkMode: appearance.data),
    ),
  );
}

class _Today extends StatefulWidget {
  const _Today({required this.database, required this.darkMode});

  final LocalDatabase database;
  final bool? darkMode;

  @override
  State<_Today> createState() => _TodayState();
}

class _TodayState extends State<_Today> {
  AppLocalizations get _strings => AppLocalizations.of(context);

  Map<int, ({String label, IconData icon})> get _effort => {
    1: (label: _strings.effortLittle, icon: Icons.battery_2_bar_outlined),
    2: (label: _strings.effortSome, icon: Icons.battery_4_bar_outlined),
    3: (label: _strings.effortLot, icon: Icons.battery_full_outlined),
  };

  LocalDatabase get _database => widget.database;
  late Future<void> _loaded;
  late Timer _clock;
  String _day = _todayKey();
  int? _available;
  bool _quiet = false;
  bool _showActions = false;
  bool _showPhaseSpending = false;
  ({String description, Activity? activity, String planKey})? _task;
  late Future<ActionProgress> _progress;
  int? _taskPoints;
  int _spent = 0;

  int get _remaining => ((_available ?? 0) - _spent).clamp(0, 100);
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
    final spent = await _database.readSpentPoints(day);
    final activities = await _database.readActivities();
    final history = await _database.readReflections();
    if (!mounted) return;
    _day = day;
    _available = daily?.capacity;
    _spent = spent;
    if (_task != null) {
      final points = _taskPoints;
      if (_remaining == 0) {
        _taskPoints = 0;
      } else if (points != null) {
        _taskPoints = points.clamp(0, _remaining);
      }
    }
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

  Map<String, ({String key, IconData icon, String Function(String) guidance})>
  get _selfCareOptions => {
    _strings.selfCareWater: (
      guidance: _strings.selfCareWaterSteps,
      key: 'preset:water',
      icon: Icons.water_drop_outlined,
    ),
    _strings.selfCareTeeth: (
      guidance: _strings.selfCareTeethSteps,
      key: 'preset:teeth',
      icon: Icons.cleaning_services_outlined,
    ),
    _strings.selfCareShower: (
      guidance: _strings.selfCareShowerSteps,
      key: 'preset:shower',
      icon: Icons.shower_outlined,
    ),
    _strings.selfCareWashFace: (
      guidance: _strings.selfCareWashFaceSteps,
      key: 'preset:washFace',
      icon: Icons.wash_outlined,
    ),
    _strings.selfCareClothes: (
      guidance: _strings.selfCareClothesSteps,
      key: 'preset:clothes',
      icon: Icons.checkroom_outlined,
    ),
    _strings.selfCareSnack: (
      guidance: _strings.selfCareSnackSteps,
      key: 'preset:snack',
      icon: Icons.restaurant_outlined,
    ),
    _strings.selfCareRest: (
      guidance: _strings.selfCareRestSteps,
      key: 'preset:rest',
      icon: Icons.self_improvement_outlined,
    ),
    _strings.selfCareMeal: (
      guidance: _strings.selfCareMealSteps,
      key: 'preset:meal',
      icon: Icons.lunch_dining_outlined,
    ),
    _strings.selfCareToilet: (
      guidance: _strings.selfCareToiletSteps,
      key: 'preset:toilet',
      icon: Icons.wc_outlined,
    ),
    _strings.selfCareHands: (
      guidance: _strings.selfCareHandsSteps,
      key: 'preset:hands',
      icon: Icons.soap_outlined,
    ),
    _strings.selfCareMedication: (
      guidance: _strings.selfCareMedicationSteps,
      key: 'preset:medication',
      icon: Icons.medication_outlined,
    ),
    _strings.selfCareLieDown: (
      guidance: _strings.selfCareLieDownSteps,
      key: 'preset:lieDown',
      icon: Icons.bed_outlined,
    ),
    _strings.selfCareSleep: (
      guidance: _strings.selfCareSleepSteps,
      key: 'preset:sleep',
      icon: Icons.bedtime_outlined,
    ),
    _strings.selfCarePosition: (
      guidance: _strings.selfCarePositionSteps,
      key: 'preset:position',
      icon: Icons.airline_seat_recline_normal,
    ),
    _strings.selfCareLight: (
      guidance: _strings.selfCareLightSteps,
      key: 'preset:light',
      icon: Icons.lightbulb_outline,
    ),
    _strings.selfCareNoise: (
      guidance: _strings.selfCareNoiseSteps,
      key: 'preset:noise',
      icon: Icons.volume_off_outlined,
    ),
    _strings.selfCareCurtains: (
      guidance: _strings.selfCareCurtainsSteps,
      key: 'preset:curtains',
      icon: Icons.wb_sunny_outlined,
    ),
    _strings.selfCareFreshAir: (
      guidance: _strings.selfCareFreshAirSteps,
      key: 'preset:freshAir',
      icon: Icons.air_outlined,
    ),
    _strings.selfCareScreenBreak: (
      guidance: _strings.selfCareScreenBreakSteps,
      key: 'preset:screenBreak',
      icon: Icons.power_settings_new,
    ),
    _strings.selfCareContact: (
      guidance: _strings.selfCareContactSteps,
      key: 'preset:contact',
      icon: Icons.message_outlined,
    ),
    _strings.selfCareAskHelp: (
      guidance: _strings.selfCareAskHelpSteps,
      key: 'preset:askHelp',
      icon: Icons.volunteer_activism_outlined,
    ),
    _strings.selfCarePostpone: (
      guidance: _strings.selfCarePostponeSteps,
      key: 'preset:postpone',
      icon: Icons.schedule_outlined,
    ),
  };

  Future<void> _addActivity() async {
    final strings = _strings;
    final existing = _activities
        .map((activity) => activity.description.toLowerCase())
        .toSet();
    final options = _selfCareOptions.entries.where(
      (option) => !existing.contains(option.key.toLowerCase()),
    );

    final choice = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Center(
          child: _MenuLabel(
            label: strings.selfCareOptions,
            icon: Icons.favorite_border,
          ),
        ),
        titlePadding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 4),
        contentPadding: const EdgeInsets.only(bottom: 8),
        children: [
          for (final option in options)
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onPressed: () => Navigator.pop(context, option.key),
              child: _MenuLabel(label: option.key, icon: option.value.icon),
            ),
          SimpleDialogOption(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onPressed: () => Navigator.pop(context, ''),
            child: _MenuLabel(
              label: strings.customOption,
              icon: Icons.edit_outlined,
            ),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    await _editActivity(initialDescription: choice);
  }

  Future<void> _editActivity({
    Activity? activity,
    String initialDescription = '',
  }) async {
    var description = activity?.description ?? initialDescription;
    var effort = activity?.expectedEffort;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          actionsAlignment: MainAxisAlignment.center,
          icon: Icon(
            activity == null
                ? Icons.playlist_add_outlined
                : Icons.edit_outlined,
          ),
          title: Text(
            activity == null ? _strings.addOption : _strings.editOption,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: description,
                  onChanged: (value) => update(() => description = value),
                  maxLength: 300,
                  autocorrect: false,
                  enableIMEPersonalizedLearning: false,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.edit_outlined),
                    labelText: _strings.activityLabel,
                    hintText: _strings.activityHint,
                  ),
                ),
                _choice(
                  _strings.expectedEffort,
                  _effort,
                  effort,
                  (value) => update(() => effort = value),
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              tooltip: _strings.cancel,
            ),
            IconButton.filled(
              onPressed: description.trim().isEmpty || effort == null
                  ? null
                  : () => Navigator.pop(context, true),
              icon: const Icon(Icons.save_outlined),
              tooltip: _strings.saveOption,
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    await _change(
      () => _database.saveActivity(
        id: activity?.id,
        description: description.trim(),
        effort: effort!,
      ),
    );
  }

  Future<void> _reflect(Activity activity) async {
    int? benefit;
    int? effort;
    int? starting;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          actionsAlignment: MainAxisAlignment.center,
          icon: const Icon(Icons.feedback_outlined),
          title: Text(_strings.reflectionTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_strings.reflectionHint, textAlign: TextAlign.center),
                _choice(
                  _strings.didItHelp,
                  {
                    -1: (
                      label: _strings.benefitWorse,
                      icon: Icons.sentiment_very_dissatisfied_outlined,
                    ),
                    0: (
                      label: _strings.benefitUnchanged,
                      icon: Icons.sentiment_neutral_outlined,
                    ),
                    1: (
                      label: _strings.benefitHelped,
                      icon: Icons.sentiment_satisfied_alt_outlined,
                    ),
                  },
                  benefit,
                  (value) => update(() => benefit = value),
                ),
                _choice(
                  _strings.actualEffort,
                  _effort,
                  effort,
                  (value) => update(() => effort = value),
                ),
                _choice(
                  _strings.startingDifficulty,
                  _effort,
                  starting,
                  (value) => update(() => starting = value),
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              tooltip: _strings.cancel,
            ),
            IconButton.filled(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.check),
              tooltip: _strings.done,
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    await _change(
      () => _database.recordReflection(
        activityId: activity.id,
        benefit: benefit,
        effort: effort,
        startingDifficulty: starting,
        day: _day,
        capacity: _available,
      ),
    );
  }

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
    if (confirmed == true) await _change(_database.eraseLocalData);
  }

  Widget _choice(
    String label,
    Map<int, ({String label, IconData icon})> options,
    int? value,
    ValueChanged<int?>? onChanged,
  ) => Align(
    alignment: Alignment.center,
    child: IntrinsicWidth(
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            isExpanded: true,
            value: value,
            items: [
              DropdownMenuItem<int>(
                child: _MenuLabel(
                  label: _strings.leaveBlank,
                  icon: Icons.remove_outlined,
                ),
              ),
              for (final option in options.entries)
                DropdownMenuItem(
                  value: option.key,
                  child: _MenuLabel(
                    label: option.value.label,
                    icon: option.value.icon,
                  ),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
      ),
    ),
  );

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

  Widget _checkIn() => _page([
    CapacitySlider(
      key: ValueKey(_day),
      capacity: _available,
      onChanged: _busy
          ? null
          : (value) => _change(
              () => _database.saveDay(_day, capacity: value, quiet: _quiet),
            ),
    ),
    const SizedBox(height: 16),
    FilledButton.icon(
      onPressed: () => setState(() => _showActions = true),
      icon: const Icon(Icons.playlist_play_outlined),
      label: Text(_strings.openActions),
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
    final choices = <String, Activity?>{
      for (final option in presets.keys) option: null,
      for (final activity in _activities) activity.description: activity,
    };
    return _page([
      CapacityHeart(capacity: _available),
      const SizedBox(height: 8),
      _SectionCard(
        children: [
          if (_available case final capacity?)
            CapacityBudgetIndicator(capacity: capacity, spent: _spent)
          else ...[
            _budgetStatus(),
            Text(_strings.capacityBudgetUnset),
          ],
        ],
      ),
      const SizedBox(height: 12),
      _SectionCard(
        children: [
          Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: IntrinsicWidth(
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: _strings.selectSelfCare,
                    prefixIcon: const Icon(
                      Icons.playlist_play_outlined,
                      size: 20,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                  ),
                  items: [
                    for (final description in choices.keys)
                      DropdownMenuItem(
                        value: description,
                        child: _MenuLabel(
                          label: description,
                          icon:
                              presets[description]?.icon ??
                              Icons.favorite_border,
                        ),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (description) {
                          if (description != null) {
                            _openTask(description, choices[description]);
                          }
                        },
                  // Recreate the field after opening a task so it can be selected again.
                  key: ValueKey(_task != null),
                ),
              ),
            ),
          ),
          const Divider(height: 24),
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
          ] else ...[
            Text(
              _activities.isEmpty
                  ? _strings.addSomethingHint
                  : _strings.noSuggestion,
            ),
            TextButton.icon(
              onPressed: _busy ? null : () => _setQuiet(true),
              icon: const Icon(Icons.pause_circle_outline),
              label: Text(_strings.pauseToday),
            ),
          ],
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
      const SizedBox(height: 12),
      _SectionCard(
        children: [
          DefaultTextStyle.merge(
            style: Theme.of(context).textTheme.titleLarge,
            child: _MenuLabel(
              label: _strings.yourOptions,
              icon: Icons.bookmark_border,
            ),
          ),
          const SizedBox(height: 8),
          for (final activity in _activities)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                minLeadingWidth: 20,
                horizontalTitleGap: 8,
                leading: Icon(
                  presets[activity.description]?.icon ?? Icons.favorite_border,
                  size: 20,
                ),
                title: Text(activity.description),
                subtitle: Text(
                  activity.paused
                      ? _strings.paused
                      : _effort[activity.expectedEffort]?.label ??
                            _strings.setExpectedEffort,
                ),
                onTap: _busy ? null : () => _editActivity(activity: activity),
                trailing: IconButton(
                  onPressed: _busy
                      ? null
                      : () => _change(
                          () => _database.setPaused(
                            activity.id,
                            !activity.paused,
                          ),
                        ),
                  icon: Icon(
                    activity.paused
                        ? Icons.play_circle_outline
                        : Icons.pause_circle_outline,
                    size: 18,
                  ),
                  tooltip: activity.paused ? _strings.resume : _strings.pause,
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _busy ? null : _addActivity,
            icon: const Icon(Icons.playlist_add_outlined),
            label: Text(_strings.addOption),
          ),
        ],
      ),
    ]);
  }

  Widget _budgetStatus() => Text(
    _available == null
        ? _strings.pointsSpent(_spent)
        : _strings.pointsStatus(_spent, _remaining),
  );

  void _openTask(String description, Activity? activity) => setState(() {
    final planKey =
        _selfCareOptions[description]?.key ?? 'activity:${activity!.id}';
    _task = (description: description, activity: activity, planKey: planKey);
    _progress = _database.readActionProgress(planKey);
    _showPhaseSpending = false;
    _taskPoints = _remaining == 0 ? 0 : null;
  });

  List<({String title, String? hint, IconData icon})> _steps(
    String description,
    ActionProgress progress,
  ) {
    final strings = _strings;
    final guidance =
        _selfCareOptions[description]?.guidance ??
        (phase) => strings.customActionSteps(phase, description);
    return [
      (
        title: strings.stageStart,
        hint: guidance('start'),
        icon: Icons.lightbulb_outline,
      ),
      (
        title: strings.stageImagine,
        hint: guidance('imagine'),
        icon: Icons.visibility_outlined,
      ),
      (title: strings.stageTiny, hint: guidance('tiny'), icon: Icons.adjust),
      (
        title: strings.stageBigger,
        hint: guidance('bigger'),
        icon: Icons.add_task,
      ),
      for (final extra in progress.extraSteps)
        (title: extra, hint: null, icon: Icons.route_outlined),
      (title: strings.stageFull, hint: guidance('full'), icon: Icons.task_alt),
    ];
  }

  Future<void> _saveProgress(ActionProgress progress) async {
    final task = _task;
    if (task == null) return;
    await _change(() async {
      await _database.saveActionProgress(task.planKey, progress);
      if (mounted && _task == task) {
        setState(() {
          _progress = Future.value(progress);
          _taskPoints = _remaining == 0 ? 0 : null;
        });
      }
    });
  }

  Future<void> _addStep(ActionProgress progress) async {
    final task = _task;
    final strings = _strings;
    var description = '';
    final step = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          actionsAlignment: MainAxisAlignment.center,
          icon: const Icon(Icons.playlist_add_outlined),
          title: Text(strings.stageAdd),
          content: TextField(
            maxLength: 100,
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
              onPressed: description.isEmpty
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
        step: progress.isFinal ? progress.step + 1 : progress.step,
        extraSteps: [...progress.extraSteps, step],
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
                onPressed: () => setState(
                  () =>
                      _progress = _database.readActionProgress(_task!.planKey),
                ),
                icon: const Icon(Icons.refresh),
                label: Text(_strings.retryOpening),
              ),
            ]);
          }
          final progress = snapshot.data;
          if (progress == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return KeyedSubtree(
            key: ValueKey(_showPhaseSpending),
            child: _taskContent(context, description, progress),
          );
        },
      );

  Widget _taskContent(
    BuildContext context,
    String description,
    ActionProgress progress,
  ) {
    final stage = _steps(description, progress)[progress.step];
    final points = _taskPoints;
    final colors = Theme.of(context).colorScheme;
    final canLog =
        !_busy && _available != null && points != null && points <= _remaining;
    return _page([
      CapacityHeart(capacity: _available),
      const SizedBox(height: 8),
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
      const SizedBox(height: 8),
      if (_showPhaseSpending)
        _SectionCard(
          children: [
            Icon(Icons.battery_charging_full_outlined, color: colors.primary),
            const SizedBox(height: 4),
            Text(stage.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            _budgetStatus(),
            const SizedBox(height: 8),
            if (_available == null)
              Text(_strings.setCapacityForTask)
            else ...[
              Text(
                progress.isFinal
                    ? _strings.taskEffortQuestion
                    : _strings.stageEffortQuestion,
              ),
              const SizedBox(height: 8),
              Text(
                points == null
                    ? _strings.capacityUnset
                    : _strings.taskPointCount(points),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              CapacityPointSlider(
                value: points ?? 0,
                maximum: _remaining,
                label: _strings.taskPointsLabel,
                isCost: true,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _taskPoints = value),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: canLog
                    ? () => _completeStep(progress, stage.title, points: points)
                    : null,
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  progress.isFinal ? _strings.logTask : _strings.stageLog,
                ),
              ),
            ],
            TextButton.icon(
              onPressed: _busy
                  ? null
                  : () => _completeStep(progress, stage.title),
              icon: const Icon(Icons.skip_next_outlined),
              label: Text(
                progress.isFinal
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
            Text(stage.title, style: Theme.of(context).textTheme.titleLarge),
            if (stage.hint case final hint?) ...[
              const SizedBox(height: 4),
              Text(hint),
            ],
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
                              extraSteps: progress.extraSteps,
                            ),
                          ),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(_strings.stagePrevious),
                  ),
                FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _taskPoints = _remaining == 0 ? 0 : null;
                          _showPhaseSpending = true;
                        }),
                  icon: const Icon(Icons.check),
                  label: Text(_strings.stageNext),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: _busy ? null : () => _addStep(progress),
              icon: const Icon(Icons.playlist_add_outlined),
              label: Text(_strings.stageAdd),
            ),
          ],
        ),
    ]);
  }

  Future<void> _completeStep(
    ActionProgress progress,
    String phaseTitle, {
    int? points,
  }) async {
    final task = _task;
    if (task == null) return;
    if (points != null && _day != _todayKey()) {
      setState(() => _loaded = _load());
      return;
    }

    final day = _day;
    final next = progress.isFinal
        ? null
        : ActionProgress(
            step: progress.step + 1,
            extraSteps: progress.extraSteps,
          );
    final entry = progress.isFinal
        ? task.description
        : _strings.stageSpendingEntry(task.description, phaseTitle);
    var completed = false;
    await _change(() async {
      await _database.transaction(() async {
        if (points != null) {
          await _database.spendPoints(
            day: day,
            description: entry,
            points: points,
          );
        }
        if (next != null) {
          await _database.saveActionProgress(task.planKey, next);
        }
      });
      completed = true;
      if (mounted && _task == task) {
        setState(() {
          _showPhaseSpending = false;
          if (next == null) {
            _task = null;
          } else {
            _progress = Future.value(next);
          }
        });
      }
    });

    final activity = task.activity;
    if (completed &&
        points != null &&
        progress.isFinal &&
        mounted &&
        _showActions &&
        _task == null &&
        activity != null &&
        _day == day) {
      await _reflect(activity);
    }
  }

  void _back() => setState(() {
    if (_showPhaseSpending) {
      _showPhaseSpending = false;
    } else if (_task != null) {
      _task = null;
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

  @override
  void dispose() {
    _clock.cancel();
    unawaited(_database.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_showActions,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _showActions) _back();
    },
    child: Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: _showActions ? BackButton(onPressed: _back) : null,
        title: Text(_strings.wellbeingTitle),
        actions: [
          IconButton(
            tooltip: widget.darkMode == true
                ? _strings.useLightMode
                : _strings.useDarkMode,
            icon: Icon(
              widget.darkMode == true
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: _busy || widget.darkMode == null
                ? null
                : () => _change(
                    () => _database.saveDarkMode(widget.darkMode != true),
                  ),
          ),
          if (!_showActions)
            PopupMenuButton<Future<void> Function()>(
              enabled: !_busy,
              onSelected: (action) => unawaited(action()),
              itemBuilder: (context) => [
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
              if (_task case final task?) _taskView(context, task.description),
            ],
          );
        },
      ),
    ),
  );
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
