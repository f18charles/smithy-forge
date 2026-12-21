export interface UserRecord {
  id: string;
  email: string;
  role: "user" | "admin";
}

const users = new Map<string, UserRecord>([
  ["u_1", { id: "u_1", email: "alice@example.com", role: "admin" }],
  ["u_2", { id: "u_2", email: "bob@example.com", role: "user" }],
]);

export function findUserById(id: string): UserRecord | null {
  return users.get(id) ?? null;
}
