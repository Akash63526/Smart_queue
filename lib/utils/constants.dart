import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const int maxAppointmentsPerSlot = 3;
  static const int avgServiceTimeMinutes = 15;

  static const List<String> serviceTypes = [
    'General Checkup',
    'Dental Care',
    'Eye Examination',
    'Hair Styling',
    'Consultation',
    'Document Verification',
    'Financial Advisory',
    'Legal Consultation',
  ];

  static const List<String> timeSlots = [
    '09:00 AM', '09:30 AM', '10:00 AM', '10:30 AM',
    '11:00 AM', '11:30 AM', '12:00 PM', '12:30 PM',
    '02:00 PM', '02:30 PM', '03:00 PM', '03:30 PM',
    '04:00 PM', '04:30 PM', '05:00 PM',
  ];

  static const Map<String, IconData> serviceIcons = {
    'General Checkup': Icons.medical_services_rounded,
    'Dental Care': Icons.healing_rounded,
    'Eye Examination': Icons.visibility_rounded,
    'Hair Styling': Icons.content_cut_rounded,
    'Consultation': Icons.chat_rounded,
    'Document Verification': Icons.description_rounded,
    'Financial Advisory': Icons.account_balance_rounded,
    'Legal Consultation': Icons.gavel_rounded,
  };

  static const Map<String, Color> statusColors = {
    'scheduled': Color(0xFF448AFF),
    'in_progress': Color(0xFFFF9800),
    'completed': Color(0xFF4CAF50),
    'cancelled': Color(0xFFFF5252),
  };

  static const Map<String, String> statusLabels = {
    'scheduled': 'Scheduled',
    'in_progress': 'In Progress',
    'completed': 'Completed',
    'cancelled': 'Cancelled',
  };

  static const Map<String, IconData> statusIcons = {
    'scheduled': Icons.schedule_rounded,
    'in_progress': Icons.play_circle_filled_rounded,
    'completed': Icons.check_circle_rounded,
    'cancelled': Icons.cancel_rounded,
  };
}
