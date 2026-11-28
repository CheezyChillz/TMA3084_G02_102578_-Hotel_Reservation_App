// ============================================================================
// SLIDES 15 and 16: Checkbox
//   Slide 15: Checkbox: CheckboxListTile and a list of bool (this whole file)
//   Slide 16: Checkbox: a Map and a loop
// In the slides this example is the project checkbox_radio_widget (lib/main.dart).
// Slide 15 is the full file. Slide 16 shows two pieces of it (the Map and the loop).
// Run: press F5 and choose "Slides 15-16: Checkbox" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: CheckboxDemo());
  }
}

class CheckboxDemo extends StatefulWidget {
  const CheckboxDemo({super.key});

  @override
  State<CheckboxDemo> createState() => _CheckboxDemoState();
}

class _CheckboxDemoState extends State<CheckboxDemo> {
  // Method 1: one bool for each checkbox
  List<bool> isChecked = [false, false, false];

  // Method 2: a Map from the label to its checked state
  // SLIDE 16: Checkbox: a Map and a loop
  Map<String, bool> subjects = {
    'Mobile Programming': false,
    'Software Engineering': false,
    'Database': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkbox Example')),
      body: ListView(
        children: [
          CheckboxListTile(
            title: const Text('Flutter'),
            value: isChecked[0],
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (bool? value) => setState(() => isChecked[0] = value!),
          ),
          CheckboxListTile(
            title: const Text('Dart'),
            value: isChecked[1],
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (bool? value) => setState(() => isChecked[1] = value!),
          ),
          CheckboxListTile(
            title: const Text('Firebase'),
            value: isChecked[2],
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (bool? value) => setState(() => isChecked[2] = value!),
          ),
          const Divider(),
          // SLIDE 16 (continued)
          ...subjects.keys.map(
            (String name) => CheckboxListTile(
              title: Text(name),
              value: subjects[name],
              onChanged: (bool? value) =>
                  setState(() => subjects[name] = value ?? false),
            ),
          ),
        ],
      ),
    );
  }
}
