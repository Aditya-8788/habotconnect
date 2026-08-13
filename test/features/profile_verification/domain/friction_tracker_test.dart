import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lsa/features/profile_verification/domain/friction/friction_event.dart';
import 'package:lsa/features/profile_verification/domain/friction/friction_tracker.dart';

void main() {
  const threshold = Duration(seconds: 5);

  group('FrictionTracker — >5s stall detection', () {
    test('emits a friction event when no interaction occurs for >5s', () {
      fakeAsync((async) {
        FrictionEvent? emitted;
        final tracker = FrictionTracker(
          threshold: threshold,
          listener: (event) => emitted = event,
        );

        tracker.markInteraction(fieldId: 'full_name');
        async.elapse(const Duration(seconds: 5));

        expect(emitted, isNotNull);
        expect(emitted!.fieldId, 'full_name');
        expect(emitted!.stallDuration, const Duration(seconds: 5));
        tracker.dispose();
      });
    });

    test('interaction before 5s resets the timer', () {
      fakeAsync((async) {
        FrictionEvent? emitted;
        final tracker = FrictionTracker(
          threshold: threshold,
          listener: (event) => emitted = event,
        );

        tracker.markInteraction(fieldId: 'full_name');
        async.elapse(const Duration(seconds: 3));
        tracker.markInteraction(fieldId: 'full_name');
        async.elapse(const Duration(seconds: 3));

        expect(emitted, isNull);

        async.elapse(const Duration(seconds: 3));
        expect(emitted, isNotNull);
        expect(emitted!.stallDuration, const Duration(seconds: 5));
        tracker.dispose();
      });
    });

    test('interaction in another field does not emit for the previous field', () {
      fakeAsync((async) {
        FrictionEvent? emitted;
        final tracker = FrictionTracker(
          threshold: threshold,
          listener: (event) => emitted = event,
        );

        tracker.markInteraction(fieldId: 'full_name');
        tracker.markInteraction(fieldId: 'email');
        async.elapse(const Duration(seconds: 5));

        expect(emitted, isNotNull);
        expect(emitted!.fieldId, 'email');
        tracker.dispose();
      });
    });
  });
}