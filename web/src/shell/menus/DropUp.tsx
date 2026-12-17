import { createContext, useContext, useEffect, useLayoutEffect, useRef, type FocusEvent, type KeyboardEvent, type ReactNode } from 'react';
import { usePopover } from '../usePopover';

const MenuClose = createContext<() => void>(() => undefined);

const itemSelector = '[role^="menuitem"]:not(:disabled)';

/** The enabled items of the open menu holding `element`. */
function itemsOf(element: Element): HTMLElement[] {
  const list = element.closest('[role="menu"]');
  return list ? Array.from(list.querySelectorAll<HTMLElement>(itemSelector)) : [];
}

/** The menu toggles of the bar holding `element`, for moving between menus with the arrow keys. */
function togglesOf(element: Element): HTMLElement[] {
  const bar = element.closest('[role="menubar"]');
  return bar ? Array.from(bar.querySelectorAll<HTMLElement>('.menubar-toggle')) : [];
}

/**
 * A Bootstrap drop-up of the bottom menu bar. Arrow keys move between items
 * (and, left and right, between menus); Escape, Tab, a click outside or
 * choosing an item close it.
 */
export function DropUp({ label, icon, testId, children }: { label: string; icon: string; testId: string; children: ReactNode }) {
  const { open, setOpen, root } = usePopover<HTMLDivElement>();
  const toggle = useRef<HTMLButtonElement>(null);
  /** Which item gets the focus when the menu opens: the first, the last, or none for a pointer. */
  const focusOnOpen = useRef<'first' | 'last' | null>(null);

  useEffect(() => {
    if (!open || !focusOnOpen.current || !root.current) return;
    const items = Array.from(root.current.querySelectorAll<HTMLElement>(itemSelector));
    (focusOnOpen.current === 'first' ? items[0] : items[items.length - 1])?.focus();
    focusOnOpen.current = null;
  }, [open, root]);

  const close = (refocus: boolean) => {
    setOpen(false);
    if (refocus) toggle.current?.focus();
  };

  const moveToMenu = (step: number) => {
    const toggles = togglesOf(root.current!);
    const next = toggles[(toggles.indexOf(toggle.current!) + step + toggles.length) % toggles.length];
    close(false);
    next?.focus();
    next?.dispatchEvent(new CustomEvent('menubar-open', { bubbles: false }));
  };

  useEffect(() => {
    const button = toggle.current!;
    const openFromNeighbour = () => {
      focusOnOpen.current = 'first';
      setOpen(true);
    };
    button.addEventListener('menubar-open', openFromNeighbour);
    return () => button.removeEventListener('menubar-open', openFromNeighbour);
  }, [setOpen]);

  const onToggleKey = (event: KeyboardEvent<HTMLButtonElement>) => {
    if (event.key === 'ArrowUp' || event.key === 'ArrowDown') {
      focusOnOpen.current = event.key === 'ArrowUp' ? 'last' : 'first';
      setOpen(true);
    } else if (event.key === 'ArrowRight' || event.key === 'ArrowLeft') {
      const toggles = togglesOf(event.currentTarget);
      const step = event.key === 'ArrowRight' ? 1 : -1;
      toggles[(toggles.indexOf(event.currentTarget) + step + toggles.length) % toggles.length]?.focus();
    } else if (event.key === 'Home' || event.key === 'End') {
      const toggles = togglesOf(event.currentTarget);
      toggles[event.key === 'Home' ? 0 : toggles.length - 1]?.focus();
    } else {
      return;
    }
    event.preventDefault();
  };

  const onMenuKey = (event: KeyboardEvent<HTMLUListElement>) => {
    const target = event.target as HTMLElement;
    const items = itemsOf(target);
    const at = items.indexOf(target);
    const focus = (i: number) => items[(i + items.length) % items.length]?.focus();
    switch (event.key) {
      case 'ArrowDown':
        focus(at + 1);
        break;
      case 'ArrowUp':
        focus(at < 0 ? -1 : at - 1);
        break;
      case 'Home':
        focus(0);
        break;
      case 'End':
        focus(-1);
        break;
      case 'ArrowRight':
        moveToMenu(1);
        break;
      case 'ArrowLeft':
        moveToMenu(-1);
        break;
      case 'Escape':
        close(true);
        break;
      case 'Tab':
        close(false);
        return;
      default:
        return;
    }
    event.preventDefault();
    // Playback keys (Space, arrows, Home, End) must not reach the page while a menu is open.
    event.stopPropagation();
  };

  return (
    <div className="dropup menubar-menu" role="none" ref={root}>
      <button
        ref={toggle}
        type="button"
        role="menuitem"
        className={`btn btn-icon menubar-toggle${open ? ' active' : ''}`}
        aria-haspopup="menu"
        aria-expanded={open}
        title={label}
        data-testid={testId}
        onClick={() => setOpen(!open)}
        onKeyDown={onToggleKey}
      >
        <i className={`bi ${icon}`} aria-hidden />
        <span className="menubar-label">{label}</span>
      </button>
      {open && (
        <MenuClose value={() => close(true)}>
          <ul className="dropdown-menu show menubar-list" role="menu" aria-label={label} data-bs-popper="static" onKeyDown={onMenuKey}>
            {children}
          </ul>
        </MenuClose>
      )}
    </div>
  );
}

