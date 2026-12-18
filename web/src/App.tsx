import { lazy, Suspense, useEffect } from 'react';
import { useEngine } from './engine/react';
import { useProject } from './project/context';
import { engineLease } from './project/lease';
import { useLayout } from './shell/layout';
import { Playground } from './shell/Playground';
import { useRoute } from './shell/route';
import { TopBar } from './shell/TopBar';
import { useColorMode } from './theme/colorMode';

const DocsPage = lazy(() => import('./docs/DocsPage').then((m) => ({ default: m.DocsPage })));
const DemosPage = lazy(() => import('./demos/DemosPage').then((m) => ({ default: m.DemosPage })));

/** The page: top bar, the playground tiles and, on their routes, the API docs or the textbooks. */
export function App() {
  const engine = useEngine();
  const { store } = useProject();
  const mode = useColorMode();
  const route = useRoute();
  const { layout, change, release, reset, toggle } = useLayout();
  const demos = route.page === 'demos';

  useEffect(() => {
    engine.setDark(mode === 'dark');
  }, [engine, mode]);

  // The demos run their scenes in the playground's engine; leaving them gives it back.
  useEffect(() => {
    if (demos) engineLease.acquire(engine);
    else void engineLease.release(engine, store);
  }, [engine, store, demos]);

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
      {route.page === 'demos' && (
        <Suspense fallback={<main className="demos" />}>
          <DemosPage series={route.series} chapter={route.chapter} />
        </Suspense>
      )}
    </div>
  );
}
