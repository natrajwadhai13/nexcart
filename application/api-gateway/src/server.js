import express from "express";
import { createProxyMiddleware } from "http-proxy-middleware";

const app = express();
const PORT = process.env.PORT || 8080;

// --------------------------------------------------
// Backend Microservice URLs
// --------------------------------------------------

const USER_SERVICE_URL =
  process.env.USER_SERVICE_URL || "http://localhost:8081";

const PRODUCT_SERVICE_URL =
  process.env.PRODUCT_SERVICE_URL || "http://localhost:8082";

const ORDER_SERVICE_URL =
  process.env.ORDER_SERVICE_URL || "http://localhost:8083";

const PAYMENT_SERVICE_URL =
  process.env.PAYMENT_SERVICE_URL || "http://localhost:8084";

const NOTIFICATION_SERVICE_URL =
  process.env.NOTIFICATION_SERVICE_URL || "http://localhost:8085";

// --------------------------------------------------
// Health Check
// --------------------------------------------------

app.get("/health", (_req, res) => {
  res.json({
    service: "api-gateway",
    status: "UP"
  });
});

// --------------------------------------------------
// Microservice Routing
// --------------------------------------------------

app.use(createProxyMiddleware({
  pathFilter: "/api/users",
  target: USER_SERVICE_URL,
  changeOrigin: true
}));

app.use(createProxyMiddleware({
  pathFilter: "/api/products",
  target: PRODUCT_SERVICE_URL,
  changeOrigin: true
}));

app.use(createProxyMiddleware({
  pathFilter: "/api/orders",
  target: ORDER_SERVICE_URL,
  changeOrigin: true
}));

app.use(createProxyMiddleware({
  pathFilter: "/api/payments",
  target: PAYMENT_SERVICE_URL,
  changeOrigin: true
}));

app.use(createProxyMiddleware({
  pathFilter: "/api/notifications",
  target: NOTIFICATION_SERVICE_URL,
  changeOrigin: true
}));

// --------------------------------------------------
// Start API Gateway
// --------------------------------------------------

if (process.env.NODE_ENV !== "test") {
  app.listen(PORT, () => {
    console.log(`NexCart API Gateway listening on ${PORT}`);
  });
}

export default app;