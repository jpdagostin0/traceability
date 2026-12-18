import type { ReactNode } from 'react';
import { Group, Panel, Separator, useDefaultLayout } from 'react-resizable-panels';
import { useMediaQuery } from '../shell/useMediaQuery';

/** Below this width the render sits under the text instead of beside it. */
const narrowQuery = '(max-width: 800px)';

/** Each panel scrolls inside its own content, never the panel itself. */
const clip = { overflow: 'hidden' } as const;

/**
 * The reader's two panes, text and render, with a draggable divider between
 * them: side by side on wide screens, stacked on narrow ones. The divider
 * takes the mouse, touch and the arrow keys once focused; a double-click
 * resets it. Each orientation remembers its own ratio in localStorage, like
 * the theme, and only the user's own moves are saved.
 */
export function ReaderSplit({ text, render }: { text: ReactNode; render: ReactNode }) {
  const narrow = useMediaQuery(narrowQuery);
  const orientation = narrow ? 'vertical' : 'horizontal';
  const { defaultLayout, onLayoutChanged } = useDefaultLayout({
    id: `traceability-reader-${orientation}`,
    storage: localStorage,
    onlySaveAfterUserInteractions: true,
  });

  return (
    <Group key={orientation} orientation={orientation} className="demos-reader" defaultLayout={defaultLayout} onLayoutChanged={onLayoutChanged}>
      <Panel id="text" defaultSize={narrow ? '55%' : '58%'} minSize={narrow ? '8rem' : '20rem'} style={clip}>
        {text}
      </Panel>
      <Separator className="demos-split" aria-label="Resize the text and the render" title="Drag to resize, double-click to reset" data-testid="demo-split">
        <span className="demos-split-grip" aria-hidden>
          <i className={narrow ? 'bi bi-grip-horizontal' : 'bi bi-grip-vertical'} />
        </span>
      </Separator>
      <Panel id="render" minSize={narrow ? '10rem' : '16rem'} style={clip}>
        {render}
      </Panel>
    </Group>
  );
}
