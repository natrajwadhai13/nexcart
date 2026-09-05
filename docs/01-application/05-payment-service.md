# NexCart – Payment Service

## Technology
- Python 3.14.2
- FastAPI 0.117.1
- Uvicorn 0.36.0
- PyMongo 4.15.0
- Python virtual environment
- MongoDB 8

## Service
- Port: `8084`
- Health: `/health`
- Payment API: `/api/payments`

## Database
Docker container: `nexcart-mongodb`
- Database: `nexcart`
- Host port: `27017`

## Setup
```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

`requirements.txt`:
```text
fastapi==0.117.1
uvicorn[standard]==0.36.0
pymongo==4.15.0
```

## Run
```powershell
uvicorn app.main:app --reload --port 8084
```

## Health
```powershell
Invoke-RestMethod http://localhost:8084/health
```

Expected:
```text
service         status database database_status
-------         ------ -------- ---------------
payment-service UP     MongoDB  UP
```

## Create payment
The API expects `order_id`, not `orderId`.

```powershell
$payment = @{
    order_id = 3
    amount = 130000
    currency = "INR"
} | ConvertTo-Json

Invoke-RestMethod `
  -Uri http://localhost:8084/api/payments `
  -Method POST `
  -ContentType "application/json" `
  -Body $payment
```

Verified payment for Order #3:
```text
transaction_id : 7043c380-599d-4703-9888-c896ce06910d
order_id       : 3
amount         : 130000
currency       : INR
status         : SUCCESS
```

## MongoDB verification
```powershell
docker exec nexcart-mongodb mongosh `
  -u nexcart `
  -p nexcart123 `
  --authenticationDatabase admin `
  --eval "db = db.getSiblingDB('nexcart'); db.payments.find({order_id:3}, {_id:0}).pretty()"
```

## Troubleshooting
### `ModuleNotFoundError: No module named 'pymongo'`
Install:
```powershell
pip install pymongo==4.15.0
```

### `ObjectId object is not iterable`
PyMongo adds `_id` to inserted documents. The API removes it before returning the response:
```python
payments_collection.insert_one(payment)
payment.pop("_id", None)
return payment
```

## Persistence
Payment records remained available after restarting the Payment Service, confirming MongoDB persistence.

## Checkpoint
**Payment Service + MongoDB integration complete.**
