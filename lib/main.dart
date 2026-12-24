import 'dart:async';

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
      title: 'NewLife',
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

  Map<int, String> get _effort => {
    1: _strings.effortLittle,
    2: _strings.effortSome,
    3: _strings.effortLot,
  };

  LocalDatabase get _database => widget.database;
  late Future<void> _loaded;
  late Timer _clock;
  String _day = _todayKey();
  int? _available;
  bool _quiet = false;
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
    final activities = await _database.readActivities();
    final history = await _database.readReflections();
    if (!mounted) return;
    _day = day;
    _available = daily?.capacity;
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

  Future<void> _editActivity([Activity? activity]) async {
    var description = activity?.description ?? '';
    var effort = activity?.expectedEffort;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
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
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_strings.cancel),
            ),
            FilledButton(
              onPressed: description.trim().isEmpty || effort == null
                  ? null
                  : () => Navigator.pop(context, true),
              child: Text(_strings.saveOption),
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
          title: Text(_strings.reflectionTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_strings.reflectionHint),
                _choice(
                  _strings.didItHelp,
                  {
                    -1: _strings.benefitWorse,
                    0: _strings.benefitUnchanged,
                    1: _strings.benefitHelped,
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
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(_strings.done),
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
        title: Text(_strings.eraseTitle),
        content: Text(_strings.eraseWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_strings.erase),
          ),
        ],
      ),
    );
    if (confirmed == true) await _change(_database.eraseLocalData);
  }

  Widget _choice(
    String label,
    Map<int, String> options,
    int? value,
    ValueChanged<int?>? onChanged,
  ) => InputDecorator(
    decoration: InputDecoration(labelText: label),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        isExpanded: true,
        value: value,
        items: [
          DropdownMenuItem<int>(child: Text(_strings.leaveBlank)),
          for (final option in options.entries)
            DropdownMenuItem(value: option.key, child: Text(option.value)),
        ],
        onChanged: onChanged,
      ),
    ),
  );

  Future<void> _setQuiet(bool quiet) => _change(
    () => _database.saveDay(_day, capacity: _available, quiet: quiet),
  );

  Widget _content(BuildContext context) {
    final suggestion = chooseSuggestion(
      activities: _activities,
      reflections: _history,
      capacity: _available,
    );
    final latest = _history.firstOrNull;
    final latestActivity = _activities
        .where((activity) => activity.id == latest?.activityId)
        .firstOrNull;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              _strings.today,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(_strings.dailyPrompt),
            CapacitySlider(
              key: ValueKey(_day),
              capacity: _available,
              onChanged: _busy
                  ? null
                  : (value) => _change(
                      () => _database.saveDay(
                        _day,
                        capacity: value,
                        quiet: _quiet,
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            if (_quiet) ...[
              Text(_strings.suggestionsPaused),
              TextButton(
                onPressed: _busy ? null : () => _setQuiet(false),
                child: Text(_strings.showSuggestion),
              ),
            ] else if (suggestion != null) ...[
              Text(
                _strings.oneOption,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(suggestion.description),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : () => _reflect(suggestion),
                child: Text(_strings.triedThis),
              ),
              TextButton(
                onPressed: _busy ? null : () => _setQuiet(true),
                child: Text(_strings.leaveForToday),
              ),
            ] else ...[
              Text(
                _activities.isEmpty
                    ? _strings.addSomethingHint
                    : _strings.noSuggestion,
              ),
              TextButton(
                onPressed: _busy ? null : () => _setQuiet(true),
                child: Text(_strings.pauseToday),
              ),
            ],
            if (latest != null &&
                latestActivity != null &&
                !latest.feltWorseLater)
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _reportLater(latest, latestActivity),
                child: Text(_strings.feltWorseLater),
              ),
            const SizedBox(height: 24),
            Text(
              _strings.yourOptions,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final activity in _activities)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(activity.description),
                subtitle: Text(
                  activity.paused
                      ? _strings.paused
                      : _effort[activity.expectedEffort] ??
                            _strings.setExpectedEffort,
                ),
                onTap: _busy ? null : () => _editActivity(activity),
                trailing: TextButton(
                  onPressed: _busy
                      ? null
                      : () => _change(
                          () => _database.setPaused(
                            activity.id,
                            !activity.paused,
                          ),
                        ),
                  child: Text(
                    activity.paused ? _strings.resume : _strings.pause,
                  ),
                ),
              ),
            OutlinedButton(
              onPressed: _busy ? null : () => _editActivity(),
              child: Text(_strings.addOption),
            ),
            TextButton(
              onPressed: _busy ? null : _erase,
              child: Text(_strings.eraseLocalData),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reportLater(Reflection reflection, Activity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_strings.pauseOptionTitle),
        content: Text(_strings.pauseOptionBody(activity.description)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_strings.recordAndPause),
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('NewLife'),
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
      ],
    ),
    body: FutureBuilder<void>(
      future: _loaded,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => _loaded = _load()),
              child: Text(_strings.retryOpening),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return _content(context);
      },
    ),
  );
}
