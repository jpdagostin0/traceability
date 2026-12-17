import { setTheme, themes, useTheme, type Theme } from '../theme/colorMode';
import { usePopover } from './usePopover';
import '../styles/menus.css';

/** A few colours of `theme`, so the menu shows what each looks like. */
function Swatch({ theme }: { theme: Theme }) {
  const p = theme.palette;
  return (
    <span className="theme-swatch" style={{ background: p.background, borderColor: p.border }} aria-hidden>
      {[p.red, p.orange, p.green, p.cyan, p.purple].map((color) => (
        <span key={color} style={{ background: color }} />
      ))}
    </span>
  );
}

/** The theme picker in the top bar. */
export function ThemeMenu() {
  const current = useTheme();
  const { open, setOpen, root } = usePopover<HTMLDivElement>();
  return (
    <div className="theme-menu" ref={root}>
      <button
        type="button"
        className={`btn btn-icon${open ? ' active' : ''}`}
        onClick={() => setOpen(!open)}
        aria-haspopup="listbox"
        aria-expanded={open}
        title="Choose the colour theme"
        data-testid="theme-menu"
      >
        <i className="bi bi-palette" aria-hidden />
        <span className="topbar-link-label">{current.label}</span>
        <i className="bi bi-chevron-down topbar-caret" aria-hidden />
      </button>
      {open && (
        <ul className="dropdown-menu show theme-list" role="listbox" aria-label="Colour theme">
          {themes.map((theme) => (
            <li key={theme.id}>
              <button
                type="button"
                role="option"
                aria-selected={theme.id === current.id}
                className={`dropdown-item${theme.id === current.id ? ' active' : ''}`}
                data-theme-id={theme.id}
                onClick={() => {
                  setTheme(theme.id);
                  setOpen(false);
                }}
              >
                <Swatch theme={theme} />
                {theme.label}
                {theme.id === current.id && <i className="bi bi-check2 ms-auto" aria-hidden />}
              </button>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
