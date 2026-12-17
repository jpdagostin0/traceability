# Project files

The Files panel's uploads live in a [ZenFS](https://github.com/zen-fs/core) file
system (the maintained successor of BrowserFS) on its IndexedDB backend from
`@zenfs/dom`, so they survive reloads. `fileStore` (`index.ts`) implements the
`FileStore` contract of `types.ts` and keeps every file in memory as well, for
object URLs and engine snapshots.
