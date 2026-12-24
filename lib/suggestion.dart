import 'dart:math' as math;

import 'local_database.dart';

Activity? chooseSuggestion({
  required List<Activity> activities,
  required List<Reflection> reflections,
  required int? capacity,
}) {
  final history = <int, List<Reflection>>{};
  for (final reflection in reflections) {
    (history[reflection.activityId] ??= []).add(reflection);
  }

  // The slider records a precise self-rating while activity effort has three bands.
  final effortBudget = ((capacity ?? 25) * 3 + 99) ~/ 100;
  Activity? best;
  var bestScore = double.negativeInfinity;
  for (final activity in activities) {
    final expectedEffort = activity.expectedEffort;
    if (activity.paused || expectedEffort == null) continue;
    final recent = (history[activity.id] ?? const <Reflection>[]).take(5);
    // Keep an effort buffer until the user explicitly changes their capacity.
    final estimatedEffort = recent
        .map((entry) => entry.effort ?? expectedEffort)
        .fold(expectedEffort, math.max);
    if (estimatedEffort > effortBudget) continue;

    // Unknown ratings contribute no observations. Start with a neutral estimate.
    final benefit = _estimate(recent.map((entry) => entry.benefit), 0);
    final difficulty = _estimate(
      recent.map((entry) => entry.startingDifficulty),
      1,
    );
    if (benefit < 0) continue;
    final score = benefit - .4 * (estimatedEffort - 1) - .2 * (difficulty - 1);
    if (score > bestScore) {
      best = activity;
      bestScore = score;
    }
  }
  return best;
}

double _estimate(Iterable<int?> observations, int prior) {
  final known = observations.whereType<int>().toList();
  return (prior + known.fold(0, (total, value) => total + value)) /
      (known.length + 1);
}
