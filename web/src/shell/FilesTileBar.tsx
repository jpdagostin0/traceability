import { useMosaic, useMosaicWindow } from 'react-mosaic-component';
import { IconButton } from './buttons';
import type { PanelId } from './layout';

/** Title bar of the Files tile, laid out like `TileBar`. */
export function FilesTileBar() {
  const { mosaicActions } = useMosaic<PanelId>();
  const { mosaicWindowActions } = useMosaicWindow();
  return (
    <>
      <i className="bi bi-folder2-open tile-icon" aria-hidden />
      <span className="tile-title">Files</span>
      <span className="tile-controls">
        <IconButton
          icon="bi-arrows-angle-expand"
          label="Enlarge this panel"
          onClick={() => mosaicActions.expand(mosaicWindowActions.getPath(), 75)}
        />
      </span>
    </>
  );
}
