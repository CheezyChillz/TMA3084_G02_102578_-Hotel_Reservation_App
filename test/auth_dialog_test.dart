import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app_102578/auth_dialog.dart';

Future<void> openAuthDialog(
  WidgetTester tester, {
  EmailPasswordHandler? signIn,
  EmailPasswordHandler? register,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showEmailAuthDialog(
              context,
              signIn: signIn,
              register: register,
            ),
            child: const Text('Open auth'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open auth'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'validates empty and malformed credentials without calling auth',
    (tester) async {
      var called = false;
      await openAuthDialog(tester, signIn: (_, _) async => called = true);

      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pump();
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(
        find.text('Password must be at least 6 characters'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
      await tester.enterText(find.byType(TextFormField).last, '123');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pump();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(called, isFalse);
    },
  );

  testWidgets(
    'sign-in callback receives trimmed values and closes the dialog',
    (tester) async {
      String? receivedEmail;
      String? receivedPassword;
      await openAuthDialog(
        tester,
        signIn: (email, password) async {
          receivedEmail = email;
          receivedPassword = password;
        },
      );

      await tester.enterText(
        find.byType(TextFormField).first,
        ' guest@mail.com ',
      );
      await tester.enterText(find.byType(TextFormField).last, ' secret1 ');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(receivedEmail, 'guest@mail.com');
      expect(receivedPassword, 'secret1');
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets('register mode uses the register callback', (tester) async {
    String? registeredEmail;
    await openAuthDialog(
      tester,
      register: (email, _) async => registeredEmail = email,
    );

    await tester.tap(find.text('Need an account? Register'));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'new@mail.com');
    await tester.enterText(find.byType(TextFormField).last, 'secret1');
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(registeredEmail, 'new@mail.com');
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('auth errors remain visible and allow retry', (tester) async {
    var attempts = 0;
    await openAuthDialog(
      tester,
      signIn: (_, _) async {
        attempts++;
        if (attempts == 1) {
          throw FirebaseAuthException(
            code: 'invalid-credential',
            message: 'Check your credentials',
          );
        }
      },
    );
    await tester.enterText(find.byType(TextFormField).first, 'a@mail.com');
    await tester.enterText(find.byType(TextFormField).last, 'secret1');

    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Check your credentials'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('unexpected auth error is shown without exposing internals', (
    tester,
  ) async {
    await openAuthDialog(
      tester,
      signIn: (_, _) async => throw StateError('private backend detail'),
    );
    await tester.enterText(find.byType(TextFormField).first, 'a@mail.com');
    await tester.enterText(find.byType(TextFormField).last, 'secret1');

    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Unexpected error while signing in.'), findsOneWidget);
    expect(find.text('private backend detail'), findsNothing);
  });

  testWidgets('shows a loading indicator while auth is pending', (
    tester,
  ) async {
    final completer = Completer<void>();
    await openAuthDialog(tester, signIn: (_, _) => completer.future);
    await tester.enterText(find.byType(TextFormField).first, 'a@mail.com');
    await tester.enterText(find.byType(TextFormField).last, 'secret1');

    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    completer.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
