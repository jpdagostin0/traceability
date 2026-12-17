import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { createEngine } from '../engine';
import { EngineProvider } from '../engine/react';
import { sharedPayload } from '../project/link';
import { EmbedPage } from './EmbedPage';

/**
 * Starts the embed in `root`: only the Render view of the `?s=` project.
 * Nothing here reads or writes the stored work (editor texts, files,
 * history, backups), so an embed never disturbs the playground.
 */
export function startEmbed(root: HTMLElement) {
  const engine = createEngine();
  // Lets headless tests drive the view; stripped from production builds.
  if (import.meta.env.DEV) Object.assign(window, { traceability: { engine } });

  createRoot(root).render(
    <StrictMode>
      <EngineProvider engine={engine}>
        <EmbedPage payload={sharedPayload()} />
      </EngineProvider>
    </StrictMode>,
  );
}
