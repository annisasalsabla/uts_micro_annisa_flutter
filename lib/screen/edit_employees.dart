import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Pastikan Anda mengimpor model yang diperlukan
import '../model/ModelEditEmployees.dart';
// Asumsi model Datum ada di ModelListEmployees.dart
import '../model/ModelListEmployees.dart';

class EditEmployeesPage extends StatefulWidget {
  // Pegawai yang akan diedit harus diterima melalui constructor
  final Datum employee;

  const EditEmployeesPage({super.key, required this.employee});

  @override
  State<EditEmployeesPage> createState() => _EditEmployeesPageState();
}

class _EditEmployeesPageState extends State<EditEmployeesPage> {
  final _formKey = GlobalKey<FormState>();

  // Controller untuk input data
  late TextEditingController _nameController;
  late TextEditingController _roleController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _departmentController;

  bool _isLoading = false;

  // Ganti dengan endpoint API Anda untuk edit pegawai
  // Endpoint ini harus menerima ID pegawai, misalnya: http://api/edit_employees.php/{id}
  final String _apiUrlBase = "http://192.168.185.17:8086/edit_employees.php";

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan data pegawai yang diterima
    final employee = widget.employee;
    _nameController = TextEditingController(text: employee.name);
    _roleController = TextEditingController(text: employee.role);
    _phoneController = TextEditingController(text: employee.phone);
    _emailController = TextEditingController(text: employee.email);
    _departmentController = TextEditingController(text: employee.department);
  }

  // --- Fungsi Edit Pegawai ---
  Future<void> _editEmployee() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // ID Pegawai yang akan diupdate
      final String employeeId = widget.employee.id;

      // Data baru yang akan dikirim ke API
      final Map<String, String> data = {
        'name': _nameController.text,
        'role': _roleController.text,
        'phone': _phoneController.text,
        'email': _emailController.text,
        'department': _departmentController.text,
        // ID bisa dikirim di body atau di URL (disarankan di URL)
      };

      try {
        // Gabungkan URL base dengan ID
        final Uri uri = Uri.parse('$_apiUrlBase/$employeeId');

        // Umumnya, operasi update menggunakan metode PUT, atau POST jika PUT tidak didukung server
        final response = await http.put(
          uri,
          headers: {
            // Header harus application/json jika backend membaca body sebagai JSON
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          // Menggunakan body URL-encoded agar mudah dibaca oleh PHP $_POST/file_get_contents
          body: data,
        );

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        if (response.statusCode == 200) {
          final modelResponse = modelEditEmployeesFromJson(response.body);

          if (modelResponse.isSuccess) {
            _showSnackbar('Berhasil mengupdate data: ${modelResponse.message}', Colors.green);

            // Setelah sukses, kembali ke halaman List Employees dan kirim sinyal refresh (true)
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
  // ------------------------------------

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
        title: Text('Edit Pegawai: ${widget.employee.name}', style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Tampilkan ID Pegawai
              Text(
                'ID Pegawai: ${widget.employee.id}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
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

              // --- Tombol Simpan Perubahan ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _editEmployee,
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'SIMPAN PERUBAHAN',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade700,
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