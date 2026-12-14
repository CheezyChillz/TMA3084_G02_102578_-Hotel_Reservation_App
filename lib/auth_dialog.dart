import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'validators.dart';

typedef EmailPasswordHandler =
    Future<void> Function(String email, String password);

Future<void> showEmailAuthDialog(
  BuildContext context, {
  EmailPasswordHandler? signIn,
  EmailPasswordHandler? register,
}) async {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isRegister = false;
  bool loading = false;
  String? errorText;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          void safeSetModalState(void Function() fn) {
            if (dialogContext.mounted) {
              setModalState(fn);
            }
          }

          Future<void> submitAuth() async {
            if (!formKey.currentState!.validate()) return;
            safeSetModalState(() {
              loading = true;
              errorText = null;
            });

            try {
              final email = emailController.text.trim();
              final password = passwordController.text.trim();

              if (isRegister) {
                if (register != null) {
                  await register(email, password);
                } else {
                  await FirebaseAuth.instance.createUserWithEmailAndPassword(
                    email: email,
                    password: password,
                  );
                }
              } else {
                if (signIn != null) {
                  await signIn(email, password);
                } else {
                  await FirebaseAuth.instance.signInWithEmailAndPassword(
                    email: email,
                    password: password,
                  );
                }
              }

              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            } on FirebaseAuthException catch (e) {
              safeSetModalState(() {
                errorText = e.message ?? 'Authentication failed (${e.code}).';
                loading = false;
              });
            } catch (_) {
              safeSetModalState(() {
                errorText = 'Unexpected error while signing in.';
                loading = false;
              });
            }
          }

          return AlertDialog(
            scrollable: true,
            title: Text(isRegister ? 'Create Account' : 'Sign In'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: validateEmail,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Password must be at least 6 characters'
                        : null,
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: loading
                    ? null
                    : () => safeSetModalState(() => isRegister = !isRegister),
                child: Text(
                  isRegister
                      ? 'Have an account? Sign In'
                      : 'Need an account? Register',
                ),
              ),
              FilledButton(
                onPressed: loading ? null : submitAuth,
                child: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isRegister ? 'Register' : 'Sign In'),
              ),
            ],
          );
        },
      );
    },
  );
}
