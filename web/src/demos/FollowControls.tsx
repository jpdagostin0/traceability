import { readerSettings, useReaderSettings } from './readerSettings';

/** Shown while the text does not follow the scene (the reader scrolled away): one click resumes. */
export function FollowButton({ following, onResume }: { following: boolean; onResume: () => void }) {
  return (
    <div className="demos-follow-dock">
      {!following && (
        <button type="button" className="btn btn-primary demos-follow" onClick={onResume} data-testid="demo-follow">
          <i className="bi bi-arrow-down-circle" aria-hidden /> Follow video
        </button>
      )}
    </div>
  );
}

/** Toggles pausing the scene where a passage that ends in a question gives way to the next. */
export function PauseAtQuestionsButton() {
  const { pauseAtQuestions } = useReaderSettings();
  const label = pauseAtQuestions ? 'Pause at questions: on' : 'Pause at questions: off';
  return (
    <button
      type="button"
      className={`btn btn-icon demos-pause-questions${pauseAtQuestions ? ' active' : ''}`}
      aria-pressed={pauseAtQuestions}
      title={label}
      aria-label="Pause at questions"
      data-testid="demo-pause-questions"
      onClick={() => readerSettings.set({ pauseAtQuestions: !pauseAtQuestions })}
    >
      <i className="bi bi-pause-circle" aria-hidden />
    </button>
  );
}
