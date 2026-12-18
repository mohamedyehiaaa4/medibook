import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<Appointment> _appointments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    try {
      final appointments = await ServiceScope.of(context).store.getAll();

      if (!mounted) return;

      setState(() {
        _appointments = appointments;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _deleteAppointment(Appointment appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete booking'),
        content: const Text('Are you sure you want to delete?'),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: K.confirmDelete,
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ServiceScope.of(context).store.delete(appointment.id!);
    if (!mounted) return;
    setState(() => _appointments.removeWhere((a) => a.id == appointment.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, style: errorStyle),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _loading = true;
                });
                _loadAppointments();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (_appointments.isEmpty) {
      return const Center(
        child: Text(
          'No bookings yet.',
          key: K.emptyAppointments,
        ),
      );
    }

    return ListView.builder(
      padding: pagePadding,
      itemCount: _appointments.length,
      itemBuilder: (context, index) {
        final appointment = _appointments[index];
        final id = appointment.id!;

        return Card(
          child: ListTile(
            key: K.appointmentCard(id),
            title: Text(
              appointment.patientName,
              style: nameStyle,
            ),
            subtitle: Text(
              'Dr. ${appointment.doctorName}\n'
              'Date: ${appointment.date}\n'
              'Time: ${appointment.time}',
              style: secondaryStyle,
            ),
            isThreeLine: true,
            trailing: IconButton(
              key: K.appointmentDelete(id),
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
              onPressed: () {
                _deleteAppointment(appointment);
              },
            ),
          ),
        );
      },
    );
  }
}


