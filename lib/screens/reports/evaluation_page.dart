import 'package:flutter/material.dart';

import '../../models/program_model.dart';
import '../../models/evaluation_model.dart';
import '../../services/program_service.dart';
import '../../services/evaluation_service.dart';

class EvaluationPage extends StatefulWidget {
  const EvaluationPage({super.key});

  @override
  State<EvaluationPage> createState() => _EvaluationPageState();
}

class _EvaluationPageState extends State<EvaluationPage> {
  static const Color primary = Color(0xFF176B5B);
  static const Color dark = Color(0xFF20312E);
  static const Color muted = Color(0xFF778581);

  late Future<List<ProgramModel>> _programFuture;

  @override
  void initState() {
    super.initState();
    _loadPrograms();
  }

  void _loadPrograms() {
    _programFuture = ProgramService.getAllPrograms();
  }

  Future<void> _refreshPrograms() async {
    setState(() {
      _loadPrograms();
    });
    await _programFuture;
  }

  Future<void> _showEvaluationForm(ProgramModel program) async {
    final formKey = GlobalKey<FormState>();
    final noteController = TextEditingController();
    final recommendationController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Evaluasi'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        program.name,
                        style: const TextStyle(
                          color: primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Departemen ${program.department}',
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: noteController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Catatan Evaluasi',
                          hintText: 'Tuliskan hasil evaluasi kegiatan...',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Catatan evaluasi wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: recommendationController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Rekomendasi / Tindak Lanjut',
                          hintText: 'Tuliskan saran atau tindak lanjut...',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Rekomendasi wajib diisi';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          try {
                            final evaluation = EvaluationModel(
                              id: DateTime.now()
                                  .microsecondsSinceEpoch
                                  .toString(),
                              programId: program.id,
                              programName: program.name,
                              department: program.department,
                              note: noteController.text.trim(),
                              recommendation:
                                  recommendationController.text.trim(),
                              evaluatorUsername: 'bph',
                              createdAt: DateTime.now(),
                            );

                            await EvaluationService.addEvaluation(
                              evaluation,
                            );

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }

                            if (mounted) {
                              setState(() {});
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Evaluasi berhasil disimpan!',
                                  ),
                                  backgroundColor: primary,
                                ),
                              );
                            }
                          } catch (e) {
                            setDialogState(() {
                              isSaving = false;
                            });

                            if (dialogContext.mounted) {
                              ScaffoldMessenger.of(dialogContext)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Gagal menyimpan evaluasi: $e',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    noteController.dispose();
    recommendationController.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildEvaluationHistory(ProgramModel program) {
    return FutureBuilder<List<EvaluationModel>>(
      future: EvaluationService.getEvaluationsByProgram(program.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(8),
            child: LinearProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Text(
            'Riwayat evaluasi gagal dimuat.',
            style: TextStyle(color: Colors.red, fontSize: 12),
          );
        }

        final evaluations = snapshot.data ?? [];

        if (evaluations.isEmpty) {
          return const Text(
            'Belum ada catatan evaluasi.',
            style: TextStyle(
              color: muted,
              fontSize: 12,
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: evaluations.map((evaluation) {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Evaluasi ${_formatDate(evaluation.createdAt)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Catatan Evaluasi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    evaluation.note,
                    style: const TextStyle(
                      fontSize: 12,
                      color: muted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Rekomendasi / Tindak Lanjut',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    evaluation.recommendation,
                    style: const TextStyle(
                      fontSize: 12,
                      color: muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildProgramCard(ProgramModel program) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            program.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.account_balance_outlined,
                size: 15,
                color: primary,
              ),
              const SizedBox(width: 6),
              Text(
                program.department,
                style: const TextStyle(
                  fontSize: 12,
                  color: muted,
                ),
              ),
              const Spacer(),
              Text(
                program.status,
                style: const TextStyle(
                  fontSize: 11,
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            program.description,
            style: const TextStyle(
              fontSize: 12,
              color: muted,
              height: 1.4,
            ),
          ),
          const Divider(height: 24),
          const Text(
            'Riwayat Evaluasi',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          _buildEvaluationHistory(program),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showEvaluationForm(program),
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Tambah Evaluasi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: const BorderSide(color: primary),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        title: const Text(
          'Evaluasi Program Kerja',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshPrograms,
        child: FutureBuilder<List<ProgramModel>>(
          future: _programFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: primary),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Gagal memuat program: ${snapshot.error}'),
              );
            }

            final programs = snapshot.data ?? [];

            if (programs.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: const [
                  SizedBox(height: 100),
                  Icon(
                    Icons.assignment_outlined,
                    size: 55,
                    color: muted,
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'Belum ada program kerja yang dapat dievaluasi.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Monitoring dan Evaluasi',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Berikan catatan evaluasi dan rekomendasi terhadap '
                  'program kerja dari seluruh departemen.',
                  style: TextStyle(
                    fontSize: 13,
                    color: muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                ...programs.map(_buildProgramCard),
              ],
            );
          },
        ),
      ),
    );
  }
}
