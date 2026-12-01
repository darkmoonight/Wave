import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/utils/async_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('runGuarded swallows errors instead of rethrowing', () async {
    await runGuarded(() async {
      throw StateError('boom');
    }, tag: 'test');
  });

  test('runGuarded completes normally on success', () async {
    var ran = false;
    await runGuarded(() async {
      ran = true;
    }, tag: 'test');
    expect(ran, isTrue);
  });
}
