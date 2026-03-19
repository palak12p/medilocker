import 'package:cloud_firestore/cloud_firestore.dart';

class MedicineReminder {
  const MedicineReminder({
    required this.id,
    required this.userId,
    required this.medicineName,
    required this.timeOfDay,
    required this.durationDays,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String medicineName;
  final String timeOfDay;
  final int durationDays;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'medicineName': medicineName,
      'timeOfDay': timeOfDay,
      'durationDays': durationDays,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory MedicineReminder.fromMap(String id, Map<String, dynamic> map) {
    return MedicineReminder(
      id: id,
      userId: map['userId'] as String? ?? '',
      medicineName: map['medicineName'] as String? ?? '',
      timeOfDay: map['timeOfDay'] as String? ?? '09:00',
      durationDays: (map['durationDays'] as num?)?.toInt() ?? 1,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
