import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'capacity_points.dart';
import 'l10n/app_localizations.dart';

const _capacityColors = [
  Color(0xff360909),
  Color(0xff811414),
  Color(0xffd62929),
  Color(0xffed802f),
  Color(0xffecc83b),
  Color(0xff3d9b61),
];

const _capacityGradient = LinearGradient(
  begin: AlignmentDirectional.centerStart,
  end: AlignmentDirectional.centerEnd,
  colors: _capacityColors,
);

Color _capacityColor(int value) {
  final position = value / 100 * (_capacityColors.length - 1);
  return Color.lerp(
    _capacityColors[position.floor()],
    _capacityColors[position.ceil()],
    position % 1,
  )!;
}

class CapacitySlider extends StatefulWidget {
  const CapacitySlider({
    super.key,
    required this.capacity,
    this.onChanged,
    this.showPoints = false,
  });

  final int? capacity;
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

  Future<void> _confirmClear() async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        actionsAlignment: MainAxisAlignment.center,
        icon: const Icon(Icons.delete_outline),
        title: Text(strings.clearCapacityTitle),
        content: Text(
          strings.clearCapacityMessage,
          textAlign: TextAlign.center,
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context, false),
            icon: const Icon(Icons.close),
            tooltip: strings.cancel,
          ),
          IconButton.filled(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete_outline),
            tooltip: strings.clearCapacity,
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) widget.onChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final capacity = _draft ?? widget.capacity;
    final onChanged = widget.onChanged;
    return Column(
      children: [
        CapacityHeart(capacity: capacity),
        const SizedBox(height: 8),
        Text(strings.today, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(strings.dailyPrompt, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Card.outlined(
          margin: EdgeInsets.zero,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.battery_charging_full_outlined, size: 18),
                    const SizedBox(width: 4),
                    Flexible(child: Text(strings.capacityOptional)),
                  ],
                ),
                CapacityPointSlider(
                  value: capacity ?? 25,
                  maximum: 100,
                  label: strings.dailyCapacity,
                  showHeart: false,
                  baseline: widget.capacity,
                  showPoints: widget.showPoints,
                  onChanged: onChanged == null
                      ? null
                      : (value) => setState(() => _draft = value),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.capacity != null) ...[
                      IconButton(
                        onPressed: onChanged == null ? null : _confirmClear,
                        icon: const Icon(Icons.delete_outline),
                        tooltip: strings.clearCapacity,
                      ),
                      const SizedBox(width: 12),
                    ],
                    IconButton.filled(
                      onPressed:
                          onChanged == null ||
                              _draft == null ||
                              _draft == widget.capacity
                          ? null
                          : () => onChanged(_draft),
                      icon: const Icon(Icons.save_outlined),
                      tooltip: strings.saveCapacity,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CapacityHeart extends StatefulWidget {
  const CapacityHeart({super.key, required this.capacity, this.size = 72});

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
    final heartColor = value == null ? outline : _capacityColor(value);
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
    return Container(
      width: widget.size + 24,
      height: widget.size + 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xff666666) : colors.surfaceContainerLow,
      ),
      child: _animate ? ScaleTransition(scale: _scale, child: heart) : heart,
    );
  }

  Widget _face(int value, Color heartColor) {
    final expression = value / 100;
    final ink = heartColor.computeLuminance() > .179
        ? Colors.black
        : Colors.white;
    Widget paintFace(double expression) => CustomPaint(
      painter: _HeartFacePainter(expression: expression, color: ink),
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

class _HeartFacePainter extends CustomPainter {
  const _HeartFacePainter({required this.expression, required this.color});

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
      final eyeX = .5 + side * .117;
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

    final mouth = Path()
      ..moveTo(.37, .56)
      ..quadraticBezierTo(.5, .31 + .50 * expression, .63, .56);
    canvas.drawPath(mouth, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeartFacePainter oldDelegate) =>
      expression != oldDelegate.expression || color != oldDelegate.color;
}

class CapacityPointSlider extends StatelessWidget {
  const CapacityPointSlider({
    super.key,
    required this.value,
    required this.maximum,
    required this.label,
    required this.onChanged,
    this.baseline,
    this.showHeart = true,
    this.showPoints = false,
    this.absoluteScale = false,
  });

  final int? value;
  final int maximum;
  final String label;
  final ValueChanged<int>? onChanged;
  final int? baseline;
  final bool showHeart;
  final bool showPoints;
  final bool absoluteScale;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final change = maximum == 0 ? null : onChanged;
    final start = baseline;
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
    return Column(
      children: [
        if (showHeart) CapacityHeart(capacity: heartCapacity, size: 48),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            trackShape: _CapacityTrack(
              baseline: start,
              maximum: maximum,
              relativeColors: showHeart,
              markerColor: colors.onSurface,
              absoluteScale: absoluteScale,
              direction: Directionality.of(context),
            ),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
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
              onChanged: change == null
                  ? null
                  : (value) => change(value.round()),
              onChangeEnd: change == null
                  ? null
                  : (value) => change(value.round()),
            ),
          ),
        ),
        if (absoluteScale && showPoints)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(material.formatDecimal(0)),
                Text(material.formatDecimal(maxCapacityPoints)),
              ],
            ),
          ),
        if (start != null || showPoints)
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              if (start != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 2, height: 13, color: colors.onSurface),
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
              if (showPoints)
                Text(
                  absoluteScale
                      ? strings.capacitySelectedValue(selected)
                      : start == null
                      ? material.formatDecimal(selected)
                      : signed,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
            ],
          ),
      ],
    );
  }
}

