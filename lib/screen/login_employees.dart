import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uts_micro_annisa_flutter/screen/list_employees.dart';
import 'package:uts_micro_annisa_flutter/screen/register_employees.dart';
import '../model/ModelLogin.dart';

class LoginEmployees extends StatefulWidget {
  const LoginEmployees({Key? key}) : super(key: key);

  @override
  State<LoginEmployees> createState() => _LoginEmployeesState();
}

class _LoginEmployeesState extends State<LoginEmployees> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameC = TextEditingController();
  final TextEditingController _passwordC = TextEditingController();

  bool _isLoading = false;
  bool _obscure = true;

  // Warna utama tema
  static const Color primaryColor = Color(0xFF06579E);
  static const Color textColor = Color(0xFF333333);

  Future<void> loginUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      var url = Uri.parse("http://192.168.185.17:8086/login.php");

      var response = await http.post(
        url,
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "username": _usernameC.text.trim(),
          "password": _passwordC.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        final data = modelLoginFromJson(response.body);

        if (data.isSuccess) {
          // Navigasi ke ListEmployeesPage
          if (!mounted) return; // Cegah error jika widget sudah dispose
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login berhasil! Selamat datang ${data.data.username}")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ListEmployeesPage()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data.message)),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Terjadi kesalahan server: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_person_sharp, size: 80, color: primaryColor),
                const SizedBox(height: 10),
                const Text(
                  "Selamat Datang",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const Text(
                  "Akses Pegawai",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, color: textColor),
                ),
                const SizedBox(height: 50),

                // Username
                TextFormField(
                  controller: _usernameC,
                  decoration: InputDecoration(
                    labelText: "Username",
                    labelStyle: const TextStyle(color: primaryColor),
                    prefixIcon: const Icon(Icons.person_outline, color: primaryColor),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                  validator: (value) => value == null || value.isEmpty ? "Username tidak boleh kosong" : null,
                ),
                const SizedBox(height: 25),

                // Password
                TextFormField(
                  controller: _passwordC,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: "Password",
                    labelStyle: const TextStyle(color: primaryColor),
                    prefixIcon: const Icon(Icons.lock_outline, color: primaryColor),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: primaryColor),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                  validator: (value) => value == null || value.isEmpty ? "Password tidak boleh kosong" : null,
                ),
                const SizedBox(height: 40),

                // Tombol Login
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : loginUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Login", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),

                // Register
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text("Belum punya akun?", style: TextStyle(color: Colors.grey)),
                    ),
                    Expanded(child: Divider(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterEmployeesPage()),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(color: primaryColor, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("Daftar Akun Baru", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
