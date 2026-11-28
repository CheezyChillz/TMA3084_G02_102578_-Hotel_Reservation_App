// ============================================================================
// SLIDES 12 and 63: validators.dart (plain validation functions)
//   Slide 12: Validators are plain functions (line by line)
//   Slide 63: validators.dart: pure functions
// Each function returns null when the value is valid, or the message to show.
// validateEmail is used by the Form example (slides 11 to 14).
// validateCheckIn and validateAgreement are used by the Hotel app (slides 66 and 70).
// ============================================================================

// SLIDE 12 and 63: validateName
String? validateName(String? value) {
  // SLIDE 63, marker 1: value?.trim() removes spaces; ?? '' turns null into empty text
  final name = value?.trim() ?? '';
  // SLIDE 63, marker 2: name.isEmpty is the "required" check
  if (name.isEmpty) return 'Please enter your name';
  // SLIDE 63, marker 3: name.length < 3 is the "too short" check
  if (name.length < 3) return 'Name must have at least 3 characters';
  return null;
}

// SLIDE 12: validateEmail
String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Please enter your email';
  final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!pattern.hasMatch(email)) return 'Enter a valid email address';
  return null;
}

// SLIDE 12 and 63: validatePhone
String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return 'Please enter your phone number';
  // SLIDE 63, marker 4: \d{10,11} means 10 or 11 digits and nothing else
  if (!RegExp(r'^\d{10,11}$').hasMatch(phone)) {
    return 'Use 10 or 11 digits, numbers only';
  }
  return null;
}

// SLIDE 12 and 63: validateCheckIn (a date is not text, so it has its own function)
String? validateCheckIn(DateTime? date) {
  if (date == null) return 'Choose a check-in date';
  return null;
}

// SLIDE 12 and 63: validateAgreement (a checkbox is a bool)
String? validateAgreement(bool accepted) {
  if (!accepted) return 'Please accept the hotel policy';
  return null;
}
