import 'package:sembast/sembast.dart';

import '../models/program_model.dart';
import 'database_service.dart';

class ProgramService {
  static final StoreRef<String, Map<String, dynamic>> _programStore =
      stringMapStoreFactory.store('programs');

  // Menambahkan program hanya untuk departemen pemiliknya.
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

  // Mengambil program milik satu departemen.
  static Future<List<ProgramModel>> getProgramsByDepartment(
    String department,
  ) async {
    final db = await DatabaseService.database;

    final records = await _programStore.find(
      db,
      finder: Finder(
        filter: Filter.equals('department', department),
        sortOrders: [
          SortOrder('createdAt', false),
        ],
      ),
    );

    return records
        .map((record) => ProgramModel.fromMap(record.value))
        .toList();
  }

  // BPH dan halaman publik dapat membaca seluruh program.
  static Future<List<ProgramModel>> getAllPrograms() async {
    final db = await DatabaseService.database;

    final records = await _programStore.find(
      db,
      finder: Finder(
        sortOrders: [
          SortOrder('createdAt', false),
        ],
      ),
    );

    return records
        .map((record) => ProgramModel.fromMap(record.value))
        .toList();
  }

  // Memperbarui program hanya jika departemennya sesuai.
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

  // Menghapus program hanya jika departemennya sesuai.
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
