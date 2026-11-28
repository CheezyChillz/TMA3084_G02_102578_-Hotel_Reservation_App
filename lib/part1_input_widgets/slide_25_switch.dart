// ============================================================================
// SLIDE 25: Switch and SwitchListTile
//   Slide 25: Switch and SwitchListTile (this whole file)
// In the slides this example is the project switch_widget (lib/main.dart).
// Slide 26 (which input control to use) is a summary table with no code.
// Run: press F5 and choose "Slide 25: Switch" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: SwitchDemo());
  }
}

class SwitchDemo extends StatefulWidget {
  const SwitchDemo({super.key});

  @override
  State<SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<SwitchDemo> {
  bool _notifications = true;
  bool _breakfast = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Switch Example')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Switch(
                  value: _notifications,
                  onChanged: (bool value) =>
                      setState(() => _notifications = value),
                ),
                const SizedBox(width: 8),
                Text(_notifications ? 'Notifications on' : 'Notifications off'),
              ],
            ),
            SwitchListTile(
              title: const Text('Include breakfast'),
              subtitle: const Text('Added to each night of the stay'),
              value: _breakfast,
              onChanged: (bool value) => setState(() => _breakfast = value),
            ),
          ],
        ),
      ),
    );
  }
}
