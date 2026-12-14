import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app_102578/hotel_map_screen.dart';
import 'package:hotel_reservation_app_102578/location_service.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env', isOptional: true);
  });

  testWidgets(
    'HotelMapScreen builds Scaffold, AppBar, and Locate Me controls',
    (tester) async {
      var mapMoveCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: HotelMapScreen(
            hotelsStream: const Stream<List<HotelPin>>.empty(),
            onMoveMap: (_, _) => mapMoveCount++,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Hotel Map & Nearby'), findsOneWidget);
      expect(find.text('Locate Me'), findsOneWidget);

      await tester.tap(find.byTooltip('Centre map on FCSIT'));
      await tester.pump();

      expect(find.byType(Scaffold), findsOneWidget);
      expect(mapMoveCount, 2);
    },
  );
}
