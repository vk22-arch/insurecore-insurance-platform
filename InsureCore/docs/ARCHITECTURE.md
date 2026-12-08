# Architecture and design decisions

## Service ownership
| Capability | Owner | Storage |
|---|---|---|
| Users, roles, products, quotes, policies, endorsements, renewals | Express API | PostgreSQL |
| Claims, assessments, evidence metadata, appeals, settlements, audit | Express API | PostgreSQL |
| Claim aggregates and premium calculation endpoint | FastAPI | Read-only PostgreSQL queries / stateless Decimal calculation |
| User experience | Next.js | API only; no authoritative business state |
| Cache/job infrastructure | Redis | Available for cache/queue integration; PostgreSQL remains source of truth |

## Trust boundaries
The browser is untrusted. Express validates request bodies with Zod and enforces role/resource checks. JWTs are short-lived access tokens; refresh/revocation and MFA are production hardening tasks. Evidence currently records metadata and a sandbox storage key only. No binary file is stored.

## Integrity
Policy issuance locks the quote row and relies on a unique quote_id. Claim decisions lock the claim row and enforce an explicit transition graph. Settlements use a unique claim_id and idempotency key, within one database transaction, preventing double payout in concurrent requests. Audit events are append-only by application convention; production should additionally revoke UPDATE/DELETE from application DB role and export events to tamper-resistant storage.

## Rating
`premium-v1`: coverage × annual product rate × term months / 12, rounded to cents. The same rule is implemented in Node and Python; Decimal is used by Python. Node calculation uses numeric inputs and cent rounding; production financial rating should use a decimal arithmetic library end-to-end and versioned configuration with dual approval.

## Reliability
Health/readiness endpoints, request IDs, structured startup/error logs, rate limiting, graceful shutdown, database connection timeout and webhook signature/idempotency checks are included. Redis is optional for current synchronous workflows. A transactional outbox, persistent job worker and dead-letter recovery UI are deployment extensions.

## Deliberate trade-offs
This is a teaching baseline with synthetic accounts, sandbox settlement, no live external identity/payment/email provider, and no cloud deployment credentials. Never use for real insurance underwriting, claims or money movement without a formal security, actuarial, legal and operational review.
