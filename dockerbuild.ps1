docker build -t nexcart/user-service:1.0 ./application/user-service
docker build -t nexcart/order-service:1.0 ./application/order-service
docker build -t nexcart/product-service:1.0 ./application/product-service
docker build -t nexcart/payment-service:1.0 ./application/payment-service
docker build -t nexcart/notification-service:1.0 ./application/notification-service
docker build -t nexcart/api-gateway:1.0 ./application/api-gateway
docker build -t nexcart/frontend:1.0 ./application/frontend
docker build -t nexcart/payroll-service:1.0 ./application/payroll-service


docker images | findstr nexcart


# docker compose -f compose.yml up -d
# docker network create nexcart-network
docker run -d --name user-service --network nexcart-network -p 8081:8081 nexcart/user-service:1.0
docker run -d --name product-service --network nexcart-network -p 8082:8082 nexcart/product-service:1.0
docker run -d --name order-service --network nexcart-network -p 8083:8083 nexcart/order-service:1.0
docker run -d --name payment-service --network nexcart-network -p 8084:8084 nexcart/payment-service:1.0
docker run -d --name notification-service --network nexcart-network -p 8085:8085 nexcart/notification-service:1.0
docker run -d --name api-gateway --network nexcart-network -p 8080:8080 nexcart/api-gateway:1.0
docker run -d --name frontend --network nexcart-network -p 80:8080 nexcart/frontend:1.0

docker run -d --name user-service -p 8081:8081 nexcart/user-service:1.0
docker run -d --name product-service -p 8082:8082 nexcart/product-service:1.0
docker run -d --name order-service -p 8083:8083 nexcart/order-service:1.0
docker run -d --name payment-service -p 8084:8084 nexcart/payment-service:1.0
docker run -d --name notification-service -p 8085:8085 nexcart/notification-service:1.0
docker run -d --name api-gateway  -p 8080:8080 nexcart/api-gateway:1.0
docker run -d --name frontend  -p 80:8080 nexcart/frontend:1.0

docker run -d --name api-gateway --network nexcart-network --env-file .env -p 8080:8080 nexcart/api-gateway:1.0
docker run -d --name frontend --network nexcart-network -p 80:8080 nexcart/frontend:1.0
docker run -d --name user-service --network nexcart-network --env-file .env -p 8081:8081 nexcart/user-service:1.0
docker run -d --name product-service --network nexcart-network --env-file .env -p 8082:8082 nexcart/product-service:1.0
docker run -d --name order-service --network nexcart-network --env-file .env -p 8083:8083 nexcart/order-service:1.0
docker run -d --name payment-service --network nexcart-network --env-file .env -p 8084:8084 nexcart/payment-service:1.0
docker run -d --name notification-service --network nexcart-network --env-file .env -p 8085:8085 nexcart/notification-service:1.0


| Service | URL |
| -- - | -- - |
| Frontend | http://localhost |
| API Gateway | http://localhost:8080 |
| User | http://localhost:8081 |
| Product | http://localhost:8082 |
| Order | http://localhost:8083 |
| Payment | http://localhost:8084 |
| Notification | http://localhost:8085 |



