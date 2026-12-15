import 'package:flutter/material.dart';

import 'models/program_model.dart';
import 'services/program_service.dart';
import 'screens/programs/programs_page.dart';
import 'screens/profile/profile_page.dart';

void main() {
  runApp(const DPlanApp());
}

class AppColors {
  static const Color primary = Color(0xFF176B5B);
  static const Color background = Color(0xFFFBF3EF);
  static const Color dark = Color(0xFF302426);
  static const Color muted = Color(0xFF806C6C);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFEBDDD7);
}

class DPlanApp extends StatelessWidget {
  const DPlanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'D-Plan',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainNavigationPage(),
    );
  }
}

// HALAMAN BERANDA PUBLIK / TAMU
class MainNavigationPage extends StatelessWidget {
  const MainNavigationPage({super.key});

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfilePage(),
      ),
    );
  }

  void _openPrograms(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProgramsPage(
          role: 'Publik',
          department: 'Semua',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              width: double.infinity,
              color: AppColors.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'D-Plan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: () => _openLogin(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Masuk',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // KONTEN BERANDA
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DEMA FST · UIN IMAM BONJOL PADANG',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Rencanakan langkah,\nbersama D-Plan.',
                      style: TextStyle(
                        color: AppColors.dark,
                        fontSize: 24,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Lihat jadwal kegiatan dan tetap terhubung '
                      'dengan program kerja DEMA FST.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // JUDUL KALENDER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kalender kegiatan',
                          style: TextStyle(
                            color: AppColors.dark,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_monthNames[DateTime.now().month - 1].toUpperCase()} '
                          '${DateTime.now().year}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    const GuestCalendarCard(),

                    const SizedBox(height: 16),

                    // KARTU LOGIN
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kelola program kerjamu',
                            style: TextStyle(
                              color: AppColors.dark,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Masuk untuk mengelola agenda, memantau '
                            'progres, dan membuat laporan.',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 42,
                            child: FilledButton(
                              onPressed: () => _openLogin(context),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Masuk ke D-Plan  →',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // AKSES DAFTAR PROGRAM PUBLIK
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _openPrograms(context),
                        icon: const Icon(Icons.assignment_outlined),
                        label: const Text('Lihat seluruh program kerja'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.primary,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    const Center(
                      child: Text(
                        'D-Plan  •  DEMA FST UIN Imam Bonjol Padang',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// KALENDER PUBLIK
const List<String> _monthNames = [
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

const List<String> _weekDays = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

class GuestCalendarCard extends StatefulWidget {
  const GuestCalendarCard({super.key});

  @override
  State<GuestCalendarCard> createState() => _GuestCalendarCardState();
}

class _GuestCalendarCardState extends State<GuestCalendarCard> {
  late DateTime displayedMonth;
  late DateTime selectedDate;

  List<ProgramModel> programs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    displayedMonth = DateTime(now.year, now.month);
    selectedDate = DateTime(now.year, now.month, now.day);

    _loadPrograms();
  }

  Future<void> _loadPrograms() async {
    try {
      final result = await ProgramService.getAllPrograms();

      if (!mounted) return;

      setState(() {
        programs = result;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat agenda: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  bool _sameDate(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  List<ProgramModel> _programsOnDate(DateTime date) {
    return programs.where((program) {
      final deadline = program.deadline;

      return _sameDate(deadline, date);
    }).toList();
  }

  void _changeMonth(int amount) {
    setState(() {
      displayedMonth = DateTime(
        displayedMonth.year,
        displayedMonth.month + amount,
      );

      selectedDate = DateTime(
        displayedMonth.year,
        displayedMonth.month,
        1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(
      displayedMonth.year,
      displayedMonth.month,
      1,
    );

    final totalDays = DateTime(
      displayedMonth.year,
      displayedMonth.month + 1,
      0,
    ).day;

    final startOffset = firstDay.weekday - 1;
    final totalCells = ((startOffset + totalDays + 6) ~/ 7) * 7;

    final selectedPrograms = _programsOnDate(selectedDate);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          // NAVIGASI BULAN
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
                color: AppColors.primary,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.background,
                ),
              ),
              Text(
                '${_monthNames[displayedMonth.month - 1]} '
                '${displayedMonth.year}',
                style: const TextStyle(
                  color: AppColors.dark,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right),
                color: AppColors.primary,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.background,
                ),
              ),
            ],
          ),

          // NAMA HARI
          Row(
            children: _weekDays.map((day) {
              return Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      day,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          // TANGGAL
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - startOffset + 1;

              if (dayNumber < 1 || dayNumber > totalDays) {
                return const SizedBox();
              }

              final date = DateTime(
                displayedMonth.year,
                displayedMonth.month,
                dayNumber,
              );

              final isSelected = _sameDate(date, selectedDate);
              final hasAgenda = _programsOnDate(date).isNotEmpty;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedDate = date;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : hasAgenda
                            ? AppColors.primary.withValues(alpha: 0.08)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.dark,
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 3),
                      if (hasAgenda)
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          const Divider(color: AppColors.border),

          // AGENDA TANGGAL TERPILIH
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Agenda ${selectedDate.day} '
              '${_monthNames[selectedDate.month - 1]} '
              '${selectedDate.year}',
              style: const TextStyle(
                color: AppColors.dark,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
          else if (selectedPrograms.isEmpty)
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Pilih tanggal untuk melihat agenda.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                ),
              ),
            )
          else
            ...selectedPrograms.map((program) {
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      program.name,
                      style: const TextStyle(
                        color: AppColors.dark,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${program.department} • ${program.status}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
