class FrictionEvent {
  const FrictionEvent({required this.fieldId, required this.stallDuration, required this.at});

  final String fieldId;
  final Duration stallDuration;
  final DateTime at;
}