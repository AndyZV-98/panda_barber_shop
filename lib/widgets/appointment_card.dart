import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../utils/validators.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final datetimeText =
        Validators.formatDateTimeForUI(appointment.datetimeUtc);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                child: Text(
                  appointment.clientName.isNotEmpty
                      ? appointment.clientName[0].toUpperCase()
                      : '?',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.clientName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(appointment.serviceName),
                    const SizedBox(height: 6),
                    Text(datetimeText, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              if (appointment.status == 'scheduled') ...[
                IconButton(
                  tooltip: 'Cancelar cita',
                  icon: const Icon(Icons.cancel_outlined),
                  onPressed: onCancel,
                ),
              ] else
                const Text('Cancelada', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
    );
  }
}
