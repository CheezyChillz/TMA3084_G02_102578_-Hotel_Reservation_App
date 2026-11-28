// ============================================================================
// SLIDE 19: SegmentedButton
//   Slide 19: SegmentedButton: choose one or many (this whole file)
// In the slides this example is the project segmented_button_widget (lib/main.dart).
// Run: press F5 and choose "Slide 19: SegmentedButton" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

enum RoomChoice { single, double, family }

enum Extra { wifi, parking, pool }

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: SegmentedDemo());
  }
}

class SegmentedDemo extends StatefulWidget {
  const SegmentedDemo({super.key});

  @override
  State<SegmentedDemo> createState() => _SegmentedDemoState();
}

class _SegmentedDemoState extends State<SegmentedDemo> {
  RoomChoice _room = RoomChoice.double;
  Set<Extra> _extras = {Extra.wifi};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SegmentedButton Example')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Room type (choose one)'),
            const SizedBox(height: 8),
            SegmentedButton<RoomChoice>(
              segments: const [
                ButtonSegment(
                  value: RoomChoice.single,
                  label: Text('Single'),
                  icon: Icon(Icons.single_bed),
                ),
                ButtonSegment(
                  value: RoomChoice.double,
                  label: Text('Double'),
                  icon: Icon(Icons.bed),
                ),
                ButtonSegment(
                  value: RoomChoice.family,
                  label: Text('Family'),
                  icon: Icon(Icons.family_restroom),
                ),
              ],
              selected: {_room},
              onSelectionChanged: (Set<RoomChoice> next) =>
                  setState(() => _room = next.first),
            ),
            const SizedBox(height: 24),
            const Text('Extras (choose any)'),
            const SizedBox(height: 8),
            SegmentedButton<Extra>(
              multiSelectionEnabled: true,
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: Extra.wifi, label: Text('Wi-Fi')),
                ButtonSegment(value: Extra.parking, label: Text('Parking')),
                ButtonSegment(value: Extra.pool, label: Text('Pool')),
              ],
              selected: _extras,
              onSelectionChanged: (Set<Extra> next) =>
                  setState(() => _extras = next),
            ),
            const SizedBox(height: 24),
            Text('Room: ${_room.name}, extras: ${_extras.length}'),
          ],
        ),
      ),
    );
  }
}
