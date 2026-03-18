import express from "express";
import cors from "cors";
import helmet from "helmet";
import morgan from "morgan";
import { env } from "./config/env";
import { errorHandler } from "./middlewares/errorHandler";

// Routes
import authRoutes from "./routes/auth.routes";
import shopRoutes from "./routes/shop.routes";
import canteenRoutes from "./routes/canteen.routes";
import staffRoutes from "./routes/staff.routes";
import adminRoutes from "./routes/admin.routes";

const app = express();

// ─── Global Middlewares ─────────────────────────────────
app.use(helmet());
app.use(cors());
app.use(morgan("dev"));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ─── Health Check ───────────────────────────────────────
app.get("/api/health", (_req, res) => {
  res.json({ status: "ok", timestamp: new Date().toISOString() });
});

// ─── Image Proxy (avoid CORS for Flutter web) ──────────
app.get("/api/image-proxy", async (req, res) => {
  const url = req.query.url as string;
  if (!url) {
    res.status(400).json({ message: "Missing url param" });
    return;
  }
  try {
    const parsed = new URL(url);
    if (!["http:", "https:"].includes(parsed.protocol)) {
      res.status(400).json({ message: "Invalid URL" });
      return;
    }
    const response = await fetch(url);
    if (!response.ok) {
      res.status(response.status).end();
      return;
    }
    const contentType = response.headers.get("content-type");
    if (contentType) res.setHeader("Content-Type", contentType);
    res.setHeader("Cache-Control", "public, max-age=86400");
    const arrayBuffer = await response.arrayBuffer();
    res.send(Buffer.from(arrayBuffer));
  } catch {
    res.status(502).json({ message: "Failed to fetch image" });
  }
});

// ─── API Routes ─────────────────────────────────────────
app.use("/api", authRoutes);
app.use("/api", shopRoutes);
app.use("/api", canteenRoutes);
app.use("/api", staffRoutes);
app.use("/api", adminRoutes);

// ─── 404 Handler ────────────────────────────────────────
app.use((_req, res) => {
  res.status(404).json({ success: false, message: "Route not found" });
});

// ─── Global Error Handler ───────────────────────────────
app.use(errorHandler);

// ─── Start Server ───────────────────────────────────────
app.listen(env.PORT, () => {
  console.log(`🚀 UMT Campus API running on http://localhost:${env.PORT}`);
  console.log(`📋 Health check: http://localhost:${env.PORT}/api/health`);
});

export default app;
