import 'package:app/src/secure_store.dart';
import 'device_id_generator.dart';
import 'e2ee_device_registration.dart';

class E2EESendContext {
  final String senderId;
  final int senderDeviceId;
  final String recipientId;
  final int recipientDeviceId;

  E2EESendContext({
    required this.senderId,
    required this.senderDeviceId,
    required this.recipientId,
    required this.recipientDeviceId,
  });
}

class E2EESendContextResolver {
  static  Future<E2EESendContext> resolveE2EESendContext(dynamic originalData) async {
    await E2EEDeviceRegistration.ensureDeviceRegistered();

    final serverUserId = await SecureStore.read(key: 'e2ee_server_user_id');
    if (serverUserId == null || serverUserId.isEmpty) {
      throw Exception('E2EE serverUserId missing');
    }

    var senderDeviceIdRaw = await SecureStore.read(key: 'e2ee_device_id');
    senderDeviceIdRaw ??= await DeviceIdGenerator.getOrGenerateDeviceId();

    final senderDeviceId =
    _toInt32(DeviceIdGenerator.deviceIdToInt(senderDeviceIdRaw));
    if (senderDeviceId == 0) {
      throw Exception('E2EE senderDeviceId invalid');
    }

    final serverDeviceIdRaw =
    await SecureStore.read(key: 'e2ee_server_device_id');
    final recipientDeviceId =
    _toInt32(int.tryParse(serverDeviceIdRaw ?? '') ?? 0);

    if (recipientDeviceId == 0) {
      throw Exception('E2EE recipientDeviceId invalid');
    }

    return E2EESendContext(
      senderId: serverUserId,
      senderDeviceId: senderDeviceId,
      recipientId: serverUserId,
      recipientDeviceId: recipientDeviceId,
    );
  }

  static int _toInt32(int value) => value & 0x7fffffff;
}

