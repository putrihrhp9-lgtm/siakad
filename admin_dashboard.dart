import 'package:flutter/material.dart';
import 'home_page.dart'; 
import 'login_page.dart';
import 'persetujuan_krs_page.dart'; // 1. Tambahkan import ini

class AdminDashboard extends StatelessWidget {
  final String nama;
  const AdminDashboard({super.key, required this.nama});

  void logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dashboard Admin - $nama"),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          )
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        children: [
          _buildMenuCard(context, Icons.person, "Data Mahasiswa", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const HomePage()));
          }),
          _buildMenuCard(context, Icons.badge, "Data Dosen", () {}),
          _buildMenuCard(context, Icons.book, "Data Mata Kuliah", () {}),
          _buildMenuCard(context, Icons.event_note, "Penjadwalan Kuliah", () {}),
          
          // 2. Arahkan menu Persetujuan KRS ke PersetujuanKrsPage
          _buildMenuCard(context, Icons.fact_check, "Persetujuan KRS", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PersetujuanKrsPage()),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.indigo),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}