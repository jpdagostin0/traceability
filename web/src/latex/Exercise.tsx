import { useContext, useId, type ReactNode } from 'react';
import { ProblemSource } from '../webwork/source';

/**
 * `\begin{exercise}`: a question box numbered with the `\pgproblem`s
 * ("Exercise 1.3" in the reader); its `hint` and `solution` stay collapsed
 * until opened.
 */
export function Exercise({ number, children }: { number: number; children: ReactNode }) {
  const source = useContext(ProblemSource);
  const id = useId();
  const label = source?.numberPrefix ? `${source.numberPrefix}.${number}` : String(number);
  return (
    <section className="pg-problem tex-exercise" aria-labelledby={id} data-exercise={number}>
      <header className="pg-head">
        <h3 className="pg-title" id={id}>
          Exercise {label}
        </h3>
      </header>
      {children}
    </section>
  );
}
