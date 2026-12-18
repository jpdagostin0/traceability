import { Mosaic, MosaicWindow, type MosaicNode, type MosaicPath } from 'react-mosaic-component';
import { KeyboardHelp } from '../viewport/access/KeyboardHelp';
import { ConfirmButton, IconButton } from './buttons';
import { defaultLatex, defaultLua } from './defaults';
import { ConsoleControls, ConsolePanel } from './Console';
import { FilesPanel } from './FilesPanel';
import { openHistory } from './HistoryDialog';
import type { PanelId } from './layout';
import { LatexPanel, LuaPanel, TypesetPanel, ViewportPanel } from './panels';
import { PdfButton } from './PdfButton';
import { TileBar, tileInfo } from './TileBar';
import { TimelinePanel } from './TimelinePanel';

/** Props of `Workspace`: the layout and the two editor texts with their setters. */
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
      case 'console':
        return <ConsolePanel />;
      case 'files':
        return <FilesPanel />;
      case 'timeline':
        return <TimelinePanel />;
    }
  };

  const historyButton = (name: 'main.tex' | 'main.lua') => (
    <IconButton icon="bi-clock-history" label={`History of ${name}`} onClick={() => openHistory(`editor:${name}`)} />
  );

  const controls = (id: PanelId) => {
    if (id === 'latex') {
      return (
        <>
          {historyButton('main.tex')}
          {resetButton('the document', defaultLatex, setLatex)}
        </>
      );
    }
    if (id === 'lua') {
      return (
        <>
          {historyButton('main.lua')}
          {resetButton('the script', defaultLua, setLua)}
        </>
      );
    }
    if (id === 'typeset') return <PdfButton source={latex} />;
    if (id === 'console') return <ConsoleControls />;
    if (id === 'viewport') return <KeyboardHelp tools placement="below" />;
    return null;
  };

  const title = (id: PanelId) => tileInfo[id].title;

  const renderTile = (id: PanelId, path: MosaicPath) => (
    <MosaicWindow<PanelId>
      path={path}
      title={title(id)}
      className={`tile tile-${id}`}
      // react-dnd connects the drag source to this element, so it must be a plain DOM node.
      renderToolbar={() => (
        <div className="tile-bar">
          <TileBar id={id} controls={controls(id)} />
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
