import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class KrsPage extends StatefulWidget {
  const KrsPage({super.key});

  @override
  State<KrsPage> createState() => _KrsPageState();
}

class _KrsPageState extends State<KrsPage> {
  static const String baseUrl = "http://10.10.178.139/flutter_api/";
  List listMk = [];
  bool isLoading = true;

  // Mengambil daftar mata kuliah dari database
  Future<void> fetchMataKuliah() async {
    try {
      final response = await http.get(
        Uri.parse("${baseUrl}krs_khs.php?action=get_mk"),
      );
      var data = jsonDecode(response.body);
      if (mounted && data["success"] == true) {
        setState(() {
          listMk = data["data"];
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Mengirimkan pengajuan KRS ke backend
  Future<void> ajukanKrs(String idMk) async {
    try {
      final response = await http.post(
        Uri.parse("${baseUrl}krs_khs.php?action=ajukan_krs"),
        body: {
          "id_mahasiswa": "1", // ID dummy mahasiswa
          "id_mk": idMk,
        },
      );
      var data = jsonDecode(response.body);

      if (!mounted) return;

      if (data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"]),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Gagal mengajukan KRS"),
            backgroundColor: Colors.orange,
          ),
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
    fetchMataKuliah();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pengajuan KRS"),
        backgroundColor: Colors.indigo,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : listMk.isEmpty
              ? const Center(child: Text("Belum ada data mata kuliah"))
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: listMk.length,
                  itemBuilder: (context, index) {
                    var item = listMk[index];
                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.book, color: Colors.indigo, size: 40),
                        title: Text(
                          "${item['kode_mk']} - ${item['nama_mk']}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("SKS: ${item['sks']}"),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                          ),
                          onPressed: () => ajukanKrs(item['id'].toString()),
                          child: const Text("Ambil"),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}