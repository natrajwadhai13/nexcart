Bilkul. Ab **1.6 Notification Service → Redis integration** karte hain.

Goal:

```text
Notification Service
        |
        v
      Redis
        |
        v
notifications data persist
```

Hum existing API ko maintain rakhenge:

```text
GET  /health
POST /api/notifications
GET  /api/notifications
```

## Step 1 — Current files check

Payment-service se Notification Service folder me jao:

```powershell
cd D:\Project\nexcart_Project\nexcart\application\notification-service
```

Files check:

```powershell
Get-ChildItem -Recurse -Filter *.py |
Where-Object { $_.FullName -notlike "*\.venv\*" } |
Select-Object FullName
```

Aur requirements:

```powershell
Get-Content .\requirements.txt
```

Aur Python code:

```powershell
Get-Content .\app\main.py
```

### Step 2 — Redis container verify

```powershell
docker ps --filter "name=nexcart-redis"
```

Expected:

```text
nexcart-redis
6379->6379
Up
```

Phir:

```powershell
docker exec nexcart-redis redis-cli ping
```

Expected:

```text
PONG
```

---

## Step 3 — Install Redis Python client

Notification Service ke `.venv` ko activate karo:

```powershell
.\.venv\Scripts\Activate.ps1
```

Phir:

```powershell
pip install redis==6.4.0
```

Verify:

```powershell
pip show redis
```

---

## Step 4 — `requirements.txt` update

`requirements.txt` ko:

```text
fastapi==0.117.1
uvicorn[standard]==0.36.0
redis==6.4.0
```

kar do.

Phir verify:

```powershell
Get-Content .\requirements.txt
```

---

## Step 5 — `main.py` Redis integration

`app/main.py` ko **poora replace** karo:

```python
from fastapi import FastAPI
from pydantic import BaseModel
import redis
import json
from uuid import uuid4

app = FastAPI(
    title="NexCart Notification Service",
    version="1.0.0"
)

# Redis configuration
REDIS_HOST = "localhost"
REDIS_PORT = 6379

redis_client = redis.Redis(
    host=REDIS_HOST,
    port=REDIS_PORT,
    decode_responses=True
)

NOTIFICATION_KEY = "nexcart:notifications"


class NotificationRequest(BaseModel):
    user_id: int
    message: str
    channel: str = "EMAIL"


@app.get("/health")
def health():

    try:
        redis_client.ping()

        return {
            "service": "notification-service",
            "status": "UP",
            "database": "Redis",
            "database_status": "UP"
        }

    except Exception as e:

        return {
            "service": "notification-service",
            "status": "UP",
            "database": "Redis",
            "database_status": "DOWN",
            "error": str(e)
        }


@app.get("/api/notifications")
def get_notifications():

    notifications = redis_client.lrange(
        NOTIFICATION_KEY,
        0,
        -1
    )

    return [
        json.loads(notification)
        for notification in notifications
    ]


@app.get("/api/notifications/{notification_id}")
def get_notification(notification_id: str):

    notifications = redis_client.lrange(
        NOTIFICATION_KEY,
        0,
        -1
    )

    for notification in notifications:

        notification_data = json.loads(notification)

        if notification_data["notification_id"] == notification_id:
            return notification_data

    return {
        "message": "Notification not found"
    }


@app.post("/api/notifications")
def create_notification(request: NotificationRequest):

    notification = {
        "notification_id": str(uuid4()),
        "user_id": request.user_id,
        "message": request.message,
        "channel": request.channel,
        "status": "QUEUED"
    }

    redis_client.rpush(
        NOTIFICATION_KEY,
        json.dumps(notification)
    )

    return notification
```

### Redis design

Yahan hum Redis List use kar rahe hain:

```text
nexcart:notifications
```

Data:

```text
Redis List
    |
    +-- notification 1
    +-- notification 2
    +-- notification 3
```

`RPUSH` new notification add karega:

```text
POST
 ↓
RPUSH
 ↓
Redis List
```

Aur:

