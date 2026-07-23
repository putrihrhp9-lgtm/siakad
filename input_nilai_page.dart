import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class InputNilaiPage extends StatefulWidget {
  const InputNilaiPage({super.key});

  @override
  State<InputNilaiPage> createState() => _InputNilaiPageState();
}

class _InputNilaiPageState extends State<InputNilaiPage> {
  static const String baseUrl = "http://10.10.178.139/flutter_api/";

  final TextEditingController idKrsController = TextEditingController();
  final TextEditingController tugasController = TextEditingController();
  final TextEditingController utsController = TextEditingController();
  final TextEditingController uasController = TextEditingController();

  bool isLoading = false;

  Future<void> simpanNilai() async {
    if (idKrsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ID KRS wajib diisi"), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse("${baseUrl}simpan_nilai.php"),
        body: {
          "id_krs": idKrsController.text,
          "nilai_tugas": tugasController.text,
          "nilai_uts": utsController.text,
          "nilai_uas": uasController.text,
        },
      );

      var data = jsonDecode(response.body);

      if (!mounted) return;

      if (data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${data['message']} (Nilai Akhir: ${data['nilai_akhir']})"), backgroundColor: Colors.green),
        );
        idKrsController.clear();
        tugasController.clear();
        utsController.clear();
        uasController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Gagal menyimpan"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    idKrsController.dispose();
    tugasController.dispose();
    utsController.dispose();
    uasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Input Nilai Mahasiswa"),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 10,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text("FORM PENILAIAN", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(
                  controller: idKrsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "ID KRS", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tugasController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Nilai Tugas", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: utsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Nilai UTS", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: uasController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Nilai UAS", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : simpanNilai,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("SIMPAN NILAI"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}