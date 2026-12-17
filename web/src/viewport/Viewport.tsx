import { useEffect, useRef } from 'react';
import { useEngine } from '../engine/react';

/** The Bevy viewport with its annotation tools. */
export function Viewport() {
  const engine = useEngine();
  const host = useRef<HTMLDivElement>(null);

  useEffect(() => engine.mount(host.current!), [engine]);

  return <div ref={host} className="w-100 h-100" />;
}
