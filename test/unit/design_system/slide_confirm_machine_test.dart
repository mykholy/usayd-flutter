import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/design_system/components/slide_to_confirm/slide_confirm_machine.dart';

void main() {
  late SlideConfirmMachine m;
  setUp(() => m = SlideConfirmMachine());

  test('spec values: 90 % threshold and 5 s arm window', () {
    expect(SlideConfirmMachine.threshold, 0.9);
    expect(SlideConfirmMachine.armWindow, const Duration(seconds: 5));
  });

  test('partial drag below 90 % resets to idle at start', () {
    m
      ..dragStart()
      ..dragUpdate(0.89);
    expect(m.dragEnd(), isFalse);
    expect(m.phase, SlidePhase.idle);
    expect(m.progress, 0);
  });

  test('drag to 90 % and release confirms', () {
    m
      ..dragStart()
      ..dragUpdate(0.9);
    expect(m.dragEnd(), isTrue);
    expect(m.phase, SlidePhase.confirming);
    expect(m.progress, 1);
  });

  test('pointer cancel resets', () {
    m
      ..dragStart()
      ..dragUpdate(0.95)
      ..dragCancel();
    expect(m.phase, SlidePhase.idle);
    expect(m.progress, 0);
  });

  test('progress is clamped to 0…1', () {
    m
      ..dragStart()
      ..dragUpdate(1.7);
    expect(m.progress, 1);
    m.dragUpdate(-3);
    expect(m.progress, 0);
  });

  test('single activation only arms', () {
    expect(m.activate(), isFalse);
    expect(m.phase, SlidePhase.armed);
  });

  test('second activation while armed confirms', () {
    m.activate();
    expect(m.activate(), isTrue);
    expect(m.phase, SlidePhase.confirming);
  });

  test('Esc / timeout disarms back to idle', () {
    m
      ..activate()
      ..disarm();
    expect(m.phase, SlidePhase.idle);
  });

  test('pending and done ignore all input (no double submit)', () {
    m
      ..activate()
      ..activate();
    expect(m.acceptsInput, isFalse);
    expect(m.activate(), isFalse);
    m.dragStart();
    expect(m.phase, SlidePhase.confirming);
    m.succeed();
    expect(m.phase, SlidePhase.done);
    expect(m.activate(), isFalse);
  });

  test('failed action returns to the start', () {
    m
      ..activate()
      ..activate()
      ..fail();
    expect(m.phase, SlidePhase.idle);
    expect(m.progress, 0);
  });

  test('dragging while armed cancels the arm', () {
    m
      ..activate()
      ..dragStart();
    expect(m.phase, SlidePhase.dragging);
  });
}
