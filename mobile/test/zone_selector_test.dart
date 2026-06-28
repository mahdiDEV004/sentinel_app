import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:app_sentinel/providers/zone_provider.dart';
import 'package:app_sentinel/screens/zone_selector_screen.dart';

void main() {
  testWidgets('zone selector screen shows available zones', (tester) async {
    final zoneProvider = ZoneProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: zoneProvider,
        child: const MaterialApp(home: ZoneSelectorScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Select Zone'), findsOneWidget);
    expect(find.text('Building A'), findsWidgets);
    expect(find.text('Room 101'), findsWidgets);
  });
}
