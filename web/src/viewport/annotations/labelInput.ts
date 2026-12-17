// The small inline editor that asks for a label's text where the user clicked.

export class LabelInput {
  private input: HTMLInputElement | null = null;

  constructor(private readonly overlay: HTMLElement) {}

  /** Opens the editor at `x`, `y` (overlay pixels); `commit` gets non-empty text. */
  open(x: number, y: number, commit: (text: string) => void) {
    this.close();
    const input = document.createElement('input');
    input.type = 'text';
    input.className = 'form-control form-control-sm shadow';
    input.placeholder = 'Label, $\\TeX$ allowed';
    input.setAttribute('aria-label', 'Label text');
    const width = Math.min(240, this.overlay.clientWidth - 8);
    Object.assign(input.style, {
      position: 'absolute',
      width: `${width}px`,
      left: `${Math.max(4, Math.min(x, this.overlay.clientWidth - width - 4))}px`,
      top: `${Math.max(4, Math.min(y + 8, this.overlay.clientHeight - 36))}px`,
      pointerEvents: 'auto',
    });

    let done = false;
    const finish = (keep: boolean) => {
      if (done) return;
      done = true;
      const text = input.value.trim();
      this.close();
      if (keep && text) commit(text);
    };
    input.addEventListener('keydown', (event) => {
      event.stopPropagation();
      if (event.key === 'Enter') finish(true);
      else if (event.key === 'Escape') finish(false);
    });
    input.addEventListener('blur', () => finish(true));
    this.overlay.append(input);
    this.input = input;
    // The press that placed the label is still being handled; focus after it.
    requestAnimationFrame(() => input.focus());
  }

  close() {
    const input = this.input;
    this.input = null;
    input?.remove();
  }
}
