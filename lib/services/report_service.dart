import 'package:sembast/sembast.dart';

import '../models/report_model.dart';
import 'database_service.dart';
import 'program_service.dart';

class ReportService {
  static final StoreRef<String, Map<String, dynamic>> _reportStore =
      stringMapStoreFactory.store('program_reports');

  // Menyimpan laporan Kadep.
  // Program harus berasal dari departemen yang sama.
  static Future<void> addReport(
    ReportModel report, {
    required String department,
  }) async {
    if (report.department != department) {
      throw StateError(
        'Kamu tidak memiliki akses ke departemen ini.',
      );
    }

    final programs =
        await ProgramService.getProgramsByDepartment(department);

    final programExists = programs.any(
      (program) => program.id == report.programId,
    );

    if (!programExists) {
      throw StateError(
        'Program kerja tidak ditemukan di departemen ini.',
      );
    }

    final db = await DatabaseService.database;

    final existing = await _reportStore.record(report.id).get(db);

    if (existing != null) {
      throw StateError('ID laporan sudah digunakan.');
    }

    await _reportStore.record(report.id).put(
      db,
      report.toMap(),
    );
  }

  // Mengambil laporan dari satu departemen.
  static Future<List<ReportModel>> getReportsByDepartment(
    String department,
  ) async {
    final db = await DatabaseService.database;

    final records = await _reportStore.find(
      db,
      finder: Finder(
        filter: Filter.equals('department', department),
        sortOrders: [
          SortOrder('submittedAt', false),
        ],
      ),
    );

    return records
        .map((record) => ReportModel.fromMap(record.value))
        .toList();
  }

  // BPH mengambil laporan dari seluruh departemen.
  static Future<List<ReportModel>> getAllReports() async {
    final db = await DatabaseService.database;

    final records = await _reportStore.find(
      db,
      finder: Finder(
        sortOrders: [
          SortOrder('submittedAt', false),
        ],
      ),
    );

    return records
        .map((record) => ReportModel.fromMap(record.value))
        .toList();
  }
}
