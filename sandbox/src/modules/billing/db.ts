export interface InvoiceRecord {
  id: string;
  orderId: string;
  amountCents: number;
  status: "open" | "paid" | "refunded";
}

const invoices = new Map<string, InvoiceRecord>();

export function saveInvoice(invoice: InvoiceRecord): InvoiceRecord {
  invoices.set(invoice.id, invoice);
  return invoice;
}

export function findInvoiceById(id: string): InvoiceRecord | null {
  return invoices.get(id) ?? null;
}
