import 'package:flutter/material.dart';
import 'package:sembast/sembast.dart';

import '../../services/database_service.dart';

class CalendarPage extends StatefulWidget {
  final String role;
  final String department;
  final bool embedded;

  const CalendarPage({
    super.key,
    required this.role,
    required this.department,
    this.embedded = false,
  });

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF352728);
  static const Color muted = Color(0xFF806C6C);
  static const Color background = Color(0xFFFBF3EF);
  static const Color border = Color(0xFFEBDDD7);

  static final StoreRef<int, Map<String, dynamic>> _agendaStore =
      intMapStoreFactory.store('agendas');

  final TextEditingController _agendaController =
      TextEditingController();

  final List<String> _months = const [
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

  final List<String> _weekdays = const [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  List<Map<String, dynamic>> _agendas = [];

  bool _isLoading = true;
  bool _isSaving = false;

  bool get _isKadep => widget.role == 'Kadep';
  bool get _isBPH => widget.role == 'BPH';

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);

    _loadAgendas();
  }

  @override
  void dispose() {
    _agendaController.dispose();
    super.dispose();
  }

  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool _sameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  Future<void> _loadAgendas() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final db = await DatabaseService.database;

      final records = await _agendaStore.find(
        db,
        finder: Finder(
          sortOrders: [SortOrder('date', false)],
        ),
      );

      final result = records
          .map((record) => {
                ...record.value,
                'id': record.key,
              })
          .where((agenda) {
        if (_isKadep) {
          return agenda['department'] == widget.department;
        }
        return true;
      }).toList();

      if (!mounted) return;

      setState(() {
        _agendas = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Gagal memuat agenda: $e');
    }
  }

  Future<void> _addAgenda() async {
    final title = _agendaController.text.trim();

    if (title.isEmpty) {
      _showMessage('Judul agenda tidak boleh kosong.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final db = await DatabaseService.database;

      await _agendaStore.add(db, {
        'title': title,
        'date': _dateKey(_selectedDate),
        'department': _isKadep ? widget.department : 'BPH',
        'createdAt': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      _agendaController.clear();
      await _loadAgendas();

      if (!mounted) return;
      _showMessage('Agenda berhasil ditambahkan.');
    } catch (e) {
      if (mounted) {
        _showMessage('Gagal menambahkan agenda: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _deleteAgenda(int id) async {
    try {
      final db = await DatabaseService.database;
      await _agendaStore.record(id).delete(db);
      await _loadAgendas();

      if (mounted) {
        _showMessage('Agenda berhasil dihapus.');
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Gagal menghapus agenda: $e');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primary,
      ),
    );
  }

  void _changeMonth(int amount) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + amount,
      );

      _selectedDate = DateTime(
        _displayedMonth.year,
        _displayedMonth.month,
        1,
      );
    });
  }

  List<Map<String, dynamic>> get _selectedAgendas {
    return _agendas.where((agenda) {
      final date = DateTime.parse(agenda['date'] as String);
      return _sameDate(date, _selectedDate);
    }).toList();
  }

  List<Map<String, dynamic>> get _monthlyAgendas {
    final result = _agendas.where((agenda) {
      final date = DateTime.parse(agenda['date'] as String);
      return date.year == _displayedMonth.year &&
          date.month == _displayedMonth.month;
    }).toList();

    result.sort((a, b) {
      return (a['date'] as String).compareTo(b['date'] as String);
    });

    return result;
  }

  bool _hasAgenda(DateTime date) {
    return _agendas.any((agenda) {
      final agendaDate =
          DateTime.parse(agenda['date'] as String);
      return _sameDate(agendaDate, date);
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(
        color: border.withValues(alpha: 0.8),
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF352728).withValues(alpha: 0.09),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget _buildCalendarHeader() {
    return Row(
      children: [
        _monthButton(
          icon: Icons.chevron_left,
          onTap: () => _changeMonth(-1),
        ),
        Expanded(
          child: Center(
            child: Text(
              '${_months[_displayedMonth.month - 1]} '
              '${_displayedMonth.year}',
              style: const TextStyle(
                color: dark,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        _monthButton(
          icon: Icons.chevron_right,
          onTap: () => _changeMonth(1),
        ),
      ],
    );
  }

  Widget _monthButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF2EF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: primary,
          size: 22,
        ),
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final firstDay = DateTime(
      _displayedMonth.year,
      _displayedMonth.month,
      1,
    );

    final totalDays = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;

    final offset = firstDay.weekday - 1;
    final totalCells = ((offset + totalDays + 6) ~/ 7) * 7;

    return Column(
      children: [
        Row(
          children: _weekdays.map((day) {
            return Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Text(
                    day,
                    style: const TextStyle(
                      color: dark,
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
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final day = index - offset + 1;

            if (day < 1 || day > totalDays) {
              return const SizedBox.shrink();
            }

            final date = DateTime(
              _displayedMonth.year,
              _displayedMonth.month,
              day,
            );

            final selected = _sameDate(date, _selectedDate);
            final hasAgenda = _hasAgenda(date);

            return InkWell(
              onTap: () {
                setState(() {
                  _selectedDate = date;
                });
              },
              borderRadius: BorderRadius.circular(11),
              child: Container(
                decoration: BoxDecoration(
                  color: selected ? primary : Colors.white,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: selected
                        ? primary
                        : hasAgenda
                            ? primary.withValues(alpha: 0.55)
                            : const Color(0xFFF0E8E5),
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: primary.withValues(alpha: 0.20),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: TextStyle(
                        color: selected ? Colors.white : dark,
                        fontSize: 12,
                        fontWeight: selected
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
                          color: selected ? Colors.white : primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCalendarCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _buildCalendarHeader(),
          const SizedBox(height: 5),
          _buildCalendarGrid(),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Titik hijau menandakan terdapat agenda.',
              style: TextStyle(
                color: muted,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddAgendaCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tambah Agenda',
            style: TextStyle(
              color: dark,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tanggal dipilih: ${_formatDate(_selectedDate)}',
            style: const TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _agendaController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Judul agenda kegiatan',
              hintStyle: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: primary,
                  width: 1.4,
                ),
              ),
            ),
            onSubmitted: (_) {
              if (!_isSaving) _addAgenda();
            },
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            height: 43,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _addAgenda,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: primary.withValues(alpha: 0.25),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      '+ Tambah Agenda',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgendaItem(Map<String, dynamic> agenda) {
    final date = DateTime.parse(agenda['date'] as String);
    final id = agenda['id'] as int;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF352728).withValues(alpha: 0.06),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0EC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '${date.day}',
                style: const TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  agenda['title'] as String? ?? '',
                  style: const TextStyle(
                    color: dark,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatDate(date),
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10,
                  ),
                ),
                if (_isBPH &&
                    agenda['department'] != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    agenda['department'] as String,
                    style: const TextStyle(
                      color: primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'Hapus agenda',
            onPressed: () => _deleteAgenda(id),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.redAccent,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedAgendas() {
    if (_selectedAgendas.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 9),
        child: Text(
          'Belum ada agenda pada tanggal ini.',
          style: TextStyle(
            color: muted,
            fontSize: 12,
          ),
        ),
      );
    }

    return Column(
      children: _selectedAgendas.map(_buildAgendaItem).toList(),
    );
  }

  Widget _buildMonthlyAgendas() {
    if (_monthlyAgendas.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 8, bottom: 4),
        child: Text(
          'Belum ada agenda untuk bulan ini.',
          style: TextStyle(
            color: muted,
            fontSize: 12,
          ),
        ),
      );
    }

    return Column(
      children: _monthlyAgendas.map(_buildAgendaItem).toList(),
    );
  }

  Widget _buildAgendaSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Agenda ${_formatDate(_selectedDate)}',
            style: const TextStyle(
              color: dark,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          _buildSelectedAgendas(),
        ],
      ),
    );
  }

  Widget _buildCalendarContent() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 35),
        child: Center(
          child: CircularProgressIndicator(color: primary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kalender Kegiatan',
          style: TextStyle(
            color: dark,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        _buildCalendarCard(),
        const SizedBox(height: 12),
        _buildAgendaSection(),
        const SizedBox(height: 12),
        if (_isKadep || _isBPH) ...[
          _buildAddAgendaCard(),
          const SizedBox(height: 12),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Agenda Bulan Ini',
                style: TextStyle(
                  color: dark,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildMonthlyAgendas(),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mode embedded dipakai di dashboard agar tidak membuat Scaffold
    // dan AppBar kedua di dalam halaman dashboard.
    if (widget.embedded) {
      return _buildCalendarContent();
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Kalender Kegiatan',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: primary,
          onRefresh: _loadAgendas,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 25),
            children: [
              _buildCalendarContent(),
            ],
          ),
        ),
      ),
    );
  }
}
