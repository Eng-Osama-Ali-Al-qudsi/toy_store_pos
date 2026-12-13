import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Only non-credential setup fields may cross the persistence boundary.
class SetupDraft {
  static const storageKey = 'retail_setup_draft_v1';
  static const allowed = <String>{
    'page', 'name', 'phone', 'address', 'tax', 'description', 'business',
    'custom', 'primary', 'secondary', 'accent', 'font', 'surface', 'logo',
    'fullName', 'username', 'hidden', 'unit', 'dimension', 'wallet',
    'adaptive', 'fontPercent',
  };
  final FlutterSecureStorage storage;
  const SetupDraft({this.storage = const FlutterSecureStorage()});

  static Map<String, String> sanitize(Map<String, dynamic> raw) => {
    for (final key in allowed)
      if (raw[key] is String && (raw[key] as String).length <= 2048)
        key: raw[key] as String,
  };

  Future<void> save(Map<String, String> fields) {
    if (fields.entries.any((entry) => allowed.contains(entry.key) && entry.value.length > 2048)) {
      throw ArgumentError('Setup field exceeds safe length');
    }
    return storage.write(key: storageKey, value: jsonEncode(sanitize(fields)));
  }

  Future<Map<String, String>> load() async {
    final raw = await storage.read(key: storageKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid setup draft');
    }
    return sanitize(decoded);
  }

  Future<void> clear() => storage.delete(key: storageKey);
}
