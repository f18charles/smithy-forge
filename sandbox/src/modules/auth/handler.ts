import { verifyUserAccess } from "./logic.ts";

export function handleCheckAccess(userId: string, requiredRole: "user" | "admin" = "user") {
  const user = verifyUserAccess(userId, requiredRole);
  if (!user) {
    return { status: 403, body: { error: "forbidden" } };
  }
  return { status: 200, body: { user } };
}
