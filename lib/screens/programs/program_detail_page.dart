import 'package:flutter/material.dart';

import '../../models/program_model.dart';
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
  static const Color background = Color(0xFFF5F7F8);

  late ProgramModel program;

  @override
  void initState() {
    super.initState();
    program = widget.program;
  }

  bool get isKadep => widget.role == 'Kadep';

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

  String get progressLabel {
    return '${(progressValue * 100).round()}%';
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
      Navigator.pop(context, true);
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
            child: Icon(
              icon,
              color: primary,
              size: 19,
            ),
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Status Program Kerja',
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
              Text(
                progressLabel,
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
                Icon(
                  Icons.circle,
                  size: 9,
                  color: statusColor,
                ),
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
              valueColor: AlwaysStoppedAnimation<Color>(
                statusColor,
              ),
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
            color: hasObstacle
                ? Colors.orange.shade800
                : primary,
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

            sectionTitle('Kendala dan Catatan'),

            buildObstacleCard(),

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
