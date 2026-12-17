import { lazy, Suspense, useEffect } from 'react';
import { useEngine } from './engine/react';
import type { Engine } from './engine/types';
import { fileStore } from './files';
import { useLayout } from './shell/layout';
import { Playground } from './shell/Playground';
import { useRoute } from './shell/route';
import { TopBar } from './shell/TopBar';
import { useColorMode } from './theme/colorMode';

/** Gives the engine the project files once the store is ready and again, debounced, after each change. */
function useEngineFiles(engine: Engine) {
  useEffect(() => {
    let timer = 0;
    let live = true;
    const send = async () => {
      const files = await fileStore.snapshot();
      if (live) engine.setFiles(files);
    };
    void fileStore.ready.then(send, (error: unknown) => console.error('project files unavailable', error));
    const unsubscribe = fileStore.subscribe(() => {
      window.clearTimeout(timer);
      timer = window.setTimeout(() => void send(), 200);
    });
    return () => {
      live = false;
      window.clearTimeout(timer);
      unsubscribe();
    };
  }, [engine]);
}

const DocsPage = lazy(() => import('./docs/DocsPage').then((m) => ({ default: m.DocsPage })));

export function App() {
  const engine = useEngine();
  const mode = useColorMode();
  const route = useRoute();
  const { layout, change, release, reset } = useLayout();
  useEngineFiles(engine);

  useEffect(() => {
    engine.setDark(mode === 'dark');
  }, [engine, mode]);

  return (
    <div className="app">
      <TopBar route={route} onResetLayout={reset} />
      <Playground
        hidden={route.page !== 'playground'}
        layout={layout}
        onLayoutChange={change}
        onLayoutRelease={release}
      />
      {route.page === 'docs' && (
        <Suspense fallback={<main className="docs" />}>
          <DocsPage target={route.target} />
        </Suspense>
      )}
    </div>
  );
}
