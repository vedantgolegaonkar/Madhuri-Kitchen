import 'package:flutter_test/flutter_test.dart';

import 'package:madhuris_kitchen/main.dart';

void main() {
  testWidgets('App launches and shows bottom navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MadhurisKitchenApp());

    // Verify the bottom navigation tabs exist.
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);
  });
}
