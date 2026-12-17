import type { ReactNode } from 'react';
import { useMosaic, useMosaicWindow } from 'react-mosaic-component';
import { IconButton } from './buttons';
import type { TileId } from './layout';

export const tileInfo: Record<TileId, { title: string; icon: string }> = {
  latex: { title: 'LaTeX', icon: 'bi-file-earmark-text' },
  lua: { title: 'Lua', icon: 'bi-braces' },
  typeset: { title: 'Typeset', icon: 'bi-journal-text' },
  viewport: { title: 'Viewport', icon: 'bi-box' },
};

function ExpandButton() {
  const { mosaicActions } = useMosaic<TileId>();
  const { mosaicWindowActions } = useMosaicWindow();
  return (
    <IconButton
      icon="bi-arrows-angle-expand"
      label="Enlarge this panel"
      onClick={() => mosaicActions.expand(mosaicWindowActions.getPath(), 75)}
    />
  );
}

/** The contents of a tile's title bar: icon, title, and the tile's own actions. */
export function TileBar({ id, controls }: { id: TileId; controls?: ReactNode }) {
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
