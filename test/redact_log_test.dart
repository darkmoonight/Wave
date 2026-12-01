import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/utils/debug_log.dart';

void main() {
  test('redactForLog strips URL query strings', () {
    final out = redactForLog(
      'fail https://cdn.example.com/a.jpg?token=secret&x=1 boom',
    );
    expect(out, contains('https://cdn.example.com/a.jpg'));
    expect(out, isNot(contains('token=secret')));
  });

  test('redactForLog collapses absolute paths', () {
    final out = redactForLog('open /home/user/Music/song.mp3 failed');
    expect(out, contains('<path>/song.mp3'));
    expect(out, isNot(contains('/home/user')));
  });
}
