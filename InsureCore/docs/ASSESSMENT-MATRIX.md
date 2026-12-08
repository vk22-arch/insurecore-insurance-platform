# Mandatory assessment coverage (01–15)

| # | Assessment | Included implementation / evidence | Status and honest boundary |
|---|---|---|---|
| 01 | Insurance frontend | Next.js responsive sign-in, role-aware navigation, quick quote, product/quote/policy/claim/audit tables | Core portal; dedicated specialist dashboards and binary upload UI are limited |
| 02 | Insurance backend APIs | Versioned Express routes for quotes, issue, renewals, endorsements, claims, evidence metadata, assessment, appeal, settlement | Implemented local workflows |
| 03 | Insurance database | PostgreSQL schema, FKs, checks, unique constraints, indexes, transactions | Implemented |
| 04 | Access security | JWT auth, RBAC, policy/claim ownership checks, evidence metadata access, audit | Implemented baseline; production refresh/revocation/MFA/DB least-privilege still required |
| 05 | Python premium engine | FastAPI Decimal premium endpoint, Pydantic validation, version label | Implemented |
| 06 | Claims analytics | Read-only totals, monthly volumes, processing-time aggregate, high-value review indicators | Implemented; indicators never make decisions |
| 07 | Claims workflow | Submit, assign, assess, decide, appeal, settle; row locks and uniqueness for idempotency | Implemented |
| 08 | Integrations | Signed/idempotent webhook receiver and sandbox settlement/evidence metadata | Sandbox boundaries; real providers and email/SMS/object storage are not connected |
| 09 | Docker stack | Compose services: web, API, analytics, PostgreSQL, Redis; DB health checks | Implemented |
| 10 | Git governance | `.github/CODEOWNERS`, PR template, branch/release guidance | Repository settings and protected branch rules must be enabled by repo owner |
| 11 | CI/CD | GitHub Actions runs API tests/build and Python tests | CI included; cloud release stages require secrets/runner and approval configuration |
| 12 | Claims/policy testing | Unit tests for rating and transition graph; Python validation tests | Included unit tests; concurrency and full DB integration tests should be added before production |
| 13 | API documentation | Swagger UI via Express OpenAPI YAML and FastAPI auto docs; Postman collection | Included |
| 14 | Deployment | Docker-ready services, env template, operational hardening checklist | Local container deployment; cloud HTTPS/backups/restore drills not executed |
| 15 | Incident simulation | Runbooks for duplicate settlement, rating mismatch, missing evidence, unauthorized access, failed workflow | Reproducible exercises documented; no claim of production incident execution |

## Verification commands
- API: `cd services/api && npm install && npm test && npm run build`
- Analytics: `cd services/analytics && pip install -r requirements.txt && pytest`
- Full stack: `docker compose up --build`
- API docs: `http://localhost:4000/docs`; analytics docs: `http://localhost:8000/docs`

Attach actual screenshots, logs and CI run links after executing in your own environment. This repository does not fabricate screenshots or cloud deployment evidence.
