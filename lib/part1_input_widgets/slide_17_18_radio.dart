// ============================================================================
// SLIDES 17 and 18: Radio
//   Slide 17: Radio: RadioGroup and RadioListTile (this whole file)
//   Slide 18: Radio: the API before and after Flutter 3.35 (the comment above RadioGroup)
// In the slides this example is the project checkbox_radio_widget (replace main.dart for the radio demo) (lib/main.dart).
// Needs Flutter 3.35 or newer (RadioGroup). Slide 18 explains the change.
// Run: press F5 and choose "Slides 17-18: Radio" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

enum Genders { male, female, unspecified }

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: RadioDemo());
  }
}

class RadioDemo extends StatefulWidget {
  const RadioDemo({super.key});

  @override
  State<RadioDemo> createState() => _RadioDemoState();
}

class _RadioDemoState extends State<RadioDemo> {
  Genders _gender = Genders.male;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Radio Example')),
      body: Column(
        children: [
          // SLIDE 18: AFTER (current, Flutter 3.35 and newer): RadioGroup holds groupValue and onChanged once,
          //           and each RadioListTile only has its own value.
          // SLIDE 18: BEFORE (deprecated): every tile repeated groupValue and onChanged, like this:
          //             RadioListTile<Genders>(
          //               title: Text('Male'),
          //               value: Genders.male,
          //               groupValue: _gender,
          //               onChanged: (v) => setState(...),
          //             ),
          RadioGroup<Genders>(
            groupValue: _gender,
            onChanged: (Genders? value) => setState(() => _gender = value!),
            child: const Column(
              children: [
                RadioListTile<Genders>(
                  title: Text('Male'),
                  value: Genders.male,
                ),
                RadioListTile<Genders>(
                  title: Text('Female'),
                  value: Genders.female,
                ),
                RadioListTile<Genders>(
                  title: Text('Prefer not to say'),
                  value: Genders.unspecified,
                ),
              ],
            ),
          ),
          Text('Selected: ${_gender.name}'),
        ],
      ),
    );
  }
}
