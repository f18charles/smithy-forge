import { createInvoice } from "./logic.ts";

export function handleCreateInvoice(orderId: string, amountCents: number) {
  try {
    const invoice = createInvoice(orderId, amountCents);
    return { status: 201, body: { invoice } };
  } catch (err) {
    return { status: 400, body: { error: err instanceof Error ? err.message : "invalid invoice" } };
  }
}
