import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'action_preparation.dart';
import 'capacity_statistics.dart';
import 'capacity_trend_plot.dart';
import 'l10n/app_localizations.dart';
import 'local_database.dart';
import 'mascot.dart';

typedef _TrendHighlight = ({
  CapacitySeries series,
  StatisticsRange range,
  double gain,
  List<TrendSample> samples,
  FittedTrend trend,
});

class _ActionHighlight {
  _ActionHighlight(this.titles);

  final List<String> titles;
  final _changes = <int>[];
  int get observations => _changes.length;
  int _gain = 0;

  void add(int change) {
    _changes.add(change);
    _gain += change;
  }

  double get average => _gain / observations;
  List<TrendSample> get samples => [
    for (final (index, change) in _changes.indexed)
      (day: index + 1, value: change),
  ];
}

class StatisticsHighlights {
  const StatisticsHighlights._(this._trends, this._actions, this._chains);

  final List<_TrendHighlight> _trends;
  final List<_ActionHighlight> _actions;
  final List<_ActionHighlight> _chains;
}

Future<StatisticsHighlights> readStatisticsHighlights(
  LocalDatabase database,
  String today,
) async {
  final history = await database.readDailyCapacityHistory();
  final actions = await database.readActionStatistics();
  final preparations = await database.readPreparations();
  return _summarize(history, today, actions.runs, actions.visits, preparations);
}

StatisticsHighlights _summarize(
  List<DailyCapacitySample> newestFirst,
  String today,
  List<ActionRun> runs,
  List<ActionStepVisit> visits,
  Map<String, String> savedPreparations,
) {
  final history = recordedCapacityThrough(newestFirst, today);
  final end = DateTime.parse('${today}T00:00:00Z');
  final bestTrends = <CapacitySeries, _TrendHighlight>{};
  for (final range in StatisticsRange.values) {
    final cutoff = range.firstDay(end);
    if (!hasEnoughCapacityHistory(history, cutoff)) continue;
    final days = capacityInRange(history, cutoff);
    if (days.length < 3) continue;
    for (final series in [
      CapacitySeries.start,
      CapacitySeries.end,
      CapacitySeries.net,
    ]) {
      final samples = [
        for (final day in days)
          (day: calendarDay(day.day), value: series.value(day)),
      ];
      final trend = fitTrend(samples);
      if (trend == null) continue;
      final gain = trend.end - trend.start;
      final previous = bestTrends[series];
      if (gain < 5 ||
          (previous != null &&
              (gain < previous.gain ||
                  (gain == previous.gain &&
                      days.length <= previous.samples.length)))) {
        continue;
      }
      bestTrends[series] = (
        series: series,
        range: range,
        gain: gain,
        samples: samples,
        trend: trend,
      );
    }
  }

  final byRun = <int, List<ActionStepVisit>>{};
  for (final visit in visits) {
    (byRun[visit.runId] ??= []).add(visit);
  }
  final finished = runs.where((run) => run.completed).toList();
  final changes = <int, int>{};
  final singles = <String, _ActionHighlight>{};
  for (final run in finished) {
    final change = recordedActionChange(run, byRun[run.id] ?? const []);
    if (change == null) continue;
    changes[run.id] = change;
    (singles[run.actionKey] ??= _ActionHighlight([
      run.description,
    ])).add(change);
  }

  // Match consecutive completed actions to their actual order and timing.
  final completedByTime =
      finished.where((run) => run.completedAtMillis != null).toList()
        ..sort((a, b) => a.completedAtMillis!.compareTo(b.completedAtMillis!));
  final startedByTime =
      completedByTime.where((run) => run.startedAtMillis != null).toList()
        ..sort((a, b) => a.startedAtMillis!.compareTo(b.startedAtMillis!));
  final preceding = <int, ActionRun>{};
  var cursor = 0;
  for (final run in startedByTime) {
    final began = run.startedAtMillis!;
    while (cursor < completedByTime.length &&
        completedByTime[cursor].completedAtMillis! <= began) {
      cursor++;
    }
    var index = cursor - 1;
    while (index >= 0 && completedByTime[index].id == run.id) {
      index--;
    }
    if (index < 0) continue;
    final prior = completedByTime[index];
    if (began - prior.completedAtMillis! <= preparationWindow.inMilliseconds) {
      preceding[run.id] = prior;
    }
  }

  final chains = <String, _ActionHighlight>{};
  void recordChain(List<ActionRun> runs) {
    if (runs.any((run) => !changes.containsKey(run.id))) return;
    final key = runs.map((run) => run.actionKey).join('|');
    final names = runs.map((run) => run.description).toList();
    final net = runs.fold(0, (total, run) => total + changes[run.id]!);
    (chains[key] ??= _ActionHighlight(names)).add(net);
  }

  for (final run in startedByTime) {
    final prior = preceding[run.id];
    if (prior == null || prior.actionKey == run.actionKey) continue;
    recordChain([prior, run]);

    if (savedPreparations[run.actionKey] != prior.actionKey) continue;
    final path = [run, prior];
    final seen = {run.actionKey, prior.actionKey};
    var previous = preceding[prior.id];
    while (previous != null &&
        savedPreparations[path.last.actionKey] == previous.actionKey &&
        seen.add(previous.actionKey)) {
      path.add(previous);
      previous = preceding[previous.id];
    }
    if (path.length > 2) recordChain(path.reversed.toList());
  }

  List<_ActionHighlight> strongest(Iterable<_ActionHighlight> results) {
    final ranked =
        results
            .where((item) => item.observations >= 2 && item.average > 0)
            .toList()
          ..sort((a, b) {
            final score = b.average.compareTo(a.average);
            return score != 0
                ? score
                : b.observations.compareTo(a.observations);
          });
    return ranked.take(3).toList();
  }

  final trends = bestTrends.values.toList()
    ..sort((a, b) => b.gain.compareTo(a.gain));
  return StatisticsHighlights._(
    trends,
    strongest(singles.values),
    strongest(chains.values),
  );
}

