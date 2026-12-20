import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class VisitPhotoStore {
  VisitPhotoStore({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;
  static const maxPhotos = 4;

  Future<Directory> _dir() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/visit_photos');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> persist(String sourcePath) async {
    final dir = await _dir();
    final ext = sourcePath.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final target = File('${dir.path}/${_uuid.v4()}.$ext');
    await File(sourcePath).copy(target.path);
    return target.path;
  }

  Future<void> deleteAll(Iterable<String> paths) async {
    for (final path in paths) {
      final file = File(path);
      if (file.existsSync()) {
        await file.delete();
      }
    }
  }
}
