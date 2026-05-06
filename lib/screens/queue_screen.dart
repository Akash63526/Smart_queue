import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_queue_app/providers/appointment_provider.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppointmentProvider>(
      builder: (context, provider, child) {
        final current = provider.currentAppointment;
        final upcoming = provider.queueAppointments;
        return RefreshIndicator(
          onRefresh: () async {
            provider.initialize();
          },
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Card(
                color: Colors.indigo.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Token',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (current != null) ...[
                        Text(
                          '${current.customerName} — ${current.serviceType}',
                        ),
                        const SizedBox(height: 8),
                        Text('Status: ${current.statusLabel}'),
                        const SizedBox(height: 8),
                        Text(
                          'Scheduled: ${current.formattedDate} ${current.formattedTime}',
                        ),
                      ] else
                        const Text('No appointment is currently being served.'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Queue Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (upcoming.isEmpty)
                const Center(child: Text('No upcoming queue items.'))
              else
                ...upcoming.map((appointment) {
                  final position = provider.queuePosition(appointment.id);
                  final wait = provider.estimatedWait(appointment.id);
                  return Card(
                    child: ListTile(
                      title: Text('${position}. ${appointment.customerName}'),
                      subtitle: Text(
                        '${appointment.serviceType} · ${appointment.formattedDate} ${appointment.formattedTime}\nWait: ${wait.inMinutes} mins',
                      ),
                      isThreeLine: true,
                      trailing: Text(appointment.statusLabel),
                    ),
                  );
                }),
              const SizedBox(height: 24),
              const Text(
                'Real-time queue indicators',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'The queue updates dynamically as appointments are booked, completed, or moved forward.',
              ),
            ],
          ),
        );
      },
    );
  }
}
