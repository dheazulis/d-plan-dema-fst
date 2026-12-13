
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
  final TextEditingController searchController =
      TextEditingController();

  late Future<List<ProgramModel>> programsFuture;

  String selectedDepartment = 'Semua';

  final List<String> departments = [
    'Semua',
    'PSDM',
    'Kastrad',
    'Sosmas',
    'Kewirausahaan',
    'Kominfo',
  ];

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
    if (widget.role == 'Kadep') {
      programsFuture =
          ProgramService.getProgramsByDepartment(widget.department);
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
    if (widget.role != 'Kadep') return;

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

  List<ProgramModel> filterPrograms(
    List<ProgramModel> programs,
  ) {
    final keyword = searchController.text.toLowerCase();

    return programs.where((program) {
      final matchesSearch =
          program.name.toLowerCase().contains(keyword) ||
          program.responsible.toLowerCase().contains(keyword);

      final matchesDepartment =
          selectedDepartment == 'Semua' ||
          program.department == selectedDepartment;

      return matchesSearch && matchesDepartment;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        title: const Text(
          'Monitoring Progres',
          style: TextStyle(
            color: Color(0xFF20312E),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xFF20312E),
        ),
      ),
      body: FutureBuilder<List<ProgramModel>>(
        future: programsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF176B5B),
              ),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Gagal memuat data monitoring.'),
            );
          }

          final allPrograms = snapshot.data ?? [];
          final programs = filterPrograms(allPrograms);

          final total = programs.length;

          final belumDimulai = programs
              .where((p) => p.status == 'Belum Dimulai')
              .length;

          final berjalan = programs
              .where((p) =>
                  p.status == 'Sedang Berjalan' ||
                  p.status == 'Berjalan')
              .length;

          final selesai = programs
              .where((p) => p.status == 'Selesai')
              .length;

          return RefreshIndicator(
            onRefresh: refreshPrograms,
            color: const Color(0xFF176B5B),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // INFORMASI
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF176B5B),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pemantauan Program Kerja',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.role == 'BPH'
                            ? 'Pantau perkembangan program kerja seluruh departemen DEMA FST.'
                            : 'Pantau perkembangan program kerja Departemen ${widget.department}.',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // RINGKASAN STATUS
                const Text(
                  'Ringkasan Progres',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20312E),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _statusSummary(
                        'Total',
                        total,
                        const Color(0xFF176B5B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statusSummary(
                        'Belum Mulai',
                        belumDimulai,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _statusSummary(
                        'Berjalan',
                        berjalan,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statusSummary(
                        'Selesai',
                        selesai,
                        Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // PENCARIAN
                const Text(
                  'Daftar Program Kerja',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20312E),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari nama program atau penanggung jawab...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                // FILTER DEPARTEMEN KHUSUS BPH
                if (widget.role == 'BPH') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedDepartment,
                    decoration: InputDecoration(
                      labelText: 'Filter Departemen',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: departments.map((department) {
                      return DropdownMenuItem(
                        value: department,
                        child: Text(department),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDepartment = value ?? 'Semua';
                      });
                    },
                  ),
                ],

                const SizedBox(height: 16),

                if (programs.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 45,
                          color: Color(0xFF778581),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Belum ada program kerja.',
                          style: TextStyle(
                            color: Color(0xFF778581),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...programs.map(
                    (program) => _programCard(program),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statusSummary(
    String title,
    int value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF778581),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _programCard(ProgramModel program) {
    final statusColor = getStatusColor(program.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.role == 'BPH')
            Text(
              program.department,
              style: const TextStyle(
                color: Color(0xFF176B5B),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),

          const SizedBox(height: 6),

          Text(
            program.name,
            style: const TextStyle(
              color: Color(0xFF20312E),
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
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              program.status,
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Divider(height: 24),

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
              Icons.warning_amber_rounded,
              'Kendala',
              program.obstacle,
            ),

            if (widget.role == 'Kadep') ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _editProgram(program),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Perbarui Progres'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF176B5B),
                  side: const BorderSide(
                    color: Color(0xFF176B5B),
                  ),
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
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 17,
            color: const Color(0xFF778581),
          ),
          const SizedBox(width: 9),
          SizedBox(
            width: 112,
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF778581),
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                color: Color(0xFF20312E),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
