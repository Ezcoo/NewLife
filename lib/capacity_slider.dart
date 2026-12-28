import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'capacity_points.dart';
import 'l10n/app_localizations.dart';

int _capacityBand(int capacity) => capacity.clamp(0, 99) * 8 ~/ 100;

String _capacityDescription(AppLocalizations strings, int capacity) =>
    switch (_capacityBand(capacity)) {
      0 => strings.capacityLevelDepleted,
      1 => strings.capacityLevelVeryLow,
      2 => strings.capacityLevelLow,
      3 => strings.capacityLevelLimited,
      4 => strings.capacityLevelModerate,
      5 => strings.capacityLevelGood,
      6 => strings.capacityLevelHigh,
      _ => strings.capacityLevelVeryHigh,
    };

const _capacityColors = [
  Color(0xff641014),
  Color(0xff811414),
  Color(0xffd62929),
  Color(0xffed802f),
  Color(0xffecc83b),
  Color(0xffa4bb49),
  Color(0xff68a758),
  Color(0xff3d9b61),
];
const _capacityStops = [0.0, .07, .20, .34, .50, .63, .80, 1.0];

const _capacityGradient = LinearGradient(
  begin: AlignmentDirectional.centerStart,
  end: AlignmentDirectional.centerEnd,
  colors: _capacityColors,
  stops: _capacityStops,
);

Color capacityColor(int value) {
  final position = value / maxCapacityPoints;
  for (var index = 1; index < _capacityStops.length; index++) {
    final end = _capacityStops[index];
    if (position <= end) {
      final start = _capacityStops[index - 1];
      return Color.lerp(
        _capacityColors[index - 1],
        _capacityColors[index],
        (position - start) / (end - start),
      )!;
    }
  }
  return _capacityColors.last;
}

class CapacitySlider extends StatefulWidget {
  const CapacitySlider({
    super.key,
    required this.capacity,
    this.currentCapacity,
    this.onAdjust,
    this.onChanged,
    this.showPoints = false,
  });

  final int? capacity;
  final int? currentCapacity;
  final VoidCallback? onAdjust;
  final bool showPoints;
  final ValueChanged<int?>? onChanged;

  @override
  State<CapacitySlider> createState() => _CapacitySliderState();
}

class _CapacitySliderState extends State<CapacitySlider> {
  int? _draft;

