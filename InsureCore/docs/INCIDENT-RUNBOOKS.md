# Incident simulation runbooks

Use only synthetic local data. Record request ID, affected record ID, timestamps, root cause, fix, regression test and prevention.

## 1. Duplicate settlement attempt
1. Approve a synthetic claim and call settlement twice with the same `Idempotency-Key`.
2. Repeat with a different key. The unique `settlements.claim_id` and claim row lock must prevent a second settlement.
3. Inspect `settlements`, `claims` and `audit_events`.
4. Regression: verify second request returns the existing settlement and no second payment reference is created.

## 2. Incorrect premium
1. Call `POST /api/v1/quotes` and compare against `POST /engine/premium`.
2. Expected formula for v1: coverage × annual rate × months / 12, rounded to cents.
3. Inspect product rate and quote `rule_version`.
4. Fix both implementations/config, increment rule version, add boundary/rounding tests and require dual review for rating changes.

## 3. Missing evidence
1. Register synthetic evidence metadata using `POST /claims/{id}/evidence`.
2. Inspect evidence row and claim detail response.
3. A missing file must not be represented as successfully uploaded: current adapter explicitly reports metadata-only sandbox storage.
4. Production remediation: object-store upload completion callback, checksum, malware scan and retention audit.

## 4. Unauthorized document access
1. Sign in as a different policyholder and request another user's claim detail.
2. Expected response is 404 (avoid confirming another user's record exists).
3. Check evidence is only returned after claim ownership/staff authorization.
4. Add a regression API test for cross-tenant denial; production must use private object storage and expiring signed URLs.

## 5. Failed claim workflow
1. Try approving a claim while it is `SUBMITTED`, or settling a `REJECTED` claim.
2. Expected response is a safe 409 business-rule error; state remains unchanged.
3. Inspect audit trail and database state.
4. Correct transition only through permitted review flow; add regression test.

## Recovery guidance
Do not manually edit settlement or audit rows. Use a reviewed, auditable repair migration/administrative command with two-person approval. Preserve logs and take a database snapshot before recovery.
