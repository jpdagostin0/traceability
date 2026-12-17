//! Output of `print`, collected per request.

/// Lines a request may log before the rest is counted instead of kept.
const MAX_LINES: usize = 1000;
/// Longest line kept, in bytes.
const MAX_LINE: usize = 4096;

/// Lines printed by the script while one request runs.
#[derive(Debug, Default)]
pub struct Logs {
    lines: Vec<String>,
    dropped: usize,
}

impl Logs {
    /// Records one printed line, truncating floods.
    pub fn push(&mut self, mut line: String) {
        if self.lines.len() >= MAX_LINES {
            self.dropped += 1;
            return;
        }
        if line.len() > MAX_LINE {
            let mut end = MAX_LINE;
            while !line.is_char_boundary(end) {
                end -= 1;
            }
            line.truncate(end);
            line.push('…');
        }
        self.lines.push(line);
    }

    /// Hands out the lines logged so far and starts over.
    pub fn take(&mut self) -> Vec<String> {
        if self.dropped > 0 {
            self.lines.push(format!("… {} more lines", self.dropped));
            self.dropped = 0;
        }
        std::mem::take(&mut self.lines)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn caps_floods() {
        let mut logs = Logs::default();
        for i in 0..MAX_LINES + 5 {
            logs.push(i.to_string());
        }
        let lines = logs.take();
        assert_eq!(lines.len(), MAX_LINES + 1);
        assert_eq!(lines.last().unwrap(), "… 5 more lines");
        assert!(logs.take().is_empty());
    }

    #[test]
    fn truncates_long_lines_on_char_boundaries() {
        let mut logs = Logs::default();
        logs.push("é".repeat(MAX_LINE));
        let line = &logs.take()[0];
        assert!(line.len() <= MAX_LINE + '…'.len_utf8());
        assert!(line.ends_with('…'));
    }
}
