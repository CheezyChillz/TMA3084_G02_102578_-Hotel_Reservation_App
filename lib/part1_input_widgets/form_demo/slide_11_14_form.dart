// ============================================================================
// SLIDES 11 to 14: Form and TextFormField
//   Slide 11: Form and TextFormField (introduction)
//   Slide 12: Validators are plain functions (validators.dart)
//   Slide 13: Form: key, fields, and submit (this whole file)
//   Slide 14: Form: what the user sees (run the app)
// In the slides this example is the project form_validation_widget (lib/main.dart).
// Slide 12 is validators.dart in this same folder (this file imports it).
// Slide 13 is this file. Slide 14 shows how the running form looks.
// Run: press F5 and choose "Slides 11-14: Form and validation" in the Run and Debug list, or use the menu.
// ============================================================================

import 'package:flutter/material.dart';
import 'validators.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: SignUpPage());
  }
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  String _result = '';

  void _submit() {
    final isValid = _formKey.currentState!.validate();
    setState(() {
      _result = isValid ? 'Form is valid' : 'Fix the errors above';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form Validation')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: validatePhone,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _submit, child: const Text('Submit')),
              const SizedBox(height: 12),
              Text(_result),
            ],
          ),
        ),
      ),
    );
  }
}
