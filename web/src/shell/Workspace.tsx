import { Mosaic, MosaicWindow, type MosaicNode, type MosaicPath } from 'react-mosaic-component';
import { ConfirmButton } from './buttons';
import { defaultLatex, defaultLua } from './defaults';
import { FilesPanel } from './FilesPanel';
import { FilesTileBar } from './FilesTileBar';
import type { PanelId } from './layout';
import { LatexPanel, LuaPanel, TypesetPanel, ViewportPanel } from './panels';
import { PdfButton } from './PdfButton';
import { TileBar, tileInfo } from './TileBar';
import { useEngineFiles } from './useEngineFiles';

export interface WorkspaceProps {
  layout: MosaicNode<PanelId>;
  onChange: (layout: MosaicNode<PanelId> | null) => void;
  onRelease: (layout: MosaicNode<PanelId> | null) => void;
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

/** The resizable, rearrangeable panels of the playground. */
export function Workspace({ layout, onChange, onRelease, latex, setLatex, lua, setLua }: WorkspaceProps) {
  useEngineFiles(lua);
  const resetButton = (label: string, value: string, set: (v: string) => void) => (
    <ConfirmButton
      icon="bi-arrow-counterclockwise"
      label={`Reset ${label} to the default`}
      confirmLabel="Reset?"
      onConfirm={() => set(value)}
    />
  );

  const content = (id: PanelId) => {
    switch (id) {
      case 'latex':
        return <LatexPanel value={latex} onChange={setLatex} />;
      case 'lua':
        return <LuaPanel value={lua} onChange={setLua} />;
      case 'typeset':
        return <TypesetPanel source={latex} />;
      case 'viewport':
        return <ViewportPanel />;
      case 'files':
        return <FilesPanel />;
    }
  };

  const controls = (id: Exclude<PanelId, 'files'>) => {
    if (id === 'latex') return resetButton('the document', defaultLatex, setLatex);
    if (id === 'lua') return resetButton('the script', defaultLua, setLua);
    if (id === 'typeset') return <PdfButton source={latex} />;
    return null;
  };

  const title = (id: PanelId) => (id === 'files' ? 'Files' : tileInfo[id].title);

  const renderTile = (id: PanelId, path: MosaicPath) => (
    <MosaicWindow<PanelId>
      path={path}
      title={title(id)}
      className={`tile tile-${id}`}
      // react-dnd connects the drag source to this element, so it must be a plain DOM node.
      renderToolbar={() => (
        <div className="tile-bar">
          {id === 'files' ? <FilesTileBar /> : <TileBar id={id} controls={controls(id)} />}
        </div>
      )}
      renderPreview={() => preview(title(id))}
    >
      {content(id)}
    </MosaicWindow>
  );

  return (
    <Mosaic<PanelId>
      className="mosaic-monokai"
      value={layout}
      onChange={onChange}
      onRelease={onRelease}
      renderTile={renderTile}
      resize={{ minimumPaneSizePercentage: 8 }}
    />
  );
}
