# LSA Profile Verification Screen

Flutter/Dart implementation of the **LSA Profile Verification Screen** per the
**Hiring-Project Form — Digivir Flutter Mobile App Developer** brief.

The platform ("Haotoet") pairs parents with **Learning Support Assistants (LSAs)**
for children with learning difficulties. This project simulates the core profile
screen that securely handles user input and API interaction under a strict
**stateless paradigm**, **modular "Byt" code boundaries**, and **fail-closed
data gates**.

---

## How to run

```bash
flutter pub get
flutter run                # pick a device (Windows / Chrome / Android / iOS)
```

Tests:

```bash
flutter test               # unit + widget tests (incl. the 3 demo scenarios)
flutter analyze            # static analysis — 0 issues
```

---

## Architecture

### Folder structure (Byt boundaries)

```
lib/
  main.dart                                  # composition root (manual DI)
  core/byt/                                  # atomic, reusable, stateless Byt widgets
    byt_label / byt_text_field / byt_button
    byt_banner / byt_chip / byt_card
  features/profile_verification/
    presentation/
      verification_page.dart                 # slim shell: owns controllers + friction tracker
      widgets/                               # stateless views composed from Byt atoms
    application/
      verification_bloc.dart                 # ONE state-management approach: Bloc
    domain/
      models/                                # payload, compliance, result, request
      services/                              # guard / validator / processor / generators / quarantine
      friction/                              # tracker, log, event (pure Dart)
    data/
      lsa_api_client.dart                    # adapter boundary (interface)
      mock_lsa_api_client.dart               # deterministic offline adapter (demo/tests)
      http_lsa_api_client.dart               # real HTTP adapter (httpbin echo)
  shared/theme/app_theme.dart                # calm, minimal Material 3 theme
```

### State management

Single approach: **Bloc** (`flutter_bloc`). The UI is stateless — widgets render
whatever state the bloc emits (`BlocBuilder`). The bloc is the orchestrator only:
all heavy logic lives in **pure Dart services** that are unit-tested without
Flutter, so the "stateless paradigm / avoid volatile memory" requirement is
enforced where it counts (widgets + services), while the fail-closed pipeline is
an explicit state machine:

```
Idle → Submitting → Success
                  → Rejected            (field validation)
                  → MissingLineage      (predecessor_id missing)
                  → Quarantined         (fail-closed compliance gate)
```

### Data flow

```
Stateless Byt UI
   │  Submit
   ▼
VerificationBloc.on<VerificationSubmitted>
   ├─ trace_id = UUID v4  (generated up-front so even quarantines are traceable)
   ├─ payload_validator   → Rejected            ── STOP
   ├─ predecessor_guard   → MissingLineage      ── STOP (API NOT called)
   ├─ logic_hash = SHA-256 (see below)
   ├─ lsa_api_client.submit( payload, headers:{trace_id, logic_hash, adapter, content-type} )
   ├─ response == null            → quarantine   ── STOP
   ├─ response.compliance invalid → quarantine   ── STOP
   └─ Success  (data released to processing)
```

Invalid data **never** reaches the API; any null/invalid compliance result
**immediately quarantines the data and halts execution** (fail-closed), which is
recorded in `QuarantineLog` and shown in the UI.

---

## Adapter metadata headers

Every outbound request carries two mandatory adapter headers.

### trace_id

```dart
final traceId = generateUuid();   // UUID v4 (package:uuid)
```
Sent as the request header `trace_id: <UUID>`.

### logic_hash

SHA-256 hex string, sent as the `logic_hash` header.

**Documented hashing contract** (the brief does not specify the input, so this
implementation defines one):

```
input        = canonicalJson(payload) + '|' + predecessorId + '|' + schemaVersion
schemaVersion = 'schema:v1'
logic_hash   = sha256Hex(utf8(input))
```

- `canonicalJson` = the payload serialized with **recursively sorted keys**, so
  the hash is independent of JSON key ordering.
- The hash is content-bound to the exact payload **and** the lineage id, making
  it tamper-evident in transit.

---

## Lineage check (predecessor_id)

Before any request:

```dart
if (predecessorId == null || predecessorId.trim().isEmpty) {
  // reject → VerificationMissingLineage → no API call
  return;
}
```

