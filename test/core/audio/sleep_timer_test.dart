import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/audio/sleep_timer_notifier.dart';

void main() {
  testWidgets('fires the callback once after the duration and resets state', (
    tester,
  ) async {
    {
      final timer = SleepTimerController();
      var fired = 0;
      final ends = timer.start(const Duration(minutes: 5), () => fired++);

      expect(timer.isActive, isTrue);
      expect(timer.endsAt, ends);

      await tester.pump(const Duration(minutes: 4));
      expect(fired, 0);
      expect(timer.isActive, isTrue);

      await tester.pump(const Duration(minutes: 2));
      expect(fired, 1);
      expect(timer.isActive, isFalse);
      expect(timer.endsAt, isNull);
    }
  });

  testWidgets('cancel prevents the callback', (tester) async {
    {
      final timer = SleepTimerController();
      var fired = 0;
      timer.start(const Duration(minutes: 1), () => fired++);
      timer.cancel();
      await tester.pump(const Duration(minutes: 5));
      expect(fired, 0);
      expect(timer.isActive, isFalse);
      expect(timer.endsAt, isNull);
    }
  });

  testWidgets('restarting replaces the previous timer', (tester) async {
    {
      final timer = SleepTimerController();
      var first = 0;
      var second = 0;
      timer.start(const Duration(minutes: 1), () => first++);
      timer.start(const Duration(minutes: 3), () => second++);
      await tester.pump(const Duration(minutes: 2));
      expect(first, 0);
      await tester.pump(const Duration(minutes: 2));
      expect(first, 0);
      expect(second, 1);
    }
  });
}
