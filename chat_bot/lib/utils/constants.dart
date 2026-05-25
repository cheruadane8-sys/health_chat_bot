import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'TENA ADAM AI';
  static const String appVersion = '2.4.0 (10293)';
  static const String copyright =
      '© 2026 TENAADAM DIGITAL SYSTEM. ALL RIGHTS RESERVED.';

  static const List<String> languages = ['English', 'አማርኛ', 'Afaan Oromoo'];

  static const List<Map<String, dynamic>> modules = [
    {
      'icon': Icons.groups_outlined,
      'title': 'Family Health',
      'description': 'A healthy family is the heart of a thriving community.',
      'tag': 'Packages',
    },
    {
      'icon': Icons.school_outlined,
      'title': 'Health Education',
      'description': 'Knowledge is the first step toward a healthier tomorrow.',
      'tag': 'Packages',
    },
    {
      'icon': Icons.sanitizer_outlined,
      'title': 'Hygien & sanitation',
      'description': 'Cleanliness is the shield that guards our health.',
      'tag': 'Packages',
    },
    {
      'icon': Icons.add_moderator_outlined,
      'title': 'Disease Prevention',
      'description': 'An ounce of prevention is worth a pound of cure.',
      'tag': 'Packages',
    },
  ];
}
