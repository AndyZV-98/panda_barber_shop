import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../providers/appointment_provider.dart';
import '../models/appointment.dart';
import '../utils/validators.dart';

class NewAppointmentScreen extends StatefulWidget {
  const NewAppointmentScreen({super.key});

  @override
  State<NewAppointmentScreen> createState() => _NewAppointmentScreenState();
}

class _NewAppointmentScreenState extends State<NewAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clientController = TextEditingController();
  final _phoneController = TextEditingController();
  final _serviceController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDateTime;

  bool _submitting = false;

  @override
  void dispose() {
    _clientController.dispose();
    _phoneController.dispose();
    _serviceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: 9, minute: 0),
    );
    if (time == null) return;

    final dt =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      _selectedDateTime = dt;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Seleccione fecha y hora')));
      return;
    }
    if (!Validators.isFutureDate(_selectedDateTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La fecha/hora debe ser futura')));
      return;
    }

    setState(() => _submitting = true);
    final provider = context.read<AppointmentProvider>();

    final id = const Uuid().v4();
    final appointment = Appointment(
      id: id,
      clientName: _clientController.text.trim(),
      phone: _phoneController.text.trim(),
      serviceId:
          '', // for MVP services are simple text; extension: map to service collection id
      serviceName: _serviceController.text.trim(),
      datetimeUtc: _selectedDateTime!.toUtc(),
      createdAt: DateTime.now().toUtc(),
      status: 'scheduled',
      notes: _notesController.text.trim(),
    );

    try {
      await provider.createAppointment(appointment);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Cita creada')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final datetimeText = _selectedDateTime == null
        ? 'Seleccionar fecha y hora'
        : 'Fecha: ${Validators.formatDateTimeForUI(_selectedDateTime!)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva cita')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _clientController,
                  decoration:
                      const InputDecoration(labelText: 'Nombre del cliente'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  keyboardType: TextInputType.phone,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Requerido';
                    if (!Validators.isValidEcuadorPhone(v.trim()))
                      return 'Teléfono inválido (Ej: 09XXXXXXXX o +5939XXXXXXX)';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _serviceController,
                  decoration:
                      const InputDecoration(labelText: 'Servicio (texto)'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: Text(datetimeText),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickDateTime,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                      labelText: 'Observaciones (opcional)'),
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const CircularProgressIndicator()
                      : const Text('Crear cita'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
