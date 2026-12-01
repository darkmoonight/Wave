import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wave/data/datasources/radio_browser_api.dart';

typedef Handler = ResponseBody Function(RequestOptions options);

class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final Handler handler;
  final requests = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody json(Object body, [int status = 200]) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Wave',
      packageName: 'com.yoshi.wave',
      version: '9.9.9',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  RadioBrowserApi apiWith(FakeAdapter adapter) {
    final dio = Dio()..httpClientAdapter = adapter;
    return RadioBrowserApi(dio: dio);
  }

  test('topClick discovers a server then parses stations', () async {
    final adapter = FakeAdapter((o) {
      if (o.uri.path == '/json/servers') {
        return json([
          {'name': 'a.api.radio-browser.info'},
        ]);
      }
      if (o.uri.host != 'a.api.radio-browser.info') return json({}, 503);
      if (o.uri.path.startsWith('/json/stations/topclick')) {
        return json([
          {
            'stationuuid': 'u1',
            'name': 'Radio One',
            'url': 'https://r.example/raw',
            'url_resolved': 'https://r.example/live',
            'countrycode': 'DE',
            'tags': 'pop,rock',
            'bitrate': 128,
            'favicon': 'null',
          },
          {'stationuuid': '', 'name': 'Broken'},
          {'name': 'No uuid'},
        ]);
      }
      return json({}, 404);
    });
    final api = apiWith(adapter);
    addTearDown(api.close);

    final stations = await api.topClick(limit: 10);

    expect(stations, hasLength(1));
    final s = stations.single.toDomain();
    expect(s.uuid, 'u1');
    expect(s.name, 'Radio One');
    expect(s.url, 'https://r.example/live');
    expect(s.countryCode, 'DE');
    expect(s.bitrate, 128);
    expect(s.favicon, isNull);
    expect(s.tagList, ['pop', 'rock']);
    final ok = adapter.requests.firstWhere(
      (u) =>
          u.path.startsWith('/json/stations/topclick') &&
          u.host.startsWith('a.'),
    );
    expect(ok.path, '/json/stations/topclick/10');
  });

  test('search sends filters and skips empty ones', () async {
    final adapter = FakeAdapter((o) {
      if (o.uri.path == '/json/servers') {
        return json([
          {'name': 'a.api.radio-browser.info'},
        ]);
      }
      return json([
        {'stationuuid': 'u', 'name': 'N', 'url': 'x'},
      ]);
    });
    final api = apiWith(adapter);
    addTearDown(api.close);

    final res = await api.search(name: 'jazz', countryCode: '', tag: 'live');

    expect(res, hasLength(1));
    final q = adapter.requests.last.queryParameters;
    expect(q['name'], 'jazz');
    expect(q['tag'], 'live');
    expect(q.containsKey('countrycode'), isFalse);
    expect(q['hidebroken'], 'true');
  });

  test('falls back to built-in hosts when discovery fails', () async {
    final adapter = FakeAdapter((o) {
      if (o.uri.path == '/json/servers') return json({}, 500);
      return json([
        {'stationuuid': 'u', 'name': 'N', 'url': 'x'},
      ]);
    });
    final api = apiWith(adapter);
    addTearDown(api.close);

    final res = await api.topClick();
    expect(res, hasLength(1));
    expect(adapter.requests.last.host, endsWith('.api.radio-browser.info'));
  });

  test('resolvePlayUrl rejects an empty url', () async {
    final adapter = FakeAdapter((o) {
      if (o.uri.path == '/json/servers') {
        return json([
          {'name': 'a.api.radio-browser.info'},
        ]);
      }
      return json({'url': ''});
    });
    final api = apiWith(adapter);
    addTearDown(api.close);

    await expectLater(api.resolvePlayUrl('u1'), throwsStateError);
  });
}
