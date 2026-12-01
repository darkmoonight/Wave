import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/network/host_race.dart';

Future<String> after(Duration d, String value) =>
    Future.delayed(d, () => value);

Future<String> failAfter(Duration d, Object error) =>
    Future.delayed(d, () => throw error);

void main() {
  group('capHosts', () {
    test('dedupes preferred then fallbacks and drops empties', () {
      expect(
        HostRacePolicy.capHosts(
          ['a', '', 'b', 'a'],
          fallbacks: ['b', 'c'],
          maxHosts: 10,
        ),
        ['a', 'b', 'c'],
      );
    });

    test('caps at maxHosts (default 3)', () {
      expect(HostRacePolicy.capHosts(['a', 'b'], fallbacks: ['c', 'd', 'e']), [
        'a',
        'b',
        'c',
      ]);
    });

    test('honours custom cap', () {
      expect(HostRacePolicy.capHosts(['a', 'b', 'c'], maxHosts: 1), ['a']);
    });

    test('empty input yields empty list', () {
      expect(HostRacePolicy.capHosts(const []), isEmpty);
    });
  });

  group('raceHosts', () {
    test('empty host list errors with StateError', () {
      expect(
        raceHosts<String>(hosts: const [], call: (h) async => h),
        throwsA(isA<StateError>()),
      );
    });

    test('fastest successful host wins the parallel race', () async {
      final result = await raceHosts<String>(
        hosts: ['slow', 'fast'],
        call: (h) => h == 'slow'
            ? after(const Duration(milliseconds: 200), h)
            : after(const Duration(milliseconds: 10), h),
      );
      expect(result, 'fast');
    });

    test('a failing fast host does not beat a slower success', () async {
      final result = await raceHosts<String>(
        hosts: ['bad', 'good'],
        call: (h) => h == 'bad'
            ? failAfter(const Duration(milliseconds: 5), StateError('boom'))
            : after(const Duration(milliseconds: 50), h),
      );
      expect(result, 'good');
    });

    test('falls back to sequential remainder after batch failure', () async {
      final called = <String>[];
      final result = await raceHosts<String>(
        hosts: ['a', 'b', 'c'],
        call: (h) async {
          called.add(h);
          if (h != 'c') throw StateError('fail $h');
          return h;
        },
      );
      expect(result, 'c');
      expect(called, containsAll(['a', 'b', 'c']));
    });

    test('throws the last error when every host fails', () {
      expect(
        raceHosts<String>(
          hosts: ['a', 'b', 'c'],
          call: (h) async => throw StateError('fail $h'),
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('only maxHosts hosts are attempted', () async {
      final called = <String>[];
      await expectLater(
        raceHosts<String>(
          hosts: ['a', 'b', 'c', 'd'],
          maxHosts: 2,
          call: (h) async {
            called.add(h);
            throw StateError('fail');
          },
        ),
        throwsA(isA<StateError>()),
      );
      expect(called.toSet(), {'a', 'b'});
    });

    test('shouldAbort stops without trying remaining hosts', () async {
      final called = <String>[];
      await expectLater(
        raceHosts<String>(
          hosts: ['a', 'b', 'c'],
          parallelCount: 1,
          shouldAbort: (e) => e is FormatException,
          call: (h) async {
            called.add(h);
            throw const FormatException('dns');
          },
        ),
        throwsA(isA<FormatException>()),
      );
      expect(called, ['a']);
    });

    test('shouldRetry=false rethrows immediately', () async {
      final called = <String>[];
      await expectLater(
        raceHosts<String>(
          hosts: ['a', 'b', 'c'],
          parallelCount: 1,
          shouldRetry: (e) => false,
          call: (h) async {
            called.add(h);
            throw StateError('client error');
          },
        ),
        throwsA(isA<StateError>()),
      );
      expect(called, ['a']);
    });

    test('overall timeout raises a DioException', () {
      expect(
        raceHosts<String>(
          hosts: ['a'],
          overallTimeout: const Duration(milliseconds: 30),
          call: (h) => after(const Duration(seconds: 2), h),
        ),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.receiveTimeout,
          ),
        ),
      );
    });
  });
}
