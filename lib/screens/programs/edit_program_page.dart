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

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _timeController;
  late final TextEditingController _audienceController;
  late final TextEditingController _picController;
  late final TextEditingController _targetController;
  late final TextEditingController _obstacleController;

  late DateTime? _deadline;
  late String _selectedStatus;

  bool _isSaving = false;

  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);
  static const Color background = Colors.white;
  static const Color borderColor = Color(0xFFE5EAE8);

  static const List<String> _statusOptions = [
    'Belum Mulai',
    'Sedang Berjalan',
    'Selesai',
  ];

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: borderColor,
        width: 0.8,
      ),
      boxShadow: [
        BoxShadow(
          color: dark.withValues(alpha: 0.09),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.8),
          blurRadius: 2,
          offset: const Offset(0, -1),
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();

    final program = widget.program;

    _nameController = TextEditingController(text: program.name);
    _descriptionController =
        TextEditingController(text: program.description);
    _timeController =
        TextEditingController(text: program.activityTime);
    _audienceController =
        TextEditingController(text: program.audience);
    _picController =
        TextEditingController(text: program.responsible);
    _targetController = TextEditingController(text: program.target);
    _obstacleController =
        TextEditingController(text: program.obstacle);

    _deadline = program.deadline;

    if (program.status == 'Selesai') {
      _selectedStatus = 'Selesai';
    } else if (program.status == 'Sedang Berjalan' ||
        program.status == 'Berjalan') {
      _selectedStatus = 'Sedang Berjalan';
    } else {
      _selectedStatus = 'Belum Mulai';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _timeController.dispose();
    _audienceController.dispose();
    _picController.dispose();
    _targetController.dispose();
    _obstacleController.dispose();
    super.dispose();
  }

  int get _progress {
    switch (_selectedStatus) {
      case 'Sedang Berjalan':
        return 50;
      case 'Selesai':
        return 100;
      default:
        return 0;
    }
  }

  String _statusForDatabase() {
    switch (_selectedStatus) {
      case 'Sedang Berjalan':
        return 'Sedang Berjalan';
      case 'Selesai':
        return 'Selesai';
      default:
        return 'Belum Dimulai';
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

  Future<void> _selectDeadline() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      helpText: 'Pilih Deadline Program',
      cancelText: 'Batal',
      confirmText: 'Pilih',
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

    if (selectedDate != null && mounted) {
      setState(() {
        _deadline = selectedDate;
      });
    }
  }

  InputDecoration _inputDecoration({
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF9AA6A2),
        fontSize: 14,
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAF9),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: borderColor,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    String? hint,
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
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(
            color: dark,
            fontSize: 14,
          ),
          decoration: _inputDecoration(hint: hint),
          validator: (value) {
            if (required &&
                (value == null || value.trim().isEmpty)) {
              return '$label wajib diisi';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDeadlineField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Deadline',
          style: TextStyle(
            color: dark,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        InkWell(
          onTap: _selectDeadline,
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: _inputDecoration(
              hint: 'Pilih tanggal deadline',
              suffixIcon: const Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: primary,
              ),
            ),
            child: Text(
              _deadline == null ? '' : _formatDate(_deadline!),
              style: TextStyle(
                color: _deadline == null ? muted : dark,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status',
          style: TextStyle(
            color: dark,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          initialValue: _selectedStatus,
          isExpanded: true,
          decoration: _inputDecoration(),
          icon: const Icon(
            Icons.arrow_drop_down,
            color: primary,
          ),
          items: _statusOptions.map((status) {
            return DropdownMenuItem<String>(
              value: status,
              child: Text(
                status,
                style: const TextStyle(
                  color: dark,
                  fontSize: 14,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedStatus = value;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildProgress() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Persentase Progres: $_progress%',
          style: const TextStyle(
            color: dark,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: _progress / 100,
            minHeight: 10,
            backgroundColor: const Color(0xFFE9EFED),
            valueColor: const AlwaysStoppedAnimation<Color>(
              primary,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih deadline program.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final updatedProgram = widget.program.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        activityTime: _timeController.text.trim(),
        audience: _audienceController.text.trim(),
        responsible: _picController.text.trim(),
        target: _targetController.text.trim(),
        deadline: _deadline!,
        status: _statusForDatabase(),
        obstacle: _obstacleController.text.trim(),
        progress: _progress,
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
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 72,
        titleSpacing: 8,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Program Kerja',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
            children: [
              Text(
                'Departemen: ${widget.program.department}',
                style: const TextStyle(
                  color: muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          color: primary,
                          size: 21,
                        ),
                        SizedBox(width: 9),
                        Text(
                          'Informasi Program Kerja',
                          style: TextStyle(
                            color: dark,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    _buildField(
                      label: 'Nama Program Kerja',
                      controller: _nameController,
                      hint: 'Masukkan nama program kerja',
                    ),

                    const SizedBox(height: 16),

                    _buildField(
                      label: 'Deskripsi Kegiatan',
                      controller: _descriptionController,
                      hint: 'Jelaskan kegiatan program kerja',
                      maxLines: 3,
                    ),

                    const SizedBox(height: 16),

                    _buildField(
                      label: 'Waktu Pelaksanaan',
                      controller: _timeController,
                      hint: 'Contoh: Agustus 2026',
                    ),

                    const SizedBox(height: 16),

                    _buildField(
                      label: 'Sasaran',
                      controller: _audienceController,
                      hint: 'Masukkan sasaran kegiatan',
                    ),

                    const SizedBox(height: 16),

                    _buildField(
                      label: 'PIC (Penanggung Jawab)',
                      controller: _picController,
                      hint: 'Nama penanggung jawab',
                    ),

                    const SizedBox(height: 16),

                    _buildField(
                      label: 'Target',
                      controller: _targetController,
                      hint: 'Masukkan target kegiatan',
                    ),

                    const SizedBox(height: 16),

                    _buildDeadlineField(),

                    const SizedBox(height: 16),

                    _buildStatusField(),

                    const SizedBox(height: 16),

                    _buildProgress(),

                    const SizedBox(height: 16),

                    _buildField(
                      label: 'Kendala (dilaporkan Kadep)',
                      controller: _obstacleController,
                      hint: 'Masukkan kendala jika ada',
                      maxLines: 3,
                      required: false,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        primary.withValues(alpha: 0.6),
                    elevation: 3,
                    shadowColor:
                        primary.withValues(alpha: 0.25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 21,
                          width: 21,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Simpan Perubahan',
                          style: TextStyle(
                            fontSize: 15,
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