  @override
  void didUpdateWidget(CapacitySlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.capacity != oldWidget.capacity) {
      _draft = null;
    }
  }

  Future<void> _confirmSave(int capacity) async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        actionsAlignment: MainAxisAlignment.center,
        icon: const Icon(Icons.save_outlined),
        title: Text(
          strings.confirmDailyCapacityTitle,
          textAlign: TextAlign.center,
        ),
        content: Text(
          strings.confirmDailyCapacityMessage,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.saveCapacity),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true && widget.capacity == null) {
      widget.onChanged?.call(capacity);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final heartCapacity = _draft ?? widget.currentCapacity ?? widget.capacity;
    final saved = widget.capacity;
    final draft = _draft;
    final canEdit = saved == null && widget.onChanged != null;
    return Column(
      children: [
        Text(
          saved == null ? strings.dailyPrompt : strings.currentCapacityPrompt,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 20),
        CapacityHeart(capacity: heartCapacity),
        const SizedBox(height: 24),
        Card.outlined(
          margin: EdgeInsets.zero,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (heartCapacity != null)
                  Text(
                    _capacityDescription(strings, heartCapacity),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                CapacityPointSlider(
                  value: heartCapacity ?? 25,
                  maximum: 100,
                  label: strings.dailyCapacity,
                  showHeart: false,
                  baseline: saved,
                  currentMarker: saved == null ? null : heartCapacity,
                  showPoints: widget.showPoints,
                  onChanged: canEdit
                      ? (value) => setState(() => _draft = value)
                      : null,
                ),
                if (saved == null) ...[
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: canEdit && draft != null
                        ? () => _confirmSave(draft)
                        : null,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(strings.saveCapacity),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: widget.onAdjust,
                    icon: const Icon(Icons.monitor_heart_outlined),
                    label: Text(strings.adjustCurrentCapacity),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CapacityHeart extends StatefulWidget {
  const CapacityHeart({super.key, required this.capacity, this.size = 112});

  final int? capacity;
  final double size;

  @override
  State<CapacityHeart> createState() => _CapacityHeartState();
}

class _CapacityHeartState extends State<CapacityHeart>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: _beatScale(1.0, 1.06), weight: 10),
    TweenSequenceItem(tween: _beatScale(1.06, 1.0), weight: 10),
    TweenSequenceItem(tween: _beatScale(1.0, 1.03), weight: 15),
    TweenSequenceItem(tween: _beatScale(1.03, 1.0), weight: 12),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 53),
  ]).animate(_pulse);

  static Animatable<double> _beatScale(double from, double to) => Tween<double>(
    begin: from,
    end: to,
  ).chain(CurveTween(curve: Curves.easeInOut));
  bool _reduceMotion = false;

  bool get _animate => widget.capacity != null && !_reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncPulse();
  }

  @override
  void didUpdateWidget(CapacityHeart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.capacity == null) != (widget.capacity == null)) {
      _syncPulse();
    }
  }

  void _syncPulse() {
    if (_animate) {
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse.reset();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = colors.brightness == Brightness.dark;
    final outline = isDark ? const Color(0xffdedede) : colors.onSurfaceVariant;
    final value = widget.capacity;
    final heartColor = value == null ? outline : capacityColor(value);
    final icon = Icon(
      value == null ? Icons.favorite_border : Icons.favorite,
      size: widget.size,
      color: heartColor,
    );
    final heart = value == null
        ? icon
        : Stack(
            children: [
              icon,
              Positioned.fill(child: _face(value, heartColor)),
            ],
          );
    final centeredHeart = Transform.translate(
      offset: Offset(0, widget.size * .04),
      child: _animate ? ScaleTransition(scale: _scale, child: heart) : heart,
    );
    final band = value == null ? null : _capacityBand(value);
    final CustomPainter? effect = switch (band) {
      0 || 1 => _SweatDropPainter(_pulse),
      6 || 7 => _JoySparklePainter(
        _pulse,
        isDark ? const Color(0xffffd66b) : const Color(0xff9a6200),
      ),
      _ => null,
    };
    return Container(
      width: widget.size + 28,
      height: widget.size + 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xff666666) : colors.surfaceContainerLow,
      ),
      child: _animate && effect != null
          ? CustomPaint(
              foregroundPainter: effect,
              child: SizedBox.expand(child: Center(child: centeredHeart)),
            )
          : centeredHeart,
    );
  }

  Widget _face(int value, Color heartColor) {
    final expression = value / 100;
    final ink = heartColor.computeLuminance() > .179
        ? Colors.black
        : Colors.white;
    Widget paintFace(double expression) => CustomPaint(
      painter: _HeartFacePainter(
        expression: expression,
        color: ink,
        band: _capacityBand(value),
      ),
    );
    if (_reduceMotion) return paintFace(expression);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: .5, end: expression),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, expression, _) => paintFace(expression),
    );
  }
}

class _SweatDropPainter extends CustomPainter {
  _SweatDropPainter(this.pulse) : super(repaint: pulse);

  final Animation<double> pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    final progress = ((pulse.value - .14) / .64).clamp(0.0, 1.0);
    final opacity = math.sin(math.pi * progress);
    canvas.save();
    canvas.scale(unit, unit);
    canvas.translate(.81 + .03 * progress, .24 + .30 * progress);
    final drop = Path()
      ..moveTo(0, -.048)
      ..quadraticBezierTo(.045, -.003, .027, .027)
      ..quadraticBezierTo(0, .051, -.027, .027)
      ..quadraticBezierTo(-.045, -.003, 0, -.048);
    canvas.drawPath(
      drop,
      Paint()..color = const Color(0xff57b9e8).withValues(alpha: opacity),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SweatDropPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}

class _JoySparklePainter extends CustomPainter {
  _JoySparklePainter(this.pulse, this.color) : super(repaint: pulse);

