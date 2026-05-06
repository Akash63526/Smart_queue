class Appointment {
  final String id;
  final String name;
  final String serviceType;
  final DateTime date;
  final String timeSlot;
  String status;
  int queuePosition;
  final DateTime createdAt;
  bool isSynced;

  Appointment({
    required this.id,
    required this.name,
    required this.serviceType,
    required this.date,
    required this.timeSlot,
    this.status = 'scheduled',
    this.queuePosition = 0,
    DateTime? createdAt,
    this.isSynced = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'serviceType': serviceType,
      'date': date.toIso8601String(),
      'timeSlot': timeSlot,
      'status': status,
      'queuePosition': queuePosition,
      'createdAt': createdAt.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  factory Appointment.fromMap(Map<dynamic, dynamic> map) {
    return Appointment(
      id: map['id'] as String,
      name: map['name'] as String,
      serviceType: map['serviceType'] as String,
      date: DateTime.parse(map['date'] as String),
      timeSlot: map['timeSlot'] as String,
      status: (map['status'] as String?) ?? 'scheduled',
      queuePosition: (map['queuePosition'] as int?) ?? 0,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isSynced: (map['isSynced'] as bool?) ?? false,
    );
  }

  Appointment copyWith({
    String? id,
    String? name,
    String? serviceType,
    DateTime? date,
    String? timeSlot,
    String? status,
    int? queuePosition,
    DateTime? createdAt,
    bool? isSynced,
  }) {
    return Appointment(
      id: id ?? this.id,
      name: name ?? this.name,
      serviceType: serviceType ?? this.serviceType,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      queuePosition: queuePosition ?? this.queuePosition,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
