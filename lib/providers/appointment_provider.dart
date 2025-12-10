import 'dart:async';
import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../services/firestore_service.dart';

enum LoadingState { idle, loading, success, error }

class AppointmentProvider extends ChangeNotifier {
  final FirestoreService firestoreService;

  AppointmentProvider({required this.firestoreService}) {
    _init();
  }

  LoadingState state = LoadingState.idle;
  String errorMessage = '';

  List<Appointment> upcoming = [];
  StreamSubscription<List<Appointment>>? _subscription;

  // Inicializa el stream
  void _init() {
    state = LoadingState.loading;
    notifyListeners();

    _subscription = firestoreService.streamUpcomingAppointments().listen(
      (data) {
        upcoming = data;
        state = LoadingState.success;
        notifyListeners();
      },
      onError: (err) {
        errorMessage = err.toString();
        state = LoadingState.error;
        notifyListeners();
      },
    );
  }

  /// Método público para reintentar cuando hay error
  void retry() {
    _subscription?.cancel();
    _init();
  }

  Future<void> createAppointment(Appointment appointment) async {
    state = LoadingState.loading;
    notifyListeners();

    try {
      await firestoreService.createAppointment(appointment);
      state = LoadingState.success;
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      state = LoadingState.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<Appointment?> getAppointment(String id) async {
    state = LoadingState.loading;
    notifyListeners();
    try {
      final a = await firestoreService.getAppointment(id);
      state = LoadingState.success;
      notifyListeners();
      return a;
    } catch (e) {
      errorMessage = e.toString();
      state = LoadingState.error;
      notifyListeners();
      return null;
    }
  }

  Future<void> cancelAppointment(String id) async {
    state = LoadingState.loading;
    notifyListeners();

    try {
      await firestoreService.cancelAppointment(id);
      state = LoadingState.success;
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      state = LoadingState.error;
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
