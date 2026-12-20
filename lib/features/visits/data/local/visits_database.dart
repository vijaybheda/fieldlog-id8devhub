import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:field_log/features/visits/data/local/visits_table.dart';

part 'visits_database.g.dart';

@DriftDatabase(tables: [VisitEntries])
class VisitsDatabase extends _$VisitsDatabase {
  VisitsDatabase(super.e);

  factory VisitsDatabase.memory() => VisitsDatabase(NativeDatabase.memory());

  factory VisitsDatabase.open({String? filePath}) {
    if (filePath != null) {
      return VisitsDatabase(NativeDatabase(File(filePath)));
    }
    return VisitsDatabase(driftDatabase(name: 'field_log_visits'));
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await customStatement(
          'ALTER TABLE visit_entries ADD COLUMN updated_at INTEGER',
        );
        await customStatement(
          'ALTER TABLE visit_entries ADD COLUMN visit_date INTEGER',
        );
        await customStatement(
          "ALTER TABLE visit_entries ADD COLUMN photo_paths TEXT NOT NULL DEFAULT '[]'",
        );
        await customStatement(
          'UPDATE visit_entries SET updated_at = created_at, visit_date = created_at WHERE updated_at IS NULL OR visit_date IS NULL',
        );
      }
    },
  );
}
