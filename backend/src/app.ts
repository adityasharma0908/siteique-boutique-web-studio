import "dotenv/config";
import cors from "cors";
import express from "express";
import inquiryRoutes from "./routes/inquiryRoutes.js";
import authRoutes from "./routes/authRoutes.js";

const app = express();

const configuredOrigins = (process.env.CORS_ORIGIN ?? "")
  .split(",")
  .map((origin) => origin.trim())
  .filter(Boolean);

app.use(
  cors({
    origin: configuredOrigins.length > 0 ? configuredOrigins : true,
  })
);
app.use(express.json());

app.get("/", (_req, res) => {
  res.json({
    message: "Siteique API is running 🚀",
  });
});

app.get("/health", (_req, res) => {
  res.status(200).json({
    status: "ok",
    service: "siteique-api",
  });
});

app.use("/api/inquiries", inquiryRoutes);
app.use("/api/auth", authRoutes);

export default app;
