# InsureCore
Digital Insurance Policy, Underwriting & Claims Management Platform

A runnable learning/reference implementation aligned to the supplied InsureCore assessment handbook. It includes a Next.js portal, Express REST API, PostgreSQL schema, FastAPI analytics service, Redis, Docker Compose, tests, OpenAPI docs, CI workflow, incident runbooks and synthetic seed data.

> **Scope / honest limitations:** this is a complete local demonstration baseline, not a licensed insurance product or production deployment. Payment, identity verification, email/SMS and object storage are sandbox adapters/stubs; no real payment or identity provider is contacted. Production hosting, DNS, TLS certificates, cloud backups and live monitoring require environment-specific infrastructure and credentials. See `docs/ASSESSMENT-MATRIX.md`.

## Architecture
- `apps/web`: Next.js App Router + TypeScript + Tailwind UI.
- `services/api`: Node.js + Express + TypeScript; JWT auth, RBAC, policy/quote/claim workflow, evidence metadata, appeals, settlement, audit, webhook idempotency.
- `services/analytics`: Python + FastAPI + Pydantic; read-only synthetic claims analytics.
- `database`: PostgreSQL migrations and deterministic demo seed.
- Redis: available for future job/cache integration; the API exposes retry-safe integration boundaries and a Redis health check.
- PostgreSQL owns all authoritative business records. Analytics reads the same database and does not make underwriting decisions.

## Prerequisites
Docker Desktop (or Docker Engine) with Compose v2. For development outside Docker: Node.js 20+, npm 10+, Python 3.11+, PostgreSQL 16+, Redis 7+.

## Run with Docker (recommended)
1. Copy `.env.example` to `.env` and change secrets for any non-local use.
2. From this directory run:
   ```bash
   docker compose up --build
   ```
3. Open:
   - Web portal: http://localhost:3000
   - API: http://localhost:4000/api/v1
   - Swagger UI: http://localhost:4000/docs
   - Analytics: http://localhost:8000/docs
   - API health: http://localhost:4000/health
4. Sign in using one of the synthetic accounts below. Password for all demo accounts: `InsureCore@123`
   - `admin@insurecore.local` (ADMIN)
   - `agent@insurecore.local` (AGENT)
   - `underwriter@insurecore.local` (UNDERWRITER)
   - `claims@insurecore.local` (CLAIMS_OFFICER)
   - `finance@insurecore.local` (FINANCE_OFFICER)
   - `customer@insurecore.local` (POLICYHOLDER)

Database migrations and seed data run automatically on first startup.

## Run services locally
Start PostgreSQL and Redis, then:
```bash
cp .env.example .env
cd services/api && npm install && npm run dev
# another terminal
cd services/analytics && python -m venv .venv
# Windows: .venv\Scripts\activate ; macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt && uvicorn app.main:app --reload --port 8000
# another terminal
cd apps/web && npm install && npm run dev
```
For host-run development, change the API and analytics `DATABASE_URL` host from `postgres` to `localhost` (and ensure the DB port is exposed); set `REDIS_URL=redis://localhost:6379`. Set `NEXT_PUBLIC_API_URL=http://localhost:4000/api/v1` for the browser.

## Tests
```bash
cd services/api && npm install && npm test
cd services/analytics && pip install -r requirements.txt && pytest
```
The API tests cover rating arithmetic, state transitions and duplicate settlement protection. Analytics tests cover safe aggregation. For a full browser E2E suite, install Playwright in a CI/deployment environment and add environment-specific browser setup; this starter does not claim an E2E run.

## Example API flow
1. `POST /api/v1/auth/login` with email/password; copy `accessToken`.
2. Send `Authorization: Bearer <token>`.
3. `POST /api/v1/quotes` with `{ "productCode":"AUTO_BASIC", "coverageAmount":"100000", "termMonths":12 }`.
4. `POST /api/v1/policies/issue` with `{ "quoteId": "<id>" }` (agent/admin).
5. `POST /api/v1/claims` with `{ "policyId":"<id>", "incidentDate":"2026-12-01", "description":"Synthetic accident" }`.
6. Claims officer uses `POST /api/v1/claims/:id/assess`, then `POST /api/v1/claims/:id/decision`.
7. Finance officer uses `POST /api/v1/claims/:id/settle` with an `Idempotency-Key` header.

## Security and production checklist
- Replace demo JWT secret and demo passwords; use a managed secret store.
- Configure HTTPS/reverse proxy, CORS allowlist, rate limiting, MFA/SSO, token rotation/revocation and account lockout.
- Replace local evidence metadata storage with private object storage and short-lived signed URLs; malware scan uploads.
- Integrate verified provider webhooks and real transactional outbox/worker; sandbox adapters are intentionally non-live.
- Apply least-privilege DB roles, encrypted backups, restore drills, retention policies, metrics/alerts and vulnerability scanning.
- Review jurisdiction-specific insurance, privacy, consumer protection and financial regulations before real use.

## Documentation
- `docs/ASSESSMENT-MATRIX.md`: maps the 15 required assessments and evidence/limitations.
- `docs/ARCHITECTURE.md`: service boundaries and decisions.
- `docs/INCIDENT-RUNBOOKS.md`: controlled incident simulations.
- `docs/API.md`: endpoints and examples.
- `postman/InsureCore.postman_collection.json`: starter collection.
