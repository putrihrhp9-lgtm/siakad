import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String baseUrl = "http://10.10.178.139/flutter_api/";

  final TextEditingController nim = TextEditingController();
  final TextEditingController nama = TextEditingController();
  final TextEditingController jurusan = TextEditingController();
  final TextEditingController alamat = TextEditingController();

  bool apiConnected = false;
  Timer? timer;

  void clearMahasiswa() {
    nim.clear();
    nama.clear();
    jurusan.clear();
    alamat.clear();
  }

  Future<bool> checkStatusApi() async {
    try {
      final response = await http.get(Uri.parse("${baseUrl}cek_koneksi.php"));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        bool status = data["status"] == true;
        if (mounted) {
          setState(() {
            apiConnected = status;
          });
        }
        return status;
      }
      if (mounted) {
        setState(() {
          apiConnected = false;
        });
      }
      return false;
    } catch (e) {
      if (mounted) {
        setState(() {
          apiConnected = false;
        });
      }
      return false;
    }
  }

  Future<void> simpan() async {
    if (nim.text.trim().isEmpty ||
        nama.text.trim().isEmpty ||
        jurusan.text.trim().isEmpty ||
        alamat.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Semua data mahasiswa wajib diisi"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    bool apiAktif = await checkStatusApi();
    if (!apiAktif) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Server API Tidak Terhubung"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      var response = await http.post(
        Uri.parse("${baseUrl}simpan_mahasiswa.php"),
        body: {
          "nim": nim.text,
          "nama": nama.text,
          "jurusan": jurusan.text,
          "alamat": alamat.text,
        },
      );
      var data = jsonDecode(response.body);
      if (data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data Berhasil Disimpan"),
            backgroundColor: Colors.green,
          ),
        );
        clearMahasiswa();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data Gagal Disimpan"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void logout() {
    clearMahasiswa();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    checkStatusApi();
    timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      checkStatusApi();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    nim.dispose();
    nama.dispose();
    jurusan.dispose();
    alamat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Mahasiswa"),
        backgroundColor: Colors.indigo,
        actions: [
          Row(
            children: [
              Icon(
                Icons.circle,
                color: apiConnected ? Colors.green : Colors.red,
                size: 15,
              ),
              const SizedBox(width: 5),
              Text(apiConnected ? "Online" : "Offline"),
              const SizedBox(width: 10),
            ],
          ),
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Card(
                color: apiConnected
                    ? Colors.green.shade100
                    : Colors.red.shade100,
                child: ListTile(
                  leading: Icon(
                    apiConnected ? Icons.cloud_done : Icons.cloud_off,
                    color: apiConnected ? Colors.green : Colors.red,
                  ),
                  title: Text(
                    apiConnected ? "API Terhubung" : "API Tidak Terhubung",
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.school, size: 80, color: Colors.indigo),
                      const SizedBox(height: 10),
                      const Text(
                        "FORM DATA MAHASISWA",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: nim,
                        decoration: const InputDecoration(
                          labelText: "NIM",
                          prefixIcon: Icon(Icons.badge),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: nama,
                        decoration: const InputDecoration(
                          labelText: "Nama",
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: jurusan,
                        decoration: const InputDecoration(
                          labelText: "Jurusan",
                          prefixIcon: Icon(Icons.school),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: alamat,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Alamat",
                          prefixIcon: Icon(Icons.home),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: simpan,
                          icon: const Icon(Icons.save),
                          label: const Text("SIMPAN DATA"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}