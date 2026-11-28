// ============================================================================
// MENU: lists every slide demo of Lesson 08 (slides 7 to 42). Tap a row to run that demo.
// Run this file with F5 and choose "Menu: all slide demos".
// To come back to this menu press hot restart (Ctrl+Shift+F5).
// To run one demo directly, pick it in the Run and Debug list and press F5.
// The comment at the top of each demo file says which slides it belongs to.
// The Hotel Reservation App (slides 61 to 88) is a separate project in the
// folder hotel_reservation_app, because it has its own tests and its own CI file.
// ============================================================================

import 'package:flutter/material.dart';

import 'part1_input_widgets/slide_07_10_text_field.dart' as s07_10;
import 'part1_input_widgets/form_demo/slide_11_14_form.dart' as s11_14;
import 'part1_input_widgets/slide_15_16_checkbox.dart' as s15_16;
import 'part1_input_widgets/slide_17_18_radio.dart' as s17_18;
import 'part1_input_widgets/slide_19_segmented_button.dart' as s19;
import 'part1_input_widgets/slide_20_22_date_time_picker.dart' as s20_22;
import 'part1_input_widgets/slide_23_24_slider.dart' as s23_24;
import 'part1_input_widgets/slide_25_switch.dart' as s25;
import 'part2_dialogs_feedback/slide_28_30_alert_dialog.dart' as s28_30;
import 'part2_dialogs_feedback/slide_31_32_cupertino_dialog.dart' as s31_32;
import 'part2_dialogs_feedback/slide_33_36_bottom_sheets.dart' as s33_36;
import 'part2_dialogs_feedback/slide_37_40_expansion_panel.dart' as s37_40;
import 'part2_dialogs_feedback/slide_41_42_snack_bar.dart' as s41_42;

void main() => runApp(const MenuApp());

/// One row in the menu: the slide numbers, a title, and the demo's main function.
class SlideDemo {
  const SlideDemo(this.slides, this.title, this.run);

  final String slides;
  final String title;
  final VoidCallback run;
}

class DemoGroup {
  const DemoGroup(this.title, this.demos);

  final String title;
  final List<SlideDemo> demos;
}

final List<DemoGroup> demoGroups = [
  DemoGroup('Part 1: Input widgets (slides 7 to 26)', [
    SlideDemo('Slides 7 to 10', 'TextField: controller, decoration, keyboard, password', s07_10.main),
    SlideDemo('Slides 11 to 14', 'Form and TextFormField validation', s11_14.main),
    SlideDemo('Slides 15 and 16', 'Checkbox: CheckboxListTile, a list of bool, a Map', s15_16.main),
    SlideDemo('Slides 17 and 18', 'Radio: RadioGroup and RadioListTile', s17_18.main),
    SlideDemo('Slide 19', 'SegmentedButton: choose one or many', s19.main),
    SlideDemo('Slides 20 to 22', 'Date picker and Time picker', s20_22.main),
    SlideDemo('Slides 23 and 24', 'Slider and RangeSlider', s23_24.main),
    SlideDemo('Slide 25', 'Switch and SwitchListTile', s25.main),
  ]),
  DemoGroup('Part 2: Dialogs and feedback (slides 28 to 42)', [
    SlideDemo('Slides 28 to 30', 'AlertDialog: title, content, actions, the answer', s28_30.main),
    SlideDemo('Slides 31 and 32', 'CupertinoAlertDialog (iOS style)', s31_32.main),
    SlideDemo('Slides 33 to 36', 'Bottom sheets: modal and persistent', s33_36.main),
    SlideDemo('Slides 37 to 40', 'ExpansionPanelList: the rooms', s37_40.main),
    SlideDemo('Slides 41 and 42', 'SnackBar: showSnackBar, action, floating', s41_42.main),
  ]),
];

class MenuApp extends StatelessWidget {
  const MenuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 06 Lesson 08',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const MenuPage(),
    );
  }
}

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 06 Lesson 08: slide demos'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Tap a row to run that demo'),
            subtitle: Text('Hot restart (Ctrl+Shift+F5) comes back to this menu'),
          ),
          for (final DemoGroup group in demoGroups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Text(
                group.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final SlideDemo demo in group.demos)
              ListTile(
                title: Text(demo.title),
                subtitle: Text(demo.slides),
                trailing: const Icon(Icons.play_arrow),
                onTap: demo.run,
              ),
          ],
          const ListTile(
            leading: Icon(Icons.folder_open),
            title: Text('Part 3 (testing and CI) and Part 4 (Lab 6.1) are in hotel_reservation_app'),
            subtitle: Text('Open README.md for the slide-to-file table'),
          ),
        ],
      ),
    );
  }
}