/** Props of `MenuItem`. */
export interface MenuItemProps {
  label: string;
  icon?: string;
  /** The keys that do the same outside the menu, shown on the right. */
  shortcut?: string;
  disabled?: boolean;
  /** A tooltip, for example why the item is disabled. */
  title?: string;
  /** Makes the item checkable and shows whether it is checked. */
  checked?: boolean;
  testId?: string;
  onSelect: () => void;
}

/** An item of a `DropUp`: choosing it closes the menu, then runs `onSelect`. */
export function MenuItem({ label, icon, shortcut, disabled, title, checked, testId, onSelect }: MenuItemProps) {
  const close = useContext(MenuClose);
  const checkable = checked !== undefined;
  return (
    <li role="none">
      <button
        type="button"
        role={checkable ? 'menuitemcheckbox' : 'menuitem'}
        aria-checked={checkable ? checked : undefined}
        className={`dropdown-item menubar-item${checked ? ' is-checked' : ''}`}
        disabled={disabled}
        title={title}
        data-testid={testId}
        onClick={() => {
          close();
          onSelect();
        }}
      >
        <span className="menubar-item-mark" aria-hidden>
          {checkable ? checked && <i className="bi bi-check2" /> : icon && <i className={`bi ${icon}`} />}
        </span>
        <span className="menubar-item-label">{label}</span>
        {shortcut && <kbd className="menubar-shortcut">{shortcut}</kbd>}
      </button>
    </li>
  );
}

/** A line between groups of items. */
export function MenuDivider() {
  return (
    <li role="separator">
      <hr className="dropdown-divider" />
    </li>
  );
}

/** A heading over a group of items. */
export function MenuHeader({ children }: { children: ReactNode }) {
  return (
    <li role="presentation">
      <h6 className="dropdown-header">{children}</h6>
    </li>
  );
}

/** Makes `current` (or the first toggle) the bar's only Tab stop; the arrow keys reach the others. */
function rove(bar: HTMLElement, current?: Element) {
  const toggles = Array.from(bar.querySelectorAll<HTMLElement>('.menubar-toggle'));
  const active = current && toggles.includes(current as HTMLElement) ? current : toggles[0];
  for (const toggle of toggles) toggle.tabIndex = toggle === active ? 0 : -1;
}

/**
 * The bar of drop-ups (an ARIA menubar): one Tab stop, the last menu
 * focused; the arrow keys walk from menu to menu.
 */
export function MenuBar({ children }: { children: ReactNode }) {
  const bar = useRef<HTMLDivElement>(null);
  useLayoutEffect(() => rove(bar.current!), []);
  return (
    <div
      ref={bar}
      className="menubar"
      role="menubar"
      aria-label="Menus"
      onFocus={(event: FocusEvent<HTMLDivElement>) => {
        if (event.target.classList.contains('menubar-toggle')) rove(event.currentTarget, event.target);
      }}
    >
      {children}
    </div>
  );
}
