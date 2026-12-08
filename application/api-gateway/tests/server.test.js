import request from "supertest";
import app from "../src/server.js";

describe("API Gateway", () => {
  test("GET /health should return UP", async () => {
    const response = await request(app)
      .get("/health")
      .expect(200);

    expect(response.body).toEqual({
      service: "api-gateway",
      status: "UP"
    });
  });
});