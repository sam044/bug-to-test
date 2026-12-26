# Bug to Test

Turns a reported bug into a failing test that describes it, before anyone writes a fix.

## Language

**Trigger**:
The concrete input or action that makes the bug appear.
_Avoid_: Repro steps, payload

**Symptom**:
The observable wrong behavior the issue reports, as opposed to its cause.
_Avoid_: Error, failure

**Missing detail**:
A fact needed to reproduce the bug that neither the issue nor the target repo states.
_Avoid_: Assumption, unknown

**Reproduced**:
The **Trigger** has produced the **Symptom** on unfixed code.
_Avoid_: Confirmed, verified

**Not reproduced**:
The outcome where the **Trigger** is complete but the **Symptom** does not appear on unfixed code.
_Avoid_: Cannot reproduce, invalid, works for me

**Pin**:
A test case that fails on unfixed code because of the **Symptom**, and will pass once the behavior is correct.
_Avoid_: Regression test, repro test

**Guard**:
A test case that already passes on unfixed code and marks nearby behavior a fix must not break. It is never evidence that the bug exists.
_Avoid_: Extra case, sanity check
