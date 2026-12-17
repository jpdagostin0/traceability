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
import { parseRoute } from './shell/route';

const embedded = parseRoute(window.location.hash).page === 'embed';
// The embed never loads the stored work (`startApp` does), so moving between it and the app takes a fresh page.
window.addEventListener('hashchange', () => {
  if ((parseRoute(window.location.hash).page === 'embed') !== embedded) window.location.reload();
});

const root = document.getElementById('root')!;
if (embedded) await import('./embed/startEmbed').then((m) => m.startEmbed(root));
else await import('./startApp').then((m) => m.startApp(root));
