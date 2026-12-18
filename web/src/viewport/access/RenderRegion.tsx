import './access.css';
import { useId, useState, type KeyboardEvent, type RefObject } from 'react';
import { useEngine, useEngineState } from '../../engine/react';
import type { EngineState } from '../../engine/types';
import { useMediaQuery } from '../../shell/useMediaQuery';
import { keySummary } from './keyHelp';
import { renderCommand, runRenderCommand } from './renderKeys';

const selectTitle = (s: EngineState) => (s.info && s.info.title !== 'Untitled' ? s.info.title : null);
const selectDescription = (s: EngineState) => s.info?.description || null;

/** The scene's title and description, from `overrides` where given, else from the loaded script. */
export function useSceneText(overrides: { title?: string | null; description?: string | null } = {}) {
  const scriptTitle = useEngineState(selectTitle);
  const scriptDescription = useEngineState(selectDescription);
  return {
    title: overrides.title || scriptTitle,
    description: overrides.description || scriptDescription,
  };
}

/**
 * The element the engine's canvas is mounted into, made a keyboard-operable
 * region: focusable, labelled with the scene's title, described by its
 * description and the key summary, and announcing what keys changed (the
 * time, playback, camera presets) politely. Pointer input still goes to the
 * canvas.
 */
export function RenderRegion({
  hostRef,
  className,
  tools = false,
  camera = true,
  title,
  description,
  testId,
}: {
  hostRef: RefObject<HTMLDivElement | null>;
  className: string;
  /** Annotation tool keys (the playground only). */
  tools?: boolean;
  /** Camera keys; off for embeds made without orbiting. */
  camera?: boolean;
  /** Replaces the script's `t.title`. */
  title?: string | null;
  /** Replaces the script's `t.description`. */
  description?: string | null;
  testId?: string;
}) {
  const engine = useEngine();
  const id = useId();
  const text = useSceneText({ title, description });
  const reducedMotion = useMediaQuery('(prefers-reduced-motion: reduce)');
  const [announcement, setAnnouncement] = useState('');

  const keydown = (event: KeyboardEvent<HTMLDivElement>) => {
    // Keys typed into overlays inside the stage (label input) are theirs.
    if (event.defaultPrevented || (event.target as Element).closest('input, textarea, select, [contenteditable]')) return;
    const command = renderCommand(event, { camera, tools });
    if (!command) return;
    const said = runRenderCommand(command, engine, { camera, tools, reducedMotion });
    if (said === null) {
      if (command.kind === 'escape') event.currentTarget.blur();
      return;
    }
    event.preventDefault();
    if (said) setAnnouncement(said);
  };

  return (
    <>
      <div
        ref={hostRef}
        className={`${className} render-region`}
        tabIndex={0}
        role="application"
        aria-roledescription="interactive 3D view"
        aria-label={text.title ?? 'Render'}
        aria-describedby={`${id}-description ${id}-keys`}
        onKeyDown={keydown}
        data-testid={testId}
      />
      <div className="visually-hidden">
        <p id={`${id}-description`} data-testid="render-description">
          {text.description ?? 'No description given.'}
        </p>
        <p id={`${id}-keys`}>{keySummary({ camera, tools })}</p>
        <p role="status" aria-live="polite" data-testid="render-announcement">
          {announcement}
        </p>
      </div>
    </>
  );
}
