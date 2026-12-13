import 'package:flutter/material.dart';
import '../../models/program_model.dart';
import '../../services/program_service.dart';

class AddProgramPage extends StatefulWidget {
  final String department;

  const AddProgramPage({
    super.key,
    required this.department,
  });

  @override
  State<AddProgramPage> createState() => _AddProgramPageState();
}

class _AddProgramPageState extends State<AddProgramPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _responsibleController = TextEditingController();
  final _targetController = TextEditingController();

  DateTime? _deadline;
  bool _isLoading = false;

  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _responsibleController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _selectDeadline() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (selectedDate != null) {
      setState(() {
        _deadline = selectedDate;
      });
    }
  }

  Future<void> _saveProgram() async {
    if (!_formKey.currentState!.validate()) return;

    if (_deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih deadline program kerja.'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final program = ProgramModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        department: widget.department,
        responsible: _responsibleController.text.trim(),
        target: _targetController.text.trim(),
        deadline: _deadline!,
        createdAt: DateTime.now(),
      );

        await ProgramService.addProgram(
        program,
        department: widget.department,
        );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Program kerja berhasil ditambahkan!'),
          backgroundColor: primary,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan program: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: dark,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label wajib diisi';
            }
            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        title: const Text(
          'Tambah Program Kerja',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF5F7F8),
        elevation: 0,
        iconTheme: const IconThemeData(color: dark),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // INFORMASI DEPARTEMEN
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_outlined,
                        color: primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Departemen',
                              style: TextStyle(
                                color: dark,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              widget.department,
                              style: const TextStyle(
                                color: primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                _buildTextField(
                  label: 'Nama Program Kerja',
                  hint: 'Masukkan nama program kerja',
                  controller: _nameController,
                ),

                const SizedBox(height: 20),

                _buildTextField(
                  label: 'Deskripsi Program',
                  hint: 'Jelaskan program kerja',
                  controller: _descriptionController,
                  maxLines: 3,
                ),

                const SizedBox(height: 20),

                _buildTextField(
                  label: 'Penanggung Jawab',
                  hint: 'Nama penanggung jawab',
                  controller: _responsibleController,
                ),

                const SizedBox(height: 20),

                _buildTextField(
                  label: 'Target Program',
                  hint: 'Contoh: 100 peserta',
                  controller: _targetController,
                ),

                const SizedBox(height: 20),

                const Text(
                  'Deadline Program',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: dark,
                  ),
                ),

                const SizedBox(height: 8),

                InkWell(
                  onTap: _selectDeadline,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          color: primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _deadline == null
                                ? 'Pilih tanggal deadline'
                                : '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}',
                            style: TextStyle(
                              color: _deadline == null
                                  ? Colors.grey
                                  : dark,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_drop_down,
                          color: muted,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProgram,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text(
                            'Simpan Program Kerja',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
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
}
