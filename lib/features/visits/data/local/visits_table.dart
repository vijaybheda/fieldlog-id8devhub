import 'package:drift/drift.dart';

@DataClassName('VisitRow')
class VisitEntries extends Table {
  TextColumn get id => text()();
  TextColumn get shopName => text()();
  TextColumn get outcome => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get visitDate => dateTime()();
  TextColumn get photoPaths => text().withDefault(const Constant('[]'))();
  TextColumn get syncStatus => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastFailure => text().nullable()();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>>? get primaryKey => {id};
}
