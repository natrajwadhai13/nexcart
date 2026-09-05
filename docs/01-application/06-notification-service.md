# NexCart – Notification Service

## Technology
- Python 3.14.2
- FastAPI 0.117.1
- Uvicorn 0.36.0
- redis 6.4.0
- Python virtual environment
- Redis 7

## Service
- Port: `8085`
- Health: `/health`
- Notification API: `/api/notifications`

## Database / Queue Store
Docker container: `nexcart-redis`
- Host port: `6379`
- Redis key: `nexcart:notifications`
- Data structure: Redis List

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
redis==6.4.0
```

## Run
```powershell
uvicorn app.main:app --reload --port 8085
```

## Health
```powershell
Invoke-RestMethod http://localhost:8085/health
```

Expected:
```text
service              status database database_status
-------              ------ -------- ---------------
notification-service UP     Redis    UP
```

## Create notification
```powershell
$notification = @{
    user_id = 1
    message = "Your order #3 has been created and payment was successful"
    channel = "EMAIL"
} | ConvertTo-Json

Invoke-RestMethod `
  -Uri http://localhost:8085/api/notifications `
  -Method POST `
  -ContentType "application/json" `
  -Body $notification
```

Verified:
```text
notification_id : 5260dcbb-3042-4868-96d8-a2ca6fe62fce
user_id         : 1
channel         : EMAIL
message         : Your order #3 has been created and payment was successful
status          : QUEUED
```

## Redis verification
```powershell
docker exec nexcart-redis redis-cli LRANGE nexcart:notifications 0 -1
```

## API verification
```powershell
Invoke-RestMethod http://localhost:8085/api/notifications
```

## Implementation
New notifications are stored using Redis `RPUSH`. Notifications are read using `LRANGE 0 -1`.

## Troubleshooting
### `ModuleNotFoundError: No module named 'redis'`
Install:
```powershell
pip install redis==6.4.0
```

### Service not reachable on port 8085
Start:
```powershell
uvicorn app.main:app --reload --port 8085
```

## Persistence
Notification records remained available after restarting the Notification Service, confirming Redis-backed persistence for the configured Redis volume.

## Checkpoint
**Notification Service + Redis integration complete.**