  final Animation<double> pulse;
  final Color color;
  static const _sparkles = [
    Offset(.24, .20),
    Offset(.81, .25),
    Offset(.19, .62),
    Offset(.78, .68),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (final (index, position) in _sparkles.indexed) {
      final progress = ((pulse.value - index * .09) / .48).clamp(0.0, 1.0);
      if (progress == 0 || progress == 1) continue;
      final intensity = math.sin(math.pi * progress);
      final origin = Offset(
        position.dx * size.width,
        position.dy * size.height,
      );
      final point = origin + (origin - center) * (.17 * progress);
      final radius = size.shortestSide * .05 * intensity;
      final sparkle = Path()
        ..moveTo(point.dx, point.dy - radius)
        ..quadraticBezierTo(point.dx, point.dy, point.dx + radius, point.dy)
        ..quadraticBezierTo(point.dx, point.dy, point.dx, point.dy + radius)
        ..quadraticBezierTo(point.dx, point.dy, point.dx - radius, point.dy)
        ..quadraticBezierTo(point.dx, point.dy, point.dx, point.dy - radius)
        ..close();
      canvas.drawPath(
        sparkle,
        Paint()..color = color.withValues(alpha: intensity),
      );
    }
  }

  @override
  bool shouldRepaint(_JoySparklePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.pulse != pulse;
}

class _HeartFacePainter extends CustomPainter {
  const _HeartFacePainter({
    required this.expression,
    required this.color,
    required this.band,
  });

  final int band;
  final double expression;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = .039
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.scale(size.width, size.height);

    final squint = (expression * 2 - 1).clamp(0, 1);
    for (final side in const [-1, 1]) {
      final eyeX = .5 + side * (band == 0 || band == 7 ? .145 : .117);
      if (band == 7) {
        const eyeY = .405;
        const outerRadius = .121;
        const innerRadius = .055;
        final star = Path()..moveTo(eyeX, eyeY - outerRadius);
        for (var vertex = 1; vertex < 10; vertex++) {
          final angle = vertex * math.pi / 5 - math.pi / 2;
          final radius = vertex.isEven ? outerRadius : innerRadius;
          star.lineTo(
            eyeX + radius * math.cos(angle),
            eyeY + radius * math.sin(angle),
          );
        }
        star.close();
        canvas.drawPath(star, Paint()..color = const Color(0xffffd66b));
        canvas.drawPath(
          star,
          Paint()
            ..color = const Color(0xff3d2c13)
            ..style = PaintingStyle.stroke
            ..strokeWidth = .013
            ..strokeJoin = StrokeJoin.round,
        );
        continue;
      }
      if (band == 0) {
        canvas.drawLine(
          Offset(eyeX - .052, .301),
          Offset(eyeX + .052, .405),
          ink,
        );
        canvas.drawLine(
          Offset(eyeX + .052, .301),
          Offset(eyeX - .052, .405),
          ink,
        );
        continue;
      }
      final eyeWidth = .016 + .027 * squint;
      final eye = Path()
        ..moveTo(eyeX - eyeWidth, .42)
        ..quadraticBezierTo(eyeX, .42 - .077 * squint, eyeX + eyeWidth, .42);
      canvas.drawPath(eye, ink);

      canvas.drawLine(
        Offset(eyeX - side * .048, .305 + .027 * expression),
        Offset(eyeX + side * .048, .36 - .034 * expression),
        ink,
      );
    }

