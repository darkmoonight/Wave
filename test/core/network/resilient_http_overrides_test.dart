import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/network/resilient_http.dart';

void main() {
  tearDown(() {
    HttpOverrides.global = null;
    ResilientDns.instance.forceDoh = false;
  });

  test('ResilientHttpOverrides is installed as the global override', () {
    HttpOverrides.global = ResilientHttpOverrides();
    expect(HttpOverrides.current, isA<ResilientHttpOverrides>());
    final client = HttpClient();
    client.close(force: true);
  });

  test('IP literal lookup succeeds without system DNS', () async {
    ResilientDns.instance.forceDoh = true;
    final addresses = await ResilientDns.instance.lookup('1.1.1.1');
    expect(addresses, isNotEmpty);
    expect(addresses.first.address, '1.1.1.1');
  });
}
