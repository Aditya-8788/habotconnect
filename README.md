# LSA Profile Verification Screen

Flutter/Dart implementation of the **LSA Profile Verification Screen** for the
**Hiring-Project Form — Digivir Flutter Mobile App Developer** assignment.

The project simulates a core mobile screen for **HabotConnect**, a platform
connecting parents with Learning Support Assistants (LSAs) for children with
learning difficulties.

The implementation focuses on the architectural and technical requirements
specified in the assignment:

- Stateless Flutter/Dart UI
- Google Material Design principles
- Modular and atomic "Byt" code boundaries
- API submission logic
- API endpoint-to-field mapping
- `trace_id` UUID metadata
- `logic_hash` SHA-256 metadata
- `predecessor_id` data-lineage validation
- Fail-closed security handling
- Data quarantine
- UI friction tracking for stalls greater than 5 seconds
- Three required demonstration scenarios
- Automated testing
- Clear architectural separation

---

# Project Objective

The purpose of this project is to demonstrate the implementation of a secure,
stateless Flutter component capable of handling user input and API interaction
under strict architectural constraints.

The core processing flow is:

```text
User Input
    ↓
Stateless Flutter UI
    ↓
Input Validation
    ↓
predecessor_id Validation
    ↓
trace_id Generation
    ↓
logic_hash Generation
    ↓
API Submission
    ↓
Compliance Validation
    ↓
 ┌───────────────┐
 │               │
 ▼               ▼
Valid          Invalid
 │               │
 ▼               ▼
Success       Quarantine
                 ↓
                STOP