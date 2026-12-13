import 'package:flutter/material.dart';
import '../../models/program_model.dart';
import '../../services/program_service.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../services/pdf_download_service.dart';

class ReportsPage extends StatefulWidget {
  final String role;
  final String department;

  const ReportsPage({
    super.key,
    required this.role,
    required this.department,
  });

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  late Future<List<ProgramModel>> programsFuture;
  bool isExporting = false;

  @override
  void initState() {
    super.initState();
    programsFuture = _loadPrograms();
  }

  Future<List<ProgramModel>> _loadPrograms() {
    if (widget.role == 'Kadep') {
      return ProgramService.getProgramsByDepartment(
        widget.department,
      );
    }

    return ProgramService.getAllPrograms();
  }

  Future<void> _refreshPrograms() async {
    setState(() {
      programsFuture = _loadPrograms();
    });

    await programsFuture;
  }

  Future<void> _exportPdf() async {
    if (isExporting) return;

    setState(() {
      isExporting = true;
    });

    try {
      final programs = await _loadPrograms();

      if (!mounted) return;

      if (programs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Belum ada program untuk diekspor.'),
          ),
        );
        return;
      }

      final pdf = pw.Document();

      final total = programs.length;
      final belumDimulai = programs
          .where((p) => p.status == 'Belum Dimulai')
          .length;
      final berjalan = programs
          .where((p) =>
              p.status == 'Sedang Berjalan' ||
              p.status == 'Berjalan')
          .length;
      final selesai =
          programs.where((p) => p.status == 'Selesai').length;

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(30),
          build: (context) => [
            pw.Center(
              child: pw.Text(
                'LAPORAN PROGRAM KERJA DEMA',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text(
                widget.role == 'Kadep'
                    ? 'Departemen: ${widget.department}'
                    : 'Rekap Seluruh Departemen',
              ),
            ),
            pw.SizedBox(height: 24),

            pw.Text(
              'A. Ringkasan Program Kerja',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),

            pw.TableHelper.fromTextArray(
              headers: ['Keterangan', 'Jumlah'],
              data: [
                ['Total Program', '$total'],
                ['Belum Dimulai', '$belumDimulai'],
                ['Sedang Berjalan', '$berjalan'],
                ['Selesai', '$selesai'],
              ],
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 24),

            pw.Text(
              'B. Daftar Program Kerja',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),

            pw.TableHelper.fromTextArray(
              headers: [
                'Program',
                'Departemen',
                'Penanggung Jawab',
                'Deadline',
                'Status',
              ],
              data: programs.map((p) {
                return [
                  p.name,
                  p.department,
                  p.responsible,
                  p.deadline.toString(),
                  p.status,
                ];
              }).toList(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 8,
              ),
              cellStyle: const pw.TextStyle(fontSize: 7),
              cellAlignment: pw.Alignment.centerLeft,
            ),

            pw.SizedBox(height: 24),

            pw.Text(
              'Dicetak pada: ${DateTime.now().toString().substring(0, 16)}',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      );

      final pdfBytes = await pdf.save();

      if (!mounted) return;

    await downloadPdf(
    pdfBytes,
    'laporan_program_kerja.pdf',
    );
    
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengekspor PDF: $e'),
          duration: const Duration(seconds: 5),
        ),
      );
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
    const primary = Color(0xFF176B5B);
    const background = Color(0xFFF5F7F8);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Laporan Program Kerja',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Ekspor PDF',
            onPressed: isExporting ? null : _exportPdf,
            icon: isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.picture_as_pdf),
          ),
        ],
      ),
      body: FutureBuilder<List<ProgramModel>>(
        future: programsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Gagal memuat laporan: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final programs = snapshot.data ?? [];

          final total = programs.length;
          final belumDimulai = programs
              .where((p) => p.status == 'Belum Dimulai')
              .length;
          final berjalan = programs
              .where((p) =>
                  p.status == 'Sedang Berjalan' ||
                  p.status == 'Berjalan')
              .length;
          final selesai =
              programs.where((p) => p.status == 'Selesai').length;

          return RefreshIndicator(
            onRefresh: _refreshPrograms,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  widget.role == 'Kadep'
                      ? 'Laporan Departemen ${widget.department}'
                      : 'Rekap Seluruh Departemen',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20312E),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ringkasan monitoring program kerja DEMA.',
                  style: TextStyle(
                    color: Color(0xFF778581),
                  ),
                ),
                const SizedBox(height: 20),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.7,
                  children: [
                    _ReportCard(
                      title: 'Total Program',
                      value: total.toString(),
                      icon: Icons.assignment_outlined,
                      color: primary,
                    ),
                    _ReportCard(
                      title: 'Belum Dimulai',
                      value: belumDimulai.toString(),
                      icon: Icons.schedule,
                      color: Colors.orange,
                    ),
                    _ReportCard(
                      title: 'Sedang Berjalan',
                      value: berjalan.toString(),
                      icon: Icons.autorenew,
                      color: Colors.blue,
                    ),
                    _ReportCard(
                      title: 'Selesai',
                      value: selesai.toString(),
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Daftar Program Kerja',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20312E),
                  ),
                ),
                const SizedBox(height: 12),

                if (programs.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.insert_drive_file_outlined,
                          size: 42,
                          color: Color(0xFF778581),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Belum ada program kerja.',
                          style: TextStyle(
                            color: Color(0xFF778581),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...programs.map(
                    (program) => _ProgramReportCard(
                      program: program,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _ReportCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF778581),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramReportCard extends StatelessWidget {
  final ProgramModel program;

  const _ProgramReportCard({
    required this.program,
  });

  Color _statusColor() {
    if (program.status == 'Selesai') {
      return Colors.green;
    }

    if (program.status == 'Sedang Berjalan' ||
        program.status == 'Berjalan') {
      return Colors.blue;
    }

    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EDEC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            program.name,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF20312E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Departemen: ${program.department}',
            style: const TextStyle(
              color: Color(0xFF778581),
              fontSize: 12,
            ),
          ),
          const Divider(height: 20),
          _InfoRow(
            icon: Icons.person_outline,
            text: 'Penanggung jawab: ${program.responsible}',
          ),
          const SizedBox(height: 7),
          _InfoRow(
            icon: Icons.flag_outlined,
            text: 'Target: ${program.target}',
          ),
          const SizedBox(height: 7),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            text: 'Deadline: ${program.deadline}',
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                program.status,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF778581),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF52615D),
            ),
          ),
        ),
      ],
    );
  }
}
