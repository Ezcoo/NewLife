import 'dart:math' as math;
import 'dart:ui' as ui show TextDirection;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'action_preparation.dart';
import 'capacity_points.dart';
import 'capacity_statistics.dart';
import 'capacity_trend_plot.dart';
import 'capacity_slider.dart' show RadarPulse, capacityColor;
import 'l10n/app_localizations.dart';
import 'local_database.dart';
import 'mascot.dart';

export 'capacity_trend_plot.dart' show CapacitySeriesPainter;

class ActionStatisticsPage extends StatefulWidget {
  const ActionStatisticsPage({
    super.key,
    required this.results,
    required this.dailyHistory,
    required this.today,
    required this.iconsByActionKey,
    required this.labelsByActionKey,
    required this.preparations,
  });

  final Future<({List<ActionRun> runs, List<ActionStepVisit> visits})> results;
  final Future<List<DailyCapacitySample>> dailyHistory;
  final String today;
  final Map<String, IconData> iconsByActionKey;
  final Map<String, String> labelsByActionKey;
  final Future<
    ({Map<String, String> saved, Map<String, PreparationSuggestion> possible})
  >
  preparations;

  @override
  State<ActionStatisticsPage> createState() => _ActionStatisticsPageState();
}

class _ActionStatisticsPageState extends State<ActionStatisticsPage> {
  bool _showCharts = true;
  StatisticsRange _range = StatisticsRange.all;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final iconColor = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.statisticsTitle),
        actions: [
          IconButton(
            tooltip: _showCharts
                ? strings.statisticsShowDetails
                : strings.statisticsShowCharts,
            onPressed: () => setState(() => _showCharts = !_showCharts),
            icon: Icon(
              _showCharts ? Icons.list_alt : Icons.bar_chart_outlined,
              color: iconColor,
            ),
          ),
        ],
      ),
      body: FutureBuilder(
        future: widget.results,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(strings.statisticsLoadError));
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final visitsByRun = <int, List<ActionStepVisit>>{};
          for (final visit in data.visits) {
            (visitsByRun[visit.runId] ??= []).add(visit);
          }
          final runsByAction = <String, List<ActionRun>>{};
          for (final run in data.runs) {
            (runsByAction[run.actionKey] ??= []).add(run);
          }
          final actionMetrics = {
            for (final entry in runsByAction.entries)
              entry.key: _Metrics.forRuns(entry.value, visitsByRun),
          };
          final helpfulActions =
              [
                for (final entry in runsByAction.entries)
                  if (actionMetrics[entry.key]!.netChange > 0)
                    (
                      title: entry.value.last.description,
                      icon:
                          widget.iconsByActionKey[entry.key] ??
                          Icons.favorite_border,
                      metrics: actionMetrics[entry.key]!,
                    ),
              ]..sort((a, b) {
                final byAverage = b.metrics.averageChange.compareTo(
                  a.metrics.averageChange,
                );
                return byAverage == 0
                    ? b.metrics.rated.compareTo(a.metrics.rated)
                    : byAverage;
              });
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    strings.statisticsActionsGroup,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  _PreparationStatisticsCard(
                    preparations: widget.preparations,
                    labels: widget.labelsByActionKey,
                    icons: widget.iconsByActionKey,
                    chart: _showCharts,
                  ),
                  const SizedBox(height: 8),
                  if (data.runs.isEmpty)
                    Text(strings.statisticsEmpty, textAlign: TextAlign.center)
                  else ...[
                    _HelpfulActionsCard(
                      actions: helpfulActions,
                      chart: _showCharts,
                    ),
                    const SizedBox(height: 8),
                    Card.outlined(
                      child: ExpansionTile(
                        leading: Icon(
                          Icons.format_list_numbered,
                          color: iconColor,
                        ),
                        title: Text(strings.statisticsSharedSteps),
                        children: _stepStatistics(context, data.visits),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _CapacityTrends(
                    history: widget.dailyHistory,
                    chart: _showCharts,
                    today: widget.today,
                    range: _range,
                    onRangeChanged: (range) => setState(() => _range = range),
                  ),
                  const SizedBox(height: 12),
                  _DailyCapacityHistory(
                    history: widget.dailyHistory,
                    today: widget.today,
                    chart: _showCharts,
                  ),
                  if (runsByAction.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      strings.statisticsPerAction,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    for (final runs in runsByAction.entries)
                      Card.outlined(
                        child: ExpansionTile(
                          leading: Icon(
                            widget.iconsByActionKey[runs.key] ??
                                Icons.favorite_border,
                            color: iconColor,
                          ),
                          title: Text(runs.value.last.description),
                          children: [
                            _MetricBlock(
                              title: strings.statisticsActionTotal,
                              metrics: actionMetrics[runs.key]!,
                              chart: _showCharts,
                            ),
                            const Divider(),
                            ..._stepStatistics(context, [
                              for (final run in runs.value)
                                ...?visitsByRun[run.id],
                            ]),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _stepStatistics(
    BuildContext context,
    List<ActionStepVisit> visits,
  ) {
    final strings = AppLocalizations.of(context);
    final titles = [
      strings.statisticsStepStart,
      strings.statisticsStepImagine,
      strings.statisticsStepTiny,
      strings.statisticsStepBigger,
      strings.statisticsStepFull,
    ];
    return [
      for (var index = 0; index < titles.length; index++)
        _MetricBlock(
          title: titles[index],
          chart: _showCharts,
          metrics: _Metrics.forSteps(
            visits.where((visit) => visit.step == index),
          ),
        ),
    ];
  }
}

double? _recentChange(List<int> values) {
  final sampleSize = math.min(7, values.length ~/ 2);
  if (sampleSize == 0) return null;
  final recentStart = values.length - sampleSize;
  var difference = 0;
  for (var index = recentStart; index < values.length; index++) {
    difference += values[index] - values[index - sampleSize];
  }
  return difference / sampleSize;
}

String _capacityTrendNote(AppLocalizations strings, double? change) =>
    switch (change) {
      null => strings.statisticsTrendEarly,
      >= 1 => strings.statisticsTrendHigher,
      <= -1 => strings.statisticsTrendLower,
      _ => strings.statisticsTrendSteady,
    };

class _Metrics {
  int started = 0;
  int completed = 0;
  int rated = 0;
  int netChange = 0;
  int positiveRatings = 0;
  double get averageChange => rated == 0 ? 0 : netChange / rated;
  final _capacityRatings = <int>[];
  final _completionHistory = <int>[];

  String trendNote(AppLocalizations strings) {
    final ratingChange = _recentChange(_capacityRatings);
    if (ratingChange != null) return _capacityTrendNote(strings, ratingChange);
    return switch (_recentChange(_completionHistory)) {
      null => strings.statisticsTrendEarly,
      > 0 => strings.statisticsCompletionHigher,
      < 0 => strings.statisticsCompletionLower,
      _ => strings.statisticsCompletionSteady,
    };
  }

  _Metrics.forSteps(Iterable<ActionStepVisit> visits) {
    for (final visit in visits) {
      started++;
      if (visit.completed) completed++;
      _completionHistory.add(visit.completed ? 1 : 0);
      if (visit.delta case final delta?) {
        _addRating(delta);
      }
    }
  }

  _Metrics.forRuns(
    List<ActionRun> runs,
    Map<int, List<ActionStepVisit>> visitsByRun,
  ) {
    started = runs.length;
    for (final run in runs) {
      _completionHistory.add(run.completed ? 1 : 0);
      if (!run.completed) continue;
      completed++;
      final change = recordedActionChange(
        run,
        visitsByRun[run.id] ?? const <ActionStepVisit>[],
      );
      if (change != null) _addRating(change);
    }
  }

  void _addRating(int total) {
    rated++;
    netChange += total;
    if (total > 0) positiveRatings++;
    _capacityRatings.add(total);
  }
}

class _PreparationStatisticsCard extends StatelessWidget {
  const _PreparationStatisticsCard({
    required this.preparations,
    required this.labels,
    required this.icons,
    required this.chart,
  });

  final Future<
    ({Map<String, String> saved, Map<String, PreparationSuggestion> possible})
  >
  preparations;
  final Map<String, String> labels;
  final Map<String, IconData> icons;
  final bool chart;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FutureBuilder(
      future: preparations,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final saved = <String, String>{
          if (data != null)
            for (final entry in data.saved.entries)
              if (labels.containsKey(entry.key) &&
                  labels.containsKey(entry.value) &&
                  !createsPreparationCycle(data.saved, entry.key, entry.value))
                entry.key: entry.value,
        };
        final upstream = saved.values.toSet();
        final goals = saved.keys.where((key) => !upstream.contains(key));
        final possible =
            data?.possible ?? const <String, PreparationSuggestion>{};

        Widget chain(List<String> path) {
          final names = path.map((key) => labels[key] ?? key);
          final spoken = strings.statisticsPreparationSequence(
            names.first,
            names.skip(1).join(strings.statisticsPreparationThen),
          );
          const bold = TextStyle(fontWeight: FontWeight.bold);
          Widget frame(Widget child) => Card.outlined(
            margin: EdgeInsets.zero,
            color: theme.colorScheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: child,
            ),
          );
          if (!chart) {
            return frame(
              Text.rich(
                TextSpan(
                  children: [
                    for (final (index, name) in names.indexed) ...[
                      if (index > 0) const TextSpan(text: ' → '),
                      TextSpan(text: name, style: bold),
                    ],
                  ],
                ),
                semanticsLabel: spoken,
              ),
            );
          }
          final chainDuration = _ChainStep.duration * path.length;
          return frame(
            Semantics(
              label: spoken,
              excludeSemantics: true,
              child: RadarPulse(
                duration: chainDuration,
                interval: chainDuration + const Duration(milliseconds: 1700),
                startImmediately: true,
                builder: (phase, _) => Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 8,
                  children: [
                    for (final (index, key) in path.indexed)
                      _ChainStep(
                        name: labels[key] ?? key,
                        icon: icons[key] ?? Icons.favorite_border,
                        showArrow: index > 0,
                        phase: phase == null
                            ? -1
                            : phase / .62 * path.length - index,
                      ),
                  ],
                ),
              ),
            ),
          );
        }

        return Card.outlined(
          child: ExpansionTile(
            leading: Icon(
              Icons.account_tree_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(strings.statisticsPreparationTitle),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    if (snapshot.hasError)
                      Text(strings.statisticsLoadError)
                    else if (data == null)
                      const LinearProgressIndicator()
                    else if (saved.isEmpty && possible.isEmpty)
                      Text(strings.statisticsPreparationEmpty)
                    else ...[
                      _TrendNote(strings.statisticsPreparationOverview),
                      if (saved.isNotEmpty) ...[
                        Text(
                          strings.statisticsPreparationSaved,
                          style: theme.textTheme.titleMedium,
                        ),
                        for (final goal in goals)
                          chain(preparationPath(saved, goal)),
                      ],
                      if (possible.isNotEmpty) ...[
                        Text(
                          strings.statisticsPreparationPossible,
                          style: theme.textTheme.titleMedium,
                        ),
                        for (final entry in possible.entries)
                          chain([entry.value.key, entry.key]),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChainStep extends StatelessWidget {
  const _ChainStep({
    required this.name,
    required this.icon,
    required this.showArrow,
    required this.phase,
  });

  static const duration = Duration(milliseconds: 1100);

  final String name;
  final IconData icon;
  final bool showArrow;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final chipProgress = phase.clamp(0.0, 1.0);
    final arrowProgress = ((phase + .70) / 1.40).clamp(0.0, 1.0);
    final glow = (1 - math.cos(2 * math.pi * chipProgress)) / 2;
    final arrowGlow =
        Curves.easeInOutSine.transform((arrowProgress / .38).clamp(0.0, 1.0)) *
        Curves.easeInOutSine.transform(
          ((1 - arrowProgress) / .38).clamp(0.0, 1.0),
        );
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        if (showArrow)
          SizedBox(
            width: 25,
            height: 24,
            child: Icon(
              Icons.arrow_forward,
              size: 20,
              color: Color.lerp(
                colors.primary,
                Color.lerp(colors.primary, Colors.white, .9)!,
                arrowGlow,
              ),
              shadows: [
                if (arrowGlow > .01) ...[
                  Shadow(
                    color: Colors.white.withValues(alpha: .88 * arrowGlow),
                    blurRadius: 9,
                  ),
                  Shadow(
                    color: colors.primary.withValues(alpha: arrowGlow),
                    blurRadius: 17,
                  ),
                ],
              ],
            ),
          ),
        Chip(
          backgroundColor: glow > .01
              ? colors.primary.withValues(alpha: .14 * glow)
              : null,
          side: glow > .01
              ? BorderSide(
                  color: Color.lerp(
                    colors.outlineVariant,
                    colors.primary,
                    .40 * glow,
                  )!,
                )
              : null,
          avatar: Icon(icon, size: 18, color: colors.primary),
          label: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _HelpfulActionsCard extends StatelessWidget {
  const _HelpfulActionsCard({required this.actions, required this.chart});

  final List<({String title, IconData icon, _Metrics metrics})> actions;
  final bool chart;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final format = NumberFormat.decimalPatternDigits(
      locale: strings.localeName,
      decimalDigits: 1,
    );
    return Card.outlined(
      child: ExpansionTile(
        leading: Icon(Icons.spa_outlined, color: theme.colorScheme.primary),
        title: Text(strings.statisticsHelpfulActions),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(strings.statisticsHelpfulActionsDescription),
                if (actions.isEmpty)
                  _TrendNote(strings.statisticsNoHelpfulActions)
                else
                  for (final (:title, :icon, :metrics) in actions.take(5))
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 5,
                      children: [
                        Row(
                          spacing: 8,
                          children: [
                            Icon(
                              icon,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            Expanded(
                              child: Text(
                                title,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        _SignedCapacityBar(
                          label: strings.statisticsAverageNet(
                            _formatChange(metrics.averageChange, format),
                          ),
                          change: metrics.averageChange,
                          showBar: chart,
                        ),
                        Text(
                          strings.statisticsHelpfulActionResult(
                            metrics.positiveRatings,
                            metrics.rated,
                          ),
                        ),
                        _TrendNote(
                          metrics.rated == 1
                              ? strings.statisticsHelpfulActionEarly
                              : strings.statisticsHelpfulActionRepeated,
                        ),
                      ],
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({
    required this.title,
    required this.metrics,
    required this.chart,
  });

  final String title;
  final _Metrics metrics;
  final bool chart;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final formatter = NumberFormat.decimalPatternDigits(
      locale: strings.localeName,
      decimalDigits: 1,
    );
    final percent = NumberFormat.percentPattern(strings.localeName);
    final colors = Theme.of(context).colorScheme;
    final rated = metrics.rated;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          if (metrics.started == 0)
            Text(strings.statisticsNoAttempts)
          else ...[
            _StatisticBar(
              label: strings.statisticsCompletion(
                percent.format(metrics.completed / metrics.started),
                metrics.completed,
                metrics.started,
              ),
              fraction: metrics.completed / metrics.started,
              color: colors.primary,
              showBar: chart,
            ),
            if (rated == 0)
              Text(strings.statisticsNoRatings)
            else ...[
              _SignedCapacityBar(
                label: strings.statisticsAverageNet(
                  _formatChange(metrics.averageChange, formatter),
                ),
                change: metrics.averageChange,
                showBar: chart,
              ),
              Text(
                strings.statisticsRatingCount(metrics.rated),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 2),
            _TrendNote(metrics.trendNote(strings)),
          ],
        ],
      ),
    );
  }
}

String _formatChange(double value, NumberFormat format) =>
    value > 0 ? '+${format.format(value)}' : format.format(value);

Color _changeColor(ColorScheme colors, double change) {
  if (change == 0) return colors.outline;
  final target = capacityColor(change > 0 ? maxCapacityPoints : 20);
  return Color.lerp(
    colors.outline,
    target,
    .55 + .45 * (change.abs() / 25).clamp(0, 1),
  )!;
}

class _CapacityTrends extends StatelessWidget {
  const _CapacityTrends({
    required this.history,
    required this.chart,
    required this.today,
    required this.range,
    required this.onRangeChanged,
  });

  final Future<List<DailyCapacitySample>> history;
  final bool chart;
  final String today;
  final StatisticsRange range;
  final ValueChanged<StatisticsRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FutureBuilder(
      future: history,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(strings.statisticsLoadError);
        final data = snapshot.data;
        if (data == null) return const LinearProgressIndicator();
        final history = recordedCapacityThrough(data, today);
        if (history.isEmpty) return Text(strings.statisticsNoDailyCapacity);
        final todayDate = DateTime.parse('${today}T00:00:00Z');
        final cutoffs = {
          for (final range in StatisticsRange.values)
            range: range.firstDay(todayDate),
        };
        bool hasData(String? cutoff) =>
            hasEnoughCapacityHistory(history, cutoff);
        final days = capacityInRange(history, cutoffs[range]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              strings.statisticsCapacityTrend,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final option in StatisticsRange.values)
                  ChoiceChip(
                    label: Text(option.label(strings)),
                    selected: option == range,
                    onSelected: hasData(cutoffs[option])
                        ? (selected) {
                            if (selected) onRangeChanged(option);
                          }
                        : null,
                  ),
              ],
            ),
            if (cutoffs.values.any((cutoff) => !hasData(cutoff)))
              Text(
                strings.statisticsRangeAvailability,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            for (final (label, seriesGroup) in [
              (
                strings.statisticsChangeGroup,
                [CapacitySeries.net, CapacitySeries.activity],
              ),
              (
                strings.statisticsLevelsGroup,
                [CapacitySeries.start, CapacitySeries.end],
              ),
            ]) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final series in seriesGroup)
                _CapacityTrendCard(
                  days: days,
                  range: range,
                  series: series,
                  chart: chart,
                ),
            ],
          ],
        );
      },
    );
  }
}

class _CapacityTrendCard extends StatelessWidget {
  const _CapacityTrendCard({
    required this.days,
    required this.range,
    required this.series,
    required this.chart,
  });

  final List<DailyCapacitySample> days;
  final StatisticsRange range;
  final CapacitySeries series;
  final bool chart;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final (title, description) = series.labels(strings);
    final date = DateFormat.yMMMd(strings.localeName);
    final samples = [
      for (final day in days)
        (day: calendarDay(day.day), value: series.value(day)),
    ];
    final overall = fitTrend(samples);
    final period = range.trendPeriod(strings);
    final trendNote = switch (overall == null
        ? null
        : overall.end - overall.start) {
      null => strings.statisticsSelectedTrendEarly,
      >= 1 => strings.statisticsSelectedTrendHigher(period),
      <= -1 => strings.statisticsSelectedTrendLower(period),
      _ => strings.statisticsSelectedTrendSteady(period),
    };
    return Card.outlined(
      child: ExpansionTile(
        leading: Icon(series.icon, color: colors.primary),
        title: Text(title),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                if (chart)
                  CapacityTrendPlot(
                    samples: samples,
                    series: series,
                    trend: overall,
                    firstLabel: date.format(DateTime.parse(days.first.day)),
                    lastLabel: days.length > 1
                        ? date.format(DateTime.parse(days.last.day))
                        : null,
                  ),
                _TrendNote(
                  '$trendNote ${series.describeLevel(strings, samples)}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendNote extends StatelessWidget {
  const _TrendNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      MascotConversation(mascotSize: 36, messages: [MascotMessage(text)]);
}

class _SignedCapacityBar extends StatelessWidget {
  const _SignedCapacityBar({
    required this.label,
    required this.change,
    required this.showBar,
  });

  final String label;
  final double change;
  final bool showBar;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 3,
      children: [
        Text(
          label,
          style: change == 0
              ? null
              : TextStyle(
                  color: Color.lerp(
                    _changeColor(colors, change),
                    colors.onSurface,
                    .42,
                  ),
                  fontWeight: FontWeight.w600,
                ),
        ),
        if (showBar)
          SizedBox(
            height: 12,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final center = constraints.maxWidth / 2;
                final width =
                    center * (change.abs() / maxCapacityPoints).clamp(0, 1);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      top: 2,
                      bottom: 2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    if (width > 0)
                      Positioned(
                        left: change < 0 ? center - width : center,
                        width: width,
                        top: 2,
                        bottom: 2,
                        child: _BarGlow(
                          fromRight: change < 0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _changeColor(colors, change),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    Container(width: 1, height: 12, color: colors.outline),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }
}

class _DailyCapacityHistory extends StatelessWidget {
  const _DailyCapacityHistory({
    required this.history,
    required this.today,
    required this.chart,
  });

  final Future<List<DailyCapacitySample>> history;
  final String today;
  final bool chart;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final date = DateFormat.yMMMd(strings.localeName);
    return Card.outlined(
      child: ExpansionTile(
        leading: Icon(
          Icons.calendar_today_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(strings.statisticsDailyCapacity),
        subtitle: Text(strings.statisticsDailyCapacityRange),
        children: [
          FutureBuilder(
            future: history,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text(strings.statisticsLoadError);
              }
              final days = snapshot.data;
              if (days == null) return const LinearProgressIndicator();
              if (days.isEmpty) return Text(strings.statisticsNoDailyCapacity);
              return Column(
                children: [
                  for (final day in days.take(7))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 4,
                        children: [
                          Text(
                            date.format(DateTime.parse(day.day)),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          _StatisticBar(
                            label: strings.statisticsDailyStart(day.start),
                            fraction: day.start / maxCapacityPoints,
                            color: capacityColor(day.start),
                            showBar: chart,
                          ),
                          _StatisticBar(
                            label: day.day == today
                                ? strings.remainingPoints(day.end)
                                : strings.statisticsDailyEnd(day.end),
                            fraction: day.end / maxCapacityPoints,
                            color: capacityColor(day.end),
                            showBar: chart,
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatisticBar extends StatelessWidget {
  const _StatisticBar({
    required this.label,
    required this.fraction,
    required this.color,
    required this.showBar,
  });

  final String label;
  final double fraction;
  final Color color;
  final bool showBar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 3,
    children: [
      Text(label),
      if (showBar)
        ExcludeSemantics(
          child: _BarGlow(
            fraction: fraction.clamp(0, 1),
            fromRight: Directionality.of(context) == ui.TextDirection.rtl,
            child: LinearProgressIndicator(
              value: fraction.clamp(0, 1),
              minHeight: 8,
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
    ],
  );
}

class _BarGlow extends StatelessWidget {
  const _BarGlow({
    required this.child,
    this.fraction = 1,
    this.fromRight = false,
  });

  final Widget child;
  final double fraction;
  final bool fromRight;

  @override
  Widget build(BuildContext context) {
    if (fraction == 0) return child;
    return RadarPulse(
      duration: const Duration(milliseconds: 2400),
      interval: const Duration(milliseconds: 4300),
      startImmediately: true,
      child: child,
      builder: (phase, child) => CustomPaint(
        foregroundPainter: phase == null
            ? null
            : _BarGlowPainter(fraction, fromRight, phase / .62),
        child: child,
      ),
    );
  }
}

class _BarGlowPainter extends CustomPainter {
  const _BarGlowPainter(this.fraction, this.fromRight, this.progress);

  final double fraction;
  final bool fromRight;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * fraction;
    if (width <= 0 || size.height <= 0) return;
    final fill = Rect.fromLTWH(
      fromRight ? size.width - width : 0,
      0,
      width,
      size.height,
    );
    const halfWidth = .65;
    final travel = Curves.easeInOutSine.transform(progress);
    final direction = fromRight ? 1 - travel : travel;
    final center = (direction * 2 - 1) * (1 + halfWidth);
    final glow = LinearGradient(
      begin: Alignment(center - halfWidth, 0),
      end: Alignment(center + halfWidth, 0),
      colors: const [
        Colors.transparent,
        Color(0x33ffffff),
        Color(0x99ffffff),
        Color(0x33ffffff),
        Colors.transparent,
      ],
      stops: const [0, .23, .5, .77, 1],
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(fill, const Radius.circular(4)),
      Paint()..shader = glow.createShader(fill),
    );
  }

  @override
  bool shouldRepaint(_BarGlowPainter oldDelegate) =>
      fraction != oldDelegate.fraction ||
      fromRight != oldDelegate.fromRight ||
      progress != oldDelegate.progress;
}
