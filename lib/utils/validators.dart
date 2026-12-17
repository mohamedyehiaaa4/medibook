import '../variant.dart';

// 1. Validate patient name
String? validatePatientName(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Enter the patient name';
  }

  return null;
}

// 2. Validate phone: 11 digits
String? validatePhone(String? v) {
  final p = v?.trim() ?? '';
  if (p.isEmpty) return 'Enter a phone number';
  if (!RegExp(r'^\d{11}$').hasMatch(p)) {
    return 'Phone number must be 11 digits long';
  }
  if (!p.startsWith(phonePrefix)) {
    return 'Phone number must start with $phonePrefix';
  }
  return null;
}

String? validateDate(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Choose a date';
  }
  return null;
}

String? validateTime(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Choose a time';
  }
  return null;
}
