import { useEffect, useState } from "react";
import { decodePayload } from "../project/codec";
import { ProjectError, type SharedProject } from "../project/types";

/** The `?s=` project of an embed once decoded, or why there is none. */
export interface SharedProjectState {
  project: SharedProject | null;
  error: string | null;
}

/** Decodes `payload` (the `?s=` parameter); null gives the "no project" error. */
export function useSharedProject(payload: string | null): SharedProjectState {
  const [state, setState] = useState<SharedProjectState>({
    project: null,
    error: null,
  });
  useEffect(() => {
    if (payload === null) {
      setState({
        project: null,
        error:
          "This embed holds no project: copy its code again from Share > Embed.",
      });
      return;
    }
    let live = true;
    decodePayload(payload).then(
      (project) => live && setState({ project, error: null }),
      (error: unknown) =>
        live &&
        setState({
          project: null,
          error:
            error instanceof ProjectError
              ? error.message
              : "The project could not be opened.",
        })
    );
    return () => {
      live = false;
    };
  }, [payload]);
  return state;
}
