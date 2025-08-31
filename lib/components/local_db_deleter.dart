import 'package:app/src/db/database_service.dart';

class LocalDatabaseDeleter {
  final databaseService = DatabaseService();
  Future<void> clearBoxContents(String database) async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox(database);
      await box.clear();
    } catch (e) {
      rethrow;
    }
  }

}