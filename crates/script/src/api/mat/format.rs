//! `tostring(A)`: columns aligned like MATLAB's `format short`.

use super::matrix::M;

/// Most rows and columns printed; larger matrices show their corners.
const MAX_ROWS: usize = 20;
const MAX_COLS: usize = 10;

/// Indices to print, `None` marking the elided middle.
fn shown(n: usize, max: usize) -> Vec<Option<usize>> {
    if n <= max {
        return (0..n).map(Some).collect();
    }
    let half = max / 2;
    (0..half)
        .map(Some)
        .chain([None])
        .chain((n - half..n).map(Some))
        .collect()
}

fn special(x: f64) -> Option<String> {
    if x.is_nan() {
        Some("NaN".to_owned())
    } else if x.is_infinite() {
        Some(if x > 0.0 { "Inf" } else { "-Inf" }.to_owned())
    } else {
        None
    }
}

/// The matrix as text, one line per row.
pub(super) fn format(a: &M) -> String {
    let (m, n) = (a.nrows(), a.ncols());
    if m == 0 || n == 0 {
        return format!("[] ({m}x{n})");
    }
    let rows = shown(m, MAX_ROWS);
    let cols = shown(n, MAX_COLS);
    let finite: Vec<f64> = rows
        .iter()
        .flatten()
        .flat_map(|&i| cols.iter().flatten().map(move |&j| (i, j)))
        .map(|at| a[at])
        .filter(|x| x.is_finite())
        .collect();
    let largest = finite.iter().fold(0.0, |m, x| f64::max(m, x.abs()));
    let integers = finite.iter().all(|x| x.fract() == 0.0) && largest < 1e10;
    let exponent = if !integers && largest > 0.0 && !(1e-3..1e5).contains(&largest) {
        Some(largest.log10().floor() as i32)
    } else {
        None
    };
    let scale = exponent.map_or(1.0, |e| 10f64.powi(e));
    let cell = |x: f64| {
        special(x).unwrap_or_else(|| {
            if integers {
                format!("{}", x as i64)
            } else {
                let s = format!("{:.4}", x / scale);
                // No "-0.0000" for tiny negatives.
                if s.trim_start_matches('-')
                    .chars()
                    .all(|c| c == '0' || c == '.')
                {
                    s.trim_start_matches('-').to_owned()
                } else {
                    s
                }
            }
        })
    };
    if m == 1 && n == 1 {
        let x = a[(0, 0)];
        return match exponent {
            Some(_) => format!("{x:e}"),
            None => cell(x),
        };
    }
    let grid: Vec<Vec<String>> = rows
        .iter()
        .map(|row| {
            cols.iter()
                .map(|col| match (row, col) {
                    (Some(i), Some(j)) => cell(a[(*i, *j)]),
                    (None, Some(_)) => ":".to_owned(),
                    (_, None) => "...".to_owned(),
                })
                .collect()
        })
        .collect();
    let width = grid.iter().flatten().map(String::len).max().unwrap_or(0);
    let mut out = String::new();
    if let Some(e) = exponent {
        out.push_str(&format!(
            "  1.0e{}{:02} *\n\n",
            if e < 0 { '-' } else { '+' },
            e.abs()
        ));
    }
    let lines: Vec<String> = grid
        .iter()
        .map(|row| {
            row.iter()
                .map(|c| format!("   {c:>width$}"))
                .collect::<String>()
        })
        .collect();
    out.push_str(&lines.join("\n"));
    if m > MAX_ROWS || n > MAX_COLS {
        out.push_str(&format!("\n  ({m}x{n})"));
    }
    out
}
