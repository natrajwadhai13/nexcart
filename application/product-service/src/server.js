import express from "express";
import cors from "cors";
import mysql from "mysql2/promise";

const app = express();
const PORT = process.env.PORT || 8082;

// Middleware
app.use(cors({
  origin: "http://localhost:5173"
}));

app.use(express.json());

// MySQL connection pool
const pool = mysql.createPool({
  host: process.env.DB_HOST || "localhost",
  port: process.env.DB_PORT || 3307,
  user: process.env.DB_USER || "nexcart",
  password: process.env.DB_PASSWORD || "nexcart123",
  database: process.env.DB_NAME || "nexcart",
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

// Health check
app.get("/health", async (_req, res) => {
  try {
    await pool.query("SELECT 1");

    res.json({
      service: "product-service",
      status: "UP",
      database: "UP"
    });
  } catch (error) {
    console.error("Database health check failed:", error.message);

    res.status(503).json({
      service: "product-service",
      status: "DOWN",
      database: "DOWN"
    });
  }
});

// Get all products
app.get("/api/products", async (_req, res) => {
  try {
    const [rows] = await pool.query(
      "SELECT id, name, price, stock FROM products ORDER BY id"
    );

    res.json(rows);
  } catch (error) {
    console.error("Failed to fetch products:", error.message);

    res.status(500).json({
      message: "Failed to fetch products"
    });
  }
});

// Get product by ID
app.get("/api/products/:id", async (req, res) => {
  try {
    const [rows] = await pool.query(
      "SELECT id, name, price, stock FROM products WHERE id = ?",
      [req.params.id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        message: "Product not found"
      });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error("Failed to fetch product:", error.message);

    res.status(500).json({
      message: "Failed to fetch product"
    });
  }
});

// Create product
app.post("/api/products", async (req, res) => {
  const { name, price, stock } = req.body;

  if (!name || price === undefined || stock === undefined) {
    return res.status(400).json({
      message: "name, price and stock are required"
    });
  }

  try {
    const [result] = await pool.query(
      "INSERT INTO products (name, price, stock) VALUES (?, ?, ?)",
      [name, price, stock]
    );

    const [rows] = await pool.query(
      "SELECT id, name, price, stock FROM products WHERE id = ?",
      [result.insertId]
    );

    res.status(201).json(rows[0]);
  } catch (error) {
    console.error("Failed to create product:", error.message);

    res.status(500).json({
      message: "Failed to create product"
    });
  }
});

// Start server
if (process.env.NODE_ENV !== "test") {
  app.listen(PORT, () => {
    console.log(`Product Service listening on ${PORT}`);
  });
}

export { app, pool };
export default app;