import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/lsa_api_client.dart';
import '../domain/models/api_request.dart';
import '../domain/models/verification_payload.dart';
import '../domain/services/compliance_processor.dart';
import '../domain/services/logic_hash_generator.dart';
import '../domain/services/payload_validator.dart';
import '../domain/services/predecessor_guard.dart';
import '../domain/services/quarantine_log.dart';
import '../domain/services/trace_id_generator.dart';

sealed class VerificationEvent {}

class VerificationSubmitted extends VerificationEvent {
  VerificationSubmitted({required this.payload});

  final VerificationPayload payload;
}

sealed class VerificationState {
  const VerificationState();
}

class VerificationIdle extends VerificationState {
  const VerificationIdle();
}

class VerificationSubmitting extends VerificationState {
  const VerificationSubmitting({required this.traceId});

  final String traceId;
}

class VerificationSuccess extends VerificationState {
  const VerificationSuccess({
    required this.traceId,
    required this.logicHash,
    required this.verified,
  });

  final String traceId;
  final String logicHash;
  final bool verified;
}

class VerificationRejected extends VerificationState {
  const VerificationRejected({required this.traceId, required this.reasons});

  final String traceId;
  final List<String> reasons;
}

class VerificationMissingLineage extends VerificationState {
  const VerificationMissingLineage({required this.traceId, this.predecessorId});

  final String traceId;
  final String? predecessorId;
}

class VerificationQuarantined extends VerificationState {
  const VerificationQuarantined({
    required this.traceId,
    required this.reason,
    required this.at,
  });

  final String traceId;
  final String reason;
  final DateTime at;
}

class VerificationBloc extends Bloc<VerificationEvent, VerificationState> {
  VerificationBloc({
    required LsaApiClient api,
    required PredecessorGuard predecessorGuard,
    required PayloadValidator payloadValidator,
    required ComplianceProcessor complianceProcessor,
    required LogicHashGenerator logicHashGenerator,
    required TraceIdGenerator traceIdGenerator,
    required QuarantineLog quarantineLog,
  }) : super(const VerificationIdle()) {
    _api = api;
    _predecessorGuard = predecessorGuard;
    _payloadValidator = payloadValidator;
    _complianceProcessor = complianceProcessor;
    _logicHashGenerator = logicHashGenerator;
    _traceIdGenerator = traceIdGenerator;
    _quarantineLog = quarantineLog;
    on<VerificationSubmitted>(_onSubmitted);
  }

  late final LsaApiClient _api;
  late final PredecessorGuard _predecessorGuard;
  late final PayloadValidator _payloadValidator;
  late final ComplianceProcessor _complianceProcessor;
  late final LogicHashGenerator _logicHashGenerator;
  late final TraceIdGenerator _traceIdGenerator;
  late final QuarantineLog _quarantineLog;

  Future<void> _onSubmitted(VerificationSubmitted event, Emitter<VerificationState> emit) async {
    final traceId = _traceIdGenerator.generate();
    emit(VerificationSubmitting(traceId: traceId));

    final errors = _payloadValidator.validate(event.payload);
    if (errors.isNotEmpty) {
      emit(VerificationRejected(traceId: traceId, reasons: errors));
      return;
    }

    if (!_predecessorGuard.isValid(event.payload.predecessorId)) {
      emit(
        VerificationMissingLineage(
          traceId: traceId,
          predecessorId: event.payload.predecessorId,
        ),
      );
      return;
    }

    final logicHash = _logicHashGenerator.hash(
      canonicalPayload: event.payload.toJson(),
      predecessorId: event.payload.predecessorId.trim(),
    );

    final result = await _api.submit(
      ApiRequest(
        payload: event.payload.toJson(),
        headers: _buildHeaders(traceId: traceId, logicHash: logicHash),
      ),
    );

    if (result == null) {
      _quarantine(
        emit: emit,
        traceId: traceId,
        reason: 'API returned a null response.',
        payload: event.payload.toJson(),
      );
      return;
    }

    final decision = _complianceProcessor.process(result.compliance);
    if (!decision.isApproved) {
      _quarantine(
        emit: emit,
        traceId: traceId,
        reason: decision.reason ?? 'Compliance check failed.',
        payload: event.payload.toJson(),
      );
      return;
    }

    emit(VerificationSuccess(traceId: traceId, logicHash: logicHash, verified: result.verified));
  }

  void _quarantine({
    required Emitter<VerificationState> emit,
    required String traceId,
    required String reason,
    required Map<String, dynamic> payload,
  }) {
    final record = _quarantineLog.record(traceId: traceId, reason: reason, payload: payload);
    emit(VerificationQuarantined(traceId: record.traceId, reason: record.reason, at: record.at));
  }

  Map<String, String> _buildHeaders({required String traceId, required String logicHash}) {
    return <String, String>{
      'trace_id': traceId,
      'logic_hash': logicHash,
      'adapter': 'byt/lsa@1',
      'content-type': 'application/json',
    };
  }
}