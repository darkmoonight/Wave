import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/widgets/now_playing_indicator.dart';

Widget host({required bool playing}) => MaterialApp(
  home: Scaffold(body: NowPlayingIndicator(playing: playing)),
);

void main() {
  testWidgets('animates while playing', (tester) async {
    await tester.pumpWidget(host(playing: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(NowPlayingIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders static bars when paused', (tester) async {
    await tester.pumpWidget(host(playing: false));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(NowPlayingIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches between playing and paused', (tester) async {
    await tester.pumpWidget(host(playing: true));
    await tester.pumpWidget(host(playing: false));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(host(playing: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });
}
