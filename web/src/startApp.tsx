import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { App } from './App';
import { createEngine } from './engine';
import { EngineProvider } from './engine/react';
import { narrationFor } from './narration/session';
import { ProjectProvider } from './project/context';
import { fileStore as store } from './files';
import { sharedTheme } from './project/link';
import { openSharedProject } from './project/open';
import { syncEngineFiles } from './project/syncFiles';
import { ShareBanner } from './shell/ShareBanner';
import { setTheme } from './theme/colorMode';

/** Starts the full app (playground, docs, textbooks) in `root`, with the stored work and the `?s=` project. */
export async function startApp(root: HTMLElement) {
  // A link's theme shows this visit only; the viewer's own choice stays stored.
  const theme = sharedTheme();
  if (theme) setTheme(theme, false);
  const engine = createEngine();
  syncEngineFiles(engine, store);
  // A shared project replaces the editors' texts before they first render.
  const opened = await openSharedProject(engine, store);
  // Lets headless tests drive the playground; stripped from production builds.
  if (import.meta.env.DEV) Object.assign(window, { traceability: { engine, store, narration: narrationFor(engine) } });

  createRoot(root).render(
    <StrictMode>
      <EngineProvider engine={engine}>
        <ProjectProvider value={{ store, opened }}>
          <App />
          <ShareBanner />
        </ProjectProvider>
      </EngineProvider>
    </StrictMode>,
  );
}
