import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';

class NuppuMascot extends StatelessWidget {
  const NuppuMascot({super.key, this.size = 46});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _NuppuPainter()),
  );
}

class AnimatedNuppuMascot extends StatefulWidget {
  const AnimatedNuppuMascot({super.key, required this.size, this.speech});

  final double size;
  final AnimationController? speech;

  @override
  State<AnimatedNuppuMascot> createState() => _AnimatedNuppuMascotState();
}

class _AnimatedNuppuMascotState extends State<AnimatedNuppuMascot>
    with SingleTickerProviderStateMixin {
  static const _idlePause = Duration(seconds: 8);
  static const _idleDuration = Duration(milliseconds: 1800);
  static const _reactionDuration = Duration(milliseconds: 720);

  late final _motion = AnimationController(vsync: this)
    ..addStatusListener(_animationFinished);
  Timer? _idleTimer;
  bool _animated = false;
  bool _reacting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animated =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (animated == _animated) return;
    _animated = animated;
    if (animated) {
      _play(reacting: false);
    } else {
      _idleTimer?.cancel();
      _reacting = false;
      _motion.reset();
    }
  }

  void _animationFinished(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_animated) return;
    _idleTimer?.cancel();
    _idleTimer = Timer(_idlePause, () => _play(reacting: false));
  }

  void _play({required bool reacting}) {
    if (!_animated) return;
    _idleTimer?.cancel();
    if (_reacting != reacting) setState(() => _reacting = reacting);
    _motion.duration = reacting ? _reactionDuration : _idleDuration;
    _motion.forward(from: 0);
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascot = CustomPaint(
      size: Size.square(widget.size),
      painter: _NuppuPainter(
        motion: _animated ? _motion : null,
        reacting: _reacting,
        speech: _animated ? widget.speech : null,
      ),
    );
    if (!_animated) return ExcludeSemantics(child: mascot);
    return Semantics(
      label: AppLocalizations.of(context).nuppuSayHello,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _play(reacting: true),
        child: mascot,
      ),
    );
  }
}

class MascotConversation extends StatelessWidget {
  const MascotConversation({
    super.key,
    required this.bubbles,
    this.mascotSize = 46,
  });

  final List<Widget> bubbles;
  final double mascotSize;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      NuppuMascot(size: mascotSize),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: bubbles,
        ),
      ),
    ],
  );
}

enum MascotBubbleTail { leading, top, none }

class MascotSpeechBubble extends StatelessWidget {
  const MascotSpeechBubble({
    super.key,
    required this.child,
    this.tail = MascotBubbleTail.leading,
  });

  final Widget child;
  final MascotBubbleTail tail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SpeechBubblePainter(
        colors.surfaceContainerHigh,
        colors.outlineVariant,
        Directionality.of(context),
        tail,
      ),
      child: Padding(
        padding: switch (tail) {
          MascotBubbleTail.leading => const EdgeInsetsDirectional.fromSTEB(
            17,
            10,
            11,
            10,
          ),
          MascotBubbleTail.top => const EdgeInsets.fromLTRB(12, 17, 12, 10),
          MascotBubbleTail.none => const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
        },
        child: child,
      ),
    );
  }
}

class _SpeechBubblePainter extends CustomPainter {
  const _SpeechBubblePainter(
    this.fill,
    this.outline,
    this.direction,
    this.tail,
  );

  final Color fill;
  final Color outline;
  final TextDirection direction;
  final MascotBubbleTail tail;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 24 || size.height < 30) return;
    canvas.save();
    if (direction == TextDirection.rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final left = tail == MascotBubbleTail.leading ? 8.0 : 1.0;
    final top = tail == MascotBubbleTail.top ? 8.0 : 1.0;
    final right = size.width - 1;
    final bottom = size.height - 1;
    final bubble = Path()..moveTo(left + 10, top);
    if (tail == MascotBubbleTail.top) {
      final center = size.width / 2;
      bubble
        ..lineTo(center - 6, top)
        ..lineTo(center, 1)
        ..lineTo(center + 6, top);
    }
    bubble
      ..lineTo(right - 10, top)
      ..quadraticBezierTo(right, top, right, top + 10)
      ..lineTo(right, bottom - 10)
      ..quadraticBezierTo(right, bottom, right - 10, bottom)
      ..lineTo(left + 10, bottom)
      ..quadraticBezierTo(left, bottom, left, bottom - 10);
    if (tail == MascotBubbleTail.leading) {
      bubble
        ..lineTo(left, 24)
        ..lineTo(1, 20)
        ..lineTo(left, 15);
    }
    bubble
      ..lineTo(left, top + 10)
      ..quadraticBezierTo(left, top, left + 10, top)
      ..close();
    canvas.drawPath(bubble, Paint()..color = fill);
    canvas.drawPath(
      bubble,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpeechBubblePainter oldDelegate) =>
      fill != oldDelegate.fill ||
      outline != oldDelegate.outline ||
      direction != oldDelegate.direction ||
      tail != oldDelegate.tail;
}

