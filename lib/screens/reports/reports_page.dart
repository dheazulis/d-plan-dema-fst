import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/program_model.dart';
import '../../models/report_model.dart';
import '../../services/program_service.dart';
import '../../services/report_service.dart';
import '../../services/pdf_download_service.dart';

class ReportsPage extends StatefulWidget {
  final String role;
  final String department;
  final String username;

  const ReportsPage({
    super.key,
    required this.role,
    required this.department,
    this.username = '',
  });

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage>
    with SingleTickerProviderStateMixin {
  static const Color primary = Color(0xFF176B5B);
  static const Color background = Colors.white;
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);

  late TabController _tabController;

  final _progressController = TextEditingController();
  final _obstacleController = TextEditingController();

  List<ProgramModel> programs = [];
  List<ReportModel> reports = [];

  String? selectedProgramId;

  bool isLoading = true;
  bool isSending = false;
  bool isExporting = false;

  bool get isKadep => widget.role == 'Kadep';

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: isKadep ? 2 : 1,
      vsync: this,
    );

    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _progressController.dispose();
    _obstacleController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      if (isKadep) {
        final results = await Future.wait([
          ProgramService.getProgramsByDepartment(
            widget.department,
          ),
          ReportService.getReportsByDepartment(
            widget.department,
          ),
        ]);

        if (!mounted) return;

        setState(() {
          programs = results[0] as List<ProgramModel>;
          reports = results[1] as List<ReportModel>;

          if (programs.isNotEmpty &&
              !programs.any((p) => p.id == selectedProgramId)) {
            selectedProgramId = programs.first.id;
          }

          isLoading = false;
        });
      } else {
        final result = await ReportService.getAllReports();

        if (!mounted) return;

        setState(() {
          reports = result;
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat laporan: $e'),
        ),
      );
    }
  }

  Future<void> _sendReport() async {
    if (selectedProgramId == null) {
      _showMessage('Pilih program kerja terlebih dahulu.');
      return;
    }

    if (_progressController.text.trim().isEmpty) {
      _showMessage('Laporan perkembangan belum diisi.');
      return;
    }

    if (_obstacleController.text.trim().isEmpty) {
      _showMessage('Kendala belum diisi.');
      return;
    }

    final selectedProgram = programs.firstWhere(
      (program) => program.id == selectedProgramId,
    );

    setState(() {
      isSending = true;
    });

    try {
      final report = ReportModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        programId: selectedProgram.id,
        programName: selectedProgram.name,
        department: widget.department,
        progressReport: _progressController.text.trim(),
        obstacle: _obstacleController.text.trim(),
        senderUsername: widget.username,
        submittedAt: DateTime.now(),
      );

      await ReportService.addReport(
        report,
        department: widget.department,
      );

      if (!mounted) return;

      _progressController.clear();
      _obstacleController.clear();

      await _loadData();

      if (!mounted) return;

      _tabController.animateTo(0);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil dikirim.'),
          backgroundColor: primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal mengirim laporan: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatDate(DateTime date) {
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

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute WIB';
  }

  Future<void> _exportAllReports() async {
    if (isExporting) return;

    setState(() {
      isExporting = true;
    });

    try {
      final allReports = await ReportService.getAllReports();

      if (!mounted) return;

      if (allReports.isEmpty) {
        _showMessage('Belum ada laporan yang dapat diunduh.');
        return;
      }

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(30),
          build: (context) => [
            pw.Center(
              child: pw.Text(
                'LAPORAN PERKEMBANGAN PROGRAM KERJA',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Center(
              child: pw.Text('DEMA FST'),
            ),
            pw.SizedBox(height: 20),
            pw.Text('Total laporan: ${allReports.length}'),
            pw.SizedBox(height: 16),
            ...allReports.map(
              (report) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 16),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(
                    color: PdfColors.grey400,
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment:
                      pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      report.programName,
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'Departemen: ${report.department}',
                    ),
                    pw.Text(
                      'Tanggal: ${_formatDate(report.submittedAt)}',
                    ),
                    pw.Text(
                      'Pengirim: ${report.senderUsername.isEmpty ? report.department : report.senderUsername}',
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Laporan Perkembangan',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(report.progressReport),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'Kendala',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(report.obstacle),
                  ],
                ),
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Dicetak pada: ${_formatDate(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      );

      final bytes = await pdf.save();

      if (!mounted) return;

      await downloadPdf(
        bytes,
        'laporan_keseluruhan_dema.pdf',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal mengunduh laporan: $e');
    } finally {
      if (mounted) {
        setState(() {
          isExporting = false;
        });
      }
    }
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
          'Laporan Kegiatan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: isKadep
            ? TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor:
                    Colors.white.withValues(alpha: 0.7),
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                tabs: const [
                  Tab(text: 'Daftar Laporan'),
                  Tab(text: 'Kirim Laporan'),
                ],
              )
            : null,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: primary,
              ),
            )
          : isKadep
              ? TabBarView(
                  controller: _tabController,
                  children: [
                    _buildReportList(),
                    _buildSendReportForm(),
                  ],
                )
              : _buildBphPage(),
    );
  }

  // HALAMAN BPH

  Widget _buildBphPage() {
    return RefreshIndicator(
      color: primary,
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Daftar Laporan',
            style: TextStyle(
              color: dark,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Laporan perkembangan program kerja dari seluruh departemen.',
            style: TextStyle(
              color: muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: isExporting
                  ? null
                  : _exportAllReports,
              icon: isExporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.download_outlined),
              label: Text(
                isExporting
                    ? 'Menyiapkan laporan...'
                    : 'Unduh Laporan Keseluruhan',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: const BorderSide(color: primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          if (reports.isEmpty)
            _buildEmptyState(
              'Belum ada laporan yang dikirim.',
            )
          else
            ...reports.map(
              (report) => _ReportItemCard(
                report: report,
                formatDate: _formatDate,
                formatTime: _formatTime,
                showDepartment: true,
              ),
            ),
        ],
      ),
    );
  }

  // DAFTAR LAPORAN KADEP

  Widget _buildReportList() {
    return RefreshIndicator(
      color: primary,
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Laporan ${widget.department}',
            style: const TextStyle(
              color: dark,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Riwayat laporan perkembangan program kerja.',
            style: TextStyle(
              color: muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),

          if (reports.isEmpty)
            _buildEmptyState(
              'Kamu belum mengirim laporan perkembangan.',
            )
          else
            ...reports.map(
              (report) => _ReportItemCard(
                report: report,
                formatDate: _formatDate,
                formatTime: _formatTime,
                showDepartment: false,
              ),
            ),
        ],
      ),
    );
  }

  // FORM KIRIM LAPORAN KADEP

  Widget _buildSendReportForm() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Kirim Laporan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Lengkapi laporan perkembangan program kerja.',
          style: TextStyle(
            fontSize: 13,
            color: muted,
          ),
        ),
        const SizedBox(height: 22),

        _fieldLabel('Program Kerja'),

        DropdownButtonFormField<String>(
          initialValue: selectedProgramId,
          isExpanded: true,
          decoration: _inputDecoration(
            hint: 'Pilih program kerja',
          ),
          items: programs.map((program) {
            return DropdownMenuItem<String>(
              value: program.id,
              child: Text(
                program.name,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedProgramId = value;
            });
          },
        ),

        if (programs.isEmpty) ...[
          const SizedBox(height: 8),
          const Text(
            'Belum ada program kerja di departemen ini.',
            style: TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ],

        const SizedBox(height: 20),

        _fieldLabel('Laporan Perkembangan'),

        TextFormField(
          controller: _progressController,
          maxLines: 5,
          minLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: _inputDecoration(
            hint: 'Tuliskan perkembangan program kerja...',
          ),
        ),

        const SizedBox(height: 20),

        _fieldLabel('Kendala'),

        TextFormField(
          controller: _obstacleController,
          maxLines: 4,
          minLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: _inputDecoration(
            hint: 'Tuliskan kendala yang dihadapi...',
          ),
        ),

        const SizedBox(height: 28),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: isSending || programs.isEmpty
                ? null
                : _sendReport,
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor:
                  primary.withValues(alpha: 0.5),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isSending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Kirim Laporan',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: dark,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: muted,
        fontSize: 13,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE0E7E4),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE0E7E4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE8EDEC),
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
        children: [
          const Icon(
            Icons.description_outlined,
            size: 42,
            color: muted,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: muted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// KARTU LAPORAN

class _ReportItemCard extends StatelessWidget {
  final ReportModel report;
  final String Function(DateTime) formatDate;
  final String Function(DateTime) formatTime;
  final bool showDepartment;

  const _ReportItemCard({
    required this.report,
    required this.formatDate,
    required this.formatTime,
    required this.showDepartment,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF176B5B);
    const dark = Color(0xFF20312E);
    const muted = Color(0xFF778581);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            report.programName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),

          const SizedBox(height: 8),

          if (showDepartment)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_outlined,
                    size: 15,
                    color: muted,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    report.department,
                    style: const TextStyle(
                      fontSize: 12,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),

          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: muted,
              ),
              const SizedBox(width: 7),
              Text(
                '${formatDate(report.submittedAt)} · ${formatTime(report.submittedAt)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: muted,
                ),
              ),
            ],
          ),

          const Divider(height: 22),

          const Text(
            'Laporan Perkembangan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            report.progressReport,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: dark,
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'Kendala',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            report.obstacle,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: dark,
            ),
          ),

          if (report.senderUsername.isNotEmpty) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Dikirim oleh ${report.senderUsername}',
                style: const TextStyle(
                  fontSize: 10,
                  color: muted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
