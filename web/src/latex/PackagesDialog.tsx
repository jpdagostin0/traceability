import { useState, useSyncExternalStore } from 'react';
import { insertPackage } from '../editors/latexCommands';
import { editorText } from '../shell/editorText';
import { Modal } from '../shell/Modal';
import { loadsPackage, supported } from './packages';

/** LaTeX > Packages: what the typesetter understands, with buttons that load a package in the preamble. */
export function PackagesDialog({ onClose }: { onClose: () => void }) {
  const source = useSyncExternalStore(editorText.latex.subscribe, editorText.latex.get);
  const [added, setAdded] = useState<string | null>(null);
  return (
    <Modal title="LaTeX packages" icon="bi-box-seam" onClose={onClose} className="packages-dialog">
      <p className="app-modal-note">
        The Compiled tile is not a full TeX: unified-latex reads the document and KaTeX typesets the math, so{' '}
        <code>\usepackage</code> changes nothing here and other packages are not available. Loading the packages below keeps the
        document valid for real LaTeX.
      </p>
      <ul className="packages-list">
        {supported.map((entry) => {
          const loaded = entry.package !== null && loadsPackage(source, entry.package);
          return (
            <li key={entry.name} className="packages-entry" data-package={entry.name}>
              <div className="packages-head">
                <span className="packages-name">{entry.name}</span>
                {entry.package && (
                  <button
                    type="button"
                    className="btn btn-sm btn-outline-secondary"
                    disabled={loaded}
                    onClick={() => {
                      if (insertPackage(entry.package!)) setAdded(entry.package);
                    }}
                  >
                    {loaded ? (
                      <>
                        <i className="bi bi-check2" aria-hidden /> {added === entry.package ? 'Added' : 'Loaded'}
                      </>
                    ) : (
                      <>
                        <i className="bi bi-plus-lg" aria-hidden /> \usepackage
                      </>
                    )}
                  </button>
                )}
              </div>
              <p className="packages-summary">{entry.summary}</p>
              <p className="packages-commands">
                {entry.commands.map((command) => (
                  <code key={command}>{command}</code>
                ))}
              </p>
            </li>
          );
        })}
      </ul>
    </Modal>
  );
}
