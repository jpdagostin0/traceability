import { createContext, useContext, useMemo, useState, type CSSProperties } from 'react';
import { fileStore, useFiles } from '../files';
import { parseGraphicOptions } from './graphics';

/**
 * Where `\includegraphics` finds images: the project's files, unless a page
 * typesetting another document (a demo chapter) provides its own.
 */
export const GraphicSource = createContext<(path: string) => string | null>((path) => fileStore.url(path));

/** An `\includegraphics` image from the project files; follows changes to the file. */
export function Graphic({ path, options }: { path: string; options: string }) {
  const files = useFiles();
  const source = useContext(GraphicSource);
  // The list changes identity on every change; a changed file gets a new URL.
  const url = useMemo(() => source(path), [files, source, path]);
  const size = useMemo(() => parseGraphicOptions(options), [options]);
  const [natural, setNatural] = useState<{ url: string; width: number } | null>(null);

  if (!url) {
    return (
      <span className="tex-graphic-missing" role="alert" title="Import the file in the Files panel">
        <i className="bi bi-image" aria-hidden /> Missing image <code>{path}</code>
      </span>
    );
  }
  const style: CSSProperties = {};
  if (size.width) style.width = size.width;
  if (size.height) style.height = size.height;
  if (size.width && !size.height) style.height = 'auto';
  if (!size.width && !size.height && size.scale && natural?.url === url) style.width = `${natural.width * size.scale}px`;
  return (
    <img
      className="tex-graphic"
      src={url}
      alt={path}
      data-path={path}
      style={style}
      onLoad={(event) => setNatural({ url, width: event.currentTarget.naturalWidth })}
    />
  );
}
