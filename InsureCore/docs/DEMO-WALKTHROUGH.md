# Five-minute evaluator walkthrough

1. Start the stack and open the web portal.
2. Sign in as `customer@insurecore.local`; create an AUTO_BASIC quote from Overview.
3. Sign out and sign in as `agent@insurecore.local`; open Quotes and copy the quote UUID. Issue it with the API (`POST /policies/issue`).
4. Sign in as customer; open Policies and submit a claim through the API using the issued policy UUID.
5. Sign in as `claims@insurecore.local`; assign/assess/decide the claim. Example assessment: `{"notes":"Synthetic evidence reviewed","recommendation":"APPROVE"}`. Example decision: `{"decision":"APPROVED","reason":"Covered event confirmed","approvedAmount":1000}`.
6. Sign in as `finance@insurecore.local`; settle with `Idempotency-Key: demo-claim-settlement-001`.
7. Repeat settlement with the same key and verify the same settlement is returned. Try a second key and verify no second settlement is created.
8. Open `/docs` and `/analytics` docs. Review `/api/v1/audit` as admin/claims officer.
