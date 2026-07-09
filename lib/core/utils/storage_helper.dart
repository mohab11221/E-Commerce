import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageHelper {
  final storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> saveToken(String token) async {
    await storage.write(key: 'token', value: token);
  }

  Future<String?> getToken() async {
    return await storage.read(key: 'token') ?? "";
  }

  Future<void> removeToken() async {
    await storage.delete(key: 'token');
  }

  Future<void> saveValue(String key, String value) async {
    await storage.write(key: key, value: value);
  }

  Future<String?> getValue(String key) async {
    return await storage.read(key: key);
  }

  Future<void> deleteValue(String key) async {
    await storage.delete(key: key);
  }
}
