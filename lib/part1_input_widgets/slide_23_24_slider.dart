// ============================================================================
// SLIDES 23 and 24: Slider and RangeSlider
//   Slide 23: Slider widget (this whole file)
//   Slide 24: RangeSlider widget
// In the slides this example is the project slider_widget (lib/main.dart).
// Slide 23 is the full file. Slide 24 shows the RangeSlider half.
// Run: press F5 and choose "Slides 23-24: Slider" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: SliderDemo());
  }
}

class SliderDemo extends StatefulWidget {
  const SliderDemo({super.key});

  @override
  State<SliderDemo> createState() => _SliderDemoState();
}

class _SliderDemoState extends State<SliderDemo> {
  double _guests = 2;
  RangeValues _budget = const RangeValues(100, 300);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Slider Example')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Guests: ${_guests.round()}'),
            Slider(
              value: _guests,
              min: 1,
              max: 10,
              divisions: 9,
              label: _guests.round().toString(),
              onChanged: (double value) => setState(() => _guests = value),
            ),
            const SizedBox(height: 24),
            // SLIDE 24: RangeSlider widget
            Text('Budget: RM ${_budget.start.round()} to '
                'RM ${_budget.end.round()}'),
            RangeSlider(
              values: _budget,
              min: 0,
              max: 500,
              divisions: 10,
              labels: RangeLabels(
                'RM ${_budget.start.round()}',
                'RM ${_budget.end.round()}',
              ),
              onChanged: (RangeValues values) =>
                  setState(() => _budget = values),
            ),
          ],
        ),
      ),
    );
  }
}
