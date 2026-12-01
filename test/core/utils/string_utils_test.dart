import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/utils/string_utils.dart';

void main() {
  group('capitalizeFirst', () {
    test('uppercases the first character only', () {
      expect(capitalizeFirst('hello world'), 'Hello world');
      expect(capitalizeFirst('Already'), 'Already');
      expect(capitalizeFirst('x'), 'X');
    });

    test('leaves empty and non-letter starts alone', () {
      expect(capitalizeFirst(''), '');
      expect(capitalizeFirst('1abc'), '1abc');
    });
  });
}
