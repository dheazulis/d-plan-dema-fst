import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    if (kIsWeb) {
      final factory = databaseFactoryWeb;

      _database = await factory.openDatabase(
        'd_plan.db',
      );
    } else {
      final appDirectory = await getApplicationDocumentsDirectory();

      final databasePath = p.join(
        appDirectory.path,
        'd_plan.db',
      );

      _database = await databaseFactoryIo.openDatabase(
        databasePath,
      );
    }

    return _database!;
  }

  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
