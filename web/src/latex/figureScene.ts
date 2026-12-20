import { createContext } from 'react';

/**
 * Whether the scene a page's `\pview` figures show is on the engine. The
 * reader's figures wait for its scene: until then the engine still holds
 * another scene (the playground's), and a figure would take that scene's
 * camera and render a still of the wrong view (tilted and clipped). Pages
 * that typeset the engine's own script need no wait.
 */
export const FigureSceneReady = createContext(true);
