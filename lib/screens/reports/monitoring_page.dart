import 'package:flutter/material.dart';

import '../../models/program_model.dart';
import '../../services/program_service.dart';
import '../programs/edit_program_page.dart';

class MonitoringPage extends StatefulWidget {
  final String role;
  final String department;

  const MonitoringPage({
    super.key,
    required this.role,
    required this.department,
  });

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);
  static const Color background = Color(0xFFF5F7F8);

  final TextEditingController searchController =
      TextEditingController();

  final List<String> departments = [
    'PSDM',
    'Kastrad',
    'Sosmas',
    'Kewirausahaan',
    'Kominfo',
  ];

  String selectedDepartment = 'Semua';

  late Future<List<ProgramModel>> programsFuture;

  bool get isBPH => widget.role == 'BPH';
  bool get isKadep => widget.role == 'Kadep';

  @override
  void initState() {
    super.initState();
    loadPrograms();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void loadPrograms() {
    if (isKadep) {
      programsFuture =
          ProgramService.getProgramsByDepartment(
        widget.department,
      );
    } else {
      programsFuture = ProgramService.getAllPrograms();
    }
  }

  Future<void> refreshPrograms() async {
    setState(() {
      loadPrograms();
    });

    await programsFuture;
  }

  Future<void> _editProgram(ProgramModel program) async {
    if (!isKadep) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProgramPage(
          program: program,
        ),
      ),
    );

    if (result == true && mounted) {
      await refreshPrograms();
    }
  }

  Color getStatusColor(String status) {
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

  int countStatus(List<ProgramModel> programs, String status) {
    return programs.where((program) {
      if (status == 'Berjalan') {
        return program.status == 'Sedang Berjalan' ||
            program.status == 'Berjalan';
      }

      return program.status == status;
    }).length;
  }

  double getProgress(List<ProgramModel> programs) {
    if (programs.isEmpty) return 0;

    final completed = countStatus(programs, 'Selesai');

    return completed / programs.length;
  }

  List<ProgramModel> filterPrograms(
    List<ProgramModel> programs,
  ) {
    final keyword = searchController.text.toLowerCase();

    return programs.where((program) {
      final matchesSearch =
          program.name.toLowerCase().contains(keyword) ||
          program.responsible.toLowerCase().contains(keyword);

      final matchesDepartment = isKadep ||
          selectedDepartment == 'Semua' ||
          program.department == selectedDepartment;

      return matchesSearch && matchesDepartment;
    }).toList();
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                color: Colors.white,
                size: 25,
              ),
              SizedBox(width: 10),
              Text(
                'Monitoring Program Kerja',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            isBPH
                ? 'Pantau perkembangan dan pencapaian program kerja seluruh departemen DEMA FST.'
                : 'Pantau perkembangan program kerja Departemen ${widget.department}.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.account_balance_outlined,
                  color: Colors.white,
                  size: 15,
                ),
                const SizedBox(width: 7),
                Text(
                  isBPH ? 'Seluruh Departemen' : widget.department,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    int value,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: color,
              size: 21,
            ),

            const SizedBox(height: 12),

            Text(
              value.toString(),
              style: TextStyle(
                color: color,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              title,
              style: const TextStyle(
                color: muted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(List<ProgramModel> programs) {
    final total = programs.length;
    final belumDimulai =
        countStatus(programs, 'Belum Dimulai');
    final berjalan = countStatus(programs, 'Berjalan');
    final selesai = countStatus(programs, 'Selesai');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ringkasan Progres',
          style: TextStyle(
            color: dark,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            _buildSummaryCard(
              'Total Proker',
              total,
              primary,
              Icons.assignment_outlined,
            ),
            const SizedBox(width: 10),
            _buildSummaryCard(
              'Belum Mulai',
              belumDimulai,
              Colors.orange,
              Icons.pending_actions_outlined,
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            _buildSummaryCard(
              'Berjalan',
              berjalan,
              Colors.blue,
              Icons.autorenew_rounded,
            ),
            const SizedBox(width: 10),
            _buildSummaryCard(
              'Selesai',
              selesai,
              Colors.green,
              Icons.check_circle_outline,
            ),
          ],
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tingkat Penyelesaian',
                    style: TextStyle(
                      color: dark,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${(getProgress(programs) * 100).round()}%',
                    style: const TextStyle(
                      color: primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: getProgress(programs),
                  minHeight: 9,
                  backgroundColor: const Color(0xFFE8EFED),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(
                    primary,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Persentase program kerja dengan status selesai.',
                style: TextStyle(
                  color: muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDepartmentProgress(
    List<ProgramModel> allPrograms,
  ) {
    if (!isBPH) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Progres Per Departemen',
          style: TextStyle(
            color: dark,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: departments.map((department) {
              final departmentPrograms =
                  allPrograms.where((program) {
                return program.department == department;
              }).toList();

              final progress =
                  getProgress(departmentPrograms);

              final completed =
                  countStatus(departmentPrograms, 'Selesai');

              return Padding(
                padding: const EdgeInsets.only(bottom: 19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            department,
                            style: const TextStyle(
                              color: dark,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            color: primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor:
                            const Color(0xFFE8EFED),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(
                          primary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      '$completed dari ${departmentPrograms.length} program kerja selesai',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: searchController,
      onChanged: (_) {
        setState(() {});
      },
      decoration: InputDecoration(
        hintText: 'Cari program atau penanggung jawab...',
        hintStyle: const TextStyle(
          color: muted,
          fontSize: 12,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: primary,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDepartmentFilter() {
    if (!isBPH) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Filter Departemen',
          style: TextStyle(
            color: dark,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        DropdownButtonFormField<String>(
          initialValue: selectedDepartment,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none,
            ),
          ),
          items: [
            const DropdownMenuItem(
              value: 'Semua',
              child: Text('Semua Departemen'),
            ),
            ...departments.map((department) {
              return DropdownMenuItem(
                value: department,
                child: Text(department),
              );
            }),
          ],
          onChanged: (value) {
            setState(() {
              selectedDepartment = value ?? 'Semua';
            });
          },
        ),
      ],
    );
  }

  Widget _buildProgramCard(ProgramModel program) {
    final statusColor = getStatusColor(program.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isBPH) ...[
            Row(
              children: [
                const Icon(
                  Icons.account_balance_outlined,
                  color: primary,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  program.department,
                  style: const TextStyle(
                    color: primary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
          ],

          Text(
            program.name,
            style: const TextStyle(
              color: dark,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              program.status,
              style: TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Divider(height: 25),

          _infoRow(
            Icons.person_outline,
            'Penanggung Jawab',
            program.responsible,
          ),

          _infoRow(
            Icons.flag_outlined,
            'Target',
            program.target,
          ),

          _infoRow(
            Icons.calendar_today_outlined,
            'Deadline',
            '${program.deadline.day.toString().padLeft(2, '0')}/'
                '${program.deadline.month.toString().padLeft(2, '0')}/'
                '${program.deadline.year}',
          ),

          if (program.obstacle.trim().isNotEmpty)
            _infoRow(
              Icons.warning_amber_outlined,
              'Kendala',
              program.obstacle,
            ),

          if (isKadep) ...[
            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _editProgram(program),
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Perbarui Progres'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: const BorderSide(color: primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 16,
            color: muted,
          ),
          const SizedBox(width: 9),
          SizedBox(
            width: 112,
            child: Text(
              title,
              style: const TextStyle(
                color: muted,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                color: dark,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 42,
            color: muted,
          ),
          SizedBox(height: 12),
          Text(
            'Belum Ada Program Kerja',
            style: TextStyle(
              color: dark,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Data program kerja akan ditampilkan di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: dark),
        title: const Text(
          'Monitoring Proker',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            onPressed: refreshPrograms,
            icon: const Icon(
              Icons.refresh_rounded,
              color: primary,
            ),
            tooltip: 'Muat ulang',
          ),
        ],
      ),

      body: FutureBuilder<List<ProgramModel>>(
        future: programsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primary,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Gagal Memuat Data Monitoring',
                      style: TextStyle(
                        color: dark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: refreshPrograms,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final allPrograms = snapshot.data ?? [];
          final filteredPrograms =
              filterPrograms(allPrograms);

          return RefreshIndicator(
            onRefresh: refreshPrograms,
            color: primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              children: [
                _buildHeader(),

                const SizedBox(height: 22),

                _buildSummary(filteredPrograms),

                if (isBPH) ...[
                  const SizedBox(height: 24),
                  _buildDepartmentProgress(allPrograms),
                ],

                const SizedBox(height: 24),

                const Text(
                  'Daftar Program Kerja',
                  style: TextStyle(
                    color: dark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                _buildSearch(),

                if (isBPH) ...[
                  const SizedBox(height: 14),
                  _buildDepartmentFilter(),
                ],

                const SizedBox(height: 16),

                if (filteredPrograms.isEmpty)
                  _buildEmptyState()
                else
                  ...filteredPrograms.map(_buildProgramCard),

                const SizedBox(height: 25),
              ],
            ),
          );
        },
      ),
    );
  }
}
