# API Gateway

Node.js + Express gateway.

## Run

```bash
npm install
npm start
```

Health:
`GET http://localhost:8080/health`

User API is proxied to `USER_SERVICE_URL` (default `http://localhost:8081`).
