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
  String? errorMessage;

  final List<String> monthNames = [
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

  final List<String> weekdays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  bool get isKadep => widget.role == 'Kadep';
  bool get isBPH => widget.role == 'BPH';

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    displayedMonth = DateTime(now.year, now.month);
    selectedDate = DateTime(now.year, now.month, now.day);

    loadPrograms();
  }

  Future<void> loadPrograms() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      List<ProgramModel> loadedPrograms;

      if (isKadep) {
        loadedPrograms =
            await ProgramService.getProgramsByDepartment(
          widget.department,
        );
      } else {
        loadedPrograms = await ProgramService.getAllPrograms();
      }

      if (!mounted) return;

      setState(() {
        programs = loadedPrograms;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  bool sameDate(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  List<ProgramModel> programsOnDate(DateTime date) {
    return programs.where((program) {
      return sameDate(
        dateOnly(program.deadline),
        dateOnly(date),
      );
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

  void goToToday() {
    final now = DateTime.now();

    setState(() {
      displayedMonth = DateTime(now.year, now.month);
      selectedDate = DateTime(now.year, now.month, now.day);
    });
  }

  Color statusColor(String status) {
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

  Widget _buildMonthHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => changeMonth(-1),
            icon: const Icon(Icons.chevron_left_rounded),
            color: primary,
            iconSize: 30,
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
                  fontSize: 13,
                  color: muted,
                ),
              ),
            ],
          ),

          IconButton(
            onPressed: () => changeMonth(1),
            icon: const Icon(Icons.chevron_right_rounded),
            color: primary,
            iconSize: 30,
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarLegend() {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: const BoxDecoration(
            color: primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        const Text(
          'Deadline program kerja',
          style: TextStyle(
            color: muted,
            fontSize: 11,
          ),
        ),
        const Spacer(),
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.15),
            shape: BoxShape.circle,
            border: Border.all(color: primary),
          ),
        ),
        const SizedBox(width: 7),
        const Text(
          'Hari ini',
          style: TextStyle(
            color: muted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarGrid() {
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

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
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

              final isSelected = sameDate(date, selectedDate);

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
                    borderRadius: BorderRadius.circular(11),
                    border: isToday && !isSelected
                        ? Border.all(
                            color: primary.withValues(alpha: 0.4),
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        dayNumber.toString(),
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected ? Colors.white : dark,
                          fontWeight: isSelected || isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),

                      const SizedBox(height: 5),

                      if (hasDeadline)
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : primary,
                            shape: BoxShape.circle,
                          ),
                        )
                      else
                        const SizedBox(height: 5),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedDateHeader() {
    final selectedPrograms = programsOnDate(selectedDate);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Agenda Kegiatan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${selectedDate.day} '
                '${monthNames[selectedDate.month - 1]} '
                '${selectedDate.year}',
                style: const TextStyle(
                  fontSize: 12,
                  color: muted,
                ),
              ),
            ],
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F2EF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${selectedPrograms.length} Kegiatan',
            style: const TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyAgenda() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 25,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.event_available_outlined,
            size: 38,
            color: muted,
          ),
          SizedBox(height: 10),
          Text(
            'Belum Ada Kegiatan',
            style: TextStyle(
              color: dark,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tidak ada deadline program kerja pada tanggal ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgendaCard(ProgramModel program) {
    final color = statusColor(program.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: primary.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 85,
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  program.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_outlined,
                      size: 14,
                      color: muted,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        program.department,
                        style: const TextStyle(
                          fontSize: 11,
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 14,
                      color: muted,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        program.responsible,
                        style: const TextStyle(
                          fontSize: 11,
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    program.status,
                    style: TextStyle(
                      fontSize: 10,
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.calendar_today_outlined,
            color: primary,
            size: 18,
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentInfo() {
    if (isKadep) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: const Color(0xFFE6F2EF),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.account_balance_outlined,
              color: primary,
              size: 18,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Kalender Departemen ${widget.department}',
                style: const TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (isBPH) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: const Color(0xFFE6F2EF),
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.groups_outlined,
              color: primary,
              size: 18,
            ),
            SizedBox(width: 9),
            Expanded(
              child: Text(
                'Kalender seluruh departemen DEMA',
                style: TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final selectedPrograms = programsOnDate(selectedDate);

    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: dark),
        title: const Text(
          'Kalender',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          TextButton(
            onPressed: goToToday,
            child: const Text(
              'Hari ini',
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            onPressed: loadPrograms,
            icon: const Icon(
              Icons.refresh_rounded,
              color: primary,
            ),
            tooltip: 'Muat ulang',
          ),
        ],
      ),

      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: primary,
                ),
              )
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 40,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Gagal Memuat Kalender',
                            style: TextStyle(
                              color: dark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 15),
                          ElevatedButton(
                            onPressed: loadPrograms,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadPrograms,
                    color: primary,
                    child: ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(18),
                      children: [
                        const Text(
                          'Jadwal Program Kerja',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          isKadep
                              ? 'Pantau jadwal dan deadline program kerja departemen ${widget.department}.'
                              : isBPH
                                  ? 'Pantau jadwal program kerja seluruh departemen DEMA.'
                                  : 'Lihat jadwal dan deadline program kerja DEMA FST.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: muted,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildDepartmentInfo(),

                        const SizedBox(height: 16),

                        _buildMonthHeader(),

                        const SizedBox(height: 14),

                        _buildCalendarLegend(),

                        const SizedBox(height: 12),

                        _buildCalendarGrid(),

                        const SizedBox(height: 24),

                        _buildSelectedDateHeader(),

                        const SizedBox(height: 13),

                        if (selectedPrograms.isEmpty)
                          _buildEmptyAgenda()
                        else
                          ...selectedPrograms.map(
                            _buildAgendaCard,
                          ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
      ),
    );
  }
}