class _NuppuPainter extends CustomPainter {
  _NuppuPainter({this.motion, this.reacting = false, this.speech})
    : super(repaint: Listenable.merge([motion, speech]));

  final Animation<double>? motion;
  final bool reacting;
  final AnimationController? speech;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    final phase = motion?.value ?? 0;
    final bob = math.sin(phase * math.pi * 2);
    final hop = reacting ? math.sin(phase * math.pi) : 0.0;
    canvas.translate(0, reacting ? -3.2 * hop : -1.6 * bob * bob);
    final blink = reacting
        ? .6 * hop
        : 1 - ((phase - .68).abs() / .065).clamp(0, 1);
    final eyeHeight = 7 - 5.7 * blink;

    final ink = Paint()
      ..color = const Color(0xff28563e)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final stem = Path()
      ..moveTo(32, 24)
      ..quadraticBezierTo(33, 15, 29, 11);
    canvas.drawPath(stem, ink);

    final leftLeaf = Path()
      ..moveTo(32, 17)
      ..quadraticBezierTo(17, 19, 16, 6)
      ..quadraticBezierTo(28, 4, 32, 17)
      ..close();
    final rightLeaf = Path()
      ..moveTo(33, 17)
      ..quadraticBezierTo(34, 3, 49, 3)
      ..quadraticBezierTo(48, 17, 33, 17)
      ..close();
    canvas.drawPath(leftLeaf, Paint()..color = const Color(0xffb7d978));
    canvas.drawPath(rightLeaf, Paint()..color = const Color(0xff73b97b));
    canvas.drawPath(leftLeaf, ink);
    canvas.drawPath(rightLeaf, ink);

    final feet = Paint()..color = const Color(0xff79ad83);
    canvas.drawOval(const Rect.fromLTWH(17, 52, 13, 9), feet);
    canvas.drawOval(const Rect.fromLTWH(34, 52, 13, 9), feet);

    const body = Rect.fromLTWH(8, 21, 48, 37);
    canvas.drawOval(
      body,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.35, -.55),
          colors: [Color(0xffd5ecae), Color(0xff94c99b)],
        ).createShader(body),
    );
    canvas.drawOval(body, ink);

    final blush = Paint()..color = const Color(0xffdf8d89);
    canvas.drawOval(const Rect.fromLTWH(14, 42, 9, 5), blush);
    canvas.drawOval(const Rect.fromLTWH(41, 42, 9, 5), blush);

    final eyes = Paint()..color = const Color(0xff244635);
    for (final x in [23.0, 41.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 37), width: 5.5, height: eyeHeight),
        eyes,
      );
      if (eyeHeight > 4) {
        canvas.drawCircle(
          Offset(x - .8, 35.6),
          1,
          Paint()..color = Colors.white,
        );
      }
    }
    final speechProgress = speech?.value ?? 1;
    if (speechProgress > 0 && speechProgress < 1 && hop < .25) {
      final seconds = speechProgress * speech!.duration!.inMilliseconds / 1000;
      final syllable = math.sin(seconds * math.pi * 3);
      final opening = 1.2 + 5.2 * syllable * syllable;
      final mouth = Path()
        ..moveTo(27, 44)
        ..quadraticBezierTo(32, 46, 37, 44)
        ..quadraticBezierTo(32, 46 + opening, 27, 44)
        ..close();
      canvas.drawPath(mouth, eyes);
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(28 - 3 * hop, 44 - hop)
          ..quadraticBezierTo(32, 49 + 4 * hop, 36 + 3 * hop, 44 - hop),
        ink,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_NuppuPainter oldDelegate) =>
      motion != oldDelegate.motion ||
      reacting != oldDelegate.reacting ||
      speech != oldDelegate.speech;
}
