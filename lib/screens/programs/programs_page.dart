import 'package:flutter/material.dart';

import '../../models/program_model.dart';
import '../../services/program_service.dart';
import 'add_program_page.dart';
import 'edit_program_page.dart';
import 'program_detail_page.dart';

class ProgramsPage extends StatefulWidget {
  final String role;
  final String department;

  const ProgramsPage({
    super.key,
    this.role = 'Publik',
    this.department = 'Semua',
  });

  @override
  State<ProgramsPage> createState() => _ProgramsPageState();
}

class _ProgramsPageState extends State<ProgramsPage> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedDepartment = 'Semua';

  late Future<List<ProgramModel>> _programFuture;

  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);
  static const Color background = Colors.white;

  final List<String> departments = [
    'Semua',
    'PSDM',
    'Kastrad',
    'Sosmas',
    'Kewirausahaan',
    'Kominfo',
  ];

  bool get isKadep => widget.role == 'Kadep';
  bool get isBPH => widget.role == 'BPH';

  @override
  void initState() {
    super.initState();

    if (isKadep) {
      selectedDepartment = widget.department;
    }

    _loadPrograms();
  }

  void _loadPrograms() {
    if (isKadep) {
      _programFuture =
          ProgramService.getProgramsByDepartment(widget.department);
    } else {
      _programFuture = ProgramService.getAllPrograms();
    }
  }

  Future<void> _refreshPrograms() async {
    setState(() {
      _loadPrograms();
    });

    await _programFuture;
  }

  List<ProgramModel> _filterPrograms(
    List<ProgramModel> programs,
  ) {
    final keyword = searchController.text.toLowerCase();

    return programs.where((program) {
      final matchesSearch =
          program.name.toLowerCase().contains(keyword) ||
          program.description.toLowerCase().contains(keyword) ||
          program.responsible.toLowerCase().contains(keyword);

      final matchesDepartment =
          isKadep ||
          selectedDepartment == 'Semua' ||
          program.department == selectedDepartment;

      return matchesSearch && matchesDepartment;
    }).toList();
  }

  Future<void> _openAddProgram() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddProgramPage(
          department: widget.department,
        ),
      ),
    );

    if (result == true && mounted) {
      await _refreshPrograms();
    }
  }

  Future<void> _openEditProgram(ProgramModel program) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProgramPage(
          program: program,
        ),
      ),
    );

    if (result == true && mounted) {
      await _refreshPrograms();
    }
  }

  Future<void> _openProgramDetail(ProgramModel program) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProgramDetailPage(
          program: program,
          role: widget.role,
        ),
      ),
    );

    if (result == true && mounted) {
      await _refreshPrograms();
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.green;
      case 'Sedang Berjalan':
      case 'Berjalan':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: muted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgramCard(ProgramModel program) {
    final statusColor = _statusColor(program.status);

    return InkWell(
      onTap: () => _openProgramDetail(program),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFFE5EAE8),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF20312E).withValues(alpha: 0.09),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.8),
              blurRadius: 2,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    program.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    program.status,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
                if (isKadep) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => _openEditProgram(program),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: primary,
                    ),
                    tooltip: 'Edit program',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(
              program.description,
              style: const TextStyle(
                fontSize: 13,
                color: muted,
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),
            _buildInfoRow(
              Icons.account_balance_outlined,
              program.department,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.person_outline,
              program.responsible,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.flag_outlined,
              program.target,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.calendar_today_outlined,
              '${program.deadline.day}/'
              '${program.deadline.month}/'
              '${program.deadline.year}',
            ),
            if (program.obstacle.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Kendala: ${program.obstacle}',
                  style: const TextStyle(
                    color: Colors.deepOrange,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Lihat Detail',
                  style: TextStyle(
                    color: primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 5),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: primary,
                  size: 15,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5EAE8),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF20312E).withValues(alpha: 0.09),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.8),
            blurRadius: 2,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F2EF),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.assignment_outlined,
              size: 38,
              color: primary,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Belum Ada Program Kerja',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Program kerja yang tersedia akan ditampilkan '
            'di halaman ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: muted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Program Kerja',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
      ),
      floatingActionButton: isKadep
          ? FloatingActionButton.extended(
              onPressed: _openAddProgram,
              backgroundColor: primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Program'),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshPrograms,
          color: primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daftar Program Kerja',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  isKadep
                      ? 'Kelola program kerja departemen ${widget.department}.'
                      : isBPH
                          ? 'Pantau program kerja seluruh departemen DEMA.'
                          : 'Lihat informasi program kerja DEMA Fakultas Sains dan Teknologi.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari program kerja...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: primary,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (!isKadep) ...[
                  const Text(
                    'Filter Departemen',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: departments.map((department) {
                      final isSelected =
                          selectedDepartment == department;

                      return ChoiceChip(
                        label: Text(department),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            selectedDepartment = department;
                          });
                        },
                        selectedColor: primary,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : dark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        side: BorderSide.none,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daftar Kegiatan',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                    Text(
                      isKadep
                          ? widget.department
                          : selectedDepartment,
                      style: const TextStyle(
                        fontSize: 11,
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FutureBuilder<List<ProgramModel>>(
                  future: _programFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(35),
                          child: CircularProgressIndicator(
                            color: primary,
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Gagal mengambil data: ${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.red,
                          ),
                        ),
                      );
                    }

                    final allPrograms = snapshot.data ?? [];

                    final filteredPrograms =
                        _filterPrograms(allPrograms);

                    if (filteredPrograms.isEmpty) {
                      return _buildEmptyState();
                    }

                    return Column(
                      children: filteredPrograms
                          .map(_buildProgramCard)
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
