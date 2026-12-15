import 'package:sembast/sembast.dart';

import '../models/program_model.dart';
import 'database_service.dart';

class ProgramService {
  static final StoreRef<String, Map<String, dynamic>> _programStore =
      stringMapStoreFactory.store('programs');

  static Future<void> addProgram(
    ProgramModel program, {
    required String department,
  }) async {
    if (program.department != department) {
      throw StateError(
        'Kamu tidak memiliki akses untuk departemen ini.',
      );
    }

    final db = await DatabaseService.database;

    final existingProgram =
        await _programStore.record(program.id).get(db);

    if (existingProgram != null) {
      throw StateError('ID program sudah digunakan.');
    }

    await _programStore.record(program.id).put(
      db,
      program.toMap(),
    );
  }

  static Future<List<ProgramModel>> getProgramsByDepartment(
    String department,
  ) async {
    final db = await DatabaseService.database;

    final records = await _programStore.find(
      db,
      finder: Finder(
        filter: Filter.equals('department', department),
        sortOrders: [SortOrder('createdAt', false)],
      ),
    );

    return records
        .map((record) => ProgramModel.fromMap(record.value))
        .toList();
  }

  static Future<List<ProgramModel>> getAllPrograms() async {
    final db = await DatabaseService.database;

    final records = await _programStore.find(
      db,
      finder: Finder(
        sortOrders: [SortOrder('createdAt', false)],
      ),
    );

    return records
        .map((record) => ProgramModel.fromMap(record.value))
        .toList();
  }

  static Future<ProgramModel?> getProgramById(String id) async {
    final db = await DatabaseService.database;
    final data = await _programStore.record(id).get(db);

    if (data == null) return null;

    return ProgramModel.fromMap(data);
  }

  static Future<void> saveBphEvaluation({
    required String id,
    required String role,
    required String evaluationNote,
    required String improvementRecommendation,
  }) async {
    if (role != 'BPH') {
      throw StateError(
        'Hanya BPH yang dapat mengisi evaluasi program.',
      );
    }

    final db = await DatabaseService.database;
    final record = _programStore.record(id);
    final existingProgram = await record.get(db);

    if (existingProgram == null) {
      throw StateError('Program kerja tidak ditemukan.');
    }

    // Hanya mengubah data evaluasi, bukan seluruh data program.
    final updatedProgram = Map<String, dynamic>.from(existingProgram);

    updatedProgram['evaluationNote'] = evaluationNote.trim();
    updatedProgram['improvementRecommendation'] =
        improvementRecommendation.trim();

    await record.put(db, updatedProgram);
  }

  static Future<void> updateProgram(
    ProgramModel program, {
    required String department,
  }) async {
    final db = await DatabaseService.database;

    final existingProgram =
        await _programStore.record(program.id).get(db);

    if (existingProgram == null) {
      throw StateError('Program kerja tidak ditemukan.');
    }

    final existingDepartment =
        existingProgram['department'] as String?;

    if (existingDepartment != department ||
        program.department != department) {
      throw StateError(
        'Kamu tidak memiliki akses untuk mengubah program ini.',
      );
    }

    await _programStore.record(program.id).put(
      db,
      program.toMap(),
    );
  }

  static Future<void> deleteProgram(
    String id, {
    required String department,
  }) async {
    final db = await DatabaseService.database;

    final existingProgram =
        await _programStore.record(id).get(db);

    if (existingProgram == null) {
      throw StateError('Program kerja tidak ditemukan.');
    }

    if (existingProgram['department'] != department) {
      throw StateError(
        'Kamu tidak memiliki akses untuk menghapus program ini.',
      );
    }

    await _programStore.record(id).delete(db);
  }
}
