import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/doctor.dart';
import '../theme.dart';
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

  // ---- Lifecycle ----------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  // ---- Actions ------------------------------------------------------------

  Future<void> _loadDoctors() async {
    // Skipped on the first load: _loading already starts true, and
    // setState isn't allowed inside initState.
    if (!_loading) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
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
    MaterialPageRoute(
      builder: (_) => BookingScreen(
        doctorId: doctor.id,
        doctorName: doctor.name,
        city: doctor.city,
      ),
    ),
  );

  // ---- UI -----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final email = ServiceScope.of(context).auth.currentEmail ?? '';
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

      body: Padding(
        padding: pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $email',
              key: K.greeting,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'Available Doctors',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(child: _buildDoctorsList()),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorsList() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(key: K.doctorsLoading),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _error!,
              key: K.doctorsError,
              textAlign: TextAlign.center,
              style: errorStyle,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadDoctors, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_doctors.isEmpty) {
      return const Center(child: Text('No doctors available.'));
    }
    return ListView.builder(
      itemCount: _doctors.length,
      itemBuilder: (_, i) {
        final d = _doctors[i];
        return Card(
          child: ListTile(
            key: K.doctorCard(d.id),
            leading: CircleAvatar(
              backgroundColor: teal,
              foregroundColor: Colors.white,
              child: Text(d.name[0]),
            ),
            title: Text(d.name, style: nameStyle),
            subtitle: Text('${d.city} · ${d.phone}', style: secondaryStyle),
            onTap: () => _openBooking(d),
          ),
        );
      },
    );
  }
}
