//! Errors and warnings reported against a source location.

use std::fmt;

/// How bad a diagnostic is. Errors make the run fail.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum Level {
    Warning,
    Error,
}

/// A message about one line of the sources.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord)]
pub struct Diagnostic {
    pub file: String,
    pub line: u32,
    pub level: Level,
    pub message: String,
}

impl fmt::Display for Diagnostic {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let level = match self.level {
            Level::Warning => "warning",
            Level::Error => "error",
        };
        write!(f, "{}:{}: {level}: {}", self.file, self.line, self.message)
    }
}

/// Collects diagnostics while the sources are processed.
#[derive(Debug, Default)]
pub struct Diagnostics {
    list: Vec<Diagnostic>,
}

impl Diagnostics {
    pub fn error(&mut self, file: &str, line: u32, message: impl Into<String>) {
        self.push(Level::Error, file, line, message.into());
    }

    pub fn warn(&mut self, file: &str, line: u32, message: impl Into<String>) {
        self.push(Level::Warning, file, line, message.into());
    }

    fn push(&mut self, level: Level, file: &str, line: u32, message: String) {
        self.list.push(Diagnostic {
            file: file.to_owned(),
            line,
            level,
            message,
        });
    }

    pub fn has_errors(&self) -> bool {
        self.list.iter().any(|d| d.level == Level::Error)
    }

    /// All diagnostics, sorted by location so output is stable.
    pub fn into_sorted(mut self) -> Vec<Diagnostic> {
        self.list.sort();
        self.list.dedup();
        self.list
    }

    pub fn iter(&self) -> impl Iterator<Item = &Diagnostic> {
        self.list.iter()
    }
}
