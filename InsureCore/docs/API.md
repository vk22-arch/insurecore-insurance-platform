# REST API quick reference

Base URL: `http://localhost:4000/api/v1`. JSON errors use `{error:{code,message,details?}}`. Authenticated routes require `Authorization: Bearer <accessToken>`.

| Method | Path | Role / purpose |
|---|---|---|
| POST | `/auth/login` | Public; issue JWT |
| GET | `/me` | Authenticated profile |
| GET | `/products` | Public product catalogue |
| POST/GET | `/quotes` | Create/list quotes |
| POST | `/policies/issue` | Agent, underwriter, admin; issue once per quote |
| GET | `/policies` | List policies; policyholder sees own |
| POST | `/policies/:id/endorsements` | Request endorsement |
| POST | `/policies/:id/renewals` | Request renewal |
| POST/GET | `/claims` | Submit/list claims |
| GET | `/claims/:id` | Claim detail and authorized evidence metadata |
| POST | `/claims/:id/assign` | Claims officer/admin |
| POST | `/claims/:id/assess` | Claims officer/underwriter/admin |
| POST | `/claims/:id/decision` | Claims officer/underwriter/admin |
| POST | `/claims/:id/appeals` | Claim owner; rejected claim |
| POST | `/claims/:id/settle` | Finance/admin; requires `Idempotency-Key` |
| POST | `/claims/:id/evidence` | Register evidence metadata; not a binary upload |
| GET | `/audit` | Admin, underwriter, claims officer |
| POST | `/webhooks/:provider` | Sandbox HMAC signed event; unique provider/event id |

## Quote request
```json
{"productCode":"AUTO_BASIC","coverageAmount":"100000","termMonths":12}
```
## Claim request
```json
{"policyId":"<policy-uuid>","incidentDate":"2026-12-01","description":"Synthetic incident details","claimedAmount":"5000"}
```
## Decision request
```json
{"decision":"APPROVED","reason":"Evidence reviewed and covered","approvedAmount":"4500"}
```
## Settlement
Set header `Idempotency-Key: claim-<unique-operation-id>` and POST `{}` to `/claims/:id/settle`.

Full machine-readable OpenAPI is served at `/openapi.yaml` and Swagger UI at `/docs`.
