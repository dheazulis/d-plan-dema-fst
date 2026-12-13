import 'package:flutter/material.dart';

import '../programs/programs_page.dart';
import '../reports/evaluation_page.dart';
import '../reports/reports_page.dart';
import '../calendar/calendar_page.dart';
import '../profile/profile_page.dart';
import '../../models/program_model.dart';
import '../../services/program_service.dart';
import '../reports/monitoring_page.dart';

class DashboardPage extends StatelessWidget {
  final String role;
  final String department;
  final String username;

  const DashboardPage({
  super.key,
  required this.role,
  required this.department,
  required this.username,
  });

  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);
  static const Color background = Color(0xFFF5F7F8);

  bool get isBPH => role == 'BPH';

  // MEMBUKA HALAMAN PROGRAM KERJA
  void _openPrograms(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProgramsPage(
          role: role,
          department: department,
        ),
      ),
    );
  }

  // PESAN UNTUK MENU YANG BELUM DIBUAT
  void _showMessage(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$feature akan dibuat pada tahap berikutnya.',
        ),
      ),
    );
  }

    Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
        return AlertDialog(
            title: const Text('Konfirmasi Logout'),
            content: const Text(
            'Apakah kamu yakin ingin keluar dari akun D-Plan?',
            ),
            actions: [
            TextButton(
                onPressed: () {
                Navigator.pop(dialogContext, false);
                },
                child: const Text('Batal'),
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                ),
                onPressed: () {
                Navigator.pop(dialogContext, true);
                },
                child: const Text('Keluar'),
            ),
            ],
        );
        },
    );

    if (shouldLogout == true && context.mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
    }
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'D-Plan',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
        IconButton(
            tooltip: 'Profil',
            icon: const Icon(
            Icons.account_circle_outlined,
            color: dark,
            ),
            onPressed: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                builder: (context) => ProfilePage(
                    role: role,
                    department: department,
                    username: username,
                ),
                ),
            );
            },
        ),
        IconButton(
            tooltip: 'Keluar',
            icon: const Icon(
            Icons.logout,
            color: dark,
            ),
            onPressed: () => _confirmLogout(context),
        ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SAPAAN PENGGUNA
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isBPH
                        ? 'Dashboard BPH'
                        : 'Dashboard $department',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    isBPH
                        ? 'Pantau dan evaluasi seluruh program kerja DEMA FST.'
                        : 'Kelola dan pantau program kerja Departemen $department.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 18),

                        Row(
                        children: [
                            const Icon(
                            Icons.account_circle_outlined,
                            color: Colors.white,
                            size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                            child: Text(
                                '$username • ${isBPH ? 'BPH' : 'Kadep $department'}',
                                style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,),
                                ),
                            ),
                        ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Ringkasan Program Kerja',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),

            const SizedBox(height: 14),

            // RINGKASAN BPH
            if (isBPH)
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Total Program',
                      value: '—',
                      icon: Icons.assignment_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Departemen',
                      value: '5',
                      icon: Icons.groups_outlined,
                    ),
                  ),
                ],
              )

            // RINGKASAN KADEP
            else
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Program Saya',
                      value: '—',
                      icon: Icons.assignment_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Selesai',
                      value: '—',
                      icon: Icons.check_circle_outline,
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 26),

            const Text(
              'Menu Utama',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),

            const SizedBox(height: 14),

            // MENU PROGRAM KERJA
            _MenuCard(
              icon: Icons.assignment_outlined,
              title: 'Program Kerja',
              subtitle: isBPH
                  ? 'Lihat seluruh program kerja departemen'
                  : 'Kelola daftar program kerja departemen',
              onTap: () => _openPrograms(context),
            ),

            const SizedBox(height: 12),
            
            // MENU MONITORING PROGRES
            _MenuCard(
            icon: Icons.trending_up_rounded,
            title: 'Monitoring Progres',
            subtitle: isBPH
                ? 'Pantau perkembangan seluruh program'
                : 'Pantau perkembangan program departemen',
            onTap: () {
                Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => MonitoringPage(
                    role: role,
                    department: department,
                    ),
                ),
                );
            },
            ),

            const SizedBox(height: 12),

            // MENU EVALUASI KHUSUS BPH
            if (isBPH) ...[
            _MenuCard(
                icon: Icons.rate_review_outlined,
                title: 'Evaluasi Program',
                subtitle: 'Berikan catatan dan rekomendasi',
                onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                    builder: (context) => const EvaluationPage(),
                    ),
                );
                },
            ),
            const SizedBox(height: 12),
            ],

            // MENU KALENDER
            _MenuCard(
            icon: Icons.calendar_month_outlined,
            title: 'Kalender',
            subtitle: 'Jadwal kegiatan dan deadline',
            onTap: () {
                Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => CalendarPage(
                    role: role,
                    department: department,
                    ),
                ),
                );
            },
            ),
            const SizedBox(height: 12),

            // MENU LAPORAN
            _MenuCard(
              icon: Icons.bar_chart_rounded,
              title: 'Laporan',
              subtitle: isBPH
                  ? 'Lihat rekapitulasi seluruh program kerja'
                  : 'Lihat laporan program departemen',
                    onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                        builder: (context) => ReportsPage(
                            role: role,
                            department: department,
                        ),
                        ),
                    );
                    },
                ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'D-Plan • DEMA FST',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardSummary extends StatefulWidget {
  final String role;
  final String department;

  const _DashboardSummary({
    required this.role,
    required this.department,
  });

  @override
  State<_DashboardSummary> createState() => _DashboardSummaryState();
}

class _DashboardSummaryState extends State<_DashboardSummary> {
  late Future<List<ProgramModel>> programsFuture;

  @override
  void initState() {
    super.initState();
    loadPrograms();
  }

  void loadPrograms() {
    if (widget.role == 'Kadep') {
      programsFuture =
          ProgramService.getProgramsByDepartment(widget.department);
    } else {
      programsFuture = ProgramService.getAllPrograms();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ProgramModel>>(
      future: programsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Text('Gagal memuat ringkasan program.');
        }

        final programs = snapshot.data ?? [];

        final totalProgram = programs.length;

        final programSelesai = programs
            .where((program) => program.status == 'Selesai')
            .length;

        return Row(
          children: [
            Expanded(
              child: _summaryCard(
                title: 'Total Program',
                value: totalProgram.toString(),
                icon: Icons.assignment_outlined,
                color: const Color(0xFF176B5B),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                title: 'Program Selesai',
                value: programSelesai.toString(),
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF20312E),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF778581),
            ),
          ),
        ],
      ),
    );
  }
}

// KARTU RINGKASAN
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xFF176B5B),
            size: 25,
          ),
          const SizedBox(height: 13),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF20312E),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF778581),
            ),
          ),
        ],
      ),
    );
  }
}

// KARTU MENU
class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F2EF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF176B5B),
                  size: 24,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF20312E),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF778581),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF778581),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