This is the data-lineage gate that prevents orphaned data. When it fails, the
API is **never invoked** (verified in tests via `submitCount == 0`).

---

## Fail-closed security

`ComplianceProcessor` is the gate. Any of these halts the pipeline and writes a
quarantine record (trace_id + reason + timestamp + payload):

- compliance response is `null`
- compliance response is invalid / denied
- HTTP transport error or non-200 → adapter returns `null`

The quarantine is visible in-app ("Quarantine log") and asserted in the test
suite.

---

## UI friction tracking

`FrictionTracker` (pure Dart, injectable clock, `package:clock`) attaches a
listener/timer to the **primary input** (`full name`):

```
User types            → start 5s timer
User types again (<5s) → reset timer
No interaction (>5s)   → FrictionEvent created (field, stall duration, timestamp)
```

Events are appended to `FrictionLog` and surfaced as a subtle "Friction events:
N" chip under the form. Timer behaviour is unit-tested with `fake_async`.

---

## Mock API

The brief provides no endpoint/schema, so a clean mock approach is used.

**Default (offline, deterministic):** `MockLsaApiClient` returns scripted
responses so the three required demo cases are 100% reproducible. The in-app
**Demo scenario** chips drive it:

| Chip            | Mock scenario   | Result                                        |
|-----------------|-----------------|-----------------------------------------------|
| A · Valid       | `valid`         | `verified: true`, compliance approved → Success |
| B · Missing lineage | —           | predecessor_id empty → MissingLineage (API not called) |
| C · Fail-closed | `complianceNull`| `compliance: null` → quarantine, execution stops |

Contract (documented):

```
POST /v1/lsa/profiles/verify
Headers:  content-type: application/json
          trace_id:     <uuid v4>
          logic_hash:   <sha256 hex>
          adapter:      byt/lsa@1
Body:     { full_name, lsa_id, email, grade_level, predecessor_id }

Response: { verified: bool, compliance: { valid: bool, reason?: string } | null }
```

**Live echo toggle:** swap `MockLsaApiClient` for `HttpLsaApiClient` in
`main.dart` to POST the same payload + headers to `https://httpbin.org/post` so
the headers are visible on the wire (useful for the demo video).

---

## Test suite

`test/features/profile_verification/`:

| Area                 | Covers                                                       |
|----------------------|--------------------------------------------------------------|
| `verification_bloc_test` | the 3 scenarios + invalid fields + null API response (fail-closed) |
| `predecessor_guard_test` | null / empty / whitespace / valid lineage                     |
| `compliance_processor_test` | null → quarantine, invalid → quarantine, valid → approved  |
| `logic_hash_generator_test` | 64-char hex, deterministic across key order, changes on data |
| `trace_id_generator_test`  | valid UUID v4, uniqueness                                   |
| `friction_tracker_test`    | 5s stall fires, <5s resets, field scoping (fake_async)      |
| `mock_lsa_api_client_test` | all mock scenarios + header capture                         |
| `widget_test`          | end-to-end A / B / C through the real UI                      |

Run: `flutter test` (35 tests, all pass).

---

## Packages

| Package         | Why                                                          |
|-----------------|--------------------------------------------------------------|
| `flutter_bloc`  | One state-management approach; stateless UI, explicit pipeline states |
| `http`          | Outbound API adapter                                         |
| `uuid`          | `trace_id` (UUID v4)                                         |
| `crypto`        | SHA-256 for `logic_hash`                                     |
| `clock`         | Injectable/faked time for the friction tracker               |
| `bloc_test` / `fake_async` | Test-only: bloc scenarios + timer simulation        |

---

## Tradeoffs / what I'd improve with two more days

- **Real endpoint contract:** the mock adapter is scripted; with a real API I'd
  add retry/backoff, token auth, and schema validation via `fromJson` checks.
- **Quarantine persistence:** the log is in-memory; wire it to Hive/SQLite so
  quarantined data survives restarts (this is the natural next step toward
  production "data quarantine" semantics).
- **Per-field validation UX:** errors are currently summarized; a live
  field-level validator keyed off `FieldChanged` events would feel tighter.
- **Pagination/telemetry endpoint** for the friction events instead of an
  in-memory log.
