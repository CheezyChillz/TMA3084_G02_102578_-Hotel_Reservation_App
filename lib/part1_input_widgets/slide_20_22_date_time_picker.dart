// ============================================================================
// SLIDES 20 to 22: Date picker and Time picker
//   Slide 20: Date picker: showDatePicker (this whole file)
//   Slide 21: Time picker: showTimePicker
//   Slide 22: Pickers: the Future, await, and null
// In the slides this example is the project date_time_picker_widget (lib/main.dart).
// Slide 20 is the full file. Slide 21 shows the time picker part. Slide 22 explains Future, await and null.
// Run: press F5 and choose "Slides 20-22: Date and Time pickers" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: PickerDemo());
  }
}

class PickerDemo extends StatefulWidget {
  const PickerDemo({super.key});

  @override
  State<PickerDemo> createState() => _PickerDemoState();
}

class _PickerDemoState extends State<PickerDemo> {
  DateTime? _date;
  TimeOfDay? _time;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    // SLIDE 22: showDatePicker returns Future<DateTime?>. await waits for the answer.
    //           The answer is null when the user cancels, so the code checks for null.
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() => _date = picked);
  }

  // SLIDE 21: Time picker: showTimePicker
  Future<void> _pickTime() async {
    // SLIDE 22: showTimePicker returns Future<TimeOfDay?>, and it can also be null.
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (!mounted || picked == null) return;
    setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final date = _date;
    final time = _time;
    return Scaffold(
      appBar: AppBar(title: const Text('Date and Time Picker')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilledButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month),
              label: const Text('Pick a date'),
            ),
            Text(
              date == null
                  ? 'No date chosen'
                  : 'Date: ${date.day}/${date.month}/${date.year}',
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.access_time),
              label: const Text('Pick a time'),
            ),
            // SLIDE 21 (continued)
            Text(
              time == null ? 'No time chosen' : 'Time: ${time.format(context)}',
            ),
          ],
        ),
      ),
    );
  }
}
