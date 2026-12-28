import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:material_ui/material_ui.dart';

import 'capacity_points.dart';
import 'capacity_slider.dart'
    show RadarPulse, capacityColor, paintCurrentDot, paintRadarRing;
import 'capacity_statistics.dart';
import 'l10n/app_localizations.dart';

const _dataSweepDuration = Duration(seconds: 2);
const _trendSweepDuration = Duration(milliseconds: 1050);
final _chartSweepDuration = _dataSweepDuration + _trendSweepDuration;

class CapacityTrendPlot extends StatelessWidget {
  const CapacityTrendPlot({
    super.key,
    required this.samples,
    required this.series,
    required this.trend,
    required this.firstLabel,
    this.lastLabel,
    this.height = 118,
  });

  final List<TrendSample> samples;
  final CapacitySeries series;
  final FittedTrend? trend;
  final String firstLabel;
  final String? lastLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context);
    final signed = series == CapacitySeries.net;
    final values = [
      for (final sample in samples) sample.value.toDouble(),
      if (trend case final fit?) ...[fit.start, fit.end],
      if (signed) 0.0,
    ];
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final padding = math.max(5.0, (high - low) * .1);
    final lower = ((low - padding) / 10).floor() * 10;
    final upper = ((high + padding) / 10).ceil() * 10;
    final min = signed ? lower : math.max(0, lower);
    final max = series == CapacitySeries.start || series == CapacitySeries.end
        ? math.min(100, upper)
        : upper;
    String label(int value) => signed && value > 0 ? '+$value' : '$value';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Row(
          children: [
            SizedBox(
              height: height,
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Opacity(
                      opacity: 0,
                      child: ExcludeSemantics(
                        child: Text(
                          label(min).length > label(max).length
                              ? label(min)
                              : label(max),
                        ),
                      ),
                    ),
                  ),
                  Positioned(top: 7, child: Text(label(max))),
                  Positioned(bottom: 7, child: Text(label(min))),
                  if (signed &&
                      -min / (max - min) >= .25 &&
                      -min / (max - min) <= .75)
                    Positioned(
                      top: 7 + (height - 34) * max / (max - min),
                      child: const Text('0'),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: height,
                child: RadarPulse(
                  duration: _chartSweepDuration,
                  interval: const Duration(milliseconds: 3600),
                  startImmediately: true,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: CapacitySeriesPainter(
                        samples,
                        min,
                        max,
                        series,
                        theme.colorScheme,
                        trend,
                      ),
                    ),
                  ),
                  builder: (phase, child) => CustomPaint(
                    foregroundPainter: _CapacitySweep(
                      samples: samples,
                      min: min,
                      max: max,
                      progress: phase == null ? null : phase / .62,
                      series: series,
                      trend: trend,
                      trendColor: theme.colorScheme.onSurface,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(firstLabel),
            if (lastLabel case final label?) Text(label),
          ],
        ),
        if (trend != null)
          Text(
            strings.statisticsTrendLineLegend,
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}

Color _directionColor(int from, int to) {
  // Use the same scale across time ranges, with vivid colors at 30 points.
  final change = ((to - from) / 30).clamp(-1.0, 1.0);
  const neutral = Color(0xff83ac77);
  if (change >= 0) {
    return Color.lerp(neutral, capacityColor(100), change)!;
  }
  final decline = -change;
  const yellowThreshold = .45;
  final yellow = capacityColor(50);
  if (decline <= yellowThreshold) {
    return Color.lerp(neutral, yellow, decline / yellowThreshold)!;
  }
  return Color.lerp(
    yellow,
    capacityColor(20),
    (decline - yellowThreshold) / (1 - yellowThreshold),
  )!;
}

Color _readingColor(
  List<TrendSample> samples,
  int index,
  CapacitySeries series,
  int max,
) {
  if (samples.length == 1) {
    return CapacitySeriesPainter.seriesColor(
      series,
      max,
      samples.single.value.toDouble(),
    );
  }
  // The first dot has no incoming segment, so use its outgoing color.
  final end = math.max(1, index);
  return _directionColor(samples[end - 1].value, samples[end].value);
}

class CapacitySeriesPainter extends CustomPainter {
  CapacitySeriesPainter(
    this.samples,
    this.min,
    this.max,
    this.series,
    this.colors,
    this.trend,
  );

  final List<TrendSample> samples;
  final int min;
  final int max;
  final CapacitySeries series;
  final ColorScheme colors;
  final FittedTrend? trend;

  static Color seriesColor(CapacitySeries series, int max, double value) =>
      switch (series) {
        CapacitySeries.net => capacityColor(
          ((value / maxCapacityPoints + 1) * maxCapacityPoints / 2).round(),
        ),
        CapacitySeries.activity => capacityColor(
          (value / math.max(maxCapacityPoints, max) * maxCapacityPoints)
              .round(),
        ),
        _ => capacityColor(value.round()),
      };

  static Rect chartRect(Size size) =>
      Rect.fromLTWH(4, 17, math.max(0, size.width - 21), size.height - 34);

  @override
  void paint(Canvas canvas, Size size) {
    final chart = chartRect(size);
    final first = samples.first.day;
    final duration = samples.last.day - first;
    double y(double value) =>
        chart.bottom - chart.height * (value - min) / (max - min);
    Offset position(int index) {
      final sample = samples[index];
      final time = duration == 0 ? .5 : (sample.day - first) / duration;
      return Offset(
        chart.left + chart.width * time,
        y(sample.value.toDouble()),
      );
    }

    final grid = Paint()..color = colors.outlineVariant;
    for (final fraction in [0.0, .5, 1.0]) {
      final y = chart.top + chart.height * fraction;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), grid);
    }
    if (min < 0 && max > 0) {
      canvas.drawLine(
        Offset(chart.left, y(0)),
        Offset(chart.right, y(0)),
        grid,
      );
    }
    final stroke = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var index = 1; index < samples.length; index++) {
      canvas.drawLine(
        position(index - 1),
        position(index),
        stroke
          ..color = _directionColor(
            samples[index - 1].value,
            samples[index].value,
          ),
      );
    }
    for (var index = 0; index < samples.length - 1; index++) {
      canvas.drawCircle(
        position(index),
        3,
        stroke..color = _readingColor(samples, index, series, max),
      );
    }
    if (trend case final fit?) {
      _drawTrend(
        canvas,
        chart,
        y(fit.start),
        y(fit.end),
        Paint()
          ..color = colors.onSurface
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(CapacitySeriesPainter oldDelegate) =>
      samples != oldDelegate.samples ||
      trend != oldDelegate.trend ||
      min != oldDelegate.min ||
      max != oldDelegate.max ||
      series != oldDelegate.series ||
      colors != oldDelegate.colors;
}

void _drawTrend(
  Canvas canvas,
  Rect plot,
  double startY,
  double endY,
  Paint paint,
) {
  final start = Offset(plot.left, startY);
  final end = Offset(plot.right, endY);
  final length = (end - start).distance;
  canvas.save();
  canvas.clipRect(plot.inflate(paint.strokeWidth / 2));
  for (var distance = 0.0; distance < length; distance += 9) {
    canvas.drawLine(
      Offset.lerp(start, end, distance / length)!,
      Offset.lerp(start, end, math.min(distance + 5, length) / length)!,
      paint,
    );
  }
  canvas.restore();
}

class _CapacitySweep extends CustomPainter {
  const _CapacitySweep({
    required this.samples,
    required this.min,
    required this.max,
    required this.progress,
    required this.series,
    required this.trend,
    required this.trendColor,
  });

  final List<TrendSample> samples;
  final int min;
  final int max;
  final double? progress;
  final CapacitySeries series;
  final FittedTrend? trend;
  final Color trendColor;

  @override
  void paint(Canvas canvas, Size size) {
    final chart = CapacitySeriesPainter.chartRect(size);
    final first = samples.first.day;
    final span = samples.last.day - first;
    Offset position(TrendSample sample) => Offset(
      span == 0
          ? chart.center.dx
          : chart.left + chart.width * (sample.day - first) / span,
      chart.bottom - chart.height * (sample.value - min) / (max - min),
    );

    final sweepEnd =
        _dataSweepDuration.inMilliseconds / _chartSweepDuration.inMilliseconds;
    final sweep = progress == null ? null : progress! / sweepEnd;
    if (sweep case final active? when active > 1 && trend != null) {
      final glowProgress = (active - 1) / (1 / sweepEnd - 1);
      const halfWidth = .33;
      final center = glowProgress * (1 + 2 * halfWidth) - halfWidth;
      double y(double value) =>
          chart.bottom - chart.height * (value - min) / (max - min);
      final start = Offset(chart.left, y(trend!.start));
      final end = Offset(chart.right, y(trend!.end));
      if (start != end) {
        final clear = trendColor.withValues(alpha: 0);
        _drawTrend(
          canvas,
          chart,
          start.dy,
          end.dy,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset.lerp(start, end, center - halfWidth)!,
              Offset.lerp(start, end, center + halfWidth)!,
              [clear, trendColor.withValues(alpha: .83), clear],
              const [0.0, .5, 1.0],
            )
            ..strokeWidth = 7.25
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    const arrival = .74;
    const glowDuration = .22;
    final lastIndex = samples.length - 1;
    if (sweep case final active? when active <= 1 && lastIndex > 0) {
      final firstActive = math.max(
        0,
        ((active - glowDuration) / arrival * lastIndex).ceil(),
      );
      final lastActive = math.min(
        lastIndex - 1,
        (active / arrival * lastIndex).floor(),
      );
      final spacing = chart.width / samples.length;
      final density = (spacing / 14).clamp(.15, 1.0);
      for (var index = firstActive; index <= lastActive; index++) {
        final age = (active - arrival * index / lastIndex) / glowDuration;
        final strength = math.sin(math.pi * age.clamp(0, 1)) * density;
        final from = position(samples[index]);
        final to = position(samples[index + 1]);
        final color = _readingColor(samples, index, series, max);
        canvas.drawLine(
          from,
          to,
          Paint()
            ..color = _directionColor(
              samples[index].value,
              samples[index + 1].value,
            ).withValues(alpha: .42 * strength)
            ..strokeWidth = 3 + 3.5 * strength
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          from,
          3 + 4.5 * strength,
          Paint()
            ..color = color.withValues(alpha: .58 * strength)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
        );
        canvas.drawCircle(
          from,
          3 + 3.5 * strength,
          Paint()..color = color.withValues(alpha: .87 * strength),
        );
      }
    }

    final current = position(samples.last);
    final color = _readingColor(samples, samples.length - 1, series, max);
    final radarStart = lastIndex == 0 ? 0.0 : arrival;
    final active = sweep;
    if (active != null && active >= radarStart && active <= 1) {
      final phase = .62 * (active - radarStart) / (1 - radarStart);
      paintRadarRing(canvas, current, color, phase);
    }
    paintCurrentDot(canvas, current);
  }

  @override
  bool shouldRepaint(_CapacitySweep oldDelegate) =>
      samples != oldDelegate.samples ||
      min != oldDelegate.min ||
      max != oldDelegate.max ||
      progress != oldDelegate.progress ||
      trend != oldDelegate.trend ||
      trendColor != oldDelegate.trendColor ||
      series != oldDelegate.series;
}
