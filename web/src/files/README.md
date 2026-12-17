# Project files

The Files panel's uploads live in a [ZenFS](https://github.com/zen-fs/core) file
system (the maintained successor of BrowserFS) on its IndexedDB backend from
`@zenfs/dom`, so they survive reloads. `store.ts` implements the `FileStore`
contract of `types.ts` and keeps every file in memory as well, for object URLs
and engine snapshots; `index.ts` holds the shared instance, `fileStore`.

`history.ts` keeps revisions of these files and of the two editor texts in a
separate IndexedDB database (`traceability-history`, through idb-keyval); see
docs/ERD.md section 10.
