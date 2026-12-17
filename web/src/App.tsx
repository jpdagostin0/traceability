import { lazy, Suspense, useEffect } from 'react';
import { useEngine } from './engine/react';
import { useLayout } from './shell/layout';
import { Playground } from './shell/Playground';
import { useRoute } from './shell/route';
import { TopBar } from './shell/TopBar';
import { useColorMode } from './theme/colorMode';

const DocsPage = lazy(() => import('./docs/DocsPage').then((m) => ({ default: m.DocsPage })));

/** The page: top bar, the playground tiles and, on its route, the API docs. */
export function App() {
  const engine = useEngine();
  const mode = useColorMode();
  const route = useRoute();
  const { layout, change, release, reset, toggle } = useLayout();

  useEffect(() => {
    engine.setDark(mode === 'dark');
  }, [engine, mode]);

  return (
    <div className="app">
      <TopBar route={route} />
      <Playground
        hidden={route.page !== 'playground'}
        layout={layout}
        onLayoutChange={change}
        onLayoutRelease={release}
        onToggleTile={toggle}
        onResetLayout={reset}
      />
      {route.page === 'docs' && (
        <Suspense fallback={<main className="docs" />}>
          <DocsPage target={route.target} />
        </Suspense>
      )}
    </div>
  );
}
