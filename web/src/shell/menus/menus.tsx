import { useRef, useState, type ChangeEvent } from 'react';
import { embedView } from '../../editors/latexCommands';
import { insertCameraKey } from '../../editors/luaCommands';
import { useEngine, useEngineState } from '../../engine/react';
import type { CameraView, EngineState, Tool } from '../../engine/types';
import { PackagesDialog } from '../../latex/PackagesDialog';
import { projectExtension } from '../../project/codec';
import { useProject } from '../../project/context';
import { useProjectSession } from '../../project/session';
import { useColorMode } from '../../theme/colorMode';
import { palettes } from '../../theme/monokai';
import { VideoDialog } from '../../video/VideoDialog';
import { penColors } from '../../viewport/penColors';
import { setBarSetting, useBarSettings } from '../barSettings';
import { download } from '../download';
import { errorMessage, formatSeconds, slug } from '../format';
import type { Layout, PanelId } from '../layout';
import { panelIds, shownPanels } from '../layout';
import { showNotice, runWithNotice } from '../notice';
import { pdfFileName, typesetPdf } from '../pdf';
import { pdfOptions, setPdfAnswers, usePdfOptions } from '../pdfOptions';
import { exportProjectFile, importProjectFile, newProject, saveProject } from '../projectActions';
import { ProjectPrompt, type Prompt } from '../ProjectPrompt';
import { tileInfo } from '../TileBar';
import { editorText } from '../editorText';
import { DropUp, MenuDivider, MenuHeader, MenuItem } from './DropUp';
import '../../styles/video.css';

const selectViewUp = (s: EngineState) => s.status !== 'unsupported' && s.status !== 'failed';
const selectCanRender = (s: EngineState) => s.status === 'ready' && s.frame !== null && s.camera !== null;
const selectHasFrame = (s: EngineState) => s.status === 'ready' && s.frame !== null;
const selectCameraKnown = (s: EngineState) => s.camera !== null;
const selectInfo = (s: EngineState) => s.info;
const selectTool = (s: EngineState) => s.tool;
const selectPen = (s: EngineState) => s.pen.color;

/** Props of the menus that show or hide tiles. */
export interface LayoutMenuProps {
  layout: Layout;
  onToggle: (id: PanelId) => void;
  onReset?: () => void;
}

/** Windows: every tile, checked when shown, and the layout reset. */
export function WindowsMenu({ layout, onToggle, onReset }: LayoutMenuProps) {
  const shown = shownPanels(layout);
  return (
    <DropUp label="Windows" icon="bi-window-stack" testId="menu-windows">
      {panelIds.map((id) => (
        <MenuItem
          key={id}
          label={tileInfo[id].title}
          checked={shown.includes(id)}
          // The last tile stays: an empty workspace would leave nothing to click.
          disabled={shown.length === 1 && shown[0] === id}
          testId={`window-${id}`}
          onSelect={() => onToggle(id)}
        />
      ))}
      <MenuDivider />
      <MenuItem label="Reset layout" icon="bi-layout-split" testId="window-reset" onSelect={() => onReset?.()} />
    </DropUp>
  );
}

