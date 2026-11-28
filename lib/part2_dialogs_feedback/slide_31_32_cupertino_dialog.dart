// ============================================================================
// SLIDES 31 and 32: CupertinoAlertDialog
//   Slide 31: CupertinoAlertDialog (this whole file)
//   Slide 32: Material and Cupertino dialogs side by side
// In the slides this example is the project cupertino_dialog_widget (lib/main.dart).
// Slide 31 is the full file. Slide 32 compares the Material and Cupertino dialogs side by side.
// Run: press F5 and choose "Slides 31-32: CupertinoAlertDialog" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: CupertinoDialogDemo());
  }
}

class CupertinoDialogDemo extends StatefulWidget {
  const CupertinoDialogDemo({super.key});

  @override
  State<CupertinoDialogDemo> createState() => _CupertinoDialogDemoState();
}

class _CupertinoDialogDemoState extends State<CupertinoDialogDemo> {
  String _status = 'Booking is active';

  Future<void> _confirmDelete() async {
    final deleted = await showCupertinoDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return CupertinoAlertDialog(
          title: const Text('Delete booking?'),
          content: const Text('This action cannot be undone.'),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    setState(() {
      _status = deleted == true ? 'Booking deleted' : 'Booking kept';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CupertinoAlertDialog')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: _confirmDelete,
              child: const Text('Delete booking'),
            ),
            const SizedBox(height: 16),
            Text(_status),
          ],
        ),
      ),
    );
  }
}
