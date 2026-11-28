// ============================================================================
// SLIDES 7 to 10: TextField
//   Slide 7: TextField widget (this whole file)
//   Slide 8: TextField: the controller
//   Slide 9: TextField: decoration, keyboard, and callbacks
//   Slide 10: TextField: multiline and password
// In the slides this example is the project text_field_widget (lib/main.dart).
// Slide 7 is the full file. Slides 8, 9 and 10 each show one part of it.
// Open the Debug Console (Ctrl+Shift+Y) to see the debugPrint output.
// Run: press F5 and choose "Slides 7-10: TextField" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: TextFieldDemo());
  }
}

class TextFieldDemo extends StatefulWidget {
  const TextFieldDemo({super.key});

  @override
  State<TextFieldDemo> createState() => _TextFieldDemoState();
}

class _TextFieldDemoState extends State<TextFieldDemo> {
  // SLIDE 8: TextField: the controller
  late final TextEditingController _nameController;
  String _typed = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  // SLIDE 8 (continued)
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TextField Example')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // SLIDE 9: TextField: decoration, keyboard, and callbacks
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                icon: Icon(Icons.person),
                labelText: 'Name',
                hintText: 'Enter your full name',
              ),
              keyboardType: TextInputType.name,
              onChanged: (value) => setState(() => _typed = value),
              onSubmitted: (value) => debugPrint('Submitted: $value'),
            ),
            const SizedBox(height: 16),
            // SLIDE 10: TextField: multiline and password
            const TextField(
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Message',
              ),
              keyboardType: TextInputType.multiline,
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            const TextField(
              obscureText: true,
              maxLength: 12,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Password',
              ),
            ),
            const SizedBox(height: 8),
            Text('Typed so far: $_typed'),
            TextButton(
              onPressed: () {
                _nameController.clear();
                setState(() => _typed = '');
              },
              child: const Text('Clear name'),
            ),
          ],
        ),
      ),
    );
  }
}
