# kind, load the locally built images into the kind node:

kind load docker-image nexcart/user-service:1.0 --name nexcart
kind load docker-image nexcart/order-service:1.0 --name nexcart
kind load docker-image nexcart/product-service:1.0 --name nexcart
kind load docker-image nexcart/payment-service:1.0 --name nexcart
kind load docker-image nexcart/notification-service:1.0 --name nexcart
kind load docker-image nexcart/api-gateway:1.0 --name nexcart
kind load docker-image nexcart/frontend:1.0 --name nexcart
