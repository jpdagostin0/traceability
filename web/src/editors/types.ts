/** An error to mark in an editor. */
export interface EditorProblem {
  message: string;
  /** 1-based line, or null to flag the whole document. */
  line: number | null;
}

/** Props shared by the code editors. */
export interface EditorProps {
  value: string;
  onChange: (value: string) => void;
  /** Errors reported from outside the editor, such as the script runtime. */
  problems?: EditorProblem[];
}
