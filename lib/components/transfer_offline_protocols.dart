import '../src/db/database_service.dart';

class TransferOfflineProtocols{
  final databaseService = DatabaseService();

  Future<void> performTransfer(String templateId) async {
    final coll = await DatabaseService().collection;
    final localBox = await coll.openSmartMapBox('unsafed_protocols');
    final box = await coll.openSmartMapBox('protocols');
    var protocol = await localBox.get(templateId);
    if (protocol != null){
      final localId = protocol['localId'];
      if (localId != null){
        protocol.remove('localId');
      }
      await box.put(protocol['id'], protocol);
    }
  }
}