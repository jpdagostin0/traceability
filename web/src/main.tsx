import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import 'bootstrap/dist/css/bootstrap.min.css';
import 'bootstrap-icons/font/bootstrap-icons.min.css';
import '@fontsource/jetbrains-mono/400.css';
import '@fontsource/jetbrains-mono/500.css';
import '@fontsource/jetbrains-mono/700.css';
import '@fontsource/jetbrains-mono/400-italic.css';
import '@fontsource/cmu-serif/500.css';
import '@fontsource/cmu-serif/500-italic.css';
import '@fontsource/cmu-serif/700.css';
import '@fontsource/cmu-serif/700-italic.css';
import 'katex/dist/katex.min.css';
import 'react-mosaic-component/react-mosaic-component.css';
import './styles/theme.css';
import './styles/controls.css';
import './styles/app.css';
import './styles/mosaic.css';
import './styles/toolbars.css';
import './styles/share.css';
import './theme/colorMode';
import { App } from './App';
import { createEngine } from './engine';
import { EngineProvider } from './engine/react';
import { ProjectProvider } from './project/context';
import { createMemoryFileStore } from './project/memoryStore';
import { openSharedProject } from './project/open';
import { syncEngineFiles } from './project/syncFiles';
import { ShareBanner } from './shell/ShareBanner';

const engine = createEngine();
// Files are kept in memory until the persistent store is wired up.
const store = createMemoryFileStore();
syncEngineFiles(engine, store);
// A shared project replaces the editors' texts before they first render.
const opened = await openSharedProject(engine, store);
// Lets headless tests drive the playground; stripped from production builds.
if (import.meta.env.DEV) Object.assign(window, { traceability: { engine, store } });

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <EngineProvider engine={engine}>
      <ProjectProvider value={{ store, opened }}>
        <App />
        <ShareBanner />
      </ProjectProvider>
    </EngineProvider>
  </StrictMode>,
);
