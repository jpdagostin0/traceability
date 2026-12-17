// WASI preview 1 imports for the script stage, backed by @bjorn3/browser_wasi_shim.
// The script worker assigns the instance once the module is instantiated.
import { ConsoleStdout, File, OpenFile, WASI } from '@bjorn3/browser_wasi_shim';

/** The shim instance; stdout goes to `console.log`, stderr to `console.warn`. */
export const wasi = new WASI(
  [],
  [],
  [
    new OpenFile(new File([])),
    ConsoleStdout.lineBuffered((line) => console.log(line)),
    ConsoleStdout.lineBuffered((line) => console.warn(line)),
  ],
);

const imports = wasi.wasiImport;

export const environ_get = imports.environ_get;
export const environ_sizes_get = imports.environ_sizes_get;
export const clock_time_get = imports.clock_time_get;
export const fd_close = imports.fd_close;
export const fd_fdstat_get = imports.fd_fdstat_get;
export const fd_fdstat_set_flags = imports.fd_fdstat_set_flags;
export const fd_prestat_get = imports.fd_prestat_get;
export const fd_prestat_dir_name = imports.fd_prestat_dir_name;
export const fd_read = imports.fd_read;
export const fd_renumber = imports.fd_renumber;
export const fd_seek = imports.fd_seek;
export const fd_write = imports.fd_write;
export const path_open = imports.path_open;
export const path_remove_directory = imports.path_remove_directory;
export const path_rename = imports.path_rename;
export const path_unlink_file = imports.path_unlink_file;
export const proc_exit = imports.proc_exit;
