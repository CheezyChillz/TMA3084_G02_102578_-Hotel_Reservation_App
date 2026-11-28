import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app_102578/room_list_page.dart';
import 'package:hotel_reservation_app_102578/room_type.dart';

Future<void> pumpRooms(
  WidgetTester tester, {
  RoomPreference preferred = RoomPreference.family,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: RoomListPage(
        preferred: preferred,
        guests: 2,
        checkIn: '20/11/2026',
      ),
    ),
  );
}

List<ExpansionPanel> panels(WidgetTester tester) {
  return tester
      .widget<ExpansionPanelList>(find.byType(ExpansionPanelList))
      .children;
}

void main() {
  testWidgets('preferred room starts expanded', (tester) async {
    await pumpRooms(tester, preferred: RoomPreference.family);

    expect(
      panels(tester).map((p) => p.isExpanded).toList(),
      [false, false, true],
    );
  });

  testWidgets('tapping a collapsed header opens that panel', (tester) async {
    await pumpRooms(tester, preferred: RoomPreference.family);

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();

    expect(
      panels(tester).map((p) => p.isExpanded).toList(),
      [true, false, true],
    );
  });
}