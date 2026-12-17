/**
 * Copies `text`; when the browser blocks the clipboard, selects `field` so
 * Ctrl+C works instead and returns false.
 */
export async function copyOrSelect(text: string, field: HTMLInputElement | HTMLTextAreaElement | null): Promise<boolean> {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    field?.select();
    return false;
  }
}
