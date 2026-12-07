import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/design_system/components/toast/toast_controller.dart';
import 'package:usayd_flutter/core/design_system/components/toast/toast_message.dart';

/// USYD-758: the toast queue, its timing and the pause.
void main() {
  late FakeAsync time;
  late ToastController toasts;

  void run(void Function(FakeAsync async) body) => fakeAsync((async) {
    time = async;
    toasts = ToastController(now: () => DateTime.utc(2026).add(async.elapsed));
    body(async);
    toasts.dispose();
  });

  /// What the host does once the exit animation ends.
  void leave() {
    if (!toasts.visible) toasts.exited();
  }

  const saved = ToastMessage(tone: ToastTone.success, title: 'Saved');
  const failed = ToastMessage(tone: ToastTone.error, title: 'Failed');

  test('one at a time, in order', () {
    run((async) {
      toasts
        ..show(saved)
        ..show(failed);
      expect(toasts.current, saved);
      expect(toasts.visible, isTrue);
      toasts.dismiss();
      expect(toasts.current, saved, reason: 'still leaving');
      leave();
      expect(toasts.current, failed);
      expect(toasts.visible, isTrue);
    });
  });

  test('the same message is never stacked', () {
    run((async) {
      toasts
        ..show(saved)
        ..show(failed)
        ..show(saved)
        ..show(failed)
        ..show(const ToastMessage(tone: ToastTone.success, title: 'Saved'));
      toasts.dismiss();
      leave();
      expect(toasts.current, failed);
      toasts.dismiss();
      leave();
      expect(toasts.current, isNull);
      toasts.show(saved);
      expect(toasts.current, saved, reason: 'once gone it can show again');
    });
  });

  test('4 s, 6 s with an action, or its own duration', () {
    run((async) {
      toasts.show(saved);
      time.elapse(const Duration(milliseconds: 3900));
      expect(toasts.visible, isTrue);
      time.elapse(const Duration(milliseconds: 200));
      expect(toasts.visible, isFalse);
      leave();

      toasts.show(
        ToastMessage(
          tone: ToastTone.info,
          title: 'Deleted',
          actionLabel: 'Undo',
          onAction: () {},
        ),
      );
      expect(toasts.lifetime, const Duration(seconds: 6));
      time.elapse(const Duration(seconds: 5));
      expect(toasts.visible, isTrue);
      time.elapse(const Duration(seconds: 1));
      expect(toasts.visible, isFalse);
      leave();

      toasts.show(
        const ToastMessage(
          tone: ToastTone.warning,
          title: 'Long',
          duration: Duration(seconds: 10),
        ),
      );
      time.elapse(const Duration(seconds: 9));
      expect(toasts.visible, isTrue);
    });
  });

  test('with a screen reader, a toast with an action waits', () {
    run((async) {
      toasts
        ..screenReader = true
        ..show(
          ToastMessage(
            tone: ToastTone.error,
            title: 'Not sent',
            actionLabel: 'Retry',
            onAction: () {},
          ),
        );
      expect(toasts.lifetime, isNull);
      time.elapse(const Duration(minutes: 2));
      expect(toasts.visible, isTrue);
      toasts.dismiss();
      leave();
      toasts.show(saved);
      expect(toasts.lifetime, const Duration(seconds: 4), reason: 'no action');
    });
  });

  test('pressing holds the countdown, releasing finishes the rest', () {
    run((async) {
      toasts.show(saved);
      time.elapse(const Duration(seconds: 3));
      toasts.pause();
      expect(toasts.paused, isTrue);
      time.elapse(const Duration(seconds: 20));
      expect(toasts.visible, isTrue);
      toasts.resume();
      time.elapse(const Duration(milliseconds: 900));
      expect(toasts.visible, isTrue);
      time.elapse(const Duration(milliseconds: 200));
      expect(toasts.visible, isFalse);
    });
  });

  test('the action runs once and closes the toast', () {
    run((async) {
      var undone = 0;
      toasts.show(
        ToastMessage(
          tone: ToastTone.info,
          title: 'Deleted',
          actionLabel: 'Undo',
          onAction: () => undone++,
        ),
      );
      toasts
        ..runAction()
        ..runAction();
      expect(undone, 1);
      expect(toasts.visible, isFalse);
    });
  });

  test('shortcuts set the tone', () {
    run((async) {
      toasts.warning('Careful', message: 'Low storage');
      expect(toasts.current!.tone, ToastTone.warning);
      expect(toasts.current!.message, 'Low storage');
    });
  });
}
