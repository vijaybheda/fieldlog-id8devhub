import 'dart:convert';
import 'dart:io';

import 'package:field_log/features/visits/domain/entities/sync_endpoint_mode.dart';
import 'package:field_log/features/visits/domain/repositories/sync_endpoint_settings.dart';
import 'package:path_provider/path_provider.dart';

class SyncEndpointSettingsImpl implements SyncEndpointSettings {
  SyncEndpointSettingsImpl({File? file}) : _file = file;

  File? _file;
  SyncEndpointMode _cache = SyncEndpointMode.healthy;

  Future<File> _ensureFile() async {
    if (_file != null) {
      return _file!;
    }
    final dir = await getApplicationSupportDirectory();
    _file = File('${dir.path}/sync_endpoint_mode.json');
    return _file!;
  }

  @override
  Future<SyncEndpointMode> getMode() async {
    final file = await _ensureFile();
    if (!file.existsSync()) {
      return _cache;
    }
    try {
      final map = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      _cache = syncEndpointModeFromStorage(map['mode'] as String? ?? 'healthy');
      return _cache;
    } on Object {
      return _cache;
    }
  }

  @override
  Future<void> setMode(SyncEndpointMode mode) async {
    _cache = mode;
    final file = await _ensureFile();
    await file.writeAsString(jsonEncode({'mode': mode.storageName}));
  }

  @override
  Stream<SyncEndpointMode> watchMode() async* {
    yield await getMode();
  }
}
