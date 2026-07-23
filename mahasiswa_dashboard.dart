import 'package:flutter/material.dart';
import 'login_page.dart';
import 'khs_page.dart';
import 'krs_page.dart';
import 'jadwal_page.dart'; // Import halaman Jadwal

class MahasiswaDashboard extends StatelessWidget {
  final String nama;
  const MahasiswaDashboard({super.key, required this.nama});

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
        title: Text("Dashboard Mahasiswa - $nama"),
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
          // 1. Menu Jadwal Kuliah
          _buildMenuCard(context, Icons.calendar_today, "Jadwal Kuliah", () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const JadwalPage(title: "Jadwal Kuliah Mahasiswa"),
              ),
            );
          }),

          // 2. Menu KRS
          _buildMenuCard(context, Icons.edit_note, "KRS (Ajukan/Cetak)", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const KrsPage()),
            );
          }),

          // 3. Menu KHS
          _buildMenuCard(context, Icons.grade, "KHS & IPK", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const KhsPage()),
            );
          }),

          // 4. Menu Cetak Nilai
          _buildMenuCard(context, Icons.print, "Cetak Nilai", () {}),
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