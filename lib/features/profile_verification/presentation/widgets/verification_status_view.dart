import 'package:flutter/material.dart';

import '../../../../core/byt/byt_banner.dart';
import '../../../../core/byt/byt_card.dart';
import '../../../../core/byt/byt_label.dart';
import '../../application/verification_bloc.dart';
import '../../domain/services/quarantine_log.dart';

class VerificationStatusView extends StatelessWidget {
  const VerificationStatusView({
    super.key,
    required this.state,
    required this.quarantineLog,
    this.lastRequestHeaders,
  });

  final VerificationState state;
  final QuarantineLog quarantineLog;
  final Map<String, String>? lastRequestHeaders;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      VerificationIdle() => const _IdleHint(),
      VerificationSubmitting() => const _SubmittingHint(),
      VerificationSuccess success =>
        _SuccessView(state: success, lastRequestHeaders: lastRequestHeaders),
      VerificationRejected rejected => _RejectedView(state: rejected),
      VerificationMissingLineage missingLineage => _MissingLineageView(state: missingLineage),
      VerificationQuarantined quarantined =>
        _QuarantinedView(state: quarantined, quarantineLog: quarantineLog),
    };  }
}

class _IdleHint extends StatelessWidget {
  const _IdleHint();

  @override
  Widget build(BuildContext context) {
    return const BytBanner(
      kind: BytBannerKind.info,
      title: 'Ready to verify',
      message: 'Fill the profile form and submit. The lineage check (predecessor_id) must pass before any request reaches the API.',
    );
  }
}

class _SubmittingHint extends StatelessWidget {
  const _SubmittingHint();

  @override
  Widget build(BuildContext context) {
    return const BytBanner(
      kind: BytBannerKind.info,
      title: 'Submitting…',
      message: 'Validating payload, running the fail-closed compliance gate and posting with trace_id / logic_hash headers.',
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.state, this.lastRequestHeaders});

  final VerificationSuccess state;
  final Map<String, String>? lastRequestHeaders;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BytBanner(
          kind: BytBannerKind.success,
          title: 'Profile verified',
          message: 'Submission accepted. Compliance approved, data released to processing.',
        ),
        const SizedBox(height: 12),
        BytCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BytLabel('trace_id', style: Theme.of(context).textTheme.labelMedium),
              BytLabel(state.traceId, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 10),
              BytLabel('logic_hash', style: Theme.of(context).textTheme.labelMedium),
              BytLabel(state.logicHash, style: Theme.of(context).textTheme.bodySmall),
              if (lastRequestHeaders != null) ...[
                const SizedBox(height: 10),
                BytLabel('Request headers', style: Theme.of(context).textTheme.labelMedium),
                for (final entry in lastRequestHeaders!.entries)
                  BytLabel(
                    '${entry.key}: ${entry.value}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RejectedView extends StatelessWidget {
  const _RejectedView({required this.state});

  final VerificationRejected state;

  @override
  Widget build(BuildContext context) {
    return BytBanner(
      kind: BytBannerKind.error,
      title: 'Request rejected',
      message: 'Execution stopped before the API call.\n${state.reasons.join('\n')}',
    );
  }
}

class _MissingLineageView extends StatelessWidget {
  const _MissingLineageView({required this.state});

  final VerificationMissingLineage state;

  @override
  Widget build(BuildContext context) {
    final raw = state.predecessorId;
    final shown = raw == null || raw.trim().isEmpty ? 'null/empty' : '"$raw"';
    return BytBanner(
      kind: BytBannerKind.warning,
      title: 'Missing lineage — API NOT called',
      message: 'predecessor_id is invalid ($shown). Data would be orphaned. trace_id: ${state.traceId}',
    );
  }
}

class _QuarantinedView extends StatelessWidget {
  const _QuarantinedView({required this.state, required this.quarantineLog});

  final VerificationQuarantined state;
  final QuarantineLog quarantineLog;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BytBanner(
          kind: BytBannerKind.error,
          title: 'Fail-closed: data quarantined',
          message: '${state.reason} Execution halted. trace_id: ${state.traceId}',
        ),
        if (quarantineLog.records.isNotEmpty) ...[
          const SizedBox(height: 12),
          BytCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BytLabel('Quarantine log (${quarantineLog.records.length})', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                for (final record in quarantineLog.records)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: BytLabel(
                      '[${record.at.toLocal()}] ${record.traceId} — ${record.reason}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}