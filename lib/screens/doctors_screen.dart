import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/doctor.dart';
import 'appointments_screen.dart';
import 'booking_screen.dart';
import 'login_screen.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  List<Doctor> _doctors = [];
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    try {
      final doctors = await ServiceScope.of(context).api.fetchDoctors();
      if (!mounted) return;
      setState(() {
        _doctors = doctors;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    await ServiceScope.of(context).auth.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openAppointments() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
  );

  void _openBooking(Doctor doctor) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => BookingScreen(doctor: doctor)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctors'),
        actions: [
          IconButton(
            key: K.openAppointments,
            icon: const Icon(Icons.calendar_month),
            tooltip: 'My appointments',
            onPressed: _openAppointments,
          ),
          IconButton(
            key: K.logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: _logout,
          ),
        ],
      ),
    );
  }
}