```text
LRANGE 0 -1
```

sabhi notifications read karega.

---

# Step 6 — Syntax check

```powershell
python -m py_compile .\app\main.py
```

**Koi output nahi** = syntax correct.

---

# Step 7 — Direct Python → Redis test

Ye important hai:

```powershell
python -c "import redis; r=redis.Redis(host='localhost', port=6379, decode_responses=True); print(r.ping())"
```

Expected:

```text
True
```

---

# Step 8 — Start Notification Service

```powershell
uvicorn app.main:app --reload --port 8085
```

Expected:

```text
Uvicorn running on http://127.0.0.1:8085
```

---

# Step 9 — Health check

New PowerShell terminal me:

```powershell
Invoke-RestMethod http://localhost:8085/health
```

Expected:

```text
service               status database database_status
-------               ------ -------- ---------------
notification-service  UP     Redis    UP
```

---

# Step 10 — Existing notifications check

```powershell
Invoke-RestMethod http://localhost:8085/api/notifications
```

Initially expected:

```text
(empty)
```

ya:

```text
[]
```

---

# Step 11 — Create notification

```powershell
$notification = @{
    user_id = 1
    message = "Your order has been created successfully"
    channel = "EMAIL"
} | ConvertTo-Json
```

Then:

```powershell
Invoke-RestMethod `
    -Uri http://localhost:8085/api/notifications `
    -Method Post `
    -ContentType "application/json" `
    -Body $notification
```

Expected:

```text
notification_id : <UUID>
user_id         : 1
message         : Your order has been created successfully
channel         : EMAIL
status          : QUEUED
```

---

# Step 12 — Create second notification

```powershell
$notification = @{
    user_id = 1
    message = "Your payment has been processed successfully"
    channel = "EMAIL"
} | ConvertTo-Json
```

```powershell
Invoke-RestMethod `
    -Uri http://localhost:8085/api/notifications `
    -Method Post `
    -ContentType "application/json" `
    -Body $notification
```

---

# Step 13 — GET all notifications

```powershell
Invoke-RestMethod http://localhost:8085/api/notifications
```

Expected: **2 notifications**.

---

# Step 14 — Verify directly in Redis

This is important for our DevOps practice.

```powershell
docker exec nexcart-redis redis-cli LRANGE nexcart:notifications 0 -1
```

You should see JSON records similar to:

```text
{"notification_id":"...","user_id":1,"message":"Your order has been created successfully","channel":"EMAIL","status":"QUEUED"}

{"notification_id":"...","user_id":1,"message":"Your payment has been processed successfully","channel":"EMAIL","status":"QUEUED"}
```

---

# Step 15 — Test individual notification

Response se kisi ek notification ka:

```text
notification_id
```

copy karo.

For example:

```text
abc123...
```

Then:

```powershell
Invoke-RestMethod http://localhost:8085/api/notifications/abc123
```

Expected same notification.

---

# Step 16 — Persistence test

Ab Notification Service ko restart karo:

```text
Ctrl + C
```

Then:

```powershell
uvicorn app.main:app --reload --port 8085
```

Phir:

```powershell
Invoke-RestMethod http://localhost:8085/api/notifications
```

Agar previous notifications abhi bhi available hain:

```text
✅ Redis persistence confirmed
```

---

## 1.6 Completion criteria

Hum **1.6 complete** tab mark karenge jab ye sab pass ho:

```text
[ ] Redis container UP
[ ] Redis PING -> PONG
[ ] Python redis package installed
[ ] Notification Service starts
[ ] /health -> Redis UP
[ ] POST /api/notifications works
[ ] GET /api/notifications works
[ ] GET /api/notifications/{id} works
[ ] Redis LRANGE shows notifications
[ ] Restart ke baad notifications available
```

**Abhi Step 1 se start karo** aur `Get-Content .\app\main.py` + `requirements.txt` ka output bhejo. Uske basis par hum existing Notification Service ko safely integrate karenge, bina unnecessary code overwrite kiye.
