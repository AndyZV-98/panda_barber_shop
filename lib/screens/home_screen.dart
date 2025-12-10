// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../providers/appointment_provider.dart';
// import '../widgets/appointment_card.dart';
// import 'new_appointment_screen.dart';
// import 'appointment_detail_screen.dart';
// import '../models/appointment.dart';
// import '../utils/validators.dart';

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final provider = context.watch<AppointmentProvider>();

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Citas - Salon Ambato'),
//         centerTitle: true,
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(12.0),
//           child: _buildBody(provider, context),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => const NewAppointmentScreen()),
//           );
//         },
//         child: const Icon(Icons.add),
//       ),
//     );
//   }

//   Widget _buildBody(AppointmentProvider provider, BuildContext context) {
//     if (provider.state == LoadingState.loading && provider.upcoming.isEmpty) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (provider.state == LoadingState.error) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.error_outline, size: 48, color: Colors.red),
//             const SizedBox(height: 8),
//             Text('Error: ${provider.errorMessage}'),
//             const SizedBox(height: 12),
//             ElevatedButton(
//               onPressed: () => provider._init(), // re-initialize listener
//               child: const Text('Reintentar'),
//             )
//           ],
//         ),
//       );
//     }

//     final list = provider.upcoming;
//     if (list.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.event_available_outlined, size: 48),
//             const SizedBox(height: 8),
//             const Text('No hay citas próximas'),
//             const SizedBox(height: 12),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const NewAppointmentScreen()),
//                 );
//               },
//               child: const Text('Crear primera cita'),
//             )
//           ],
//         ),
//       );
//     }

//     return ListView.separated(
//       itemCount: list.length,
//       separatorBuilder: (_, __) => const SizedBox(height: 8),
//       itemBuilder: (context, index) {
//         final a = list[index];
//         return AppointmentCard(
//           appointment: a,
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (_) => AppointmentDetailScreen(appointmentId: a.id)),
//             );
//           },
//           onCancel: () async {
//             final confirm = await showDialog<bool>(
//               context: context,
//               builder: (_) => AlertDialog(
//                 title: const Text('Confirmar'),
//                 content: const Text('¿Deseas cancelar esta cita?'),
//                 actions: [
//                   TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
//                   TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí')),
//                 ],
//               ),
//             );
//             if (confirm == true) {
//               await context.read<AppointmentProvider>().cancelAppointment(a.id);
//               final snack = SnackBar(content: Text('Cita cancelada'));
//               ScaffoldMessenger.of(context).showSnackBar(snack);
//             }
//           },
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/appointment_provider.dart';
import '../widgets/appointment_card.dart';
import 'new_appointment_screen.dart';
import 'appointment_detail_screen.dart';
//import '../models/appointment.dart';
//import '../utils/validators.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Citas - Salon Ambato'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: _buildBody(provider, context),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NewAppointmentScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(AppointmentProvider provider, BuildContext context) {
    if (provider.state == LoadingState.loading && provider.upcoming.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.state == LoadingState.error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 8),
            Text('Error: ${provider.errorMessage}'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => provider.retry(), // método corregido
              child: const Text('Reintentar'),
            )
          ],
        ),
      );
    }

    final list = provider.upcoming;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_available_outlined, size: 48),
            const SizedBox(height: 8),
            const Text('No hay citas próximas'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NewAppointmentScreen()),
                );
              },
              child: const Text('Crear primera cita'),
            )
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final a = list[index];

        return AppointmentCard(
          appointment: a,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AppointmentDetailScreen(appointmentId: a.id),
              ),
            );
          },
          onCancel: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Confirmar'),
                content: const Text('¿Deseas cancelar esta cita?'),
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
              await context.read<AppointmentProvider>().cancelAppointment(a.id);

              final snack = const SnackBar(content: Text('Cita cancelada'));
              ScaffoldMessenger.of(context).showSnackBar(snack);
            }
          },
        );
      },
    );
  }
}
