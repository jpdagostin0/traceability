/** Widest the label editor gets, in pixels. */
const maxWidth = 240;
/** Space kept between the editor and the overlay's edges, in pixels. */
const margin = 4;
/** How far below the click the editor opens, in pixels. */
const drop = 8;
/** Height reserved for the editor when keeping it inside the overlay, in pixels. */
const height = 36;

/** The small inline editor that asks for a label's text where the user clicked. */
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
    const width = Math.min(maxWidth, this.overlay.clientWidth - 2 * margin);
    Object.assign(input.style, {
      position: 'absolute',
      width: `${width}px`,
      left: `${Math.max(margin, Math.min(x, this.overlay.clientWidth - width - margin))}px`,
      top: `${Math.max(margin, Math.min(y + drop, this.overlay.clientHeight - height))}px`,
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

  /** Removes the editor without committing. */
  close() {
    const input = this.input;
    this.input = null;
    input?.remove();
  }
}
