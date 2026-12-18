import { lazy, Suspense, useContext, useEffect, useState } from 'react';
import { fileStore, useFiles } from '../files';
import { ProblemSource } from './source';
import './webwork.css';

// The engine (math.js and the PG interpreter) loads only on pages that show a problem.
const ProblemView = lazy(() => import('./ProblemView'));

/** The path `\pgproblem{name}` reads. */
export const problemPath = (name: string) => `problems/${name}.pg`;

type Loaded = { text: string | null; path: string } | null;

/** `\pgproblem{name}`: a WeBWorK problem from the document's files, numbered as an exercise. */
export function PGProblem({ name, number }: { name: string; number: number }) {
  const source = useContext(ProblemSource);
  const files = useFiles();
  const path = problemPath(name);
  const [loaded, setLoaded] = useState<Loaded>(null);

  useEffect(() => {
    let live = true;
    const read = source
      ? source.read(path)
      : files.some((f) => f.path === path)
        ? fileStore.read(path).then((data) => new TextDecoder().decode(data))
        : Promise.resolve(null);
    read.then(
      (text) => live && setLoaded({ text, path }),
      () => live && setLoaded({ text: null, path }),
    );
    return () => {
      live = false;
    };
    // The file list changes identity on every change to a project file.
  }, [source, files, path]);

  const label = source?.numberPrefix ? `${source.numberPrefix}.${number}` : String(number);
  if (!loaded || loaded.path !== path) return <div className="pg-problem pg-loading" aria-busy="true" />;
  if (loaded.text === null) {
    return (
      <div className="pg-problem pg-missing" role="alert">
        <i className="bi bi-exclamation-triangle" aria-hidden /> Exercise {label}: missing problem file <code>{path}</code>
      </div>
    );
  }
  return (
    <Suspense fallback={<div className="pg-problem pg-loading" aria-busy="true" />}>
      <ProblemView source={loaded.text} path={path} label={label} seedKey={`${source?.scope ?? 'project'}:${path}`} />
    </Suspense>
  );
}
