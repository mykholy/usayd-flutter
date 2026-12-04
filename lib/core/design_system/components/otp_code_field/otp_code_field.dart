import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart'
    show LatinDigitsFormatter;
import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_motion.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/otp_caret.dart';
part 'items/otp_cell.dart';

/// One-time-code input: [length] boxed cells over a single hidden field
/// (paste + SMS autofill work). The boxes follow the app direction: the
/// first digit fills the rightmost box in Arabic, the leftmost in English.
/// Digits typed on an Arabic keyboard (٠–٩) are stored as 0–9.
///
/// Motion (off with reduced motion): cells rise in with a stagger, the
/// active cell glows with a blinking caret, digits pop in, a wrong code
/// shakes the row, success sweeps the cells green.
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.length = 6,
    this.error = false,
    this.success = false,
    this.enabled = true,
    this.autofocus = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String semanticLabel;
  final int length;
  final bool error;
  final bool success;
  final bool enabled;
  final bool autofocus;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField>
    with TickerProviderStateMixin {
  late final _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();
  late final _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final _caret = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  bool _motion = true;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = context.motion.enabled;
    if (!_motion) {
      _entrance.value = 1;
      _caret.value = 1;
    } else if (_entrance.value == 0) {
      _entrance.forward();
      _caret.repeat(reverse: true);
    }
    if (widget.success) _sweep.value = 1;
  }

  @override
  void didUpdateWidget(OtpCodeField old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
    if (widget.error && !old.error) {
      HapticFeedback.mediumImpact();
      if (_motion) _shake.forward(from: 0);
    }
    if (widget.success && !old.success) {
      _motion ? _sweep.forward(from: 0) : _sweep.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    _entrance.dispose();
    _shake.dispose();
    _sweep.dispose();
    _caret.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final input = Opacity(
      opacity: 0,
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        autofocus: widget.autofocus,
        enabled: widget.enabled,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [
          // Arabic keyboards type ٠–٩; map them to 0–9 before filtering.
          const LatinDigitsFormatter(),
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(widget.length),
        ],
        showCursor: false,
        enableInteractiveSelection: false,
        onChanged: widget.onChanged,
        decoration: const InputDecoration(
          border: InputBorder.none,
          counterText: '',
        ),
      ),
    );
    final cells = AnimatedBuilder(
      animation: Listenable.merge([_entrance, _shake, _sweep]),
      builder: (context, _) {
        final t = _shake.value;
        final dx = math.sin(t * math.pi * 6) * (1 - t) * 12;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Row(
            spacing: UsaydSpace.s8,
            children: [
              for (var i = 0; i < widget.length; i++)
                Expanded(
                  child: _OtpCell(
                    digit: i < widget.value.length ? widget.value[i] : null,
                    active: _isActive(i),
                    error: widget.error,
                    success: _sweepAt(i),
                    rise: _riseAt(i),
                    caret: _caret,
                    motion: _motion,
                  ),
                ),
            ],
          ),
        );
      },
    );
    return Semantics(
      label: widget.semanticLabel,
      value: widget.value,
      textField: true,
      // The boxes follow the app direction (USYD-751): in Arabic the first
      // digit fills the rightmost box.
      child: Stack(
        children: [
          ExcludeSemantics(child: IgnorePointer(child: cells)),
          Positioned.fill(child: input),
        ],
      ),
    );
  }

  double _riseAt(int i) {
    final stagger = i / widget.length * 0.45;
    return UsaydMotion.ease.transform(
      ((_entrance.value - stagger) / 0.55).clamp(0.0, 1.0),
    );
  }

  double _sweepAt(int i) => ((_sweep.value - i * 0.08) / 0.4).clamp(0.0, 1.0);

  bool _isActive(int i) =>
      _focus.hasFocus &&
      !widget.success &&
      i == widget.value.length.clamp(0, widget.length - 1);
}
