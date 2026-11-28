// ============================================================================
// SLIDES 37 to 40: ExpansionPanelList
//   Slide 37: ExpansionPanelList anatomy (picture only)
//   Slide 38: Expansion panel: the data class
//   Slide 39: Expansion panel: the list of rooms
//   Slide 40: Expansion panel: build the list
// In the slides this example is the project expansion_panel_widget (lib/main.dart).
// Slide 37 is the anatomy picture. Slides 38, 39 and 40 show the data class, the list and the build.
// The lecturer's version used photos for each room. This one uses icons, so no image files are needed.
// Run: press F5 and choose "Slides 37-40: Expansion panel" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

// SLIDE 38: Expansion panel: the data class
class RoomType {
  RoomType({
    required this.type,
    required this.icon,
    required this.description,
    this.isExpanded = false,
  });

  final String type;
  final IconData icon;
  final String description;
  bool isExpanded;
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: ExpansionDemo());
  }
}

class ExpansionDemo extends StatefulWidget {
  const ExpansionDemo({super.key});

  @override
  State<ExpansionDemo> createState() => _ExpansionDemoState();
}

class _ExpansionDemoState extends State<ExpansionDemo> {
  // SLIDE 39: Expansion panel: the list of rooms
  final List<RoomType> _roomTypes = [
    RoomType(
      type: 'Double Room',
      icon: Icons.bed,
      description: 'Two guests, one double bed, city view. RM 180 per night.',
    ),
    RoomType(
      type: 'King Room',
      icon: Icons.king_bed,
      description: 'Two guests, one king bed, sea view. RM 240 per night.',
    ),
    RoomType(
      type: 'Family Room',
      icon: Icons.family_restroom,
      description: 'Four guests, two beds, living area. RM 260 per night.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ExpansionPanel Example')),
      body: SingleChildScrollView(
        // SLIDE 40: Expansion panel: build the list
        child: ExpansionPanelList(
          expansionCallback: (int index, bool isExpanded) {
            setState(() => _roomTypes[index].isExpanded = isExpanded);
          },
          children: _roomTypes.map<ExpansionPanel>((RoomType room) {
            return ExpansionPanel(
              isExpanded: room.isExpanded,
              canTapOnHeader: true,
              headerBuilder: (BuildContext context, bool isExpanded) {
                return ListTile(
                  leading: Icon(room.icon),
                  title: Text(room.type),
                );
              },
              body: ListTile(title: Text(room.description)),
            );
          }).toList(),
        ),
      ),
    );
  }
}
