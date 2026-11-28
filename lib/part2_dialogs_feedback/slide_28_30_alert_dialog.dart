// ============================================================================
// SLIDES 28 to 30: AlertDialog
//   Slide 28: AlertDialog (introduction)
//   Slide 29: AlertDialog: title, content, and actions (the builder part)
//   Slide 30: AlertDialog: showDialog and the answer
// In the slides this example is the project alert_dialog_widget (lib/main.dart).
// Slide 28 is the introduction. Slide 29 shows the builder. Slide 30 shows _askTerms and the answer.
// Run: press F5 and choose "Slides 28-30: AlertDialog" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: AlertDemo());
  }
}

class AlertDemo extends StatefulWidget {
  const AlertDemo({super.key});

  @override
  State<AlertDemo> createState() => _AlertDemoState();
}

class _AlertDemoState extends State<AlertDemo> {
  String _answer = 'No answer yet';

  // SLIDE 30: AlertDialog: showDialog and the answer
  Future<void> _askTerms() async {
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        // SLIDE 29: AlertDialog: title, content, and actions
        return AlertDialog(
          title: const Text('Terms and Conditions'),
          content: const Text('Do you agree to the terms of this booking?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'no'),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'yes'),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    setState(() => _answer = result ?? 'closed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AlertDialog Example')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: _askTerms,
              child: const Text('Agree T&C'),
            ),
            const SizedBox(height: 16),
            Text('Answer: $_answer'),
          ],
        ),
      ),
    );
  }
}
