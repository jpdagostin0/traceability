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
import './theme/colorMode';
import { App } from './App';
import { createEngine } from './engine';
import { EngineProvider } from './engine/react';

const engine = createEngine();

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <EngineProvider engine={engine}>
      <App />
    </EngineProvider>
  </StrictMode>,
);
