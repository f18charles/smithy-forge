export interface AppConfig {
  port: number;
  databaseUrl: string;
  logLevel: string;
  defaultTimeoutMs: number;
}

export function loadConfig(env: Record<string, string | undefined> = process.env): AppConfig {
  return {
    port: Number(env.PORT ?? 3000),
    databaseUrl: env.DATABASE_URL ?? "postgres://localhost:5432/forge_sandbox",
    logLevel: env.LOG_LEVEL ?? "info",
    defaultTimeoutMs: 1000,
  };
}
