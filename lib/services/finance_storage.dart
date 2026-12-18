import 'package:shared_preferences/shared_preferences.dart';

/// Tempat menyimpan data. Dibuat abstrak supaya nanti mudah diganti SQLite.
abstract class FinanceStorage {
  Future<String?> read();
  Future<void> write(String data);

  /// Menyimpan salinan data yang gagal dibaca agar tidak hilang.
  Future<void> backup(String data);
}

class PrefsStorage implements FinanceStorage {
  static const _key = 'rafin_data_v1';
  static const _backupKey = 'rafin_data_backup';

  @override
  Future<String?> read() async =>
      (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> write(String data) async {
    await (await SharedPreferences.getInstance()).setString(_key, data);
  }

  @override
  Future<void> backup(String data) async {
    await (await SharedPreferences.getInstance()).setString(_backupKey, data);
  }
}

/// Penyimpanan di memori, dipakai untuk tes.
class MemoryStorage implements FinanceStorage {
  String? data;
  String? backupData;

  MemoryStorage([this.data]);

  @override
  Future<String?> read() async => data;

  @override
  Future<void> write(String value) async => data = value;

  @override
  Future<void> backup(String value) async => backupData = value;
}
