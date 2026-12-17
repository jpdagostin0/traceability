import type { ReactNode } from 'react';
import { useMosaic, useMosaicWindow } from 'react-mosaic-component';
import { IconButton } from './buttons';
import type { PanelId } from './layout';

/** Title and Bootstrap icon of each tile. */
export const tileInfo: Record<PanelId, { title: string; icon: string }> = {
  latex: { title: 'LaTeX', icon: 'bi-file-earmark-text' },
  lua: { title: 'Lua', icon: 'bi-braces' },
  typeset: { title: 'Compiled', icon: 'bi-journal-text' },
  viewport: { title: 'Render', icon: 'bi-box' },
  console: { title: 'Console', icon: 'bi-terminal' },
  files: { title: 'Files', icon: 'bi-folder2-open' },
  timeline: { title: 'Timeline', icon: 'bi-graph-up' },
};

/** Percent of the parent split an enlarged tile takes. */
const enlargedShare = 75;

function ExpandButton() {
  const { mosaicActions } = useMosaic<PanelId>();
  const { mosaicWindowActions } = useMosaicWindow();
  return (
    <IconButton
      icon="bi-arrows-angle-expand"
      label="Enlarge this panel"
      onClick={() => mosaicActions.expand(mosaicWindowActions.getPath(), enlargedShare)}
    />
  );
}

/** The contents of a tile's title bar: icon, title, and the tile's own actions. */
export function TileBar({ id, controls }: { id: PanelId; controls?: ReactNode }) {
  const { title, icon } = tileInfo[id];
  return (
    <>
      <i className={`bi ${icon} tile-icon`} aria-hidden />
      <span className="tile-title">{title}</span>
      <span className="tile-controls">
        {controls}
        <ExpandButton />
      </span>
    </>
  );
}
