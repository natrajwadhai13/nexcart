import express from "express";
import { createProxyMiddleware } from "http-proxy-middleware";

const app = express();
const PORT = process.env.PORT || 8080;
const USER_SERVICE_URL = process.env.USER_SERVICE_URL || "http://localhost:8081";

app.get("/health", (_req, res) => {
  res.json({ service: "api-gateway", status: "UP" });
});

app.use("/api/users", createProxyMiddleware({
  target: USER_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: { "^/api/users": "/api/users" }
}));

if (process.env.NODE_ENV !== "test") {
  app.listen(PORT, () => {
    console.log(`NexCart API Gateway listening on ${PORT}`);
  });
}

export default app;
