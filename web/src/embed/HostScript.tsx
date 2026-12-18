import { useMemo, useRef, useState } from "react";
import { copyOrSelect } from "../shell/clipboard";
import { hostScriptTag } from "./snippet";

/** Share > Embed: the optional embed.js tag for the host page, with Copy. */
export function HostScript() {
  const tag = useMemo(() => hostScriptTag(), []);
  const field = useRef<HTMLInputElement>(null);
  const [copied, setCopied] = useState(false);
  return (
    <div className="share-embed-script" data-testid="embed-script">
      <p className="share-hint share-embed-note">
        Optional: add this before &lt;/body&gt; for lazy loading, theme sync and
        scripting.
      </p>
      <div className="share-embed-script-row">
        <input
          ref={field}
          className="form-control form-control-sm share-embed-code"
          readOnly
          value={tag}
          aria-label="Script tag for the host page"
          onFocus={(event) => event.currentTarget.select()}
          data-testid="embed-script-tag"
        />
        <button
          type="button"
          className="btn btn-sm btn-outline-secondary"
          onClick={async () =>
            setCopied(await copyOrSelect(tag, field.current))
          }
          data-testid="embed-script-copy"
        >
          <i
            className={`bi ${copied ? "bi-check2" : "bi-clipboard"}`}
            aria-hidden
          />{" "}
          {copied ? "Copied" : "Copy"}
        </button>
      </div>
    </div>
  );
}
