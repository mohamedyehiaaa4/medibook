import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';
import '../utils/validators.dart';
import 'appointments_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  final int doctorId;
  final String doctorName;
  final String city;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  final _patientController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _patientController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
    });

    try {
      final services = ServiceScope.of(context);
      final email = services.auth.currentEmail ?? '';

      final appointment = Appointment(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        patientName: _patientController.text.trim(),
        phone: _phoneController.text.trim(),
        date: _dateController.text,
        time: _timeController.text,
        userEmail: email,
      );

      await services.store.insert(appointment);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Booking saved')));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to save booking: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (picked == null) return;
    _dateController.text =
        '${picked.year}-${_two(picked.month)}-${_two(picked.day)}';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null) return;
    _timeController.text = '${_two(picked.hour)}:${_two(picked.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: ListView(
        padding: pagePadding,
        children: [
          Card(
            key: K.bookingDoctorCard,
            color: const Color(0xFFE0F2F1), 
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.doctorName, style: nameStyle),
                  const SizedBox(height: 4),
                  Text(widget.city, style: secondaryStyle),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  key: K.patientName,
                  controller: _patientController,
                  decoration: const InputDecoration(
                    labelText: 'Patient name',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: validatePatientName,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: K.phone,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    prefixIcon: Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: validatePhone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: K.date,
                  controller: _dateController,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: validateDate,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: K.time,
                  controller: _timeController,
                  readOnly: true,
                  onTap: _pickTime,
                  decoration: const InputDecoration(
                    labelText: 'Time',
                    prefixIcon: Icon(Icons.access_time_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: validateTime,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  key: K.confirm,
                  onPressed: _saving ? null : _confirmBooking,
                  child: _saving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Confirm booking'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
