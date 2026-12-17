import 'package:flutter/material.dart';

class BookingScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book appointment')),
      body: Center(child: Text('Booking $doctorName (placeholder)')),
    );
  }
}
