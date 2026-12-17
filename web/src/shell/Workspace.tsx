import { Mosaic, MosaicWindow, type MosaicNode, type MosaicPath } from 'react-mosaic-component';
import { ConfirmButton } from './buttons';
import { defaultLatex, defaultLua } from './defaults';
import type { TileId } from './layout';
import { LatexPanel, LuaPanel, TypesetPanel, ViewportPanel } from './panels';
import { PdfButton } from './PdfButton';
import { TileBar, tileInfo } from './TileBar';

export interface WorkspaceProps {
  layout: MosaicNode<TileId>;
  onChange: (layout: MosaicNode<TileId> | null) => void;
  onRelease: (layout: MosaicNode<TileId> | null) => void;
  latex: string;
  setLatex: (value: string) => void;
  lua: string;
  setLua: (value: string) => void;
}

/** What follows the pointer while a tile is dragged; react-dnd needs a plain DOM element here too. */
function preview(title: string) {
  return (
    <div className="mosaic-preview">
      <div className="mosaic-window-toolbar">
        <div className="tile-bar">
          <span className="tile-title">{title}</span>
        </div>
      </div>
      <div className="mosaic-window-body" />
    </div>
  );
}

/** The four resizable, rearrangeable panels of the playground. */
export function Workspace({ layout, onChange, onRelease, latex, setLatex, lua, setLua }: WorkspaceProps) {
  const resetButton = (label: string, value: string, set: (v: string) => void) => (
    <ConfirmButton
      icon="bi-arrow-counterclockwise"
      label={`Reset ${label} to the default`}
      confirmLabel="Reset?"
      onConfirm={() => set(value)}
    />
  );

  const content = (id: TileId) => {
    switch (id) {
      case 'latex':
        return <LatexPanel value={latex} onChange={setLatex} />;
      case 'lua':
        return <LuaPanel value={lua} onChange={setLua} />;
      case 'typeset':
        return <TypesetPanel source={latex} />;
      case 'viewport':
        return <ViewportPanel />;
    }
  };

  const controls = (id: TileId) => {
    if (id === 'latex') return resetButton('the document', defaultLatex, setLatex);
    if (id === 'lua') return resetButton('the script', defaultLua, setLua);
    if (id === 'typeset') return <PdfButton source={latex} />;
    return null;
  };

  const renderTile = (id: TileId, path: MosaicPath) => (
    <MosaicWindow<TileId>
      path={path}
      title={tileInfo[id].title}
      className={`tile tile-${id}`}
      // react-dnd connects the drag source to this element, so it must be a plain DOM node.
      renderToolbar={() => (
        <div className="tile-bar">
          <TileBar id={id} controls={controls(id)} />
        </div>
      )}
      renderPreview={() => preview(tileInfo[id].title)}
    >
      {content(id)}
    </MosaicWindow>
  );

  return (
    <Mosaic<TileId>
      className="mosaic-monokai"
      value={layout}
      onChange={onChange}
      onRelease={onRelease}
      renderTile={renderTile}
      resize={{ minimumPaneSizePercentage: 8 }}
    />
  );
}
