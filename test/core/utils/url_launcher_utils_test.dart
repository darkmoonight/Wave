import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/utils/url_launcher_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final launched = <String>[];
  var launchResult = true;

  setUp(() {
    launched.clear();
    launchResult = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'launch') {
            launched.add((call.arguments as Map)['url'] as String);
            return launchResult;
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  const rejected = [
    'javascript:alert(1)',
    'file:///etc/passwd',
    'ftp://example.com/file',
    'intent://scan/#Intent;scheme=zxing;end',
    'https://',
    'not a url',
    '',
  ];

  for (final url in rejected) {
    test('rejects "$url" without launching', () async {
      await expectLater(launchExternalUrl(url), throwsException);
      expect(launched, isEmpty);
    });
  }

  test('error message does not leak the URL', () async {
    const secret = 'ftp://example.com/?token=SECRET';
    try {
      await launchExternalUrl(secret);
      fail('expected an exception');
    } on Exception catch (e) {
      expect(e.toString(), isNot(contains('SECRET')));
      expect(e.toString(), isNot(contains('example.com')));
    }
  });

  test('launches http and https urls', () async {
    await launchExternalUrl('https://example.com/a');
    await launchExternalUrl('http://example.com/b');
    expect(launched, ['https://example.com/a', 'http://example.com/b']);
  });

  test('throws when the platform refuses to launch', () async {
    launchResult = false;
    await expectLater(
      launchExternalUrl('https://example.com'),
      throwsException,
    );
  });
}
