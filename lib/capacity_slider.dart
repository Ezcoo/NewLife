import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';

class CapacitySlider extends StatefulWidget {
  const CapacitySlider({super.key, required this.capacity, this.onChanged});

  final int? capacity;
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
        title: Text(strings.clearCapacityTitle),
        content: Text(strings.clearCapacityMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.clearCapacity),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) widget.onChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final capacity = _draft ?? widget.capacity;
    final onChanged = widget.onChanged;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(strings.capacityOptional),
            Text(
              capacity == null
                  ? strings.capacityUnset
                  : strings.capacityValue(capacity, 100),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            trackShape: const _CapacityTrack(),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
            thumbColor: colors.onSurface,
            activeTickMarkColor: Colors.transparent,
            inactiveTickMarkColor: Colors.transparent,
            disabledActiveTickMarkColor: Colors.transparent,
            disabledInactiveTickMarkColor: Colors.transparent,
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Semantics(
            label: strings.dailyCapacity,
            child: Slider(
              value: (capacity ?? 25).toDouble(),
              max: 100,
              divisions: 100,
              semanticFormatterCallback: (value) =>
                  strings.capacitySpokenValue(value.round()),
              onChanged: onChanged == null
                  ? null
                  : (value) => setState(() => _draft = value.round()),
              onChangeEnd: onChanged == null
                  ? null
                  : (value) => setState(() => _draft = value.round()),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(material.formatDecimal(0)),
              Text(material.formatDecimal(100)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: widget.capacity == null
                      ? null
                      : TextButton(
                          onPressed: onChanged == null ? null : _confirmClear,
                          child: Text(strings.clearCapacity),
                        ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton(
                    onPressed:
                        onChanged == null ||
                            _draft == null ||
                            _draft == widget.capacity
                        ? null
                        : () => onChanged(_draft),
                    child: Text(strings.saveCapacity),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CapacityTrack extends SliderTrackShape with BaseSliderTrackShape {
  const _CapacityTrack();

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
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    const gradient = LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: [
        Color(0xff360909),
        Color(0xff811414),
        Color(0xffd62929),
        Color(0xffed802f),
        Color(0xffecc83b),
        Color(0xff3d9b61),
      ],
    );
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
      Paint()
        ..shader = gradient.createShader(rect, textDirection: textDirection),
    );
  }
}
