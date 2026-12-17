import { toggleColorMode, useColorMode } from '../theme/colorMode';

/** A switch between the light and dark Monokai variants. */
export function ThemeSwitch() {
  const mode = useColorMode();
  const dark = mode === 'dark';
  return (
    <label className="theme-switch" title={dark ? 'Switch to light mode' : 'Switch to dark mode'}>
      <i className="bi bi-sun" aria-hidden />
      <span className="form-check form-switch m-0">
        <input
          className="form-check-input"
          type="checkbox"
          role="switch"
          aria-label="Dark mode"
          checked={dark}
          onChange={toggleColorMode}
        />
      </span>
      <i className="bi bi-moon-stars" aria-hidden />
    </label>
  );
}
