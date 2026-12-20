import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:path_provider/path_provider.dart';

class StubServerStore {
  StubServerStore({File? file}) : _file = file;

  File? _file;
  final Map<String, DateTime> _memory = {};

  Future<File> _ensureFile() async {
    if (_file != null) {
      return _file!;
    }
    final dir = await getApplicationSupportDirectory();
    _file = File('${dir.path}/stub_visit_acceptances.json');
    return _file!;
  }

  Future<Map<String, DateTime>> _load() async {
    if (_file == null && _memory.isNotEmpty) {
      return Map.from(_memory);
    }
    final file = await _ensureFile();
    if (!file.existsSync()) {
      return {};
    }
    try {
      final decoded =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, DateTime.parse(value as String)),
      );
    } on Object {
      return {};
    }
  }

  Future<void> _save(Map<String, DateTime> data) async {
    _memory
      ..clear()
      ..addAll(data);
    final file = await _ensureFile();
    final encoded = data.map(
      (key, value) => MapEntry(key, value.toUtc().toIso8601String()),
    );
    await file.writeAsString(jsonEncode(encoded));
  }

  Future<DateTime?> findAccepted(String visitId) async {
    final data = await _load();
    return data[visitId];
  }

  Future<DateTime> accept(String visitId) async {
    final data = await _load();
    final existing = data[visitId];
    if (existing != null) {
      return existing;
    }
    final acceptedAt = clock.now().toUtc();
    data[visitId] = acceptedAt;
    await _save(data);
    return acceptedAt;
  }
}
