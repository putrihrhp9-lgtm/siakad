import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PersetujuanKrsPage extends StatefulWidget {
  const PersetujuanKrsPage({super.key});

  @override
  State<PersetujuanKrsPage> createState() => _PersetujuanKrsPageState();
}

class _PersetujuanKrsPageState extends State<PersetujuanKrsPage> {
  static const String baseUrl = "http://10.10.178.139/flutter_api/";
  List listKrs = [];
  bool isLoading = true;

  Future<void> fetchKrsAdmin() async {
    try {
      final response = await http.get(
        Uri.parse("${baseUrl}krs_khs.php?action=get_krs_admin"),
      );
      var data = jsonDecode(response.body);
      if (mounted && data["success"] == true) {
        setState(() {
          listKrs = data["data"];
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> updateStatusKrs(String idKrs, String status) async {
    try {
      final response = await http.post(
        Uri.parse("${baseUrl}krs_khs.php?action=approve_krs"),
        body: {
          "id_krs": idKrs,
          "status": status,
        },
      );
      var data = jsonDecode(response.body);

      if (!mounted) return;

      if (data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"]), backgroundColor: Colors.green),
        );
        fetchKrsAdmin(); // Refresh data setelah update
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Gagal update"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchKrsAdmin();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Persetujuan KRS Admin"),
        backgroundColor: Colors.indigo,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : listKrs.isEmpty
              ? const Center(child: Text("Belum ada pengajuan KRS"))
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: listKrs.length,
                  itemBuilder: (context, index) {
                    var item = listKrs[index];
                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text("${item['nama_mahasiswa']}",
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          "MK: ${item['kode_mk']} - ${item['nama_mk']}\n"
                          "Status: ${item['status']}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check_circle, color: Colors.green),
                              onPressed: () => updateStatusKrs(item['id'].toString(), 'Disetujui'),
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              onPressed: () => updateStatusKrs(item['id'].toString(), 'Ditolak'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}