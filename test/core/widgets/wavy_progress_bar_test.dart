import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/widgets/wavy_progress_bar.dart';

Widget host({required bool playing, double value = 0.4}) => MaterialApp(
  home: Scaffold(
    body: SizedBox(
      width: 300,
      child: WavyProgressBar(
        value: value,
        isPlaying: playing,
        onChanged: (_) {},
      ),
    ),
  ),
);

void main() {
  testWidgets('renders while playing', (tester) async {
    await tester.pumpWidget(host(playing: true));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WavyProgressBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders while paused', (tester) async {
    await tester.pumpWidget(host(playing: false));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WavyProgressBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('toggles between paused and playing', (tester) async {
    await tester.pumpWidget(host(playing: false));
    await tester.pumpWidget(host(playing: true));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(host(playing: false));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('tolerates out-of-range values', (tester) async {
    await tester.pumpWidget(host(playing: false, value: 1.7));
    await tester.pumpWidget(host(playing: false, value: -0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging reports progress via onChanged / onChangeEnd', (
    tester,
  ) async {
    final changed = <double>[];
    double? ended;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 200,
              child: WavyProgressBar(
                value: 0,
                isPlaying: false,
                onChanged: changed.add,
                onChangeEnd: (v) => ended = v,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(tester.getCenter(find.byType(WavyProgressBar)));
    await tester.pump();
    expect(changed, isNotEmpty);
    expect(changed.last, closeTo(0.5, 0.05));
    expect(ended, closeTo(0.5, 0.05));
  });
}
