import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/ModelRegister.dart';
import 'login_employees.dart'; // Import halaman Login

class RegisterEmployeesPage extends StatefulWidget {
  const RegisterEmployeesPage({super.key});

  @override
  State<RegisterEmployeesPage> createState() => _RegisterEmployeesPageState();
}

class _RegisterEmployeesPageState extends State<RegisterEmployeesPage> {
  // GlobalKey untuk validasi form
  final _formKey = GlobalKey<FormState>();

  // Controller untuk mengambil teks dari input
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _fullnameController = TextEditingController();

  // State untuk indikator loading dan visibilitas password
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  // --- Fungsi Registrasi ---
  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Tampilkan loading
      });

      // Data yang akan dikirim ke API
      final Map<String, dynamic> data = {
        'username': _usernameController.text,
        'password': _passwordController.text,
        'email': _emailController.text,
        'fullname': _fullnameController.text,
      };

      try {
        // Ganti dengan endpoint API registrasi Anda yang sebenarnya
        final Uri uri = Uri.parse("http://192.168.185.17:8086/register.php");

        final response = await http.post(
          uri,
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: data,
        );

        // Pastikan widget masih mounted sebelum setState
        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        // Cek status code
        if (response.statusCode == 200) {
          // Parsing ModelRegister
          final modelRegister = modelRegisterFromJson(response.body);

          if (modelRegister.isSuccess) {
            _showSnackbar(context, 'Registrasi Berhasil! Silakan Login.', Colors.green);

            // --- MODIFIKASI: NAVIGASI KE HALAMAN LOGIN ---
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginEmployees()),
            );
            // ---------------------------------------------

          } else {
            // Menampilkan pesan error dari server
            _showSnackbar(context, 'Registrasi Gagal: ${modelRegister.message}', Colors.red);
          }
        } else {
          _showSnackbar(context, 'Server Error: ${response.statusCode}', Colors.red);
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        _showSnackbar(context, 'Terjadi Kesalahan Jaringan: $e', Colors.red);
      }
    }
  }
  // -------------------------

  void _showSnackbar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrasi Karyawan Baru'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(
                  'Daftar Akun Baru',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
                const SizedBox(height: 30),

                // --- Input Full Name ---
                _buildTextFormField(
                  controller: _fullnameController,
                  label: 'Nama Lengkap',
                  icon: Icons.badge,
                  validatorMessage: 'Masukkan nama lengkap',
                ),
                const SizedBox(height: 15),

                // --- Input Username ---
                _buildTextFormField(
                  controller: _usernameController,
                  label: 'Username',
                  icon: Icons.person,
                  validatorMessage: 'Masukkan username',
                ),
                const SizedBox(height: 15),

                // --- Input Email ---
                _buildTextFormField(
                  controller: _emailController,
                  label: 'Email',
                  icon: Icons.email,
                  validatorMessage: 'Masukkan email yang valid',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 15),

                // --- Input Password ---
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length < 6) {
                      return 'Password minimal 6 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),

                // --- Tombol Register ---
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : const Text(
                      'REGISTER',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String validatorMessage,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return validatorMessage;
        }
        return null;
      },
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    _fullnameController.dispose();
    super.dispose();
  }
}