docker build -t nexcart/user-service:1.0 ./application/user-service
docker build -t nexcart/order-service:1.0 ./application/order-service
docker build -t nexcart/product-service:1.0 ./application/product-service
docker build -t nexcart/payment-service:1.0 ./application/payment-service
docker build -t nexcart/notification-service:1.0 ./application/notification-service
docker build -t nexcart/api-gateway:1.0 ./application/api-gateway
docker build -t nexcart/frontend:1.0 ./application/frontend


docker images | findstr nexcart