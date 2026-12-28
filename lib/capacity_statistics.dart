import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'local_database.dart';

typedef TrendSample = ({int day, int value});
typedef FittedTrend = ({double start, double end});

int calendarDay(String day) =>
    DateTime.parse('${day}T00:00:00Z').millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

FittedTrend? fitTrend(List<TrendSample> samples) {
  if (samples.length < 2) return null;
  final first = samples.first.day;
  final span = samples.last.day - first;
  if (span == 0) return null;
  var sumX = 0.0;
  var sumY = 0.0;
  var sumXX = 0.0;
  var sumXY = 0.0;
  for (final sample in samples) {
    final x = (sample.day - first).toDouble();
    sumX += x;
    sumY += sample.value;
    sumXX += x * x;
    sumXY += x * sample.value;
  }
  final count = samples.length;
  final slope = (sumXY - sumX * sumY / count) / (sumXX - sumX * sumX / count);
  final start = (sumY - slope * sumX) / count;
  return (start: start, end: start + slope * span);
}

enum CapacitySeries {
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

  String describeLevel(AppLocalizations strings, List<TrendSample> samples) {
    final average =
        samples.fold(0, (total, sample) => total + sample.value) /
        samples.length;
    return switch (this) {
      net => switch (average) {
        <= -5 => strings.statisticsLevelNetLower,
        >= 5 => strings.statisticsLevelNetHigher,
        _ => strings.statisticsLevelNetSteady,
      },
      activity => switch (average) {
        < 35 => strings.statisticsLevelActivityLow,
        < 70 => strings.statisticsLevelActivityModerate,
        _ => strings.statisticsLevelActivityHigh,
      },
      start || end => switch (average) {
        < 35 => strings.statisticsLevelCapacityLow,
        < 70 => strings.statisticsLevelCapacityModerate,
        _ => strings.statisticsLevelCapacityHigh,
      },
    };
  }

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

enum StatisticsRange {
  week,
  month,
  halfYear,
  year,
  all;

  String label(AppLocalizations strings) => switch (this) {
    week => strings.statisticsRangeWeek,
    month => strings.statisticsRangeMonth,
    halfYear => strings.statisticsRangeHalfYear,
    year => strings.statisticsRangeYear,
    all => strings.statisticsRangeAll,
  };

  String trendPeriod(AppLocalizations strings) => switch (this) {
    week => strings.statisticsTrendPeriodWeek,
    month => strings.statisticsTrendPeriodMonth,
    halfYear => strings.statisticsTrendPeriodHalfYear,
    year => strings.statisticsTrendPeriodYear,
    all => strings.statisticsTrendPeriodAll,
  };

  String? firstDay(DateTime today) {
    if (this == all) return null;
    if (this == week) {
      return today
          .subtract(const Duration(days: 6))
          .toIso8601String()
          .split('T')
          .first;
    }
    final months = switch (this) {
      month => 1,
      halfYear => 6,
      _ => 12,
    };
    final targetMonth = DateTime.utc(today.year, today.month - months);
    final lastDay = DateTime.utc(
      targetMonth.year,
      targetMonth.month + 1,
      0,
    ).day;
    // The rolling window excludes the matching day in the earlier month.
    return DateTime.utc(
      targetMonth.year,
      targetMonth.month,
      math.min(today.day, lastDay) + 1,
    ).toIso8601String().split('T').first;
  }
}

List<DailyCapacitySample> recordedCapacityThrough(
  List<DailyCapacitySample> newestFirst,
  String today,
) => newestFirst.reversed
    .where((sample) => sample.day.compareTo(today) <= 0)
    .toList();

List<DailyCapacitySample> capacityInRange(
  List<DailyCapacitySample> history,
  String? cutoff,
) => cutoff == null
    ? history
    : history.where((sample) => sample.day.compareTo(cutoff) >= 0).toList();

bool hasEnoughCapacityHistory(
  List<DailyCapacitySample> history,
  String? cutoff,
) =>
    history.length >= 2 &&
    (cutoff == null || history.first.day.compareTo(cutoff) <= 0) &&
    history
            .where(
              (sample) => cutoff == null || sample.day.compareTo(cutoff) >= 0,
            )
            .take(2)
            .length ==
        2;
