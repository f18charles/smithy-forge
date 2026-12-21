import { findUserById, type UserRecord } from "./db.ts";

export function verifyUserAccess(userId: string, requiredRole: "user" | "admin" = "user"): UserRecord | null {
  const user = findUserById(userId);
  if (!user) return null;
  if (requiredRole === "admin" && user.role !== "admin") return null;
  return user;
}
