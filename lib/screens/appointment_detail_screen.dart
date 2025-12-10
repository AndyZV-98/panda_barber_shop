import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/appointment.dart';
import '../providers/appointment_provider.dart';
import '../utils/validators.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final String appointmentId;
  const AppointmentDetailScreen({super.key, required this.appointmentId});

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  Appointment? _appointment;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final provider = context.read<AppointmentProvider>();
      final a = await provider.getAppointment(widget.appointmentId);
      setState(() {
        _appointment = a;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _cancel() async {
    if (_appointment == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar cita'),
        content: const Text('¿Confirmas cancelar esta cita?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sí')),
        ],
      ),
    );
    if (confirm == true) {
      await context
          .read<AppointmentProvider>()
          .cancelAppointment(_appointment!.id);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Cita cancelada')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle')),
        body: Center(child: Text('Error: $_error')),
      );
    }

    if (_appointment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle')),
        body: const Center(child: Text('Cita no encontrada')),
      );
    }

    final a = _appointment!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de cita'),
        actions: [
          if (a.status == 'scheduled')
            IconButton(
                onPressed: _cancel, icon: const Icon(Icons.cancel_outlined)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.clientName, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Teléfono: ${a.phone}'),
            const SizedBox(height: 8),
            Text('Servicio: ${a.serviceName}'),
            const SizedBox(height: 8),
            Text('Fecha: ${Validators.formatDateTimeForUI(a.datetimeUtc)}'),
            const SizedBox(height: 8),
            Text('Estado: ${a.status}'),
            const SizedBox(height: 12),
            const Text('Observaciones:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(a.notes.isNotEmpty ? a.notes : '-'),
          ],
        ),
      ),
    );
  }
}
