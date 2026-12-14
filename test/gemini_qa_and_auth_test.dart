import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app_102578/ai_service.dart';
import 'package:hotel_reservation_app_102578/auth_dialog.dart';
import 'package:hotel_reservation_app_102578/gemini_qa_page.dart';

class _FakeAiService implements AiService {
  _FakeAiService({this.reply = 'Pack light clothes and an umbrella.', this.shouldThrow = false});

  final String reply;
  final bool shouldThrow;

  @override
  Future<String> ask(String prompt) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (shouldThrow) {
      throw AiException('Service unavailable');
    }
    return reply;
  }
}

void main() {
  group('GeminiQaPage', () {
    testWidgets('shows validation error when asking with empty prompt', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: GeminiQaPage(service: _FakeAiService())),
      );
      await tester.pump();

      await tester.tap(find.text('Ask'));
      await tester.pump();

      expect(find.text('Please type a question before tapping Ask.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('submits prompt and renders answer from AiService', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: GeminiQaPage(service: _FakeAiService(reply: 'Check-in starts at 3 PM.')),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'What time is check-in?');
      await tester.tap(find.text('Ask'));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Check-in starts at 3 PM.'), findsOneWidget);
    });

    testWidgets('shows AiException message on failure', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: GeminiQaPage(service: _FakeAiService(shouldThrow: true)),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'Any rooms?');
      await tester.tap(find.text('Ask'));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Service unavailable'), findsOneWidget);
    });
  });

  group('showEmailAuthDialog', () {
    testWidgets('opens dialog, validates inputs, switches to register, and signs in', (tester) async {
      String? signedInEmail;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showEmailAuthDialog(
                  context,
                  signIn: (email, password) async {
                    signedInEmail = email;
                  },
                ),
                child: const Text('Open Auth'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Auth'));
      await tester.pumpAndSettle();

      expect(find.text('Sign In'), findsWidgets);

      // Trigger validation errors on empty form
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pump();

      // Switch to Register mode
      await tester.tap(find.text('Need an account? Register'));
      await tester.pump();
      expect(find.text('Create Account'), findsOneWidget);

      // Switch back to Sign In and submit valid credentials
      await tester.tap(find.text('Have an account? Sign In'));
      await tester.pump();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'guest@example.com');
      await tester.enterText(fields.at(1), 'secret123');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(signedInEmail, 'guest@example.com');
    });
  });
}