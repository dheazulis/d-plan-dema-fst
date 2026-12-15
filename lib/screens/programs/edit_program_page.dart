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
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  late final TextEditingController responsibleController;
  late final TextEditingController targetController;
  late final TextEditingController activityTimeController;
  late final TextEditingController audienceController;
  late final TextEditingController obstacleController;

  late DateTime selectedDeadline;
  late String selectedStatus;

  bool isSaving = false;

  static const Color primary = Color(0xFF176B5B);
  static const Color background = Color(0xFFF5F7F8);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);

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
    activityTimeController =
        TextEditingController(text: program.activityTime);
    audienceController =
        TextEditingController(text: program.audience);
    obstacleController =
        TextEditingController(text: program.obstacle);

    selectedDeadline = program.deadline;
    selectedStatus = program.status;
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    responsibleController.dispose();
    targetController.dispose();
    activityTimeController.dispose();
    audienceController.dispose();
    obstacleController.dispose();
    super.dispose();
  }

  int get progressValue {
    switch (selectedStatus) {
      case 'Sedang Berjalan':
        return 50;
      case 'Selesai':
        return 100;
      default:
        return 0;
    }
  }

  Future<void> _selectDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDeadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: dark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDeadline = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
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
        activityTime: activityTimeController.text.trim(),
        audience: audienceController.text.trim(),
        deadline: selectedDeadline,
        status: selectedStatus,
        obstacle: obstacleController.text.trim(),
        progress: progressValue,
      );

      await ProgramService.updateProgram(
        updatedProgram,
        department: widget.program.department,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Program kerja berhasil diperbarui.'),
          backgroundColor: primary,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui program: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: dark,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(
            color: dark,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: muted,
              fontSize: 13,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE1E8E5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE1E8E5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: primary,
                width: 1.5,
              ),
            ),
          ),
          validator: (value) {
            if (required &&
                (value == null || value.trim().isEmpty)) {
              return '$label tidak boleh kosong';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildStatusField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status Program Kerja',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedStatus,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE1E8E5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE1E8E5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: primary),
            ),
          ),
          items: const [
            DropdownMenuItem(
              value: 'Belum Dimulai',
              child: Text('Belum Dimulai'),
            ),
            DropdownMenuItem(
              value: 'Sedang Berjalan',
              child: Text('Sedang Berjalan'),
            ),
            DropdownMenuItem(
              value: 'Selesai',
              child: Text('Selesai'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                selectedStatus = value;
              });
            }
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Progres otomatis: $progressValue%',
          style: const TextStyle(
            color: muted,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildDeadlineField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Target Deadline',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectDeadline,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE1E8E5)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _formatDate(selectedDeadline),
                    style: const TextStyle(
                      color: dark,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: muted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: muted,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: dark,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Program Kerja',
          style: TextStyle(
            color: dark,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE8EEEB)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.edit_note,
                      color: primary,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Perbarui Informasi Program',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.program.department,
                          style: const TextStyle(
                            fontSize: 12,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _buildSectionTitle(
              'Informasi Program',
              'Perbarui informasi dasar program kerja.',
            ),

            const SizedBox(height: 16),

            _buildField(
              label: 'Nama Program Kerja',
              controller: nameController,
              hint: 'Masukkan nama program kerja',
            ),

            const SizedBox(height: 16),

            _buildField(
              label: 'Deskripsi Program',
              controller: descriptionController,
              hint: 'Jelaskan program kerja',
              maxLines: 4,
            ),

            const SizedBox(height: 16),

            _buildField(
              label: 'Penanggung Jawab',
              controller: responsibleController,
              hint: 'Nama penanggung jawab',
            ),

            const SizedBox(height: 16),

            _buildField(
              label: 'Target Program',
              controller: targetController,
              hint: 'Masukkan target program',
              maxLines: 2,
            ),

            const SizedBox(height: 24),

            _buildSectionTitle(
              'Informasi Pelaksanaan',
              'Lengkapi informasi waktu dan sasaran kegiatan.',
            ),

            const SizedBox(height: 16),

            _buildField(
              label: 'Waktu Pelaksanaan',
              controller: activityTimeController,
              hint: 'Contoh: Januari - Februari 2027',
            ),

            const SizedBox(height: 16),

            _buildField(
              label: 'Sasaran Peserta',
              controller: audienceController,
              hint: 'Contoh: Mahasiswa FST',
            ),

            const SizedBox(height: 16),

            _buildDeadlineField(),

            const SizedBox(height: 24),

            _buildSectionTitle(
              'Progres Program',
              'Pilih kondisi terbaru program kerja.',
            ),

            const SizedBox(height: 16),

            _buildStatusField(),

            const SizedBox(height: 16),

            _buildField(
              label: 'Kendala Program',
              controller: obstacleController,
              hint: 'Tuliskan kendala jika ada',
              maxLines: 3,
              required: false,
            ),

            const SizedBox(height: 28),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isSaving ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: primary.withOpacity(0.5),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
