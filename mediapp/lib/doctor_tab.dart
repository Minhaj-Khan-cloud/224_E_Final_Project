import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorTab extends StatelessWidget {
  const DoctorTab({super.key});

  void _book(BuildContext context, String docName) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      final user = Supabase.instance.client.auth.currentUser;
      await Supabase.instance.client.from('appointments').insert({
        'patient_id': user!.id,
        'doctor_name': docName,
        'appointment_time': date.toIso8601String(),
        'status': 'confirmed',
      });
      if (context.mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Appointment Booked!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Supabase.instance.client.from('doctors').select(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final docs = List<Map<String, dynamic>>.from(snapshot.data as List);

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final d = docs[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF003366),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(
                  d['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "${d['specialty']} • ${d['hospital']}\nFees: ৳${d['fees']}",
                ),
                isThreeLine: true,
                trailing: ElevatedButton(
                  onPressed: () => _book(context, d['name']),
                  child: const Text("Book"),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
