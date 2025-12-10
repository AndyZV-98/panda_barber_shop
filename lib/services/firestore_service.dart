import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/appointment.dart';
import '../models/service.dart';

class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  // Collection refs
  CollectionReference get _appointments => _db.collection('appointments');
  CollectionReference get _services => _db.collection('services');

  // LISTEN upcoming appointments (scheduled and future)
  Stream<List<Appointment>> streamUpcomingAppointments() {
    final nowUtc = DateTime.now().toUtc();
    return _appointments
        .where('status', isEqualTo: 'scheduled')
        .where('datetimeUtc', isGreaterThan: Timestamp.fromDate(nowUtc))
        .orderBy('datetimeUtc')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Appointment.fromFirestore(doc))
            .toList());
  }

  // CREATE appointment
  Future<void> createAppointment(Appointment appointment) async {
    await _appointments.add(appointment.toFirestore());
  }

  // GET appointment by id
  Future<Appointment?> getAppointment(String id) async {
    final doc = await _appointments.doc(id).get();
    if (!doc.exists) return null;
    return Appointment.fromFirestore(doc);
  }

  // CANCEL appointment (update status)
  Future<void> cancelAppointment(String id) async {
    await _appointments.doc(id).update({'status': 'cancelled'});
  }

  // SERVICES: simple list fetch (optional)
  Future<List<Service>> getServices() async {
    final snapshot = await _services.get();
    return snapshot.docs
        .map((d) => Service.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  // Error handling: wrap for debug logging
  // ignore: unused_element
  Future<T> _wrap<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } catch (e, st) {
      if (kDebugMode) {
        print('FirestoreService error: $e\n$st');
      }
      rethrow;
    }
  }

  // Puntos de extensión:
  // - Añadir métodos para autenticación (ej. attach userId) en producción.
  // - Añadir lógica de reserva/overlap checks si se integra un calendario.
}