    if (band == 7) {
      final grin = Path()
        ..moveTo(.33, .53)
        ..quadraticBezierTo(.50, .60, .67, .53)
        ..quadraticBezierTo(.50, .87, .33, .53)
        ..close();
      canvas.drawPath(grin, Paint()..color = const Color(0xff251b1b));

      final teeth = Path()
        ..moveTo(.365, .56)
        ..quadraticBezierTo(.50, .608, .635, .56)
        ..quadraticBezierTo(.50, .699, .365, .56)
        ..close();
      canvas.drawPath(teeth, Paint()..color = Colors.white);
    } else {
      final mouthExpression = band == 0 ? .13 : expression;
      final mouth = Path()
        ..moveTo(.37, .56)
        ..quadraticBezierTo(.5, .31 + .50 * mouthExpression, .63, .56);
      canvas.drawPath(mouth, ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeartFacePainter oldDelegate) =>
      expression != oldDelegate.expression ||
      color != oldDelegate.color ||
      band != oldDelegate.band;
}

class CapacityPointSlider extends StatelessWidget {
  const CapacityPointSlider({
    super.key,
    required this.value,
    required this.maximum,
    required this.label,
    required this.onChanged,
    this.baseline,
    this.currentMarker,
    this.showHeart = true,
    this.showPoints = false,
    this.absoluteScale = false,
  });

  final int? value;
  final int maximum;
  final String label;
  final ValueChanged<int>? onChanged;
  final int? baseline;
  final int? currentMarker;
  final bool showHeart;
  final bool showPoints;
  final bool absoluteScale;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final change = maximum == 0 ? null : onChanged;
    final start = baseline;
    final current = currentMarker;
    final selected = value ?? start ?? 0;
    final delta = selected - (start ?? 0);
    final material = MaterialLocalizations.of(context);
    final signed = delta == 0
        ? '0'
        : '${delta < 0 ? '−' : '+'}${material.formatDecimal(delta.abs())}';
    final heartCapacity = absoluteScale
        ? selected
        : start == null
        ? value
        : delta < 0
        ? (50 * selected / start).round()
        : delta > 0
        ? 50 + (50 * delta / (maximum - start)).round()
        : 50;
    Widget sliderTrack(double? phase) => SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 6,
        trackShape: _CapacityTrack(
          baseline: start,
          currentMarker: current,
          radarPhase: phase,
          maximum: maximum,
          relativeColors: showHeart,
          markerColor: colors.onSurface,
          absoluteScale: absoluteScale,
          direction: Directionality.of(context),
        ),
        thumbShape: current == null
            ? const RoundSliderThumbShape(enabledThumbRadius: 9)
            : SliderComponentShape.noThumb,
        thumbColor: colors.onSurface,
        disabledThumbColor: colors.onSurfaceVariant,
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
        disabledActiveTickMarkColor: Colors.transparent,
        disabledInactiveTickMarkColor: Colors.transparent,
        showValueIndicator: ShowValueIndicator.never,
      ),
      child: Semantics(
        label: label,
        child: Slider(
          value: selected.toDouble(),
          max: maximum.toDouble(),
          divisions: maximum == 0 ? null : maximum,
          semanticFormatterCallback: (value) => start == null
              ? strings.capacitySpokenValue(value.round())
              : strings.capacityChangeSpoken(value.round(), start),
          onChanged: change == null ? null : (value) => change(value.round()),
          onChangeEnd: change == null ? null : (value) => change(value.round()),
        ),
      ),
    );
    Widget content(double? phase) {
      final legend = <Widget>[
        if (start != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                painter: _RadarLegendDot(
                  color: colors.onSurface,
                  phase: phase,
                  drawDot: false,
                ),
                child: Container(width: 2, height: 13, color: colors.onSurface),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  showPoints
                      ? strings.capacityStartValue(start)
                      : strings.capacityStartMarker,
                ),
              ),
            ],
          ),
        if (current != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: const Size.square(20),
                painter: _RadarLegendDot(color: colors.onSurface, phase: phase),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  showPoints
                      ? strings.remainingPoints(current)
                      : strings.currentCapacityMarker,
                ),
              ),
            ],
          ),
        if (showPoints && current == null)
          Text(
            absoluteScale
                ? strings.capacitySelectedValue(selected)
                : start == null
                ? material.formatDecimal(selected)
                : signed,
            style: Theme.of(context).textTheme.titleMedium,
          ),
      ];
      return Column(
        children: [
          if (showHeart) ...[
            const SizedBox(height: 8),
            CapacityHeart(capacity: heartCapacity, size: 70),
            const SizedBox(height: 16),
          ],
          if (showHeart && heartCapacity != null)
            Text(
              _capacityDescription(strings, heartCapacity),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          sliderTrack(phase),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (description, alignment, endpoint) in [
                  (strings.capacityRangeLow, CrossAxisAlignment.start, 0),
                  (
                    strings.capacityRangeHigh,
                    CrossAxisAlignment.end,
                    maxCapacityPoints,
                  ),
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: alignment,
                      children: [
                        Text(
                          description,
                          textAlign: alignment == CrossAxisAlignment.start
                              ? TextAlign.start
                              : TextAlign.end,
                        ),
                        if (absoluteScale && showPoints)
                          Text(material.formatDecimal(endpoint)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (current != null)
            Column(spacing: 4, children: legend)
          else if (legend.isNotEmpty)
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: legend,
            ),
        ],
      );
    }

    return RadarPulse(builder: (phase, _) => content(phase));
  }
}

