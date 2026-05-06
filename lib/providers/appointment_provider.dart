import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/appointment.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

class AppointmentProvider extends ChangeNotifier {
  List<Appointment> _appointments = [];
  bool _isLoading = false;
  String? _error;

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ---- Load ----

  void loadAppointments() {
    _appointments = DatabaseService.getAllAppointments();
    notifyListeners();
  }

  // ---- Book ----

  Future<Appointment?> bookAppointment({
    required String name,
    required String serviceType,
    required DateTime date,
    required String timeSlot,
  }) async {
    // Conflict check
    final count = DatabaseService.getSlotBookingCount(date, timeSlot);
    if (count >= AppConstants.maxAppointmentsPerSlot) {
      _error = 'This time slot is fully booked. Please choose another slot.';
      notifyListeners();
      return null;
    }

    final id = 'APT-${const Uuid().v4().substring(0, 8).toUpperCase()}';
    final queuePos = DatabaseService.getNextQueuePosition(date);

    final appointment = Appointment(
      id: id,
      name: name,
      serviceType: serviceType,
      date: date,
      timeSlot: timeSlot,
      queuePosition: queuePos,
    );

    await DatabaseService.saveAppointment(appointment);
    _error = null;
    loadAppointments();
    return appointment;
  }

  // ---- Status Updates ----

  Future<void> updateStatus(String id, String status) async {
    final apt = DatabaseService.getAppointment(id);
    if (apt != null) {
      apt.status = status;
      await DatabaseService.updateAppointment(apt);
      loadAppointments();
    }
  }

  Future<void> cancelAppointment(String id) async {
    await updateStatus(id, 'cancelled');
  }

  Future<void> markInProgress(String id) async {
    await updateStatus(id, 'in_progress');
  }

  Future<void> markCompleted(String id) async {
    await updateStatus(id, 'completed');
  }

  // ---- Reschedule ----

  Future<bool> rescheduleAppointment(String id, DateTime newDate, String newSlot) async {
    final count = DatabaseService.getSlotBookingCount(newDate, newSlot);
    if (count >= AppConstants.maxAppointmentsPerSlot) {
      _error = 'New slot is fully booked.';
      notifyListeners();
      return false;
    }

    final apt = DatabaseService.getAppointment(id);
    if (apt != null) {
      final updated = Appointment(
        id: apt.id,
        name: apt.name,
        serviceType: apt.serviceType,
        date: newDate,
        timeSlot: newSlot,
        status: 'scheduled',
        queuePosition: DatabaseService.getNextQueuePosition(newDate),
        createdAt: apt.createdAt,
        isSynced: false,
      );
      await DatabaseService.updateAppointment(updated);
      _error = null;
      loadAppointments();
      return true;
    }
    return false;
  }

  // ---- Queue ----

  List<Appointment> getQueueForDate(DateTime date) {
    return _appointments.where((a) =>
      a.date.year == date.year &&
      a.date.month == date.month &&
      a.date.day == date.day &&
      a.status != 'cancelled'
    ).toList()
      ..sort((a, b) => a.queuePosition.compareTo(b.queuePosition));
  }

  int getCurrentServing(DateTime date) {
    final key = '${date.year}-${date.month}-${date.day}';
    return DatabaseService.getCurrentServing(key);
  }

  Future<void> moveQueueForward(DateTime date) async {
    final queue = getQueueForDate(date);
    final currentServing = getCurrentServing(date);

    // Mark current as completed
    final currentApt = queue.where((a) =>
      a.queuePosition == currentServing && a.status == 'in_progress'
    ).toList();
    for (var apt in currentApt) {
      await markCompleted(apt.id);
    }

    // Find next scheduled
    final nextList = queue.where((a) =>
      a.queuePosition > currentServing && a.status == 'scheduled'
    ).toList();

    if (nextList.isNotEmpty) {
      final next = nextList.first;
      await markInProgress(next.id);
      final key = '${date.year}-${date.month}-${date.day}';
      await DatabaseService.setCurrentServing(key, next.queuePosition);
    }
    loadAppointments();
  }

  Future<void> startServing(DateTime date) async {
    final queue = getQueueForDate(date);
    final scheduled = queue.where((a) => a.status == 'scheduled').toList();
    if (scheduled.isNotEmpty) {
      await markInProgress(scheduled.first.id);
      final key = '${date.year}-${date.month}-${date.day}';
      await DatabaseService.setCurrentServing(key, scheduled.first.queuePosition);
      loadAppointments();
    }
  }

  int getEstimatedWaitMinutes(DateTime date, int queuePosition) {
    final currentServing = getCurrentServing(date);
    final ahead = queuePosition - currentServing;
    if (ahead <= 0) return 0;
    return ahead * AppConstants.avgServiceTimeMinutes;
  }

  // ---- Search & Filter ----

  List<Appointment> searchAppointments(String query) {
    final q = query.toLowerCase();
    return _appointments.where((a) =>
      a.name.toLowerCase().contains(q) ||
      a.id.toLowerCase().contains(q)
    ).toList();
  }

  List<Appointment> filterAppointments({
    DateTime? date,
    String? status,
    String? serviceType,
  }) {
    return _appointments.where((a) {
      bool match = true;
      if (date != null) {
        match = match && a.date.year == date.year &&
            a.date.month == date.month && a.date.day == date.day;
      }
      if (status != null && status.isNotEmpty) {
        match = match && a.status == status;
      }
      if (serviceType != null && serviceType.isNotEmpty) {
        match = match && a.serviceType == serviceType;
      }
      return match;
    }).toList();
  }

  // ---- Stats ----

  int get totalToday => getQueueForDate(DateTime.now()).length;

  int get scheduledToday => getQueueForDate(DateTime.now())
      .where((a) => a.status == 'scheduled').length;

  int get inProgressToday => getQueueForDate(DateTime.now())
      .where((a) => a.status == 'in_progress').length;

  int get completedToday => getQueueForDate(DateTime.now())
      .where((a) => a.status == 'completed').length;

  // ---- Sync ----

  Future<int> syncAppointments() async {
    final unsynced = DatabaseService.getUnsyncedAppointments();
    int synced = 0;
    for (var apt in unsynced) {
      // Simulate network sync delay
      await Future.delayed(const Duration(milliseconds: 200));
      await DatabaseService.markAsSynced(apt.id);
      synced++;
    }
    loadAppointments();
    return synced;
  }

  int get unsyncedCount => _appointments.where((a) => !a.isSynced).length;

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
