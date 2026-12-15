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
  static const Color background = Color(0xFFFBF3F0);
  static const Color borderColor = Color(0xFFD4BCB9);

  static const List<String> _statusOptions = [
    'Belum Mulai',
    'Sedang Berjalan',
    'Selesai',
  ];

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

    // Menyesuaikan status lama dengan label pada mockup.
    if (program.status == 'Selesai') {
      _selectedStatus = 'Selesai';
    } else if (program.status == 'Sedang Berjalan' ||
        program.status == 'Berjalan') {
      _selectedStatus = 'Sedang Berjalan';
    } else {
      _selectedStatus = 'Direncanakan';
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
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now(),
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
        _deadline = picked;
      });
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF604746),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            style: const TextStyle(
              color: Color(0xFF342626),
              fontSize: 14,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: borderColor,
                  width: 1.3,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: borderColor,
                  width: 1.3,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: primary,
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: Colors.red),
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
      ),
    );
  }

  Widget _buildDeadlineField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Deadline',
            style: TextStyle(
              color: Color(0xFF604746),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          InkWell(
            onTap: _selectDeadline,
            borderRadius: BorderRadius.circular(11),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: borderColor,
                  width: 1.3,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _deadline == null
                          ? 'Pilih tanggal deadline'
                          : _formatDate(_deadline!),
                      style: const TextStyle(
                        color: Color(0xFF342626),
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 19,
                    color: muted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status',
            style: TextStyle(
              color: Color(0xFF604746),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          DropdownButtonFormField<String>(
            initialValue: _selectedStatus,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: borderColor,
                  width: 1.3,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: primary),
              ),
            ),
            icon: const Icon(
              Icons.arrow_drop_down,
              color: dark,
            ),
            items: _statusOptions.map((status) {
              return DropdownMenuItem<String>(
                value: status,
                child: Text(
                  status,
                  style: const TextStyle(
                    color: Color(0xFF342626),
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
      ),
    );
  }

  Widget _buildProgress() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Persentase Progres: $_progress%',
            style: const TextStyle(
              color: Color(0xFF604746),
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
              backgroundColor: const Color(0xFFE9DCD8),
              valueColor: const AlwaysStoppedAnimation<Color>(
                primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    if (_deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih deadline program.'),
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
        title: const Text(
          'Edit Program Kerja',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 25),
            children: [
              Text(
                'Departemen: ${widget.program.department}',
                style: const TextStyle(
                  color: Color(0xFF806B68),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),

              _buildTextField(
                label: 'Nama Program Kerja',
                controller: _nameController,
              ),

              _buildTextField(
                label: 'Deskripsi Kegiatan',
                controller: _descriptionController,
                maxLines: 3,
              ),

              _buildTextField(
                label: 'Waktu Pelaksanaan',
                controller: _timeController,
              ),

              _buildTextField(
                label: 'Sasaran',
                controller: _audienceController,
              ),

              _buildTextField(
                label: 'PIC (Penanggung Jawab)',
                controller: _picController,
              ),

              _buildTextField(
                label: 'Target',
                controller: _targetController,
              ),

              _buildDeadlineField(),

              _buildStatusField(),

              _buildProgress(),

              _buildTextField(
                label: 'Kendala (dilaporkan Kadep)',
                controller: _obstacleController,
                maxLines: 3,
                required: false,
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: 49,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 21,
                          height: 21,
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
            ],
          ),
        ),
      ),
    );
  }
}
