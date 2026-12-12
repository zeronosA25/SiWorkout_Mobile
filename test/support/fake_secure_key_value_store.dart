import 'package:siworkout_mobile/core/storage/secure_key_value_store.dart';

/// Penyimpanan aman in-memory untuk pengujian.
class FakeSecureKeyValueStore implements SecureKeyValueStore {
  FakeSecureKeyValueStore({
    Map<String, String>? initialValues,
    this.failOnRead = false,
    this.failOnWrite = false,
    this.failOnDelete = false,
  }) : values = <String, String>{...?initialValues};

  final Map<String, String> values;
  bool failOnRead;
  bool failOnWrite;
  bool failOnDelete;

  @override
  Future<String?> read(String key) async {
    if (failOnRead) {
      throw StateError('read failure');
    }
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (failOnWrite) {
      throw StateError('write failure');
    }
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    if (failOnDelete) {
      throw StateError('delete failure');
    }
    values.remove(key);
  }
}
