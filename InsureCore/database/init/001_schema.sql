CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TABLE IF NOT EXISTS users (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), email TEXT NOT NULL UNIQUE,
 password_hash TEXT NOT NULL, full_name TEXT NOT NULL,
 role TEXT NOT NULL CHECK (role IN ('POLICYHOLDER','AGENT','UNDERWRITER','CLAIMS_OFFICER','FINANCE_OFFICER','ADMIN')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), is_active BOOLEAN NOT NULL DEFAULT true
);
CREATE TABLE IF NOT EXISTS products (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), code TEXT NOT NULL UNIQUE, name TEXT NOT NULL,
 description TEXT NOT NULL, base_rate NUMERIC(8,5) NOT NULL CHECK(base_rate > 0),
 deductible NUMERIC(12,2) NOT NULL DEFAULT 500, max_coverage NUMERIC(14,2) NOT NULL,
 active BOOLEAN NOT NULL DEFAULT true
);
CREATE TABLE IF NOT EXISTS quotes (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), customer_id UUID NOT NULL REFERENCES users(id),
 product_id UUID NOT NULL REFERENCES products(id), coverage_amount NUMERIC(14,2) NOT NULL CHECK(coverage_amount > 0),
 term_months INT NOT NULL CHECK(term_months BETWEEN 1 AND 60), premium NUMERIC(14,2) NOT NULL,
 rule_version TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'PENDING' CHECK(status IN ('PENDING','ACCEPTED','DECLINED','EXPIRED')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS policies (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), policy_number TEXT NOT NULL UNIQUE,
 customer_id UUID NOT NULL REFERENCES users(id), product_id UUID NOT NULL REFERENCES products(id),
 quote_id UUID NOT NULL UNIQUE REFERENCES quotes(id), coverage_amount NUMERIC(14,2) NOT NULL,
 premium NUMERIC(14,2) NOT NULL, deductible NUMERIC(12,2) NOT NULL,
 start_date DATE NOT NULL, end_date DATE NOT NULL, status TEXT NOT NULL DEFAULT 'ACTIVE'
 CHECK(status IN ('ACTIVE','EXPIRED','CANCELLED','LAPSED')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS endorsements (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), policy_id UUID NOT NULL REFERENCES policies(id),
 requested_by UUID NOT NULL REFERENCES users(id), change_json JSONB NOT NULL,
 status TEXT NOT NULL DEFAULT 'PENDING' CHECK(status IN ('PENDING','APPROVED','REJECTED')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS renewals (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), policy_id UUID NOT NULL REFERENCES policies(id),
 requested_by UUID NOT NULL REFERENCES users(id), new_end_date DATE NOT NULL,
 status TEXT NOT NULL DEFAULT 'PENDING', created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS claims (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), claim_number TEXT NOT NULL UNIQUE,
 policy_id UUID NOT NULL REFERENCES policies(id), claimant_id UUID NOT NULL REFERENCES users(id),
 incident_date DATE NOT NULL, description TEXT NOT NULL, claimed_amount NUMERIC(14,2) NOT NULL DEFAULT 0,
 status TEXT NOT NULL DEFAULT 'SUBMITTED' CHECK(status IN ('SUBMITTED','ASSESSING','APPROVED','REJECTED','APPEALED','SETTLED')),
 assigned_to UUID REFERENCES users(id), decision_reason TEXT, approved_amount NUMERIC(14,2),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS evidence (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), claim_id UUID NOT NULL REFERENCES claims(id),
 uploaded_by UUID NOT NULL REFERENCES users(id), file_name TEXT NOT NULL, storage_key TEXT NOT NULL,
 content_type TEXT NOT NULL, size_bytes BIGINT NOT NULL CHECK(size_bytes > 0),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS assessments (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), claim_id UUID NOT NULL REFERENCES claims(id),
 assessor_id UUID NOT NULL REFERENCES users(id), notes TEXT NOT NULL, recommendation TEXT NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS appeals (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), claim_id UUID NOT NULL REFERENCES claims(id),
 requested_by UUID NOT NULL REFERENCES users(id), reason TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'PENDING', resolution TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS settlements (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), claim_id UUID NOT NULL UNIQUE REFERENCES claims(id),
 amount NUMERIC(14,2) NOT NULL CHECK(amount >= 0), payment_reference TEXT NOT NULL UNIQUE,
 status TEXT NOT NULL DEFAULT 'SANDBOX_PENDING', idempotency_key TEXT NOT NULL UNIQUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS audit_events (
 id BIGSERIAL PRIMARY KEY, actor_id UUID REFERENCES users(id), action TEXT NOT NULL,
 entity_type TEXT NOT NULL, entity_id TEXT NOT NULL, metadata JSONB NOT NULL DEFAULT '{}',
 request_id TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS webhook_events (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), provider TEXT NOT NULL, event_id TEXT NOT NULL,
 received_at TIMESTAMPTZ NOT NULL DEFAULT now(), UNIQUE(provider,event_id)
);
CREATE INDEX IF NOT EXISTS idx_policies_customer ON policies(customer_id);
CREATE INDEX IF NOT EXISTS idx_claims_policy_status ON claims(policy_id,status);
CREATE INDEX IF NOT EXISTS idx_claims_created ON claims(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_entity ON audit_events(entity_type,entity_id,created_at DESC);
