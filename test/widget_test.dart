import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:paste2plan/main.dart';

void main() {
  testWidgets('Smoke test app initialization', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: Paste2PlanApp(),
      ),
    );
    expect(find.byType(Paste2PlanApp), findsOneWidget);
  });
}
