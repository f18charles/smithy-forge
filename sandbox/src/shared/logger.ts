export type LogLevel = "debug" | "info" | "warn" | "error";

export function getLevelName(level: LogLevel | null | undefined): string {
  // Bug (T01): throws TypeError when level is null/undefined instead of defaulting to "INFO".
  return (level as string).toUpperCase();
}

export function formatLog(level: LogLevel | null | undefined, message: string): string {
  return `[${getLevelName(level)}] ${message}`;
}