class CapacityBudgetIndicator extends StatefulWidget {
  const CapacityBudgetIndicator({
    super.key,
    required this.remaining,
    this.produced = 0,
  });

  final int remaining;
  final int produced;

  @override
  State<CapacityBudgetIndicator> createState() =>
      _CapacityBudgetIndicatorState();
}

class _CapacityBudgetIndicatorState extends State<CapacityBudgetIndicator>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 840),
  );
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !reduceMotion) {
      _timer ??= Timer.periodic(
        const Duration(seconds: 7),
        (_) => _sweep.forward(from: 0),
      );
    } else {
      _timer?.cancel();
      _timer = null;
      _sweep.reset();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.remaining;
    final produced = widget.produced;
    const maximum = maxCapacityPoints;
    final strings = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    const markSize = 14.0;
    const producedMark = Icon(Icons.add_circle_outline, size: markSize);
    final balanceMark = Icon(
      Icons.circle,
      size: markSize,
      color: colors.onSurface,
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
                child: _sweepingMark(balanceMark),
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

  Widget _sweepingMark(Icon marker) => AnimatedBuilder(
    animation: _sweep,
    child: marker,
    builder: (context, child) {
      final progress = _sweep.value;
      if (progress == 0 || progress == 1) return child!;
      final center = -3 + 6 * progress;
      return ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment(center - 1, -.65),
          end: Alignment(center + 1, .65),
          colors: const [
            Colors.transparent,
            Color(0x66fff6d8),
            Colors.transparent,
          ],
          stops: const [.2, .5, .8],
        ).createShader(bounds),
        child: child,
      );
    },
  );

  Widget _legendEntry(Icon marker, String label) => Row(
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
    required this.maximum,
    required this.relativeColors,
    required this.markerColor,
    required this.absoluteScale,
    required this.direction,
  });

  final int? baseline;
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
    if (start != null) {
      final visualFraction = textDirection == TextDirection.ltr
          ? fraction
          : 1 - fraction;
      final x = active.left + active.width * visualFraction;
      context.canvas.drawLine(
        Offset(x, full.top - 10),
        Offset(x, full.bottom + 10),
        Paint()
          ..color = markerColor
          ..strokeWidth = 2,
      );
    }
  }

  LinearGradient _relativeGradient(double fraction) {
    final neutral = _capacityColor(50);
    final lower = _capacityColors.take(3);
    final upper = _capacityColors.skip(3);
    final (colors, stops) = switch (fraction) {
      0 => ([neutral, ...upper], [0.0, .2, .6, 1.0]),
      1 => ([...lower, neutral], [0.0, .4, .8, 1.0]),
      _ => (
        [...lower, neutral, ...upper],
        [
          0.0,
          .4 * fraction,
          .8 * fraction,
          fraction,
          fraction + .2 * (1 - fraction),
          fraction + .6 * (1 - fraction),
          1.0,
        ],
      ),
    };
    return LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: colors,
      stops: stops,
    );
  }
}
