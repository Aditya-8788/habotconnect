import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/profile_verification/application/verification_bloc.dart';
import 'features/profile_verification/data/lsa_api_client.dart';
import 'features/profile_verification/data/mock_lsa_api_client.dart';
import 'features/profile_verification/domain/services/compliance_processor.dart';
import 'features/profile_verification/domain/services/logic_hash_generator.dart';
import 'features/profile_verification/domain/services/payload_validator.dart';
import 'features/profile_verification/domain/services/predecessor_guard.dart';
import 'features/profile_verification/domain/services/quarantine_log.dart';
import 'features/profile_verification/domain/services/trace_id_generator.dart';
import 'features/profile_verification/presentation/verification_page.dart';
import 'shared/theme/app_theme.dart';

void main() {
  final quarantineLog = QuarantineLog();
  final api = MockLsaApiClient();

  final bloc = VerificationBloc(
    api: api,
    predecessorGuard: const PredecessorGuard(),
    payloadValidator: const PayloadValidator(),
    complianceProcessor: const ComplianceProcessor(),
    logicHashGenerator: const LogicHashGenerator(),
    traceIdGenerator: const TraceIdGenerator(),
    quarantineLog: quarantineLog,
  );

  runApp(
    LsaApp(bloc: bloc, api: api, quarantineLog: quarantineLog),
  );
}

class LsaApp extends StatelessWidget {
  const LsaApp({super.key, required this.bloc, required this.api, required this.quarantineLog});

  final VerificationBloc bloc;
  final LsaApiClient api;
  final QuarantineLog quarantineLog;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LSA Profile Verification',
      theme: AppTheme.light(),
      debugShowCheckedModeBanner: false,
      home: BlocProvider.value(
        value: bloc,
        child: VerificationPage(api: api, quarantineLog: quarantineLog),
      ),
    );
  }
}