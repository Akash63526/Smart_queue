import 'package:hive_flutter/hive_flutter.dart';
import '../models/appointment.dart';

class DatabaseService {
  static const String _appointmentBox = 'appointments';
  static const String _settingsBox = 'settings';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox(_appointmentBox);
    await Hive.openBox(_settingsBox);
  }

  static Box get _appointments => Hive.box(_appointmentBox);
  static Box get _settings => Hive.box(_settingsBox);

  // ---- Appointment CRUD ----

  static Future<void> saveAppointment(Appointment appointment) async {
    await _appointments.put(appointment.id, appointment.toMap());
  }

  static List<Appointment> getAllAppointments() {
    return _appointments.values
        .map((e) => Appointment.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  static Appointment? getAppointment(String id) {
    final data = _appointments.get(id);
    if (data == null) return null;
    return Appointment.fromMap(Map<dynamic, dynamic>.from(data as Map));
  }

  static Future<void> updateAppointment(Appointment appointment) async {
    await _appointments.put(appointment.id, appointment.toMap());
  }

  static Future<void> deleteAppointment(String id) async {
    await _appointments.delete(id);
  }

  // ---- Conflict Detection ----

  static int getSlotBookingCount(DateTime date, String timeSlot) {
    final all = getAllAppointments();
    return all.where((a) =>
      a.date.year == date.year &&
      a.date.month == date.month &&
      a.date.day == date.day &&
      a.timeSlot == timeSlot &&
      a.status != 'cancelled'
    ).length;
  }

  // ---- Queue Position ----

  static int getNextQueuePosition(DateTime date) {
    final all = getAllAppointments();
    final dayAppointments = all.where((a) =>
      a.date.year == date.year &&
      a.date.month == date.month &&
      a.date.day == date.day &&
      a.status != 'cancelled'
    ).toList();
    if (dayAppointments.isEmpty) return 1;
    final maxPos = dayAppointments.fold<int>(0,
        (max, a) => a.queuePosition > max ? a.queuePosition : max);
    return maxPos + 1;
  }

  // ---- Settings ----

  static int getCurrentServing(String dateKey) {
    return _settings.get('serving_$dateKey', defaultValue: 0) as int;
  }

  static Future<void> setCurrentServing(String dateKey, int position) async {
    await _settings.put('serving_$dateKey', position);
  }

  // ---- Sync Status ----

  static List<Appointment> getUnsyncedAppointments() {
    return getAllAppointments().where((a) => !a.isSynced).toList();
  }

  static Future<void> markAsSynced(String id) async {
    final appointment = getAppointment(id);
    if (appointment != null) {
      appointment.isSynced = true;
      await saveAppointment(appointment);
    }
  }

  static Future<void> clearAll() async {
    await _appointments.clear();
    await _settings.clear();
  }
}
