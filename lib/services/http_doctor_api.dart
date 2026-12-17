import 'dart:convert';

import 'package:http/http.dart' as http;

import '../contract/services.dart';
import '../models/doctor.dart';

class HttpDoctorApi implements DoctorApi {
  HttpDoctorApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final res = await _client.get(
      Uri.parse('https://jsonplaceholder.typicode.com/users'),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to load doctors (${res.statusCode})');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => Doctor.fromJson(e as Map<String, dynamic>)).toList();
  }
}
