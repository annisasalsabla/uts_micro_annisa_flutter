import 'package:flutter/material.dart';
import 'dart:convert'; // DITAMBAHKAN: Diperlukan untuk parsing JSON jika Anda tidak mengimpor file ini secara eksplisit di model Anda
import 'package:http/http.dart' as http;

// Import model yang Anda sediakan
// Asumsi ModelAddEmployees.dart memiliki struktur yang sama dengan ModelRegister
import '../model/ModelRegister.dart';

class AddEmployeesPage extends StatefulWidget {
  const AddEmployeesPage({super.key});

  @override
  State<AddEmployeesPage> createState() => _AddEmployeesPageState();
}

class _AddEmployeesPageState extends State<AddEmployeesPage> {
  // GlobalKey untuk validasi form
  final _formKey = GlobalKey<FormState>();

  // Controller untuk input data
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();

  bool _isLoading = false;

  // PERBAIKAN UTAMA: Ganti placeholder dengan URL IP/Port yang Anda gunakan
  final String _apiUrl = 'http://192.168.185.17:8086/add_employees.php';

  // --- Fungsi Tambah Pegawai ---
  Future<void> _addEmployee() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Mulai loading
      });

      // Data yang akan dikirim ke API
      final Map<String, String> data = {
        'name': _nameController.text,
        'role': _roleController.text,
        'phone': _phoneController.text,
        'email': _emailController.text,
        'department': _departmentController.text,
      };

      try {
        final response = await http.post(
          Uri.parse(_apiUrl),
          // Menggunakan x-www-form-urlencoded agar mudah dibaca oleh PHP $_POST
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: data,
        );

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        if (response.statusCode == 200) {
          // Menggunakan modelRegisterFromJson karena strukturnya sama (isSuccess, message)
          final modelResponse = modelRegisterFromJson(response.body);

          if (modelResponse.isSuccess) {
            _showSnackbar('Berhasil menambah pegawai: ${modelResponse.message}', Colors.green);

            // Setelah sukses, kembali ke halaman sebelumnya (List Employees) dan kirim sinyal refresh (true)
            Navigator.pop(context, true);
          } else {
            _showSnackbar('Gagal: ${modelResponse.message}', Colors.red);
          }
        } else {
          _showSnackbar('Server Error: ${response.statusCode}', Colors.red);
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('Terjadi Kesalahan Jaringan: $e', Colors.red);
      }
    }
  }
  // -----------------------------

  void _showSnackbar(String message, Color color) {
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
        title: const Text('Tambah Pegawai Baru', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Data Pegawai',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueAccent),
              ),
              const Divider(height: 30),

              // --- Input Name ---
              _buildTextFormField(
                controller: _nameController,
                label: 'Nama Lengkap',
                icon: Icons.person,
                validatorMessage: 'Nama wajib diisi',
              ),
              const SizedBox(height: 15),

              // --- Input Role ---
              _buildTextFormField(
                controller: _roleController,
                label: 'Jabatan (Role)',
                icon: Icons.work,
                validatorMessage: 'Jabatan wajib diisi',
              ),
              const SizedBox(height: 15),

              // --- Input Department ---
              _buildTextFormField(
                controller: _departmentController,
                label: 'Departemen',
                icon: Icons.business,
                validatorMessage: 'Departemen wajib diisi',
              ),
              const SizedBox(height: 15),

              // --- Input Phone ---
              _buildTextFormField(
                controller: _phoneController,
                label: 'Nomor Telepon',
                icon: Icons.phone,
                validatorMessage: 'Nomor telepon wajib diisi',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 15),

              // --- Input Email ---
              _buildTextFormField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.email,
                validatorMessage: 'Email wajib diisi',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 30),

              // --- Tombol Simpan ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _addEmployee,
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'SIMPAN PEGAWAI',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pembantu untuk TextFormField yang konsisten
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
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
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
    _nameController.dispose();
    _roleController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    super.dispose();
  }
}