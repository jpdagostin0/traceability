import type { EditorProps } from './types';

/** Lua source editor. */
export function LuaEditor({ value, onChange }: EditorProps) {
  return (
    <textarea
      className="w-100 h-100 font-monospace"
      spellCheck={false}
      value={value}
      onChange={(event) => onChange(event.target.value)}
    />
  );
}
