import 'package:flutter/material.dart';

import '../../models/program_model.dart';
import '../../services/program_service.dart';
import 'edit_program_page.dart';

class ProgramDetailPage extends StatefulWidget {
  final ProgramModel program;
  final String role;

  const ProgramDetailPage({
    super.key,
    required this.program,
    required this.role,
  });

  @override
  State<ProgramDetailPage> createState() =>
      _ProgramDetailPageState();
}

class _ProgramDetailPageState extends State<ProgramDetailPage> {
  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);
  static const Color background = Colors.white;

  late ProgramModel program;

  final TextEditingController evaluationController =
      TextEditingController();

  final TextEditingController recommendationController =
      TextEditingController();

  bool isSavingEvaluation = false;

  bool get isBPH => widget.role == 'BPH';
  bool get isKadep => widget.role == 'Kadep';

  @override
  void initState() {
    super.initState();
    program = widget.program;
    _fillEvaluationForm();
  }

  void _fillEvaluationForm() {
    evaluationController.text = program.evaluationNote;
    recommendationController.text =
        program.improvementRecommendation;
  }

  @override
  void dispose() {
    evaluationController.dispose();
    recommendationController.dispose();
    super.dispose();
  }

  Color get statusColor {
    switch (program.status) {
      case 'Selesai':
        return const Color(0xFF27845A);
      case 'Sedang Berjalan':
      case 'Berjalan':
        return const Color(0xFF3979B8);
      default:
        return const Color(0xFFE49A36);
    }
  }

  double get progressValue {
    switch (program.status) {
      case 'Selesai':
        return 1.0;
      case 'Sedang Berjalan':
      case 'Berjalan':
        return 0.5;
      default:
        return 0.0;
    }
  }

  String formatDate(DateTime date) {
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

  Future<void> editProgram() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProgramPage(
          program: program,
        ),
      ),
    );

    if (result == true && mounted) {
      final updated = await ProgramService.getProgramById(program.id);

      if (updated != null && mounted) {
        setState(() {
          program = updated;
        });
      }
    }
  }

  Future<void> saveEvaluation() async {
    if (!isBPH || isSavingEvaluation) return;

    if (evaluationController.text.trim().isEmpty &&
        recommendationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Isi catatan evaluasi atau rekomendasi perbaikan terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    setState(() {
      isSavingEvaluation = true;
    });

    try {
      await ProgramService.saveBphEvaluation(
        id: program.id,
        role: widget.role,
        evaluationNote: evaluationController.text,
        improvementRecommendation:
            recommendationController.text,
      );

      final updated = await ProgramService.getProgramById(program.id);

      if (!mounted) return;

      if (updated != null) {
        setState(() {
          program = updated;
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Evaluasi BPH berhasil disimpan.'),
          backgroundColor: primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan evaluasi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSavingEvaluation = false;
        });
      }
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: dark,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget informationCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: primary, size: 19),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value.trim().isEmpty ? '-' : value,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF20312E).withValues(alpha: 0.16),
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
              program.department,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            program.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            program.description.trim().isEmpty
                ? 'Tidak ada deskripsi kegiatan.'
                : program.description,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Status Program Kerja',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              Text(
                '${(progressValue * 100).round()}%',
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 9, color: statusColor),
                const SizedBox(width: 8),
                Text(
                  program.status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 8,
              backgroundColor: const Color(0xFFE8EEEC),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildObstacleCard() {
    final hasObstacle = program.obstacle.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasObstacle
            ? const Color(0xFFFFF6E9)
            : const Color(0xFFEAF4EF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasObstacle
              ? const Color(0xFFF2DFC1)
              : const Color(0xFFD8E9DF),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            hasObstacle
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline,
            color: hasObstacle ? Colors.orange.shade800 : primary,
            size: 21,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kendala Program',
                  style: TextStyle(
                    color: dark,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hasObstacle
                      ? program.obstacle
                      : 'Belum ada kendala yang dilaporkan.',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEvaluationInformation() {
    return Container(
      width: double.infinity,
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
          const Text(
            'Catatan Evaluasi BPH',
            style: TextStyle(
              color: dark,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            program.evaluationNote.trim().isEmpty
                ? 'Belum ada catatan evaluasi.'
                : program.evaluationNote,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const Divider(height: 25),
          const Text(
            'Rekomendasi Perbaikan',
            style: TextStyle(
              color: dark,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            program.improvementRecommendation.trim().isEmpty
                ? 'Belum ada rekomendasi perbaikan.'
                : program.improvementRecommendation,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget evaluationInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    required int maxLines,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: dark,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          minLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFAAAAAA),
              fontSize: 12,
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAF9),
            contentPadding: const EdgeInsets.all(13),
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
        ),
      ],
    );
  }

  Widget buildBphEvaluationForm() {
    return Container(
      width: double.infinity,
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
          evaluationInput(
            label: 'Catatan Evaluasi',
            hint: 'Tuliskan hasil evaluasi program kerja...',
            controller: evaluationController,
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          evaluationInput(
            label: 'Rekomendasi Perbaikan',
            hint: 'Tuliskan saran atau rekomendasi perbaikan...',
            controller: recommendationController,
            maxLines: 4,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: isSavingEvaluation ? null : saveEvaluation,
              icon: isSavingEvaluation
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined, size: 18),
              label: Text(
                isSavingEvaluation
                    ? 'Menyimpan...'
                    : 'Simpan Evaluasi',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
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
        backgroundColor: background,
        elevation: 0,
        iconTheme: const IconThemeData(color: dark),
        title: const Text(
          'Detail Program Kerja',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          children: [
            buildHeader(),
            const SizedBox(height: 22),

            sectionTitle('Informasi Program'),
            informationCard(
              icon: Icons.account_balance_outlined,
              label: 'Departemen',
              value: program.department,
            ),
            informationCard(
              icon: Icons.person_outline,
              label: 'Penanggung Jawab',
              value: program.responsible,
            ),
            informationCard(
              icon: Icons.access_time_outlined,
              label: 'Waktu Kegiatan',
              value: program.activityTime,
            ),
            informationCard(
              icon: Icons.groups_outlined,
              label: 'Sasaran Kegiatan',
              value: program.audience,
            ),
            informationCard(
              icon: Icons.flag_outlined,
              label: 'Target Kegiatan',
              value: program.target,
            ),
            informationCard(
              icon: Icons.calendar_month_outlined,
              label: 'Deadline Program',
              value: formatDate(program.deadline),
            ),

            const SizedBox(height: 10),
            sectionTitle('Perkembangan Program'),
            buildStatusCard(),

            const SizedBox(height: 16),
            sectionTitle('Kendala Program'),
            buildObstacleCard(),

            const SizedBox(height: 22),
            sectionTitle('Catatan Evaluasi dan Rekomendasi BPH'),
            buildEvaluationInformation(),

            if (isBPH) ...[
              const SizedBox(height: 22),
              sectionTitle('Evaluasi BPH'),
              buildBphEvaluationForm(),
            ],

            if (isKadep) ...[
              const SizedBox(height: 8),
              const Text(
                'Evaluasi ini hanya dapat diubah oleh BPH.',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],

            if (isKadep) ...[
              const SizedBox(height: 25),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: editProgram,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text(
                    'Perbarui Progres Program',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
