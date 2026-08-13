import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/lsa_api_client.dart';
import '../data/mock_lsa_api_client.dart';
import '../domain/friction/friction_event.dart';
import '../domain/friction/friction_log.dart';
import '../domain/friction/friction_tracker.dart';
import '../domain/models/verification_payload.dart';
import '../domain/services/quarantine_log.dart';
import '../application/verification_bloc.dart';
import 'widgets/demo_scenario_selector.dart';
import 'widgets/friction_indicator.dart';
import 'widgets/verification_form_view.dart';
import 'widgets/verification_status_view.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key, required this.api, required this.quarantineLog});

  final LsaApiClient api;
  final QuarantineLog quarantineLog;

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  static const Duration _frictionThreshold = Duration(seconds: 5);

  final TextEditingController _fullName = TextEditingController();
  final TextEditingController _lsaId = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _grade = TextEditingController();
  final TextEditingController _predecessor = TextEditingController();

  late final FrictionLog _frictionLog = FrictionLog();
  late final ValueNotifier<int> _frictionCount = ValueNotifier<int>(0);
  late final FrictionTracker _frictionTracker = FrictionTracker(
    threshold: _frictionThreshold,
    listener: _onFriction,
  );

  DemoCase _demoCase = DemoCase.valid;

  MockLsaApiClient? get _mockApi =>
      widget.api is MockLsaApiClient ? widget.api as MockLsaApiClient : null;

  @override
  void initState() {
    super.initState();
    _prefillDemoFields();
  }

  @override
  void dispose() {
    _frictionTracker.dispose();
    _frictionCount.dispose();
    _fullName.dispose();
    _lsaId.dispose();
    _email.dispose();
    _grade.dispose();
    _predecessor.dispose();
    super.dispose();
  }

  void _prefillDemoFields() {
    _fullName.text = 'Rhea Sharma';
    _lsaId.text = 'LSA-2026-0112';
    _email.text = 'rhea.sharma@example.com';
    _grade.text = 'Grade 4';
    _predecessor.text = 'PRED-001';
  }

  void _onPrimaryChanged(String value) {
    _frictionTracker.markInteraction(fieldId: 'full_name');
  }

  void _onFriction(FrictionEvent event) {
    _frictionLog.add(event);
    _frictionCount.value = _frictionLog.count;
  }

  void _onSelectDemoCase(DemoCase demoCase) {
    setState(() => _demoCase = demoCase);
    final mockApi = _mockApi;
    if (mockApi == null) return;
    switch (demoCase) {
      case DemoCase.valid:
        mockApi.scenario = MockApiScenario.valid;
        _predecessor.text = 'PRED-001';
      case DemoCase.missingLineage:
        mockApi.scenario = MockApiScenario.valid;
        _predecessor.text = '';
      case DemoCase.failClosed:
        mockApi.scenario = MockApiScenario.complianceNull;
        _predecessor.text = 'PRED-001';
    }
  }

  void _onSubmit() {
    final payload = VerificationPayload(
      fullName: _fullName.text.trim(),
      lsaId: _lsaId.text.trim(),
      email: _email.text.trim(),
      gradeLevel: _grade.text.trim(),
      predecessorId: _predecessor.text.trim(),
    );
    context.read<VerificationBloc>().add(VerificationSubmitted(payload: payload));
  }

  Map<String, String>? get _lastRequestHeaders {
    final mockApi = _mockApi;
    if (mockApi == null || mockApi.requests.isEmpty) return null;
    return mockApi.requests.last.headers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LSA Profile Verification'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_mockApi != null) ...[
              DemoScenarioSelector(selected: _demoCase, onSelected: _onSelectDemoCase),
              const SizedBox(height: 16),
            ],
            BlocBuilder<VerificationBloc, VerificationState>(
              builder: (context, state) {
                final isSubmitting = state is VerificationSubmitting;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    VerificationFormView(
                      fullNameController: _fullName,
                      lsaIdController: _lsaId,
                      emailController: _email,
                      gradeController: _grade,
                      predecessorController: _predecessor,
                      onPrimaryChanged: _onPrimaryChanged,
                      onSubmit: _onSubmit,
                      isSubmitting: isSubmitting,
                    ),
                    const SizedBox(height: 12),
                    ValueListenableBuilder<int>(
                      valueListenable: _frictionCount,
                      builder: (context, count, _) => FrictionIndicator(
                        eventCount: count,
                        lastEvent: _frictionLog.lastEvent,
                      ),
                    ),
                    const SizedBox(height: 16),
                    VerificationStatusView(
                      state: state,
                      quarantineLog: widget.quarantineLog,
                      lastRequestHeaders: _lastRequestHeaders,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}