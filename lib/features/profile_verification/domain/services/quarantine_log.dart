class QuarantineRecord {
  const QuarantineRecord({
    required this.traceId,
    required this.reason,
    required this.at,
    required this.payload,
  });

  final String traceId;
  final String reason;
  final DateTime at;
  final Map<String, dynamic> payload;
}

class QuarantineLog {
  final List<QuarantineRecord> _records = [];

  List<QuarantineRecord> get records => List.unmodifiable(_records);

  QuarantineRecord record({
    required String traceId,
    required String reason,
    required Map<String, dynamic> payload,
  }) {
    final record = QuarantineRecord(
      traceId: traceId,
      reason: reason,
      at: DateTime.now(),
      payload: payload,
    );
    _records.add(record);
    return record;
  }
}