/** File: export and import `.trace` files, and save, copy or start projects. */
export function FileMenu() {
  const engine = useEngine();
  const { store } = useProject();
  const session = useProjectSession();
  const [prompt, setPrompt] = useState<Prompt | null>(null);
  const picker = useRef<HTMLInputElement>(null);

  const importFile = (file: File) =>
    void runWithNotice(`Importing ${file.name}`, () => importProjectFile(engine, store, file), `Imported ${file.name}`);

  const onPicked = (event: ChangeEvent<HTMLInputElement>) => {
    const file = event.currentTarget.files?.[0];
    event.currentTarget.value = '';
    if (!file) return;
    if (session.dirty) setPrompt({ kind: 'discard', action: 'import', file });
    else importFile(file);
  };

  const name = session.name ?? engine.getState().info?.title ?? 'Untitled';

  return (
    <>
      <DropUp label="File" icon="bi-file-earmark" testId="menu-file">
        <MenuItem
          label="Export…"
          icon="bi-box-arrow-up"
          title={`Download the whole project as a ${projectExtension} file`}
          testId="file-export"
          onSelect={() => void runWithNotice('Exporting the project', () => exportProjectFile(engine, store))}
        />
        <MenuItem
          label="Import…"
          icon="bi-box-arrow-in-down"
          title={`Open a ${projectExtension} file in place of this project`}
          testId="file-import"
          onSelect={() => picker.current?.click()}
        />
        <MenuDivider />
        <MenuItem
          label="Save Project"
          icon="bi-floppy"
          title={session.id ? `Save over “${name}”` : 'Save this project in the browser under a name'}
          testId="file-save"
          onSelect={() => {
            const id = session.id;
            if (id) void runWithNotice(`Saving “${name}”`, () => saveProject(engine, store, name, id), `Saved “${name}”`);
            else setPrompt({ kind: 'name', copy: false, name });
          }}
        />
        <MenuItem
          label="Copy Project…"
          icon="bi-copy"
          title="Save a copy under a new name and continue in the copy"
          testId="file-copy"
          onSelect={() => setPrompt({ kind: 'name', copy: true, name: `${name} copy` })}
        />
        <MenuItem
          label="New Project"
          icon="bi-file-earmark-plus"
          title="Start over from the example project"
          testId="file-new"
          onSelect={() => {
            if (session.dirty) setPrompt({ kind: 'discard', action: 'new' });
            else void runWithNotice('Starting a new project', () => newProject(engine, store));
          }}
        />
      </DropUp>
      <input ref={picker} type="file" accept={`${projectExtension},application/octet-stream`} hidden data-testid="file-import-input" onChange={onPicked} />
      {prompt && <ProjectPrompt prompt={prompt} onImport={importFile} onClose={() => setPrompt(null)} />}
    </>
  );
}

/** Render: the current view as PNG or OBJ, or the timeline as a video. */
export function RenderMenu() {
  const engine = useEngine();
  const canRender = useEngineState(selectCanRender);
  const hasFrame = useEngineState(selectHasFrame);
  const info = useEngineState(selectInfo);
  const [video, setVideo] = useState(false);
  const notReady = 'The 3D view is not ready yet';

  const png = () =>
    runWithNotice('Exporting PNG', async () => {
      const blob = await engine.exportPng({ width: 1920, height: 1440 });
      download(`${slug(info?.title ?? 'view') || 'view'}-t${engine.getState().time.toFixed(2)}.png`, blob);
    });
  const obj = () =>
    runWithNotice('Exporting OBJ', async () => {
      const { name, data } = await engine.exportObj();
      download(name, new Blob([data], { type: 'model/obj' }));
    });

  return (
    <>
      <DropUp label="Render" icon="bi-box" testId="menu-render">
        <MenuItem label="Export PNG" icon="bi-image" disabled={!canRender} title={canRender ? 'The current view, 1920 × 1440' : notReady} testId="render-png" onSelect={() => void png()} />
        <MenuItem label="Export OBJ" icon="bi-download" disabled={!hasFrame} title={hasFrame ? 'The frame on screen as Wavefront OBJ' : notReady} testId="render-obj" onSelect={() => void obj()} />
        <MenuItem label="Export Video…" icon="bi-film" disabled={!canRender || !info} title={canRender ? 'Render the timeline to a video file' : notReady} testId="render-video" onSelect={() => setVideo(true)} />
      </DropUp>
      {video && info && <VideoDialog info={info} onClose={() => setVideo(false)} />}
    </>
  );
}

