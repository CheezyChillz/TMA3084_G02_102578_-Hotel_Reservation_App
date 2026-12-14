import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth_dialog.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';
import 'gemini_qa_page.dart';
import 'hotel_map_screen.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    this.accountAction,
    this.reservationHandler,
  });

  /// Optional overrides used by widget tests or alternate app shells.
  final Widget? accountAction;
  final Future<void> Function()? reservationHandler;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  bool _saving = false;
  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    if (_saving) return;
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final checkInDate = _checkIn!;
    final checkInText = MaterialLocalizations.of(
      context,
    ).formatShortDate(checkInDate);

    final reservationHandler = widget.reservationHandler;
    if (reservationHandler != null) {
      setState(() => _saving = true);
      try {
        await reservationHandler();
        if (mounted) _openRoomList(checkInText);
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in first before making a reservation.'),
        ),
      );
      await showEmailAuthDialog(context);
      return;
    }

    setState(() => _saving = true);
    final guest = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    try {
      await FirebaseFirestore.instance.collection('reservations').add({
        'guestName': guest,
        'phoneNumber': phone,
        'checkInDate': Timestamp.fromDate(checkInDate),
        'checkInLabel': checkInText,
        'guests': _guests.round(),
        'roomType': _room.name,
        'breakfastIncluded': _breakfast,
        'policyAccepted': _accepted,
        'userId': user.uid,
        'userEmail': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1E293B),
          behavior: SnackBarBehavior.floating,
          content: Text('Booking saved for $guest'),
        ),
      );

      _openRoomList(checkInText);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save reservation: ${e.message ?? e.code}'),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openRoomList(String checkInText) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  String get _roomLabel {
    switch (_room) {
      case RoomPreference.single:
        return 'Single Suite selected';
      case RoomPreference.double:
        return 'Double Deluxe selected';
      case RoomPreference.family:
        return 'Family Residence selected';
    }
  }

  @override
  Widget build(BuildContext context) {
    final errorStyle = const TextStyle(
      color: Color(0xFFB91C1C),
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFEA580C), width: 1.5),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Room'),
        actions: [
          IconButton(
            tooltip: 'Gemini Q&A',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const GeminiQaPage()),
              );
            },
          ),
          IconButton(
            tooltip: 'Open hotel map',
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HotelMapScreen()),
              );
            },
          ),
          if (widget.accountAction != null)
            widget.accountAction!
          else
            StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                final user = snapshot.data;
                if (user == null) {
                  return TextButton(
                    onPressed: () => showEmailAuthDialog(context),
                    child: const Text(
                      'Sign In',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }
                return IconButton(
                  tooltip: 'Sign out (${user.email ?? user.uid})',
                  icon: const Icon(Icons.logout),
                  onPressed: () => FirebaseAuth.instance.signOut(),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Guest name',
                          prefixIcon: const Icon(
                            Icons.person_outline,
                            color: Color(0xFFEA580C),
                          ),
                          enabledBorder: fieldBorder,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF1E293B),
                              width: 2,
                            ),
                          ),
                          border: fieldBorder,
                        ),
                        validator: validateName,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Phone number',
                          prefixIcon: const Icon(
                            Icons.phone_iphone,
                            color: Color(0xFFEA580C),
                          ),
                          enabledBorder: fieldBorder,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF1E293B),
                              width: 2,
                            ),
                          ),
                          border: fieldBorder,
                        ),
                        validator: validatePhone,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1E293B),
                          side: const BorderSide(
                            color: Color(0xFFEA580C),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _pickDate,
                        icon: const Icon(
                          Icons.calendar_month,
                          color: Color(0xFFEA580C),
                        ),
                        label: Text(
                          _checkIn == null
                              ? 'Choose check-in date'
                              : MaterialLocalizations.of(
                                  context,
                                ).formatShortDate(_checkIn!),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SizeTransition(
                            sizeFactor: animation,
                            child: child,
                          ),
                        ),
                        child: _dateError == null
                            ? const SizedBox.shrink()
                            : Padding(
                                key: ValueKey(_dateError),
                                padding: const EdgeInsets.only(
                                  top: 8,
                                  left: 12,
                                ),
                                child: Text(_dateError!, style: errorStyle),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Guests: ${_guests.round()}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      Slider(
                        value: _guests,
                        min: 1,
                        max: 6,
                        divisions: 5,
                        activeColor: const Color(0xFFEA580C),
                        label: _guests.round().toString(),
                        onChanged: (double value) =>
                            setState(() => _guests = value),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<RoomPreference>(
                        style: SegmentedButton.styleFrom(
                          selectedBackgroundColor: const Color(0xFFEA580C),
                          selectedForegroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1E293B),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: RoomPreference.single,
                            label: Text('Single'),
                            icon: Icon(Icons.single_bed),
                          ),
                          ButtonSegment(
                            value: RoomPreference.double,
                            label: Text('Double'),
                            icon: Icon(Icons.bed),
                          ),
                          ButtonSegment(
                            value: RoomPreference.family,
                            label: Text('Family'),
                            icon: Icon(Icons.family_restroom),
                          ),
                        ],
                        selected: {_room},
                        onSelectionChanged: (Set<RoomPreference> next) =>
                            setState(() => _room = next.first),
                      ),
                      const SizedBox(height: 10),
                      AnimatedScale(
                        scale: 1.0,
                        duration: const Duration(milliseconds: 250),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Text(
                            _roomLabel,
                            key: ValueKey(_room),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFEA580C),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        activeTrackColor: const Color(0xFFEA580C),
                        title: const Text(
                          'Include breakfast',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        value: _breakfast,
                        onChanged: (bool value) =>
                            setState(() => _breakfast = value),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.only(top: 6),
                        padding: EdgeInsets.all(_breakfast ? 16 : 10),
                        decoration: BoxDecoration(
                          color: _breakfast
                              ? const Color(0xFFFFEDD5)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _breakfast
                                ? const Color(0xFFEA580C)
                                : const Color(0xFFCBD5E1),
                            width: _breakfast ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _breakfast
                                  ? Icons.free_breakfast
                                  : Icons.no_meals_outlined,
                              color: _breakfast
                                  ? const Color(0xFFEA580C)
                                  : const Color(0xFF64748B),
                              size: _breakfast ? 26 : 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _breakfast
                                    ? 'Morning buffet & coffee included!'
                                    : 'Room-only booking selected',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _breakfast
                                      ? const Color(0xFF9A3412)
                                      : const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CheckboxListTile(
                        activeColor: const Color(0xFFEA580C),
                        title: const Text('I accept the hotel policy'),
                        value: _accepted,
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (bool? value) {
                          setState(() {
                            _accepted = value ?? false;
                            _policyError = null;
                          });
                        },
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SizeTransition(
                            sizeFactor: animation,
                            child: child,
                          ),
                        ),
                        child: _policyError == null
                            ? const SizedBox.shrink()
                            : Padding(
                                key: ValueKey(_policyError),
                                padding: const EdgeInsets.only(
                                  left: 12,
                                  bottom: 10,
                                ),
                                child: Text(_policyError!, style: errorStyle),
                              ),
                      ),
                      const SizedBox(height: 6),
                      FilledButton.icon(
                        onPressed: _saving ? null : _submit,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: Text(_saving ? 'Saving...' : 'Reserve'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
