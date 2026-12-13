import 'package:sembast/sembast.dart';

import '../models/evaluation_model.dart';
import 'database_service.dart';

class EvaluationService {
  static final StoreRef<String, Map<String, dynamic>> _evaluationStore =
      stringMapStoreFactory.store('evaluations');

  // Menambahkan catatan evaluasi BPH.
  static Future<void> addEvaluation(
    EvaluationModel evaluation,
  ) async {
    final db = await DatabaseService.database;

    await _evaluationStore.record(evaluation.id).put(
      db,
      evaluation.toMap(),
    );
  }

  // Mengambil semua evaluasi dari seluruh departemen.
  static Future<List<EvaluationModel>> getAllEvaluations() async {
    final db = await DatabaseService.database;

    final records = await _evaluationStore.find(
      db,
      finder: Finder(
        sortOrders: [
          SortOrder('createdAt', false),
        ],
      ),
    );

    return records
        .map((record) => EvaluationModel.fromMap(record.value))
        .toList();
  }

  // Mengambil riwayat evaluasi untuk satu program.
  static Future<List<EvaluationModel>> getEvaluationsByProgram(
    String programId,
  ) async {
    final db = await DatabaseService.database;

    final records = await _evaluationStore.find(
      db,
      finder: Finder(
        filter: Filter.equals('programId', programId),
        sortOrders: [
          SortOrder('createdAt', false),
        ],
      ),
    );

    return records
        .map((record) => EvaluationModel.fromMap(record.value))
        .toList();
  }
}
