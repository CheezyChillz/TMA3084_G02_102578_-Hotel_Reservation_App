import 'package:flutter/material.dart';
import 'booking_form_page.dart';

void main() {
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