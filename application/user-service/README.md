# User Service

Java 21 / Spring Boot REST service.

## Run

```bash
mvn clean spring-boot:run
```

Health:
`GET http://localhost:8081/actuator/health`

Create user:
`POST http://localhost:8081/api/users`
```json
{"name":"Natraj","email":"natraj@example.com"}
```
