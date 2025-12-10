import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String id;
  final String clientName;
  final String phone;
  final String serviceId;
  final String serviceName;
  final DateTime datetimeUtc;
  final DateTime createdAt;
  final String status; // "scheduled" | "cancelled"
  final String notes;

  Appointment({
    required this.id,
    required this.clientName,
    required this.phone,
    required this.serviceId,
    required this.serviceName,
    required this.datetimeUtc,
    required this.createdAt,
    required this.status,
    required this.notes,
  });

  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Appointment(
      id: doc.id,
      clientName: data['clientName'] ?? '',
      phone: data['phone'] ?? '',
      serviceId: data['serviceId'] ?? '',
      serviceName: data['serviceName'] ?? '',
      datetimeUtc: (data['datetimeUtc'] as Timestamp).toDate().toUtc(),
      createdAt: (data['createdAt'] as Timestamp).toDate().toUtc(),
      status: data['status'] ?? 'scheduled',
      notes: data['notes'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'clientName': clientName,
      'phone': phone,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'datetimeUtc': Timestamp.fromDate(datetimeUtc.toUtc()),
      'createdAt': Timestamp.fromDate(createdAt.toUtc()),
      'status': status,
      'notes': notes,
    };
  }
}
