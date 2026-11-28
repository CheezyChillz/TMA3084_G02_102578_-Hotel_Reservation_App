// ============================================================================
// SLIDES 33 to 36: Bottom sheets (modal and persistent)
//   Slide 33: Modal and persistent bottom sheets (introduction)
//   Slide 34: Modal bottom sheet: showModalBottomSheet
//   Slide 35: Modal bottom sheet: the content
//   Slide 36: Persistent bottom sheet
// In the slides this example is the project bottom_sheet_widget (lib/main.dart).
// Slide 33 is the introduction. Slides 34 and 35 are the modal sheet. Slide 36 is the persistent sheet.
// Run: press F5 and choose "Slides 33-36: Bottom sheets" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: BottomSheetDemo());
  }
}

class BottomSheetDemo extends StatefulWidget {
  const BottomSheetDemo({super.key});

  @override
  State<BottomSheetDemo> createState() => _BottomSheetDemoState();
}

class _BottomSheetDemoState extends State<BottomSheetDemo> {
  // SLIDE 36: Persistent bottom sheet
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // SLIDE 34: Modal bottom sheet: showModalBottomSheet
  void _openModalSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SizedBox(
            height: 300,
            // SLIDE 35: Modal bottom sheet: the content
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Modal Bottom Sheet'),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: TextField(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Special request',
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // SLIDE 36 (continued)
  void _openPersistentSheet() {
    _scaffoldKey.currentState?.showBottomSheet((BuildContext sheetContext) {
      return Container(
        height: 200,
        width: double.infinity,
        color: Colors.deepPurple.shade50,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Persistent Bottom Sheet'),
            TextButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: const Text('Bottom Sheets')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: _openModalSheet,
              child: const Text('Show modal sheet'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _openPersistentSheet,
              child: const Text('Show persistent sheet'),
            ),
          ],
        ),
      ),
    );
  }
}
