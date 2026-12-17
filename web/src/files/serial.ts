/** A runner that starts each operation only after the previous one has settled. */
export function serial(): <T>(op: () => Promise<T>) => Promise<T> {
  let queue: Promise<unknown> = Promise.resolve();
  return (op) => {
    const next = queue.then(op);
    queue = next.catch(() => {});
    return next;
  };
}
