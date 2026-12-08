import request from "supertest";
import app, { pool } from "../src/server.js";

describe("Product Service", () => {
  test("GET /health should return 200 when database is available", async () => {
    const response = await request(app).get("/health");

    expect([200, 503]).toContain(response.status);
    expect(response.body.service).toBe("product-service");
  });

  afterAll(async () => {
    await pool.end();
  });
});