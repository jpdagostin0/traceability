//! The project's uploaded files, as scripts see them through `require` and
//! `pipeline.fs`.

use std::collections::BTreeMap;

/// Read-only files keyed by normalised path (`data/points.csv`).
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Files {
    entries: BTreeMap<String, Vec<u8>>,
}

impl Files {
    /// No files.
    pub fn new() -> Files {
        Files::default()
    }

    /// Adds or replaces a file. Returns an error for a path that leaves the
    /// project (`..`) or names no file.
    pub fn insert(&mut self, path: &str, data: impl Into<Vec<u8>>) -> Result<(), String> {
        let path = normalize(path)?;
        if path.is_empty() {
            return Err("empty file path".to_owned());
        }
        self.entries.insert(path, data.into());
        Ok(())
    }

    /// The contents of the file at `path`, if any.
    pub fn get(&self, path: &str) -> Option<&[u8]> {
        let path = normalize(path).ok()?;
        self.entries.get(&path).map(Vec::as_slice)
    }

    /// Sorted paths of the files under `dir`; every file when `dir` is empty.
    pub fn list(&self, dir: &str) -> Result<Vec<&str>, String> {
        let dir = normalize(dir)?;
        let prefix = if dir.is_empty() {
            String::new()
        } else {
            format!("{dir}/")
        };
        Ok(self
            .entries
            .keys()
            .filter(|path| path.starts_with(&prefix))
            .map(String::as_str)
            .collect())
    }

    /// Number of files.
    pub fn len(&self) -> usize {
        self.entries.len()
    }

    /// Whether there are no files.
    pub fn is_empty(&self) -> bool {
        self.entries.is_empty()
    }
}

/// `./a//b/` -> `a/b`: no leading `./` or `/`, no empty or `.` segments.
/// Paths with a `..` segment are rejected.
pub fn normalize(path: &str) -> Result<String, String> {
    let mut parts = Vec::new();
    for part in path.split(['/', '\\']) {
        match part {
            "" | "." => {}
            ".." => return Err(format!("'..' is not allowed in file paths: '{path}'")),
            part => parts.push(part),
        }
    }
    Ok(parts.join("/"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn normalizes_paths() {
        assert_eq!(normalize("./a/b.lua").unwrap(), "a/b.lua");
        assert_eq!(normalize("/a//b/").unwrap(), "a/b");
        assert_eq!(normalize("").unwrap(), "");
        assert!(normalize("a/../b").is_err());
    }

    #[test]
    fn lists_sorted_paths_under_a_folder() {
        let mut files = Files::new();
        for path in ["z.txt", "data/b.csv", "data/a.csv", "database.txt"] {
            files.insert(path, b"x".to_vec()).unwrap();
        }
        assert_eq!(
            files.list("").unwrap(),
            ["data/a.csv", "data/b.csv", "database.txt", "z.txt"]
        );
        assert_eq!(files.list("./data/").unwrap(), ["data/a.csv", "data/b.csv"]);
        assert_eq!(files.get("/data/a.csv"), Some(&b"x"[..]));
    }
}
