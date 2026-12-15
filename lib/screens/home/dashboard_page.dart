import 'package:flutter/material.dart';

import '../programs/programs_page.dart';
import '../reports/reports_page.dart';
import '../calendar/calendar_page.dart';
import '../profile/profile_page.dart';
import '../../models/program_model.dart';
import '../../services/program_service.dart';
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
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);
  static const Color background = Color(0xFFF5F7F8);

  int selectedIndex = 0;

  bool get isBPH => widget.role == 'BPH';

  List<_NavigationItem> get navigationItems => [
        const _NavigationItem(
          label: 'Beranda',
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
        ),
        const _NavigationItem(
          label: 'Program',
          icon: Icons.assignment_outlined,
          activeIcon: Icons.assignment_rounded,
        ),
        const _NavigationItem(
          label: 'Kalender',
          icon: Icons.calendar_month_outlined,
          activeIcon: Icons.calendar_month_rounded,
        ),
        if (isBPH)
          const _NavigationItem(
            label: 'Monitor',
            icon: Icons.trending_up_outlined,
            activeIcon: Icons.trending_up_rounded,
          ),
        const _NavigationItem(
          label: 'Laporan',
          icon: Icons.description_outlined,
          activeIcon: Icons.description_rounded,
        ),
        const _NavigationItem(
          label: 'Profil',
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
        ),
      ];

  Widget _getSelectedPage() {
    final label = navigationItems[selectedIndex].label;

    switch (label) {
      case 'Beranda':
        return _buildHomePage();

      case 'Program':
        return ProgramsPage(
          role: widget.role,
          department: widget.department,
        );

      case 'Kalender':
        return CalendarPage(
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

    if (shouldLogout == true && mounted) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  Widget _buildHomePage() {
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
            tooltip: 'Keluar',
            icon: const Icon(
              Icons.logout,
              color: dark,
            ),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        : 'Dashboard ${widget.department}',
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
                        : 'Kelola dan pantau program kerja Departemen ${widget.department}.',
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
                          '${widget.username} • ${isBPH ? 'BPH' : 'Kadep ${widget.department}'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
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

            _DashboardSummary(
              role: widget.role,
              department: widget.department,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: _getSelectedPage(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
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
            items: navigationItems.map((item) {
              final isSelected = navigationItems[selectedIndex].label ==
                  item.label;

              return BottomNavigationBarItem(
                icon: Icon(
                  isSelected ? item.activeIcon : item.icon,
                  size: 22,
                ),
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
  final IconData activeIcon;

  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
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
            child: CircularProgressIndicator(
              color: Color(0xFF176B5B),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Text(
            'Gagal memuat ringkasan program.',
            style: TextStyle(color: Colors.red),
          );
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
            color: Colors.black.withValues(alpha: 0.04),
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