const radarPulseDuration = Duration(milliseconds: 2600);

void paintRadarRing(
  Canvas canvas,
  Offset center,
  Color color,
  double? phase, {
  double scale = 1,
  double opacity = .78,
}) {
  if (phase == null || phase >= .62) return;
  final progress = phase / .62;
  canvas.drawCircle(
    center,
    (6 + 10 * Curves.easeOut.transform(progress)) * scale,
    Paint()
      ..color = color.withValues(alpha: opacity * (1 - progress))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * scale,
  );
}

void paintCurrentDot(
  Canvas canvas,
  Offset center, {
  double radius = 4.5,
  Color color = Colors.white,
}) {
  canvas.drawCircle(center, radius, Paint()..color = color);
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1,
  );
}

class _RadarLegendDot extends CustomPainter {
  const _RadarLegendDot({
    required this.color,
    required this.phase,
    this.drawDot = true,
  });

  final Color color;
  final double? phase;
  final bool drawDot;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    paintRadarRing(canvas, center, color, phase, scale: .58);
    if (drawDot) paintCurrentDot(canvas, center);
  }

  @override
  bool shouldRepaint(_RadarLegendDot oldDelegate) =>
      color != oldDelegate.color ||
      phase != oldDelegate.phase ||
      drawDot != oldDelegate.drawDot;
}

class RadarPulse extends StatefulWidget {
  const RadarPulse({
    super.key,
    required this.builder,
    this.child,
    this.duration = const Duration(milliseconds: 1612),
    this.interval = radarPulseDuration,
    this.startImmediately = false,
  });

  final Widget Function(double?, Widget?) builder;
  final Widget? child;
  final Duration duration;
  final Duration interval;
  final bool startImmediately;

  @override
  State<RadarPulse> createState() => _RadarPulseState();
}

class _RadarPulseState extends State<RadarPulse>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled) {
      if (_timer == null) {
        if (widget.startImmediately) _pulse.forward(from: 0);
        _timer = Timer.periodic(
          widget.interval,
          (_) => _pulse.forward(from: 0),
        );
      }
    } else {
      _timer?.cancel();
      _timer = null;
      _pulse.value = 1;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    child: widget.child,
    builder: (context, child) =>
        widget.builder(_pulse.value == 1 ? null : _pulse.value * .62, child),
  );
}

class CapacityBudgetIndicator extends StatelessWidget {
  const CapacityBudgetIndicator({
    super.key,
    required this.remaining,
    this.produced = 0,
  });

  final int remaining;
  final int produced;

