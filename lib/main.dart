import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'booking_form_page.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: AndroidDebugProvider(),
      providerApple: AppleDebugProvider(),
    );
  }
  // The .env file only overrides optional map settings. Do not prevent the
  // booking form from starting if the asset is unavailable (e.g. on web).
  await dotenv.load(fileName: ".env", isOptional: true);
  runApp(const HotelReservationApp());
}

class HotelReservationApp extends StatelessWidget {
  const HotelReservationApp({super.key});

  @override
  Widget build(BuildContext context) {
    const slatePrimary = Color(0xFF1E293B);
    const amberAccent = Color(0xFFEA580C);
    const warmCream = Color(0xFFFFFBEB);

    final scheme = ColorScheme.fromSeed(
      seedColor: amberAccent,
      primary: slatePrimary,
      onPrimary: Colors.white,
      secondary: amberAccent,
      onSecondary: Colors.white,
      surface: warmCream,
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Hotel Reservation App',
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        scaffoldBackgroundColor: warmCream,
        appBarTheme: const AppBarTheme(
          backgroundColor: slatePrimary,
          foregroundColor: Colors.white,
          elevation: 2,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 3,
          color: Colors.white,
          shadowColor: slatePrimary.withValues(alpha: 0.18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFFDE68A), width: 1.5),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: amberAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
      home: const BookingFormPage(),
    );
  }
}
