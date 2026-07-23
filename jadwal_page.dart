import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class JadwalPage extends StatefulWidget {
  final String title;
  const JadwalPage({super.key, this.title = "Jadwal Perkulihan"});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  static const String baseUrl = "http://10.10.178.139/flutter_api/";
  List listJadwal = [];
  bool isLoading = true;

  Future<void> fetchJadwal() async {
    try {
      final response = await http.get(
        Uri.parse("${baseUrl}jadwal.php?action=get_jadwal"),
      );
      var data = jsonDecode(response.body);
      if (mounted && data["success"] == true) {
        setState(() {
          listJadwal = data["data"];
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchJadwal();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.indigo,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : listJadwal.isEmpty
              ? const Center(child: Text("Belum ada jadwal perkuliahan"))
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: listJadwal.length,
                  itemBuilder: (context, index) {
                    var item = listJadwal[index];
                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo,
                          child: Text(
                            item['hari'].toString().substring(0, 3),
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                        title: Text(
                          "${item['kode_mk']} - ${item['nama_mk']}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Dosen: ${item['nama_dosen'] ?? '-'}\n"
                          "Waktu: ${item['jam']} | Ruang: ${item['ruang']}",
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}