class StatisticsHighlightsPage extends StatelessWidget {
  const StatisticsHighlightsPage({super.key, required this.highlights});

  final Future<StatisticsHighlights> highlights;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.statisticsHighlightsTitle)),
      body: FutureBuilder(
        future: highlights,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(strings.statisticsLoadError));
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          String gain(double value) => switch (value) {
            >= 25 => strings.statisticsGainLarge,
            >= 10 => strings.statisticsGainModerate,
            _ => strings.statisticsGainSmall,
          };
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _section(
                    context,
                    strings.statisticsHighlightsTrends,
                    Icons.trending_up,
                    [
                      for (final trend in data._trends)
                        (
                          note:
                              "${strings.statisticsHighlightTrend(trend.range.trendPeriod(strings), trend.series.labels(strings).$1, switch (trend.gain) {
                                >= 25 => strings.statisticsRiseLarge,
                                >= 10 => strings.statisticsRiseModerate,
                                _ => strings.statisticsRiseSmall,
                              })} ${trend.series.describeLevel(strings, trend.samples)}",
                          plot: _calendarPlot(strings, trend),
                        ),
                    ],
                    strings.statisticsHighlightsNoTrends,
                  ),
                  _section(
                    context,
                    strings.statisticsHelpfulActions,
                    Icons.favorite_outline,
                    [
                      for (final action in data._actions)
                        (
                          note: strings.statisticsHighlightAction(
                            action.titles.single,
                            gain(action.average),
                            action.observations,
                          ),
                          plot: _attemptPlot(strings, action),
                        ),
                    ],
                    strings.statisticsNoHelpfulActions,
                  ),
                  _section(
                    context,
                    strings.statisticsHighlightsChains,
                    Icons.account_tree_outlined,
                    [
                      for (final chain in data._chains)
                        (
                          note: strings.statisticsHighlightChain(
                            chain.titles.join(' → '),
                            gain(chain.average),
                            chain.observations,
                          ),
                          plot: _attemptPlot(strings, chain),
                        ),
                    ],
                    strings.statisticsHighlightsNoChains,
                    separateItems: true,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _calendarPlot(AppLocalizations strings, _TrendHighlight highlight) {
    final date = DateFormat.yMMMd(strings.localeName);
    String label(TrendSample sample) => date.format(
      DateTime.fromMillisecondsSinceEpoch(
        sample.day * Duration.millisecondsPerDay,
        isUtc: true,
      ),
    );
    return CapacityTrendPlot(
      samples: highlight.samples,
      series: highlight.series,
      trend: highlight.trend,
      firstLabel: label(highlight.samples.first),
      lastLabel: label(highlight.samples.last),
      height: 104,
    );
  }

  Widget _attemptPlot(AppLocalizations strings, _ActionHighlight highlight) {
    final samples = highlight.samples;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(strings.statisticsHighlightsAttemptOrder),
        CapacityTrendPlot(
          samples: samples,
          series: CapacitySeries.net,
          trend: fitTrend(samples),
          firstLabel: strings.statisticsHighlightsFirstAttempt,
          lastLabel: strings.statisticsHighlightsLastAttempt,
          height: 104,
        ),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    IconData icon,
    List<({String note, Widget plot})> items,
    String empty, {
    bool separateItems = false,
  }) {
    final theme = Theme.of(context);
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 8,
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            if (items.isEmpty)
              MascotConversation(messages: [MascotMessage(empty)])
            else
              for (final (index, item) in items.indexed)
                if (separateItems)
                  Card.outlined(
                    margin: EdgeInsets.zero,
                    color: theme.colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          MascotConversation(
                            messages: [MascotMessage(item.note)],
                          ),
                          item.plot,
                        ],
                      ),
                    ),
                  )
                else ...[
                  if (index > 0) const Divider(height: 1),
                  MascotConversation(messages: [MascotMessage(item.note)]),
                  item.plot,
                ],
          ],
        ),
      ),
    );
  }
}
