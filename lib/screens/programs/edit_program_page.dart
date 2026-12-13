import 'package:flutter/material.dart';

import '../../models/program_model.dart';
import '../../services/program_service.dart';

class EditProgramPage extends StatefulWidget {
  final ProgramModel program;

  const EditProgramPage({
    super.key,
    required this.program,
  });

  @override
  State<EditProgramPage> createState() => _EditProgramPageState();
}

class _EditProgramPageState extends State<EditProgramPage> {
  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);

  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController descriptionController;
  late TextEditingController responsibleController;
  late TextEditingController targetController;
  late TextEditingController obstacleController;

  late DateTime selectedDeadline;
  late String selectedStatus;

  bool isSaving = false;

  final List<String> statusOptions = [
    'Belum Dimulai',
    'Sedang Berjalan',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();

    final program = widget.program;

    nameController = TextEditingController(text: program.name);
    descriptionController =
        TextEditingController(text: program.description);
    responsibleController =
        TextEditingController(text: program.responsible);
    targetController = TextEditingController(text: program.target);
    obstacleController = TextEditingController(text: program.obstacle);

    selectedDeadline = program.deadline;
    selectedStatus = program.status;
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    responsibleController.dispose();
    targetController.dispose();
    obstacleController.dispose();
    super.dispose();
  }

  Future<void> _selectDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDeadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDeadline = picked;
      });
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    try {
      final updatedProgram = widget.program.copyWith(
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        responsible: responsibleController.text.trim(),
        target: targetController.text.trim(),
        deadline: selectedDeadline,
        status: selectedStatus,
        obstacle: obstacleController.text.trim(),
      );

    await ProgramService.updateProgram(
    updatedProgram,
    department: widget.program.department,
    );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Program kerja berhasil diperbarui!'),
          backgroundColor: primary,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui program: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primary),
              ),
              contentPadding: const EdgeInsets.all(14),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label tidak boleh kosong';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        title: const Text('Edit Program Kerja'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildField('Nama Program Kerja', nameController),
              _buildField(
                'Deskripsi Kegiatan',
                descriptionController,
                maxLines: 3,
              ),
              _buildField(
                'Penanggung Jawab',
                responsibleController,
              ),
              _buildField('Target Kegiatan', targetController),

              const Text(
                'Deadline',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: dark,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _selectDeadline,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_month, color: primary),
                      const SizedBox(width: 10),
                      Text(
                        '${selectedDeadline.day}/'
                        '${selectedDeadline.month}/'
                        '${selectedDeadline.year}',
                      ),
                      const Spacer(),
                      const Icon(Icons.edit_calendar, color: muted),
                    ],
                  ),
                ),
              ),

              const Text(
                'Status Program',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: dark,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: statusOptions.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedStatus = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              _buildField(
                'Kendala Program Kerja',
                obstacleController,
                maxLines: 3,
              ),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSaving ? null : _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Simpan Perubahan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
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
}
