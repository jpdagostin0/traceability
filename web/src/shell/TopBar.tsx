import { demosHref, type Route } from './route';
import { ProjectsMenu } from './ProjectsMenu';
import { ShareButton } from './ShareButton';
import { ThemeMenu } from './ThemeMenu';

const repository = 'https://github.com/jpdagostin0/traceability';

/** Brand, page navigation, the source link, projects, sharing and the theme menu. */
export function TopBar({ route }: { route: Route }) {
  const link = (href: string, label: string, icon: string, active: boolean) => (
    <a className={`topbar-link${active ? ' is-active' : ''}`} href={href} aria-current={active ? 'page' : undefined}>
      <i className={`bi ${icon}`} aria-hidden />
      <span className="topbar-link-label">{label}</span>
    </a>
  );

  return (
    <header className="topbar">
      <a className="topbar-brand" href="#/">
        <span className="topbar-logo" aria-hidden>
          Tr
        </span>
        <span className="topbar-brand-name">Traceability</span>
      </a>
      <nav className="topbar-nav" aria-label="Pages">
        {link('#/', 'Playground', 'bi-grid-1x2', route.page === 'playground')}
        {link('#/docs', 'Docs', 'bi-book', route.page === 'docs')}
        {link(demosHref(), 'Textbooks', 'bi-journal-bookmark', route.page === 'demos')}
        <a className="topbar-link" href={repository} target="_blank" rel="noopener noreferrer">
          <i className="bi bi-github" aria-hidden />
          <span className="topbar-link-label">Code</span>
          <i className="bi bi-box-arrow-up-right topbar-external" aria-hidden />
        </a>
      </nav>
      <div className="topbar-end">
        {route.page === 'playground' && <ProjectsMenu />}
        {route.page === 'playground' && <ShareButton />}
        <ThemeMenu />
      </div>
    </header>
  );
}
