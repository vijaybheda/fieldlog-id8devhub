enum VisitOutcome { orderPlaced, followUp, noOrder, shopClosed }

extension VisitOutcomeX on VisitOutcome {
  String get storageName => name;
}

VisitOutcome visitOutcomeFromStorage(String value) {
  return VisitOutcome.values.firstWhere(
    (e) => e.name == value,
    orElse: () => VisitOutcome.followUp,
  );
}
