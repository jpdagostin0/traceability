import { memo } from 'react';
import { docsHref } from '../shell/route';
import { highlight } from './highlight';
import { Markdown } from './Markdown';
import { anchor } from './search';
import type { ApiItem, ApiParam, ApiReturn } from './types';

const repository = 'https://github.com/jpdagostin0/sample-pipeline/blob/main';

function Type({ type, language }: { type: string; language: string }) {
  return <code className="doc-type">{highlight(type, language) ?? type}</code>;
}

function Params({ params, language }: { params: ApiParam[]; language: string }) {
  return (
    <table className="table doc-table">
      <caption>Parameters</caption>
      <tbody>
        {params.map((p) => (
          <tr key={p.name}>
            <th scope="row">
              <code>{p.name}</code>
              {p.optional && <span className="doc-optional">optional</span>}
            </th>
            <td className="doc-table-type">
              <Type type={p.type} language={language} />
            </td>
            <td>
              <Markdown inline>{p.description}</Markdown>
            </td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

function Returns({ returns, language }: { returns: ApiReturn[]; language: string }) {
  return (
    <table className="table doc-table">
      <caption>Returns</caption>
      <tbody>
        {returns.map((r, i) => (
          <tr key={i}>
            <td className="doc-table-type">
              <Type type={r.type} language={language} />
            </td>
            <td>
              <Markdown inline>{r.description}</Markdown>
            </td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

/** One documented function, method, callback or Rust item. */
export const ItemCard = memo(function ItemCard({ item, language }: { item: ApiItem; language: string }) {
  return (
    <article className="doc-item" id={anchor('item', item.id)}>
      <header className="doc-item-head">
        <a className="doc-item-name" href={docsHref(item.id)} title="Link to this entry">
          {item.name}
        </a>
        <span className={`doc-kind doc-kind-${item.kind}`}>{item.kind}</span>
        {item.source.file && (
          <a
            className="doc-source"
            href={`${repository}/${item.source.file}#L${item.source.line}`}
            target="_blank"
            rel="noopener noreferrer"
            title="View the source"
          >
            {item.source.file.split('/').pop()}:{item.source.line}
          </a>
        )}
      </header>
      {item.signature && (
        <pre className="doc-signature">
          <code>{highlight(item.signature, language) ?? item.signature}</code>
        </pre>
      )}
      {item.brief && (
        <div className="doc-brief">
          <Markdown inline>{item.brief}</Markdown>
        </div>
      )}
      {item.params.length > 0 && <Params params={item.params} language={language} />}
      {item.returns.length > 0 && <Returns returns={item.returns} language={language} />}
      <Markdown>{item.description}</Markdown>
    </article>
  );
});
