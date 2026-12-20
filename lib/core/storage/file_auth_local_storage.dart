import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Persists the Supabase session in app support (not SharedPreferences).
class FileAuthLocalStorage extends LocalStorage {
  FileAuthLocalStorage({File? file}) : _file = file;

  File? _file;
  static const _fileName = 'supabase_session.json';

  Future<File> _ensureFile() async {
    if (_file != null) {
      return _file!;
    }
    final dir = await getApplicationSupportDirectory();
    _file = File('${dir.path}/$_fileName');
    return _file!;
  }

  @override
  Future<void> initialize() async {
    await _ensureFile();
  }

  @override
  Future<bool> hasAccessToken() async {
    final token = await accessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<String?> accessToken() async {
    final file = await _ensureFile();
    if (!file.existsSync()) {
      return null;
    }
    try {
      return await file.readAsString();
    } on Object {
      return null;
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    final file = await _ensureFile();
    await file.writeAsString(persistSessionString, flush: true);
  }

  @override
  Future<void> removePersistedSession() async {
    final file = await _ensureFile();
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
