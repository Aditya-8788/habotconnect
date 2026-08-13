import 'package:uuid/uuid.dart';

const Uuid _uuid = Uuid();

class TraceIdGenerator {
  const TraceIdGenerator();

  String generate() => _uuid.v4();
}