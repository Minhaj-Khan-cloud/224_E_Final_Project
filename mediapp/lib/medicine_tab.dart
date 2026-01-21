import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MedicineTab extends StatefulWidget {
  const MedicineTab({super.key});

  @override
  State<MedicineTab> createState() => _MedicineTabState();
}

class _MedicineTabState extends State<MedicineTab> {
  String _search = "";

  Future<void> _addToCart(String name, dynamic price) async {
    final user = Supabase.instance.client.auth.currentUser;
    await Supabase.instance.client.from('cart').insert({
      'user_id': user!.id,
      'medicine_name': name,
      'price': price,
      'quantity': 1,
    });
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("$name added!"),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final stream = Supabase.instance.client
        .from('medicines')
        .stream(primaryKey: ['id'])
        .order('name');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: "Search Medicines...",
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder(
            stream: stream,
            builder: (context, snapshot) {
              if (!snapshot.hasData)
                return const Center(child: CircularProgressIndicator());
              final meds = (snapshot.data as List<Map<String, dynamic>>)
                  .where(
                    (m) => m['name'].toString().toLowerCase().contains(
                      _search.toLowerCase(),
                    ),
                  )
                  .toList();

              return GridView.builder(
                padding: const EdgeInsets.all(10),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: meds.length,
                itemBuilder: (context, i) {
                  final m = meds[i];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Center(
                              child: Icon(
                                Icons.medical_services_outlined,
                                size: 40,
                                color: Colors.blue[800],
                              ),
                            ),
                          ),
                          Text(
                            m['name'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            m['requires_prescription']
                                ? "Prescription Required"
                                : "No Prescription needed",
                            style: TextStyle(
                              color: m['requires_prescription']
                                  ? Colors.red
                                  : Colors.green,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "${m['price']}Taka",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: Color(0xFFFFC107),
                                ),
                                onPressed: () =>
                                    _addToCart(m['name'], m['price']),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
