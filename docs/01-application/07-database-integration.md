# NexCart – Local Database Integration

## Goal
Run NexCart development databases locally in Docker and connect every backend service to its assigned database.

## Final Mapping
| Service | Technology | Database | Host Port | Status |
|---|---|---|---:|---|
| User Service | Java + Spring Boot | PostgreSQL | 5432 | Complete |
| Product Service | Node.js + Express | MySQL | 3307 | Complete |
| Order Service | Java + Spring Boot | PostgreSQL | 5432 | Complete |
| Payment Service | Python + FastAPI | MongoDB | 27017 | Complete |
| Notification Service | Python + FastAPI | Redis | 6379 | Complete |

## Docker Compose
File:
```text
docker/docker-compose.yml
```

Containers:
- `nexcart-postgres`
- `nexcart-mysql`
- `nexcart-mongodb`
- `nexcart-redis`

## Start databases
```powershell
docker compose -f .\docker\docker-compose.yml up -d
```

## Stop databases
```powershell
docker compose -f .\docker\docker-compose.yml stop
```

## Validate compose
```powershell
docker compose -f .\docker\docker-compose.yml config
```

## Connectivity
```powershell
docker exec nexcart-postgres pg_isready -U nexcart -d nexcart
docker exec nexcart-mysql mysqladmin ping -u nexcart -pnexcart123
docker exec nexcart-mongodb mongosh -u nexcart -p nexcart123 --authenticationDatabase admin --eval "db.adminCommand({ ping: 1 })"
docker exec nexcart-redis redis-cli ping
```

Expected:
- PostgreSQL: accepting connections
- MySQL: mysqld is alive
- MongoDB: `{ ok: 1 }`
- Redis: `PONG`

## Persistence
Named Docker volumes:
- `postgres_data`
- `mysql_data`
- `mongodb_data`
- `redis_data`

## Final checkpoint
**All five backend services are database-backed locally.**
