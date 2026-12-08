from fastapi.testclient import TestClient
from app.main import app
client=TestClient(app)
def test_premium_calculation():
    r=client.post('/engine/premium',json={'coverage':'100000','annual_rate':'0.0125','term_months':12})
    assert r.status_code==200 and r.json()['premium']=='1250.00'
def test_premium_rejects_invalid_coverage():
    assert client.post('/engine/premium',json={'coverage':'0','annual_rate':'0.01','term_months':12}).status_code==422
def test_docs_available():
    assert client.get('/openapi.json').status_code==200
