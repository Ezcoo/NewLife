import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'action_preparation.dart';
import 'capacity_points.dart';
import 'capacity_slider.dart'
    show capacityColor, paintRadarRing, radarPulseDuration;
import 'l10n/app_localizations.dart';
import 'local_database.dart';
import 'mascot.dart';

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

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.statisticsTitle),
        actions: [
          IconButton(
            tooltip: _showCharts
                ? strings.statisticsShowDetails
                : strings.statisticsShowCharts,
            onPressed: () => setState(() => _showCharts = !_showCharts),
            icon: Icon(_showCharts ? Icons.list_alt : Icons.bar_chart_outlined),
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
                  _CapacityTrends(
                    history: widget.dailyHistory,
                    chart: _showCharts,
                  ),
                  const SizedBox(height: 12),
                  _DailyCapacityHistory(
                    history: widget.dailyHistory,
                    today: widget.today,
                    chart: _showCharts,
                  ),
                  const SizedBox(height: 16),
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
                    Text(
                      strings.statisticsExplanation,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    _HelpfulActionsCard(
                      actions: helpfulActions,
                      chart: _showCharts,
                    ),
                    const SizedBox(height: 8),
                    Card.outlined(
                      child: ExpansionTile(
                        leading: const Icon(Icons.format_list_numbered),
                        title: Text(strings.statisticsSharedSteps),
                        children: _stepStatistics(context, data.visits),
                      ),
                    ),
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
          if (!chart) return Text(names.join(' → '), semanticsLabel: spoken);
          return Semantics(
            label: spoken,
            excludeSemantics: true,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final (index, key) in path.indexed)
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      if (index > 0) const Icon(Icons.arrow_forward, size: 16),
                      Chip(
                        avatar: Icon(
                          icons[key] ?? Icons.favorite_border,
                          size: 18,
                        ),
                        label: Text(labels[key] ?? key),
                      ),
                    ],
                  ),
              ],
            ),
          );
        }

        return Card.outlined(
          child: ExpansionTile(
            leading: const Icon(Icons.account_tree_outlined),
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

enum _CapacitySeries {
  net,
  activity,
  start,
  end;

  int value(DailyCapacitySample day) => switch (this) {
    net => day.end - day.start,
    activity => day.activity,
    start => day.start,
    end => day.end,
  };

  IconData get icon => switch (this) {
    net => Icons.compare_arrows,
    activity => Icons.swap_vert,
    start => Icons.wb_sunny_outlined,
    end => Icons.bedtime_outlined,
  };

  (String, String) labels(AppLocalizations strings) => switch (this) {
    net => (strings.statisticsTrendNet, strings.statisticsTrendNetDescription),
    activity => (
      strings.statisticsTrendActivity,
      strings.statisticsTrendActivityDescription,
    ),
    start => (
      strings.statisticsTrendStart,
      strings.statisticsTrendStartDescription,
    ),
    end => (strings.statisticsTrendEnd, strings.statisticsTrendEndDescription),
  };
}

class _CapacityTrends extends StatefulWidget {
  const _CapacityTrends({required this.history, required this.chart});

  final Future<List<DailyCapacitySample>> history;
  final bool chart;

  @override
  State<_CapacityTrends> createState() => _CapacityTrendsState();
}

class _CapacityTrendsState extends State<_CapacityTrends>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: radarPulseDuration,
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncPulse();
  }

  @override
  void didUpdateWidget(_CapacityTrends oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chart != oldWidget.chart) _syncPulse();
  }

  void _syncPulse() {
    if (widget.chart && !_reduceMotion) {
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FutureBuilder(
      future: widget.history,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(strings.statisticsLoadError);
        final data = snapshot.data;
        if (data == null) return const LinearProgressIndicator();
        if (data.isEmpty) return Text(strings.statisticsNoDailyCapacity);
        final days = data.reversed.toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              strings.statisticsCapacityTrend,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(strings.statisticsCapacityTrendRange),
            for (final (label, seriesGroup) in [
              (
                strings.statisticsChangeGroup,
                [_CapacitySeries.net, _CapacitySeries.activity],
              ),
              (
                strings.statisticsLevelsGroup,
                [_CapacitySeries.start, _CapacitySeries.end],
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
                  series: series,
                  chart: widget.chart,
                  pulse: _reduceMotion ? null : _pulse,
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
    required this.series,
    required this.chart,
    required this.pulse,
  });

  final List<DailyCapacitySample> days;
  final _CapacitySeries series;
  final bool chart;
  final Animation<double>? pulse;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final (title, description) = series.labels(strings);
    final date = DateFormat.yMMMd(strings.localeName);
    final format = NumberFormat.decimalPatternDigits(
      locale: strings.localeName,
      decimalDigits: 1,
    );
    final values = days.map(series.value).toList();
    final change = _recentChange(values);
    final trendNote = series == _CapacitySeries.activity
        ? switch (change) {
            null => strings.statisticsTrendEarly,
            >= 1 => strings.statisticsActivityHigher,
            <= -1 => strings.statisticsActivityLower,
            _ => strings.statisticsActivitySteady,
          }
        : _capacityTrendNote(strings, change);
    final average =
        values.fold(0, (total, value) => total + value) / values.length;
    final min = series == _CapacitySeries.net ? -maxCapacityPoints : 0;
    final max = series == _CapacitySeries.activity
        ? values.fold(maxCapacityPoints, math.max)
        : maxCapacityPoints;
    String number(double value) => series == _CapacitySeries.net
        ? _formatChange(value, format)
        : format.format(value);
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
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    Text(strings.statisticsTrendAverage(number(average))),
                    Text(
                      strings.statisticsTrendLatest(
                        number(values.last.toDouble()),
                      ),
                    ),
                  ],
                ),
                if (chart) ...[
                  Row(
                    children: [
                      SizedBox(
                        height: 118,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(min < 0 ? '+$max' : '$max'),
                            if (min < 0) const Text('0'),
                            Text('$min'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 118,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              RepaintBoundary(
                                child: CustomPaint(
                                  painter: _CapacitySeriesPainter(
                                    days,
                                    values,
                                    min,
                                    max,
                                    series,
                                    colors,
                                  ),
                                ),
                              ),
                              if (pulse case final animation?)
                                CustomPaint(
                                  painter: _CapacityEndpointPulse(
                                    animation: animation,
                                    singleDay: days.length == 1,
                                    position: (values.last - min) / (max - min),
                                    color: _CapacitySeriesPainter.seriesColor(
                                      series,
                                      max,
                                      values.last.toDouble(),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(date.format(DateTime.parse(days.first.day))),
                      if (days.length > 1)
                        Text(date.format(DateTime.parse(days.last.day))),
                    ],
                  ),
                ],
                _TrendNote(trendNote),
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
  Widget build(BuildContext context) => MascotConversation(
    mascotSize: 36,
    bubbles: [
      MascotSpeechBubble(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}

class _CapacitySeriesPainter extends CustomPainter {
  _CapacitySeriesPainter(
    this.days,
    this.values,
    this.min,
    this.max,
    this.series,
    this.colors,
  );

  final List<DailyCapacitySample> days;
  final List<int> values;
  final int min;
  final int max;
  final _CapacitySeries series;
  final ColorScheme colors;

  static Color seriesColor(_CapacitySeries series, int max, double value) =>
      switch (series) {
        _CapacitySeries.net => capacityColor(
          ((value + maxCapacityPoints) / 2).round(),
        ),
        _CapacitySeries.activity => capacityColor(
          (value / max * maxCapacityPoints).round(),
        ),
        _ => capacityColor(value.round()),
      };

  Color _color(double value) => seriesColor(series, max, value);

  static Rect chartRect(Size size) =>
      Rect.fromLTWH(4, 17, math.max(0, size.width - 21), size.height - 34);

  @override
  void paint(Canvas canvas, Size size) {
    final chart = chartRect(size);
    final dates = [
      for (final day in days) DateTime.parse('${day.day}T00:00:00Z'),
    ];
    final duration = dates.last.difference(dates.first).inDays;
    Offset position(int index) {
      final time = duration == 0
          ? .5
          : dates[index].difference(dates.first).inDays / duration;
      return Offset(
        chart.left + chart.width * time,
        chart.bottom - chart.height * (values[index] - min) / (max - min),
      );
    }

    final grid = Paint()..color = colors.outlineVariant;
    for (final fraction in [0.0, .5, 1.0]) {
      final y = chart.top + chart.height * fraction;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), grid);
    }
    final stroke = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    void drawSegment(Offset from, Offset to, int a, int b) {
      if (from == to) return;
      const stops = [0.0, .25, .5, .75, 1.0];
      stroke.shader = ui.Gradient.linear(from, to, [
        for (final stop in stops) _color(a + (b - a) * stop),
      ], stops);
      canvas.drawLine(from, to, stroke);
    }

    for (var index = 1; index < values.length; index++) {
      final a = values[index - 1];
      final b = values[index];
      final from = position(index - 1);
      final to = position(index);
      if (series == _CapacitySeries.net && a * b < 0) {
        final zero = Offset.lerp(from, to, a / (a - b))!;
        drawSegment(from, zero, a, 0);
        drawSegment(zero, to, 0, b);
      } else {
        drawSegment(from, to, a, b);
      }
    }
    stroke.shader = null;
    for (var index = 0; index < values.length; index++) {
      canvas.drawCircle(
        position(index),
        index == values.length - 1 ? 4 : 3,
        stroke..color = _color(values[index].toDouble()),
      );
    }
  }

  @override
  bool shouldRepaint(_CapacitySeriesPainter oldDelegate) =>
      days != oldDelegate.days ||
      values != oldDelegate.values ||
      min != oldDelegate.min ||
      max != oldDelegate.max ||
      series != oldDelegate.series ||
      colors != oldDelegate.colors;
}

class _CapacityEndpointPulse extends CustomPainter {
  _CapacityEndpointPulse({
    required this.animation,
    required this.singleDay,
    required this.position,
    required this.color,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final bool singleDay;
  final double position;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final chart = _CapacitySeriesPainter.chartRect(size);
    final point = Offset(
      singleDay ? chart.center.dx : chart.right,
      chart.bottom - chart.height * position,
    );
    paintRadarRing(
      canvas,
      point,
      color,
      animation.value,
      scale: .95,
      opacity: .8,
    );
  }

  @override
  bool shouldRepaint(_CapacityEndpointPulse oldDelegate) =>
      animation != oldDelegate.animation ||
      singleDay != oldDelegate.singleDay ||
      position != oldDelegate.position ||
      color != oldDelegate.color;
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
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _changeColor(colors, change),
                            borderRadius: BorderRadius.circular(4),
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
        leading: const Icon(Icons.calendar_today_outlined),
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
          child: LinearProgressIndicator(
            value: fraction.clamp(0, 1),
            minHeight: 8,
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
    ],
  );
}
