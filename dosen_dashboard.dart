import 'package:flutter/material.dart';
import 'login_page.dart';
import 'input_nilai_page.dart';
import 'jadwal_page.dart'; // Import halaman Jadwal

class DosenDashboard extends StatelessWidget {
  final String nama;
  const DosenDashboard({super.key, required this.nama});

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
        title: Text("Dashboard Dosen - $nama"),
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
          // 1. Menu Jadwal Mengajar
          _buildMenuCard(context, Icons.schedule, "Jadwal Mengajar", () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const JadwalPage(title: "Jadwal Mengajar Dosen"),
              ),
            );
          }),

          // 2. Menu Input Nilai
          _buildMenuCard(context, Icons.score, "Input Nilai", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InputNilaiPage()),
            );
          }),

          // 3. Menu Daftar Mahasiswa
          _buildMenuCard(context, Icons.people, "Daftar Mahasiswa", () {}),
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
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}