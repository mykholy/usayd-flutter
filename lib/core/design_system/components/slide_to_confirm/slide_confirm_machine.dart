/// Phases of [SlideConfirmMachine] (`SLIDE_TO_CONFIRM_SPEC.md`).
enum SlidePhase { idle, dragging, armed, confirming, done }

/// Pure state machine behind `SlideToConfirm`; widget-free so every
/// transition is unit-tested.
///
/// - Drag ≥ [threshold] and release → confirming; below → reset.
/// - Pointer cancel → reset.
/// - First activation (tap / Enter / Space / semantic tap) → armed;
///   second activation while armed → confirming. Esc or the 5 s window → idle.
/// - While confirming or done all input is ignored (no double submit).
/// - A failed action returns to idle at the start position.
class SlideConfirmMachine {
  SlidePhase _phase = SlidePhase.idle;
  double _progress = 0;

  /// Final spec value: 90 % of the travel.
  static const double threshold = 0.9;

  /// Tap-twice window.
  static const Duration armWindow = Duration(seconds: 5);

  SlidePhase get phase => _phase;

  /// Thumb travel 0…1 along the reading direction.
  double get progress => _progress;

  bool get acceptsInput =>
      _phase == SlidePhase.idle ||
      _phase == SlidePhase.dragging ||
      _phase == SlidePhase.armed;

  bool get isArmed => _phase == SlidePhase.armed;

  void dragStart() {
    if (_phase == SlidePhase.idle || _phase == SlidePhase.armed) {
      _phase = SlidePhase.dragging;
    }
  }

  void dragUpdate(double progress) {
    if (_phase != SlidePhase.dragging) return;
    _progress = progress.clamp(0.0, 1.0);
  }

  /// Returns true when the release confirms the action.
  bool dragEnd() {
    if (_phase != SlidePhase.dragging) return false;
    if (_progress >= threshold) {
      _phase = SlidePhase.confirming;
      _progress = 1;
      return true;
    }
    _reset();
    return false;
  }

  void dragCancel() {
    if (_phase == SlidePhase.dragging) _reset();
  }

  /// Non-drag activation. Returns true when it confirms (second activation).
  bool activate() {
    switch (_phase) {
      case SlidePhase.idle:
        _phase = SlidePhase.armed;
        return false;
      case SlidePhase.armed:
        _phase = SlidePhase.confirming;
        _progress = 1;
        return true;
      case SlidePhase.dragging:
      case SlidePhase.confirming:
      case SlidePhase.done:
        return false;
    }
  }

  /// Esc or arm-window timeout.
  void disarm() {
    if (_phase == SlidePhase.armed) _reset();
  }

  void succeed() {
    if (_phase == SlidePhase.confirming) _phase = SlidePhase.done;
  }

  void fail() {
    if (_phase == SlidePhase.confirming) _reset();
  }

  void _reset() {
    _phase = SlidePhase.idle;
    _progress = 0;
  }
}
