import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/program_model.dart';
import '../../services/program_service.dart';
import '../programs/programs_page.dart';
import '../reports/reports_page.dart';
import '../calendar/calendar_page.dart';
import '../profile/profile_page.dart';
import '../reports/monitoring_page.dart';

class DashboardPage extends StatefulWidget {
  final String role;
  final String department;
  final String username;

  const DashboardPage({
    super.key,
    required this.role,
    required this.department,
    required this.username,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF352728);
  static const Color muted = Color(0xFF806C6C);
  static const Color background = Colors.white;
  static const Color border = Color(0xFFEBDDD7);

  int selectedIndex = 0;

  bool get isBPH => widget.role == 'BPH';

  List<_NavigationItem> get navigationItems => [
        const _NavigationItem('Beranda', Icons.home_outlined),
        const _NavigationItem('Program', Icons.assignment_outlined),
        if (isBPH)
          const _NavigationItem('Monitor', Icons.trending_up_outlined),
        const _NavigationItem('Laporan', Icons.description_outlined),
        const _NavigationItem('Profil', Icons.person_outline_rounded),
      ];

  Widget _getSelectedPage() {
    switch (navigationItems[selectedIndex].label) {
      case 'Beranda':
        return _buildHomePage();
      case 'Program':
        return ProgramsPage(
          role: widget.role,
          department: widget.department,
        );
      case 'Monitor':
        return MonitoringPage(
          role: widget.role,
          department: widget.department,
        );
      case 'Laporan':
        return ReportsPage(
          role: widget.role,
          department: widget.department,
          username: widget.username,
        );
      case 'Profil':
        return ProfilePage(
          role: widget.role,
          department: widget.department,
          username: widget.username,
        );
      default:
        return _buildHomePage();
    }
  }

  Future<void> _confirmLogout() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun D-Plan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: primary,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  Widget _buildHomePage() {
    final displayName = widget.username.trim().isEmpty
        ? 'Pengguna'
        : widget.username.trim();

    final subtitle = isBPH
        ? 'BPH · Selamat datang di D-Plan DEMA FST'
        : 'Kadep ${widget.department} · Selamat datang di D-Plan DEMA FST';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        toolbarHeight: 48,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'D-Plan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: _confirmLogout,
            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: primary,
        onRefresh: () async {
          setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $displayName',
                style: const TextStyle(
                  color: dark,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),

              // Kalender berada di atas seluruh ringkasan dashboard.
              CalendarPage(
                role: widget.role,
                department: widget.department,
                embedded: true,
              ),

              const SizedBox(height: 16),

              _DashboardOverview(
                role: widget.role,
                department: widget.department,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: _getSelectedPage(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: border, width: 0.8),
          ),
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: primary,
            unselectedItemColor: muted,
            selectedFontSize: 10,
            unselectedFontSize: 10,
            elevation: 0,
            showUnselectedLabels: true,
            items: navigationItems.map((item) {
              return BottomNavigationBarItem(
                icon: Icon(item.icon, size: 21),
                label: item.label,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem {
  final String label;
  final IconData icon;

  const _NavigationItem(this.label, this.icon);
}

class _DashboardOverview extends StatefulWidget {
  final String role;
  final String department;

  const _DashboardOverview({
    required this.role,
    required this.department,
  });

  @override
  State<_DashboardOverview> createState() =>
      _DashboardOverviewState();
}

class _DashboardOverviewState extends State<_DashboardOverview> {
  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF352728);
  static const Color border = Color(0xFFEBDDD7);

  static const List<String> departments = [
    'PSDM',
    'Kastrad',
    'Sosmas',
    'Kewirausahaan',
    'Kominfo',
  ];

  late Future<List<ProgramModel>> programsFuture;

  bool get isBPH => widget.role == 'BPH';

  @override
  void initState() {
    super.initState();
    _loadPrograms();
  }

  void _loadPrograms() {
    programsFuture = isBPH
        ? ProgramService.getAllPrograms()
        : ProgramService.getProgramsByDepartment(
            widget.department,
          );
  }

  Future<void> _refreshPrograms() async {
    setState(_loadPrograms);
    await programsFuture;
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(
        color: border.withValues(alpha: 0.75),
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF352728).withValues(alpha: 0.09),
          blurRadius: 12,
          spreadRadius: 0,
          offset: const Offset(0, 5),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.9),
          blurRadius: 2,
          offset: const Offset(-1, -1),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ProgramModel>>(
      future: programsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 35),
            child: Center(
              child: CircularProgressIndicator(color: primary),
            ),
          );
        }

        if (snapshot.hasError) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Column(
              children: [
                const Text(
                  'Gagal memuat ringkasan program kerja.',
                  style: TextStyle(color: Colors.red),
                ),
                TextButton(
                  onPressed: _refreshPrograms,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }

        final programs = snapshot.data ?? [];
        final total = programs.length;

        final completed = programs.where((program) {
          return program.status.trim().toLowerCase() == 'Sedang Berjalan';
        }).length;

        final notCompleted = total - completed;
        final percentage =
            total == 0 ? 0.0 : completed / total;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan Program Kerja',
              style: TextStyle(
                color: dark,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _StatisticCard(
                    value: '$total',
                    label: 'Total Proker',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatisticCard(
                    value: '$completed',
                    label: 'Terlaksana',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatisticCard(
                    value: '$notCompleted',
                    label: 'Belum Selesai',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(13, 13, 13, 14),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Departemen',
                    style: TextStyle(
                      color: dark,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          children: (isBPH
                                  ? departments
                                  : [widget.department])
                              .map((department) {
                            final departmentPrograms =
                                programs.where(
                              (program) =>
                                  program.department == department,
                            ).toList();

                            final departmentCompleted =
                                departmentPrograms.where((program) {
                              return program.status
                                      .trim()
                                      .toLowerCase() ==
                                  'selesai';
                            }).length;

                            return _DepartmentRow(
                              department: department,
                              completed: departmentCompleted,
                              total: departmentPrograms.length,
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 105,
                        height: 105,
                        child: CustomPaint(
                          painter: _DonutPainter(
                            percentage: percentage,
                            primary: const Color(0xFF2C9E5B),
                            track: const Color(0xFFE9E0DE),
                          ),
                          child: Center(
                            child: Text(
                              '${(percentage * 100).toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: dark,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatisticCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatisticCard({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEBDDD7),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF352728).withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF15532F),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF806C6C),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _DepartmentRow extends StatelessWidget {
  final String department;
  final int completed;
  final int total;

  const _DepartmentRow({
    required this.department,
    required this.completed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFECE6E4),
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              department,
              style: const TextStyle(
                color: Color(0xFF352728),
                fontSize: 12,
              ),
            ),
          ),
          Text(
            '$completed/$total',
            style: const TextStyle(
              color: Color(0xFF352728),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double percentage;
  final Color primary;
  final Color track;

  _DonutPainter({
    required this.percentage,
    required this.primary,
    required this.track,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 13.0;

    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius = math.min(size.width, size.height) / 2 -
        strokeWidth / 2;

    final trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    canvas.drawCircle(center, radius, trackPaint);

    if (percentage > 0) {
      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
        -math.pi / 2,
        2 * math.pi * percentage.clamp(0.0, 1.0),
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.primary != primary ||
        oldDelegate.track != track;
  }
}
