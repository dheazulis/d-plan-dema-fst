import 'package:flutter/material.dart';

import '../../models/program_model.dart';
import '../../services/program_service.dart';

class CalendarPage extends StatefulWidget {
  final String role;
  final String department;

  const CalendarPage({
    super.key,
    required this.role,
    required this.department,
  });

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);
  static const Color background = Color(0xFFF5F7F8);

  late DateTime displayedMonth;
  late DateTime selectedDate;

  List<ProgramModel> programs = [];
  bool isLoading = true;

  final List<String> monthNames = [
    'Januari', 'Februari', 'Maret', 'April',
    'Mei', 'Juni', 'Juli', 'Agustus',
    'September', 'Oktober', 'November', 'Desember',
  ];

  final List<String> weekdays = [
    'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min',
  ];

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    displayedMonth = DateTime(now.year, now.month);
    selectedDate = DateTime(now.year, now.month, now.day);

    loadPrograms();
  }

  Future<void> loadPrograms() async {
    setState(() {
      isLoading = true;
    });

    try {
      if (widget.role == 'Kadep') {
        programs = await ProgramService.getProgramsByDepartment(
          widget.department,
        );
      } else {
        programs = await ProgramService.getAllPrograms();
      }
    } catch (e) {
      debugPrint('Gagal memuat kalender: $e');
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  DateTime? parseDeadline(String value) {
    final parsed = DateTime.tryParse(value);

    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }

    // Mendukung format tanggal dd/MM/yyyy
    final parts = value.split('/');

    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    return null;
  }

  bool sameDate(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  List<ProgramModel> programsOnDate(DateTime date) {
    return programs.where((program) {
      final deadline = parseDeadline(program.deadline.toString());

      return deadline != null && sameDate(deadline, date);
    }).toList();
  }

  void changeMonth(int amount) {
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

    // Kalender dimulai dari hari Senin.
    final startOffset = firstDay.weekday - 1;
    final totalCells = ((startOffset + totalDays + 6) ~/ 7) * 7;

    final selectedPrograms = programsOnDate(selectedDate);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Kalender Program Kerja',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: dark),
        actions: [
          IconButton(
            onPressed: loadPrograms,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadPrograms,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // HEADER BULAN
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => changeMonth(-1),
                          icon: const Icon(Icons.chevron_left),
                          color: primary,
                        ),
                        Column(
                          children: [
                            Text(
                              monthNames[displayedMonth.month - 1],
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: dark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              displayedMonth.year.toString(),
                              style: const TextStyle(
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => changeMonth(1),
                          icon: const Icon(Icons.chevron_right),
                          color: primary,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // KETERANGAN
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Ada deadline program kerja',
                          style: TextStyle(
                            color: muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // GRID KALENDER
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: weekdays.map((day) {
                            return Expanded(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Text(
                                    day,
                                    style: const TextStyle(
                                      color: muted,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: totalCells,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            childAspectRatio: 0.85,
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

                            final isSelected = sameDate(
                              date,
                              selectedDate,
                            );

                            final isToday = sameDate(
                              date,
                              DateTime.now(),
                            );

                            final hasDeadline =
                                programsOnDate(date).isNotEmpty;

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
                                      ? primary
                                      : isToday
                                          ? primary.withValues(alpha: 0.10)
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      dayNumber.toString(),
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : dark,
                                        fontWeight: isSelected ||
                                                isToday
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (hasDeadline)
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? Colors.white
                                              : primary,
                                          shape: BoxShape.circle,
                                        ),
                                      )
                                    else
                                      const SizedBox(height: 6),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // PROGRAM PADA TANGGAL TERPILIH
                  Text(
                    '${selectedDate.day} ${monthNames[selectedDate.month - 1]} ${selectedDate.year}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (selectedPrograms.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.event_available,
                            size: 36,
                            color: muted,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Tidak ada deadline program kerja pada tanggal ini.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: muted),
                          ),
                        ],
                      ),
                    )
                  else
                    ...selectedPrograms.map((program) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: primary.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              program.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: dark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              program.department,
                              style: const TextStyle(
                                color: primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Penanggung jawab: ${program.responsible}',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Status: ${program.status}',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}
