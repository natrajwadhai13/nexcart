Excellent. Ab exact situation clear hai.

- `app/main.py` hi actual application file hai.
- `requirements.txt` mein abhi MongoDB driver nahi hai.
- MongoDB container **UP** hai aur `ping` successful hai.
- Port `8084` par Payment Service **running nahi hai**, isliye health check connection refused aaya. Ye abhi expected hai, kyunki hum service ko restart karenge.

Ab **MongoDB integration complete** karte hain.

## Step 1 — Payment Service stop/check

Agar Payment Service ka koi terminal running hai to `Ctrl+C` karo.

Current folder already correct hai:

```text
D:\Project\nexcart_Project\nexcart\application\payment-service
```

---

## Step 2 — MongoDB Python driver install karo

Hum `pymongo` use karenge.

Pehle virtual environment activate karo:

```powershell
.\.venv\Scripts\Activate.ps1
```

Expected prompt kuch aisa:

```text
(.venv) PS D:\Project\nexcart_Project\nexcart\application\payment-service>
```

Then:

```powershell
pip install pymongo==4.15.0
```

Verify:

```powershell
pip show pymongo
```

---

## Step 3 — `requirements.txt` update karo

Open:

```powershell
notepad .\requirements.txt
```

Complete content:

```text id="3h7gk2"
fastapi==0.117.1
uvicorn[standard]==0.36.0
pymongo==4.15.0
```

Save.

Verify:

```powershell
Get-Content .\requirements.txt
```

---

# Step 4 — `main.py` replace karo

Open:

```powershell
notepad .\app\main.py
```

Existing code ko **poora replace** karke ye code paste karo:

```python id="6v4g2p"
from fastapi import FastAPI
from pydantic import BaseModel
from uuid import uuid4
from pymongo import MongoClient

app = FastAPI(
    title="NexCart Payment Service",
    version="1.0.0"
)

# MongoDB configuration
MONGO_URI = "mongodb://nexcart:nexcart123@localhost:27017/?authSource=admin"

client = MongoClient(MONGO_URI)

db = client["nexcart"]
payments_collection = db["payments"]


class PaymentRequest(BaseModel):
    order_id: int
    amount: float
    currency: str = "INR"


@app.get("/health")
def health():

    try:
        client.admin.command("ping")

        return {
            "service": "payment-service",
            "status": "UP",
            "database": "MongoDB",
            "database_status": "UP"
        }

    except Exception as e:

        return {
            "service": "payment-service",
            "status": "UP",
            "database": "MongoDB",
            "database_status": "DOWN",
            "error": str(e)
        }


@app.get("/api/payments")
def get_payments():

    payments = list(
        payments_collection.find(
            {},
            {"_id": 0}
        )
    )

    return payments


@app.get("/api/payments/{transaction_id}")
def get_payment(transaction_id: str):

    payment = payments_collection.find_one(
        {"transaction_id": transaction_id},
        {"_id": 0}
    )

    if payment is None:
        return {"message": "Payment not found"}

    return payment


@app.post("/api/payments")
def create_payment(request: PaymentRequest):

    payment = {
        "transaction_id": str(uuid4()),
        "order_id": request.order_id,
        "amount": request.amount,
        "currency": request.currency,
        "status": "SUCCESS"
    }

    payments_collection.insert_one(payment)

    return payment
```

### Important

MongoDB mein automatically `_id` generate hota hai. API response mein hum `_id` nahi dikhayenge:

```python
{"_id": 0}
```

Isliye API clean rahegi.

---

# Step 5 — Python syntax check

Application start karne se pehle:

```powershell
python -m py_compile .\app\main.py
```

Agar **kuch output nahi aaya**, syntax correct hai.

---

# Step 6 — MongoDB connection direct Python se test

Ye bahut useful check hai:

```powershell
python -c "from pymongo import MongoClient; c=MongoClient('mongodb://nexcart:nexcart123@localhost:27017/?authSource=admin'); print(c.admin.command('ping'))"
```

Expected:

```text
{'ok': 1.0}
```

---

# Step 7 — Payment Service start karo

```powershell
uvicorn app.main:app --reload --port 8084
```

Expected:

```text
Uvicorn running on http://127.0.0.1:8084
```

**Is terminal ko running rehne do.**

---

# Step 8 — Health test

New PowerShell terminal kholo:

```powershell
cd D:\Project\nexcart_Project\nexcart\application\payment-service
```

Run:

```powershell
Invoke-RestMethod http://localhost:8084/health
```

Expected:

```text
service         : payment-service
status          : UP
database        : MongoDB
database_status : UP
```

Ye pehle wale simple health check se better hai, because ab hum **application + MongoDB dono** verify kar rahe hain.

---

# Step 9 — Existing payments check

```powershell
Invoke-RestMethod http://localhost:8084/api/payments
```

Expected initially:

```text
[]
```

---

# Step 10 — New payment create karo

```powershell
$payment = @{
    order_id = 1
    amount = 130000
    currency = "INR"
} | ConvertTo-Json

Invoke-RestMethod `
    -Uri http://localhost:8084/api/payments `
    -Method Post `
    -ContentType "application/json" `
    -Body $payment
```

Expected:

```text
transaction_id : <UUID>
order_id       : 1
amount         : 130000
currency       : INR
status         : SUCCESS
```

**Transaction ID ko copy karke rakhna**, next GET test mein use karenge.

---

# Step 11 — API se verify

```powershell
Invoke-RestMethod http://localhost:8084/api/payments
```

Expected:

```text
transaction_id : ...
order_id       : 1
amount         : 130000
currency       : INR
status         : SUCCESS
```

---

# Step 12 — MongoDB directly verify karo

Ab actual DB check:

```powershell
docker exec nexcart-mongodb mongosh `
  -u nexcart `
  -p nexcart123 `
  --authenticationDatabase admin `
  --eval "use nexcart; db.payments.find({}, {_id:0}).pretty()"
```

Expected document:

```text
{
  transaction_id: '...',
  order_id: 1,
  amount: 130000,
  currency: 'INR',
  status: 'SUCCESS'
}
```

Ab confirm ho jayega:

```text
FastAPI
   ↓
PyMongo
   ↓
MongoDB
   ↓
nexc﻿art.payments
```

---

# Step 13 — Restart persistence test

Payment Service terminal mein:

```text
Ctrl + C
```

Then restart:

```powershell
uvicorn app.main:app --reload --port 8084
```

New terminal:

```powershell
Invoke-RestMethod http://localhost:8084/api/payments
```

Agar previous transaction **restart ke baad bhi available hai**, MongoDB persistence confirmed. ✅

---

## Final Payment Service architecture

```text
                Payment Service
                       |
                       v
                 FastAPI API
                       |
                       v
                    PyMongo
                       |
                       v
                  MongoDB 8
                       |
                       v
               nexcart.payments
```

Ab NexCart ke databases ka mapping:

```text
User Service
     ↓
PostgreSQL
     ↓
users

Product Service
     ↓
MySQL
     ↓
products

Order Service
     ↓
PostgreSQL
     ↓
orders

Payment Service
     ↓
MongoDB
     ↓
payments
```

Tumhare uploaded output mein bhi `requirements.txt` aur actual application source `app/main.py` present confirm hua tha, isliye humne existing structure ko hi retain kiya hai.

**Step 1 se Step 13 tak run karo.** Agar koi error aaye, error ka complete output bhej dena; agar sab successful hua to **Step 13 ka restart result** bhejna—phir Payment Service ko officially complete mark karke **Notification Service → Redis integration** par jayenge.
