# NexCart – Local Runbook

This is the quick-start guide for running NexCart without needing to remember individual developer commands.

## Recommended one-file control
Use:
```text
scripts/nexcart.ps1
```

From the NexCart root:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\nexcart.ps1
```

The script provides a menu to:
- Start all databases and backend services + frontend
- Stop application services
- Start/stop databases
- Check service health
- Add a product through the Product API
- List products
- Show running NexCart processes/ports

## Manual service ports
- User: 8081
- Product: 8082
- Order: 8083
- Payment: 8084
- Notification: 8085
- Frontend: 5173

## Databases
- PostgreSQL: 5432
- MySQL: 3307
- MongoDB: 27017
- Redis: 6379

## Important
The runbook script opens separate PowerShell windows for services so each service keeps its own logs. Stop commands target the NexCart ports rather than indiscriminately killing all Java/Node/Python processes.
