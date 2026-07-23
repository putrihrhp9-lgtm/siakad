import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'register_page.dart';
import 'admin_dashboard.dart';
import 'dosen_dashboard.dart';
import 'mahasiswa_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const String baseUrl = "http://10.10.178.139/flutter_api/";
  final TextEditingController username = TextEditingController();
  final TextEditingController password = TextEditingController();

  bool apiConnected = false;
  bool isLoading = false;
  Timer? timer;

  void clearLogin() {
    username.clear();
    password.clear();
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

  Future<void> login() async {
    if (username.text.trim().isEmpty || password.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Username dan Password wajib diisi"),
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

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse("${baseUrl}login.php"),
        body: {"username": username.text, "password": password.text},
      );
      var data = jsonDecode(response.body);
      // GANTI BAGIAN INI DI login_page.dart:
if (data["success"] == true) {
  String role = data["role"] ?? "mahasiswa";
  String namaUser = data["nama"] ?? "";

  clearLogin();
  Future.delayed(const Duration(seconds: 1), () {
    Widget targetPage;
    if (role == 'admin') {
      targetPage = AdminDashboard(nama: namaUser);
    } else if (role == 'dosen') {
      targetPage = DosenDashboard(nama: namaUser);
    } else {
      targetPage = MahasiswaDashboard(nama: namaUser);
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => targetPage),
    );
  });
} else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Username atau Password Salah"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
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
    username.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue, Colors.indigo],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              elevation: 15,
              margin: const EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.school, size: 80, color: Colors.indigo),
                    const SizedBox(height: 10),
                    const Text(
                      "LOGIN",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 15,
                          color: apiConnected ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 5),
                        Text(apiConnected ? "API Online" : "API Offline"),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: username,
                      decoration: const InputDecoration(
                        labelText: "Username",
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Password",
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : login,
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("LOGIN"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        clearLogin();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RegisterPage()),
                        );
                      },
                      child: const Text("Belum punya akun? Register"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}