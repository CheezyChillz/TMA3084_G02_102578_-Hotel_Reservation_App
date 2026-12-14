import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hotel_reservation_app_102578/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Hotel app end-to-end user flow', (WidgetTester tester) async {
    app.main();

    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      if (find.byType(app.HotelReservationApp).evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.byType(app.HotelReservationApp), findsOneWidget);
    expect(find.byType(Scaffold), findsAtLeastNWidgets(1));

    final textFields = find.byType(TextFormField);
    if (textFields.evaluate().isNotEmpty) {
      await tester.tap(textFields.first);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(textFields.first, 'Gabriel');
      await tester.pump(const Duration(milliseconds: 500));
    }
  });
}