/** Compiled: the typeset document as PDF. */
export function CompiledMenu({ layout }: { layout: Layout }) {
  const engine = useEngine();
  const shown = shownPanels(layout).includes('typeset');
  const { answers } = usePdfOptions();
  const pdf = () => {
    const article = document.querySelector<HTMLElement>('.tile-typeset .tex-page');
    if (!article) return;
    const source = editorText.latex.get();
    void runWithNotice('Exporting PDF', async () => {
      const blob = await typesetPdf(engine, article, pdfOptions(), (progress) =>
        showNotice(
          {
            kind: 'info',
            text:
              progress.phase === 'views'
                ? `Rendering views ${progress.done}/${progress.total}…`
                : `Rendering page ${Math.min(progress.done + 1, progress.total)}/${progress.total}…`,
          },
          true,
        ),
      );
      download(pdfFileName(source), blob);
    });
  };
  return (
    <DropUp label="Compiled" icon="bi-journal-text" testId="menu-compiled">
      <MenuItem
        label="Export PDF"
        icon="bi-file-earmark-pdf"
        disabled={!shown}
        title={shown ? 'The typeset document as an A4 PDF' : 'Show the Compiled tile (Windows) to export it'}
        testId="compiled-pdf"
        onSelect={pdf}
      />
      <MenuItem
        label="Include answers"
        checked={answers}
        title="End the PDF with the exercises' answers and solutions"
        testId="compiled-pdf-answers"
        onSelect={() => setPdfAnswers(!answers)}
      />
    </DropUp>
  );
}

/** LaTeX: the supported packages, and embedding the current view as a figure. */
export function LatexMenu({ layout }: { layout: Layout }) {
  const engine = useEngine();
  const cameraKnown = useEngineState(selectCameraKnown);
  const editorShown = shownPanels(layout).includes('latex');
  const [packages, setPackages] = useState(false);
  const embed = () => {
    const spec = engine.captureView();
    if (spec && embedView(spec)) showNotice({ kind: 'info', text: `Embedded the view at ${formatSeconds(spec.time)}` });
  };
  return (
    <>
      <DropUp label="LaTeX" icon="bi-file-earmark-text" testId="menu-latex">
        <MenuItem label="Packages…" icon="bi-box-seam" testId="latex-packages" onSelect={() => setPackages(true)} />
        <MenuItem
          label="Embed View"
          icon="bi-camera"
          disabled={!cameraKnown || !editorShown}
          title={!editorShown ? 'Show the LaTeX tile (Windows) to embed a view' : cameraKnown ? 'Insert a \\pview figure of this view' : 'The 3D view is not ready yet'}
          testId="latex-embed"
          onSelect={embed}
        />
      </DropUp>
      {packages && <PackagesDialog onClose={() => setPackages(false)} />}
    </>
  );
}

const presets: { view: CameraView; label: string }[] = [
  { view: 'reset', label: 'Reset' },
  { view: 'front', label: 'Front' },
  { view: 'right', label: 'Side' },
  { view: 'top', label: 'Top' },
  { view: 'iso', label: 'Isometric' },
  { view: 'fit', label: 'Fit' },
];

/** Camera: keyframe the current pose, or move to a preset view. */
export function CameraMenu() {
  const engine = useEngine();
  const viewUp = useEngineState(selectViewUp);
  const cameraKnown = useEngineState(selectCameraKnown);
  const info = useEngineState(selectInfo);
  const addKey = () => {
    const spec = engine.captureView();
    if (!spec) return;
    try {
      insertCameraKey(spec.time, spec.camera);
      showNotice({ kind: 'info', text: `Camera keyframe at ${formatSeconds(spec.time)} written to pipeline.conf` });
    } catch (error) {
      showNotice({ kind: 'error', text: errorMessage(error) });
    }
  };
  return (
    <DropUp label="Camera" icon="bi-camera-video" testId="menu-camera">
      <MenuItem
        label="Add Position to Timeline"
        icon="bi-plus-circle"
        disabled={!cameraKnown || !info}
        title={cameraKnown ? 'Write this camera at the current time into t.camera' : 'The 3D view is not ready yet'}
        testId="camera-key"
        onSelect={addKey}
      />
      <MenuDivider />
      {presets.map(({ view, label }) => (
        <MenuItem
          key={view}
          label={label}
          icon={view === 'reset' ? 'bi-bullseye' : view === 'fit' ? 'bi-fullscreen' : 'bi-camera'}
          disabled={!viewUp}
          testId={`camera-${view}`}
          onSelect={() => engine.setCameraView(view)}
        />
      ))}
    </DropUp>
  );
}

