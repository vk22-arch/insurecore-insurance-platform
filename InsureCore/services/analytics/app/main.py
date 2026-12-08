import os
from decimal import Decimal
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
import psycopg
from psycopg.rows import dict_row
app=FastAPI(title="InsureCore Claims Analytics",version="1.0.0",description="Read-only analytics over synthetic claims. Not an underwriting decision engine.")
def connect():
    return psycopg.connect(os.getenv("DATABASE_URL","postgresql://insurecore:local_dev_password_change_me@localhost:5432/insurecore"),row_factory=dict_row,connect_timeout=4)
@app.get("/health")
def health():
    try:
        with connect() as c: c.execute("SELECT 1")
        return {"status":"ok","database":"ok"}
    except Exception: raise HTTPException(503,"Analytics database unavailable")
@app.get("/analytics/claims")
def claims_analytics():
    try:
        with connect() as c:
            totals=c.execute("""SELECT count(*) total,count(*) FILTER(WHERE status='SUBMITTED') submitted,
            count(*) FILTER(WHERE status='ASSESSING') assessing,count(*) FILTER(WHERE status='APPROVED') approved,
            count(*) FILTER(WHERE status='REJECTED') rejected,count(*) FILTER(WHERE status='SETTLED') settled,
            coalesce(avg(extract(epoch from (updated_at-created_at))/3600),0) avg_processing_hours FROM claims""").fetchone()
            monthly=c.execute("""SELECT to_char(date_trunc('month',created_at),'YYYY-MM') month,count(*) count FROM claims GROUP BY 1 ORDER BY 1""").fetchall()
            high=c.execute("""SELECT claim_number,status,claimed_amount,approved_amount FROM claims WHERE claimed_amount > 100000 ORDER BY claimed_amount DESC LIMIT 25""").fetchall()
        return {"summary":dict(totals),"monthly":[dict(x) for x in monthly],"review_indicators":[dict(x) for x in high],"notice":"Indicators are for human review only; they do not determine eligibility, fraud, or claim outcomes."}
    except Exception as e: raise HTTPException(503,"Analytics query unavailable") from e
class PremiumInput(BaseModel):
    coverage: Decimal=Field(gt=0,le=Decimal("100000000"))
    annual_rate: Decimal=Field(gt=0,le=Decimal("1"))
    term_months: int=Field(ge=1,le=60)
@app.post("/engine/premium")
def calculate_premium(body:PremiumInput):
    value=(body.coverage*body.annual_rate*Decimal(body.term_months)/Decimal(12)).quantize(Decimal("0.01"))
    return {"premium":str(value),"currency":"configured_by_deployment","rule_version":"premium-v1"}
