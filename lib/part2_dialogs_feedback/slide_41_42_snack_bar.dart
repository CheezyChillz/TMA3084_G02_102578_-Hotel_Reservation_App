// ============================================================================
// SLIDES 41 and 42: SnackBar
//   Slide 41: SnackBar: showSnackBar and SnackBarAction (this whole file)
//   Slide 42: SnackBar: fixed and floating
// In the slides this example is the project snack_bar_widget (lib/main.dart).
// Needs Flutter 3.38 or newer (the persist property). Slide 42 compares fixed and floating.
// Run: press F5 and choose "Slides 41-42: SnackBar" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: SnackBarDemo());
  }
}

class SnackBarDemo extends StatefulWidget {
  const SnackBarDemo({super.key});

  @override
  State<SnackBarDemo> createState() => _SnackBarDemoState();
}

class _SnackBarDemoState extends State<SnackBarDemo> {
  String _status = 'Booking saved';

  // SLIDE 41: SnackBar: showSnackBar and SnackBarAction
  void _showSimple() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking saved')),
    );
  }

  // SLIDE 41 (continued)
  void _showWithAction() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Booking deleted'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
        persist: false,
        showCloseIcon: true,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(() => _status = 'Delete undone'),
        ),
      ),
    );
    setState(() => _status = 'Booking deleted');
  }

  // SLIDE 42: SnackBar: fixed and floating
  void _clearAll() {
    ScaffoldMessenger.of(context).clearSnackBars();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SnackBar Example')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: _showSimple,
              child: const Text('Show SnackBar'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _showWithAction,
              child: const Text('Show SnackBar with Undo'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _clearAll,
              child: const Text('Clear SnackBars'),
            ),
            const SizedBox(height: 16),
            Text('Status: $_status'),
          ],
        ),
      ),
    );
  }
}
