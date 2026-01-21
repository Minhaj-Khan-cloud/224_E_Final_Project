import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class AppointmentTab extends StatelessWidget {
  const AppointmentTab({super.key});

  Future<void> _cancel(BuildContext context, int id) async {
    try {
      await Supabase.instance.client.from('appointments').delete().eq('id', id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Appointment Cancelled")));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _reschedule(BuildContext context, int id) async {
    final newDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (newDate != null) {
      await Supabase.instance.client
          .from('appointments')
          .update({'appointment_time': newDate.toIso8601String()})
          .eq('id', id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final stream = Supabase.instance.client
        .from('appointments')
        .stream(primaryKey: ['id'])
        .eq('patient_id', user!.id)
        .order('appointment_time');

    return StreamBuilder(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final appts = snapshot.data as List<Map<String, dynamic>>;

        if (appts.isEmpty)
          return const Center(child: Text("No appointments yet"));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: appts.length,
          itemBuilder: (context, i) {
            final a = appts[i];
            final date = DateFormat(
              'MMM dd, yyyy',
            ).format(DateTime.parse(a['appointment_time']));

            return Card(
              child: ListTile(
                title: Text(
                  a['doctor_name'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Date: $date\nStatus: ${a['status'].toUpperCase()}",
                ),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_calendar, color: Colors.blue),
                      onPressed: () => _reschedule(context, a['id']),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _cancel(context, a['id']),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
