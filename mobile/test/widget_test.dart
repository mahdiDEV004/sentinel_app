import 'package:flutter_test/flutter_test.dart';

import 'package:app_sentinel/main.dart';

void main() {
  testWidgets('Sentinel app starts at splash screen', (tester) async {
    await tester.pumpWidget(const SentinelApp());

    expect(find.text('SENTINEL'), findsOneWidget);
    expect(find.text('Smart Facility Security'), findsOneWidget);
  });
}
