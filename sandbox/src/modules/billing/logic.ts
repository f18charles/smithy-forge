import { saveInvoice, findInvoiceById, type InvoiceRecord } from "./db.ts";
import { nextSequenceId } from "../../shared/ids.ts";

export function createInvoice(orderId: string, amountCents: number): InvoiceRecord {
  if (amountCents < 0) {
    throw new Error("invoice amount cannot be negative");
  }
  const invoice: InvoiceRecord = {
    id: nextSequenceId("inv"),
    orderId,
    amountCents,
    status: "open",
  };
  return saveInvoice(invoice);
}

export function getInvoice(id: string): InvoiceRecord | null {
  return findInvoiceById(id);
}
