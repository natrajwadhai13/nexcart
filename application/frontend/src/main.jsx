import React, { useEffect, useMemo, useState } from "react";
import { createRoot } from "react-dom/client";
import "./style.css";

// const PRODUCT_API = "http://localhost:8082/api/products";
const PRODUCT_API = "/api/products";

function App() {
  const [products, setProducts] = useState([]);
  const [search, setSearch] = useState("");
  const [cart, setCart] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    fetch(PRODUCT_API)
      .then((res) => {
        if (!res.ok) throw new Error("Unable to load products");
        return res.json();
      })
      .then(setProducts)
      .catch((err) => setError(err.message))
      .finally(() => setLoading(false));
  }, []);

  const filteredProducts = useMemo(() => {
    const query = search.trim().toLowerCase();
    return products.filter((product) => product.name.toLowerCase().includes(query));
  }, [products, search]);

  const addToCart = (product) => setCart((current) => [...current, product]);
  const cartTotal = cart.reduce((sum, item) => sum + Number(item.price), 0);

  return (
    <div className="app-shell">
      <header className="topbar">
        <div className="container nav">
          <div className="brand"><span className="brand-mark">N</span> NexCart</div>
          <nav>
            <a href="#shop">Shop</a>
            <a href="#features">Why NexCart</a>
            <a href="#services">Platform</a>
          </nav>
          <button className="cart-button" onClick={() => document.getElementById("cart")?.scrollIntoView({ behavior: "smooth" })}>
            🛒 Cart <span>{cart.length}</span>
          </button>
        </div>
      </header>

      <main>
        <section className="hero">
          <div className="container hero-grid">
            <div>
              <div className="eyebrow">CLOUD-NATIVE COMMERCE PLATFORM</div>
              <h1>Everything you need.<br /><span>Built to scale.</span></h1>
              <p className="hero-copy">Discover quality products through NexCart, a production-style e-commerce platform powered by modern microservices.</p>
              <div className="hero-actions">
                <a className="primary-button" href="#shop">Explore products →</a>
                <a className="secondary-button" href="#services">View platform</a>
              </div>
              <div className="hero-stats">
                <div><strong>6</strong><span>Microservices</span></div>
                <div><strong>3+</strong><span>Databases</span></div>
                <div><strong>24/7</strong><span>Observable</span></div>
              </div>
            </div>
            <div className="hero-card">
              <div className="hero-orb">N</div>
              <div className="floating-card card-one"><span>⚡</span><div><b>Fast checkout</b><small>Ready for orders</small></div></div>
              <div className="floating-card card-two"><span>✓</span><div><b>Platform healthy</b><small>All systems operational</small></div></div>
            </div>
          </div>
        </section>

        <section id="shop" className="shop section container">
          <div className="section-heading">
            <div><div className="eyebrow">CURATED FOR YOU</div><h2>Featured products V2</h2></div>
            <div className="search-wrap"><span>⌕</span><input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Search products..." /></div>
          </div>

          {loading && <div className="state-card">Loading products...</div>}
          {error && <div className="state-card error">{error}. Make sure Product Service is running on port 8082.</div>}
          {!loading && !error && (
            <div className="product-grid">
              {filteredProducts.map((product, index) => (
                <article className="product-card" key={product.id}>
                  <div className={`product-visual visual-${index % 4}`}><span>{index % 2 === 0 ? "⌘" : "◈"}</span></div>
                  <div className="product-info">
                    <div className="product-meta"><span>IN STOCK</span><span>#{String(product.id).padStart(3, "0")}</span></div>
                    <h3>{product.name}</h3>
                    <p>Premium NexCart selection with reliable availability.</p>
                    <div className="product-bottom"><strong>₹{Number(product.price).toLocaleString("en-IN")}</strong><button onClick={() => addToCart(product)}>Add to cart</button></div>
                  </div>
                </article>
              ))}
            </div>
          )}
        </section>

        <section id="features" className="feature-strip">
          <div className="container feature-grid">
            <div><span>✓</span><div><b>Reliable delivery</b><small>Designed for resilient services</small></div></div>
            <div><span>◇</span><div><b>Secure by design</b><small>Secrets and security scanning ready</small></div></div>
            <div><span>◉</span><div><b>Fully observable</b><small>Metrics, logs and traces</small></div></div>
          </div>
        </section>

        <section id="services" className="platform section container">
          <div className="eyebrow">ENGINEERED FOR DEVOPS</div><h2>A real platform, not just a demo Version 2.</h2>
          <p>Each customer action flows through independently deployable services, making NexCart an ideal hands-on environment for CI/CD, containers, Kubernetes, GitOps, security and observability.</p>
          <div className="service-chips"><span>React</span><span>Node.js</span><span>Spring Boot</span><span>Python</span><span>PostgreSQL</span><span>MySQL</span><span>MongoDB</span><span>Redis</span></div>
        </section>

        <section id="cart" className="cart-section section container">
          <div className="cart-panel"><div><div className="eyebrow">YOUR CART</div><h2>{cart.length ? `${cart.length} item${cart.length > 1 ? "s" : ""} selected` : "Your cart is empty"}</h2></div><div className="cart-total"><small>Total</small><strong>₹{cartTotal.toLocaleString("en-IN")}</strong></div></div>
        </section>
      </main>

      <footer><div className="container footer-inner"><div className="brand"><span className="brand-mark">N</span> NexCart</div><span>Cloud-native commerce platform · DevOps learning project</span><span>© 2026 NexCart</span></div></footer>
    </div>
  );
}

createRoot(document.getElementById("root")).render(<App />);