const tools: { tool: Exclude<Tool, 'orbit'>; label: string; icon: string; title: string }[] = [
  { tool: 'text', label: 'Text', icon: 'bi-chat-square-text', title: 'Click the model to place a pl:callout, then type its text in the Lua editor' },
  { tool: 'draw', label: 'Draw', icon: 'bi-pencil', title: 'Draw on the model: strokes are written into pipeline.annotate' },
  { tool: 'label', label: 'Label', icon: 'bi-fonts', title: 'Place a label on the model: written into pipeline.annotate' },
];

/** Annotate: the drawing tools (picking the active one again returns to orbiting), the eraser and the pen colour. */
export function AnnotateMenu() {
  const engine = useEngine();
  const viewUp = useEngineState(selectViewUp);
  const tool = useEngineState(selectTool);
  const pen = useEngineState(selectPen);
  const palette = palettes[useColorMode()];
  return (
    <DropUp label="Annotate" icon="bi-brush" testId="menu-annotate">
      {tools.map((entry) => (
        <MenuItem
          key={entry.tool}
          label={entry.label}
          checked={tool === entry.tool}
          disabled={!viewUp}
          title={entry.title}
          testId={`annotate-${entry.tool}`}
          onSelect={() => engine.setTool(tool === entry.tool ? 'orbit' : entry.tool)}
        />
      ))}
      <MenuItem
        label="Eraser"
        icon="bi-eraser"
        title="Remove the strokes, labels and callouts in pipeline.annotate (undo in the Lua editor brings them back)"
        testId="annotate-eraser"
        onSelect={() => engine.clearAnnotations()}
      />
      <MenuDivider />
      <MenuHeader>Pen colour</MenuHeader>
      <li role="presentation" className="menubar-swatches">
        {penColors.map((name) => (
          <button
            key={name}
            type="button"
            role="menuitemradio"
            aria-checked={palette[name] === pen}
            className="menubar-swatch"
            style={{ background: palette[name] }}
            title={name}
            aria-label={`Pen colour ${name}`}
            data-testid={`pen-${name}`}
            onClick={() => engine.setPen({ color: palette[name] })}
          />
        ))}
      </li>
    </DropUp>
  );
}

/** Stats/Timeline: what the bar shows, and the Timeline tile. */
export function StatsMenu({ layout, onToggle }: LayoutMenuProps) {
  const settings = useBarSettings();
  const timelineShown = shownPanels(layout).includes('timeline');
  return (
    <DropUp label="Stats/Timeline" icon="bi-graph-up" testId="menu-stats">
      <MenuItem
        label="Measurements"
        checked={settings.measurements}
        title="Volume, area and track values at the playhead"
        testId="stats-measurements"
        onSelect={() => setBarSetting('measurements', !settings.measurements)}
      />
      <MenuItem
        label="Timeline curve"
        checked={settings.curve}
        title="The volume over time behind the scrubber"
        testId="stats-curve"
        onSelect={() => setBarSetting('curve', !settings.curve)}
      />
      <MenuItem
        label="Frame stats"
        checked={settings.frameStats}
        title="Frames per second, script time per frame and triangles"
        testId="stats-frame"
        onSelect={() => setBarSetting('frameStats', !settings.frameStats)}
      />
      <MenuDivider />
      <MenuItem
        label="Timeline tile"
        checked={timelineShown}
        title="A large chart of every track over time"
        testId="stats-timeline"
        onSelect={() => onToggle('timeline')}
      />
    </DropUp>
  );
}
