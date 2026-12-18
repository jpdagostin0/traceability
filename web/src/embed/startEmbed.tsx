import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { createEngine } from "../engine";
import { EngineProvider } from "../engine/react";
import { sharedPayload } from "../project/link";
import { parseRoute } from "../shell/route";
import { EmbedPage } from "./EmbedPage";

/**
 * Starts the embed in `root`: only the Render view of the `?s=` project.
 * Nothing here reads or writes the stored work (editor texts, files,
 * history, backups), so an embed never disturbs the playground.
 */
export function startEmbed(root: HTMLElement) {
  const route = parseRoute(window.location.hash);
  // A click-to-start embed loads only the script stage until its play button is pressed.
  const engine = createEngine({
    deferView: route.page === "embed" && route.options.launch === "click",
  });
  // Lets headless tests drive the view; stripped from production builds.
  if (import.meta.env.DEV) Object.assign(window, { traceability: { engine } });

  createRoot(root).render(
    <StrictMode>
      <EngineProvider engine={engine}>
        <EmbedPage payload={sharedPayload()} />
      </EngineProvider>
    </StrictMode>
  );
}
