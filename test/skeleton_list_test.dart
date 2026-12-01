import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/widgets/skeletons.dart';

void main() {
  testWidgets('SkeletonList builds the requested number of tiles', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SkeletonList(count: 5, shrinkWrap: true)),
      ),
    );
    expect(find.byType(ListTileSkeleton), findsNWidgets(5));
  });
}