  @override
  Widget build(BuildContext context) {
    const maximum = maxCapacityPoints;
    final strings = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    const markSize = 14.0;
    final producedMark = RadarPulse(
      child: const Icon(Icons.add_circle_outline, size: markSize),
      builder: (phase, child) => CustomPaint(
        painter: _RadarLegendDot(
          color: colors.onSurface,
          phase: phase,
          drawDot: false,
        ),
        child: child,
      ),
    );
    final balanceMark = RadarPulse(
      builder: (phase, _) => CustomPaint(
        size: const Size.square(markSize),
        painter: _RadarLegendDot(color: colors.onSurface, phase: phase),
      ),
    );
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 4,
          children: [
            _legendEntry(balanceMark, strings.remainingPoints(remaining)),
            if (produced > 0)
              _legendEntry(producedMark, strings.capacityProduced(produced)),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 22,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const PositionedDirectional(
                start: markSize / 2,
                end: markSize / 2,
                top: 15,
                height: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                    gradient: _capacityGradient,
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional(
                  2 * remaining / maximum - 1,
                  -1,
                ),
                child: balanceMark,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: markSize / 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(material.formatDecimal(0)),
              Text(material.formatDecimal(maximum)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _legendEntry(Widget marker, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      marker,
      const SizedBox(width: 6),
      Flexible(child: Text(label)),
    ],
  );
}

class _CapacityTrack extends SliderTrackShape with BaseSliderTrackShape {
  const _CapacityTrack({
    required this.baseline,
    required this.currentMarker,
    required this.radarPhase,
    required this.maximum,
    required this.relativeColors,
    required this.markerColor,
    required this.absoluteScale,
    required this.direction,
  });

  final int? baseline;
  final int? currentMarker;
  final double? radarPhase;
  final int maximum;
  final bool relativeColors;
  final Color markerColor;
  final bool absoluteScale;
  final TextDirection direction;

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final full = super.getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    if (!absoluteScale) return full;
    final width = full.width * maximum / maxCapacityPoints;
    final left = direction == TextDirection.ltr
        ? full.left
        : full.right - width;
    return Rect.fromLTWH(left, full.top, width, full.height);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final full = super.getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final active = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final start = baseline;
    final fraction = maximum == 0 ? 0.0 : (start ?? 0) / maximum;
    final gradient = absoluteScale || start == null || !relativeColors
        ? _capacityGradient
        : _relativeGradient(fraction);
    final shader = gradient.createShader(
      absoluteScale ? full : active,
      textDirection: textDirection,
    );
    final radius = Radius.circular(full.height / 2);
    if (absoluteScale) {
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(full, radius),
        Paint()
          ..shader = shader
          ..color = const Color(0x55ffffff),
      );
    }
    if (active.width > 0) {
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(active, radius),
        Paint()..shader = shader,
      );
    }
    double markerX(double fraction) => textDirection == TextDirection.ltr
        ? active.left + active.width * fraction
        : active.right - active.width * fraction;
    if (start != null) {
      final x = markerX(fraction);
      if (start != currentMarker) {
        paintRadarRing(
          context.canvas,
          Offset(x, full.center.dy),
          markerColor,
          radarPhase,
        );
      }
      context.canvas.drawLine(
        Offset(x, full.top - 10),
        Offset(x, full.bottom + 10),
        Paint()
          ..color = markerColor
          ..strokeWidth = 2,
      );
    }
    if (currentMarker case final current? when maximum > 0) {
      final center = Offset(markerX(current / maximum), full.center.dy);
      paintRadarRing(context.canvas, center, markerColor, radarPhase);
      paintCurrentDot(context.canvas, center);
    } else {
      paintRadarRing(
        context.canvas,
        thumbCenter,
        markerColor,
        radarPhase,
        scale: 1.3,
      );
    }
  }

  LinearGradient _relativeGradient(double fraction) {
    final stops = <double>[];
    final colors = <Color>[];
    for (var index = 0; index < _capacityStops.length; index++) {
      final stop = _capacityStops[index];
      if ((fraction == 0 && stop < .5) || (fraction == 1 && stop > .5)) {
        continue;
      }
      stops.add(
        stop <= .5
            ? 2 * stop * fraction
            : fraction + 2 * (stop - .5) * (1 - fraction),
      );
      colors.add(_capacityColors[index]);
    }
    return LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: colors,
      stops: stops,
    );
  }
}
