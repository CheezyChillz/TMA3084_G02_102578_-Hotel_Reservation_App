// Smoke test for the menu app (lib/main.dart). Run it with: flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app_102578/main.dart';

void main() {
  testWidgets('menu shows the title and the first demo', (WidgetTester tester) async {
    await tester.pumpWidget(const HotelReservationApp());

    expect(find.text('Lab 06 Lesson 08: slide demos'), findsOneWidget);
    expect(find.text('TextField: controller, decoration, keyboard, password'), findsOneWidget);
  });
}
