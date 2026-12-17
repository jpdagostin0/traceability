import { useState } from 'react';
import { LatexEditor } from './editors/LatexEditor';
import { LuaEditor } from './editors/LuaEditor';
import { Viewport } from './viewport/Viewport';

export function App() {
  const [latex, setLatex] = useState('');
  const [lua, setLua] = useState('');

  return (
    <div className="vh-100 d-grid" style={{ gridTemplate: '1fr 1fr / 1fr 1fr' }}>
      <LatexEditor value={latex} onChange={setLatex} />
      <div>{latex}</div>
      <LuaEditor value={lua} onChange={setLua} />
      <Viewport />
    </div>
  );
}
