import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class KhsPage extends StatefulWidget {
  const KhsPage({super.key});

  @override
  State<KhsPage> createState() => _KhsPageState();
}

class _KhsPageState extends State<KhsPage> {
  static const String baseUrl = "http://10.10.178.139/flutter_api/";
  List listKhs = [];
  bool isLoading = true;

  Future<void> fetchKhs() async {
    try {
      // Menggunakan id_mahasiswa dummy 1 untuk pengujian
      final response = await http.post(
        Uri.parse("${baseUrl}krs_khs.php?action=get_khs"),
        body: {"id_mahasiswa": "1"},
      );
      var data = jsonDecode(response.body);
      if (mounted && data["success"] == true) {
        setState(() {
          listKhs = data["data"];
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
    fetchKhs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kartu Hasil Studi (KHS)"),
        backgroundColor: Colors.indigo,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : listKhs.isEmpty
              ? const Center(child: Text("Belum ada data nilai/KRS"))
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: listKhs.length,
                  itemBuilder: (context, index) {
                    var item = listKhs[index];
                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text("${item['kode_mk']} - ${item['nama_mk']}",
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          "SKS: ${item['sks']} | Status KRS: ${item['status']}\n"
                          "Tugas: ${item['nilai_tugas'] ?? '-'} | UTS: ${item['nilai_uts'] ?? '-'} | UAS: ${item['nilai_uas'] ?? '-'}",
                        ),
                        trailing: Text(
                          "Akhir: ${item['nilai_akhir'] ?? '-'}",
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}