//! @luamodule pipeline
//!
//! The global table scripts talk to. Define the callbacks below on it; the
//! pipeline calls them, the way a LÖVR project defines `lovr.draw`.

mod callbacks;
mod config;
mod math;
mod pass;
mod timeline;
mod track;
