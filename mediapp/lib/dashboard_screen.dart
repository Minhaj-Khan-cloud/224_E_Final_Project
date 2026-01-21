import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'cart_screen.dart';
import 'medicine_tab.dart';
import 'doctor_tab.dart';
import 'appointment_tab.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;
  final _tabs = [
    const MedicineTab(),
    const DoctorTab(),
    const AppointmentTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("MediQuick BD"),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF003366)),
              accountName: const Text("Welcome"),
              accountEmail: Text(user?.email ?? ""),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Color(0xFFFFC107),
                child: Icon(Icons.person, color: Color(0xFF003366), size: 35),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: () => Supabase.instance.client.auth.signOut(),
            ),
          ],
        ),
      ),
      body: _tabs[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        indicatorColor: const Color.fromARGB(255, 2, 200, 108),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.medication),
            label: "Medicines",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_search),
            label: "Doctors",
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: "Visits",
          ),
        ],
      ),
    );
  }
}
