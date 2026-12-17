import 'package:flutter/material.dart';

import '../../models/program_model.dart';
import '../../models/evaluation_model.dart';
import '../../services/program_service.dart';
import '../../services/evaluation_service.dart';

class EvaluationPage extends StatefulWidget {
  const EvaluationPage({super.key});

  @override
  State<EvaluationPage> createState() => _EvaluationPageState();
}

class _EvaluationPageState extends State<EvaluationPage> {
  static const Color primary = Color(0xFF176B5B);
  static const Color background = Colors.white;
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);

  late Future<List<ProgramModel>> programFuture;

  @override
  void initState() {
    super.initState();
    programFuture = ProgramService.getAllPrograms();
  }

  Future<void> refreshPrograms() async {
    setState(() {
      programFuture = ProgramService.getAllPrograms();
    });
    await programFuture;
  }

  Color statusColor(String status) {
    if (status == 'Selesai') return Colors.green;
    if (status == 'Sedang Berjalan' || status == 'Berjalan') {
      return Colors.blue;
    }
    return Colors.orange;
  }

  Future<void> openDetail(ProgramModel program) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EvaluationDetailPage(program: program),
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
        title: const Text(
          'Evaluasi Program',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<ProgramModel>>(
        future: programFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat program: ${snapshot.error}'),
            );
          }

          final programs = snapshot.data ?? [];

          return RefreshIndicator(
            color: primary,
            onRefresh: refreshPrograms,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              children: [
                const Text(
                  'Monitoring dan Evaluasi',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Pilih program kerja untuk melihat detail dan memberikan evaluasi.',
                  style: TextStyle(
                    fontSize: 13,
                    color: muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF20312E)
                            .withValues(alpha: 0.16),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.assignment_outlined,
                        color: Colors.white,
                        size: 30,
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Program Kerja DEMA',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${programs.length} program terdaftar dari seluruh departemen',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 23),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Daftar Program Kerja',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: dark,
                        ),
                      ),
                    ),
                    Text(
                      '${programs.length} Program',
                      style: const TextStyle(
                        fontSize: 12,
                        color: muted,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (programs.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: const Color(0xFFE5EAE8),
                        width: 0.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF20312E)
                              .withValues(alpha: 0.09),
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
                    child: const Column(
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 45,
                          color: muted,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Belum ada program kerja.',
                          style: TextStyle(color: muted),
                        ),
                      ],
                    ),
                  )
                else
                  ...programs.map((program) {
                    return _EvaluationProgramCard(
                      program: program,
                      color: statusColor(program.status),
                      onTap: () => openDetail(program),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EvaluationProgramCard extends StatelessWidget {
  final ProgramModel program;
  final Color color;
  final VoidCallback onTap;

  const _EvaluationProgramCard({
    required this.program,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      program.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF20312E),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF778581),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_outlined,
                    size: 15,
                    color: Color(0xFF176B5B),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      program.department,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF778581),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      program.status,
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                program.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF778581),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 13),
              const Divider(height: 1),
              const SizedBox(height: 11),
              const Row(
                children: [
                  Icon(
                    Icons.rate_review_outlined,
                    size: 16,
                    color: Color(0xFF176B5B),
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Lihat Detail dan Evaluasi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF176B5B),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HALAMAN DETAIL DAN FORM EVALUASI BPH

class EvaluationDetailPage extends StatefulWidget {
  final ProgramModel program;

  const EvaluationDetailPage({
    super.key,
    required this.program,
  });

  @override
  State<EvaluationDetailPage> createState() =>
      _EvaluationDetailPageState();
}

class _EvaluationDetailPageState extends State<EvaluationDetailPage> {
  static const Color primary = Color(0xFF176B5B);
  static const Color background = Color(0xFFF5F7F8);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);

  final formKey = GlobalKey<FormState>();
  final noteController = TextEditingController();
  final recommendationController = TextEditingController();

  late Future<List<EvaluationModel>> evaluationFuture;
  bool isSaving = false;

  ProgramModel get program => widget.program;

  @override
  void initState() {
    super.initState();
    loadEvaluations();
  }

  void loadEvaluations() {
    evaluationFuture =
        EvaluationService.getEvaluationsByProgram(program.id);
  }

  @override
  void dispose() {
    noteController.dispose();
    recommendationController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April',
      'Mei', 'Juni', 'Juli', 'Agustus',
      'September', 'Oktober', 'November', 'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Color get currentStatusColor {
    if (program.status == 'Selesai') return Colors.green;
    if (program.status == 'Sedang Berjalan' ||
        program.status == 'Berjalan') {
      return Colors.blue;
    }
    return Colors.orange;
  }

  Future<void> saveEvaluation() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    try {
      final evaluation = EvaluationModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        programId: program.id,
        programName: program.name,
        department: program.department,
        note: noteController.text.trim(),
        recommendation: recommendationController.text.trim(),
        evaluatorUsername: 'bph',
        createdAt: DateTime.now(),
      );

      await EvaluationService.addEvaluation(evaluation);

      if (!mounted) return;

      setState(() {
        noteController.clear();
        recommendationController.clear();
        loadEvaluations();
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Evaluasi berhasil disimpan.'),
          backgroundColor: primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan evaluasi: $e'),
        ),
      );
    }
  }

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 20),
          const SizedBox(width: 9),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
        ],
      ),
    );
  }

  Widget infoItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Belum dicantumkan' : value,
                  style: const TextStyle(
                    fontSize: 13,
                    color: dark,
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

  Widget detailCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 15),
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
      child: child,
    );
  }

  Widget buildEvaluationHistory() {
    return FutureBuilder<List<EvaluationModel>>(
      future: evaluationFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(10),
            child: Center(
              child: CircularProgressIndicator(color: primary),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Text(
            'Riwayat evaluasi gagal dimuat.',
            style: TextStyle(color: Colors.red, fontSize: 12),
          );
        }

        final evaluations = snapshot.data ?? [];

        if (evaluations.isEmpty) {
          return const Text(
            'Belum ada evaluasi untuk program ini.',
            style: TextStyle(
              color: muted,
              fontSize: 12,
            ),
          );
        }

        return Column(
          children: evaluations.map((evaluation) {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Evaluasi • ${formatDate(evaluation.createdAt)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 11),
                  const Text(
                    'Catatan Evaluasi BPH',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    evaluation.note,
                    style: const TextStyle(
                      fontSize: 12,
                      color: muted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Rekomendasi Perbaikan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    evaluation.recommendation,
                    style: const TextStyle(
                      fontSize: 12,
                      color: muted,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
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
        title: const Text(
          'Detail Evaluasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // HEADER PROGRAM
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(17),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF20312E)
                      .withValues(alpha: 0.16),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.17),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    program.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Text(
                  program.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Departemen ${program.department}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // INFORMASI PROGRAM
          detailCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                  'Informasi Kegiatan',
                  Icons.info_outline,
                ),
                const Text(
                  'Deskripsi Program',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  program.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: muted,
                    height: 1.5,
                  ),
                ),
                const Divider(height: 25),

                infoItem(
                  'Waktu Kegiatan',
                  'Belum tersedia pada data program',
                  Icons.access_time,
                ),
                infoItem(
                  'Sasaran',
                  'Belum tersedia pada data program',
                  Icons.groups_outlined,
                ),
                infoItem(
                  'Target',
                  program.target,
                  Icons.flag_outlined,
                ),
                infoItem(
                  'Deadline',
                  formatDate(program.deadline),
                  Icons.calendar_today_outlined,
                ),
                infoItem(
                  'Penanggung Jawab (PIC)',
                  program.responsible,
                  Icons.person_outline,
                ),
              ],
            ),
          ),

          // STATUS DAN KENDALA
          detailCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                  'Status dan Kendala',
                  Icons.trending_up_rounded,
                ),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Status Program',
                        style: TextStyle(
                          fontSize: 12,
                          color: muted,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: currentStatusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        program.status,
                        style: TextStyle(
                          color: currentStatusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                const Text(
                  'Kendala Program',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    program.obstacle.isEmpty
                        ? 'Tidak ada kendala yang dicatat.'
                        : program.obstacle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: muted,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // PROGRES PROGRAM
          detailCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                  'Progres Program',
                  Icons.show_chart_rounded,
                ),
                Text(
                  'Status perkembangan saat ini: ${program.status}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: dark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Informasi progres numerik belum tersedia pada data program.',
                  style: TextStyle(
                    fontSize: 11,
                    color: muted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          // FORM EVALUASI BPH
          detailCard(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle(
                    'Evaluasi BPH',
                    Icons.rate_review_outlined,
                  ),
                  const Text(
                    'Catatan Evaluasi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: noteController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Tuliskan hasil evaluasi kegiatan...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: muted,
                      ),
                      filled: true,
                      fillColor: background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(13),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Catatan evaluasi wajib diisi.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 17),
                  const Text(
                    'Rekomendasi Perbaikan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: recommendationController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Tuliskan rekomendasi atau tindak lanjut...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: muted,
                      ),
                      filled: true,
                      fillColor: background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(13),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Rekomendasi wajib diisi.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: isSaving ? null : saveEvaluation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      icon: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        isSaving ? 'Menyimpan...' : 'Simpan Evaluasi',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // RIWAYAT EVALUASI
          detailCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                  'Riwayat Evaluasi',
                  Icons.history_rounded,
                ),
                buildEvaluationHistory(),
              ],
            ),
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }
}
