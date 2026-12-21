let counter = 0;

export function nextSequenceId(prefix: string): string {
  counter += 1;
  return `${prefix}_${counter}`;
}
