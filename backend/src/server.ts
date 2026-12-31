import Fastify from "fastify";

const app = Fastify({
  logger: {
    level: process.env.NODE_ENV === "production" ? "info" : "debug",
    redact: [
      "req.headers.authorization",
      "req.headers.cookie"
    ]
  },
  trustProxy: false
});

const port = Number.parseInt(process.env.PORT ?? "8080", 10);
const host = process.env.HOST ?? "0.0.0.0";
const region = process.env.SERVER_REGION ?? "unconfigured";

if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new Error("PORT must be a valid TCP port.");
}

app.get("/health", async () => ({
  status: "ok",
  service: "royal-gorkha-battle-api",
  region,
  timestamp: new Date().toISOString()
}));

app.get("/", async () => ({
  name: "ROYAL GORKHA BATTLE API",
  version: "0.1.0",
  docs: "API documentation will be added in a later phase."
}));

const shutdown = async (signal: string): Promise<void> => {
  app.log.info({ signal }, "Shutdown signal received");
  try {
    await app.close();
    process.exit(0);
  } catch (error) {
    app.log.error(error, "Graceful shutdown failed");
    process.exit(1);
  }
};

process.once("SIGINT", () => void shutdown("SIGINT"));
process.once("SIGTERM", () => void shutdown("SIGTERM"));

try {
  await app.listen({ host, port });
} catch (error) {
  app.log.error(error, "API failed to start");
  process.exit(1);
}
