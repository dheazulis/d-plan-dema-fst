import 'package:flutter/material.dart';

import '../../models/program_model.dart';
import '../../services/program_service.dart';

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
  static const Color background = Colors.white;
  static const Color dark = Color(0xFF352728);
  static const Color muted = Color(0xFF806C6C);
  static const Color track = Color(0xFFEADBD7);

  final List<String> departments = const [
    'PSDM',
    'Kastrad',
    'Sosmas',
    'Kewirausahaan',
    'Kominfo',
  ];

  late Future<List<ProgramModel>> programsFuture;

  @override
  void initState() {
    super.initState();
    _loadPrograms();
  }

  void _loadPrograms() {
    programsFuture = ProgramService.getAllPrograms();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadPrograms();
    });

    await programsFuture;
  }

  int _completed(List<ProgramModel> programs) {
    return programs.where((program) {
      return program.status.trim().toLowerCase() == 'selesai';
    }).length;
  }

  int _notCompleted(List<ProgramModel> programs) {
    return programs.length - _completed(programs);
  }

  double _progress(List<ProgramModel> programs) {
    if (programs.isEmpty) return 0;
    return _completed(programs) / programs.length;
  }

  Widget _buildTotalProgress(List<ProgramModel> programs) {
    final completed = _completed(programs);
    final notCompleted = _notCompleted(programs);
    final progress = _progress(programs);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 14,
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
      child: Row(
        children: [
          SizedBox(
            width: 110,
            height: 110,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    strokeCap: StrokeCap.butt,
                    backgroundColor: track,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(primary),
                  ),
                ),
                Text(
                  '${(progress * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: dark,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Progres',
                  style: TextStyle(
                    color: dark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Terlaksana: $completed',
                  style: const TextStyle(
                    color: dark,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'Belum: $notCompleted',
                  style: const TextStyle(
                    color: dark,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentCard(
    String department,
    List<ProgramModel> allPrograms,
  ) {
    final departmentPrograms = allPrograms.where((program) {
      return program.department == department;
    }).toList();

    final completed = _completed(departmentPrograms);
    final notCompleted = _notCompleted(departmentPrograms);
    final total = departmentPrograms.length;
    final progress = _progress(departmentPrograms);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  department,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: dark,
                  fontSize: 15,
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
              minHeight: 9,
              backgroundColor: track,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(primary),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '$completed terlaksana · $notCompleted belum · dari $total proker',
            style: const TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<ProgramModel> programs) {
    return RefreshIndicator(
      color: primary,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 20),
        children: [
          _buildTotalProgress(programs),
          const SizedBox(height: 10),
          const Text(
            'Progres Semua Departemen',
            style: TextStyle(
              color: dark,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          ...departments.map(
            (department) =>
                _buildDepartmentCard(department, programs),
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
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Monitoring Proker',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<List<ProgramModel>>(
        future: programsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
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
                      'Gagal memuat data monitoring.',
                      style: TextStyle(color: dark),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          return _buildContent(snapshot.data ?? []);
        },
      ),
    );
  }
}
