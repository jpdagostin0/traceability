//! Linear algebra backed by faer: solvers and decompositions.

use faer::Side;
use faer::linalg::solvers::{DenseSolveCore, PartialPivLu, Solve, SolveLstsq};
use mlua::{Lua, Table, Value};

use super::matrix::{Arg, M, Matrix, column, error, is_vector, size};
use crate::api::function;
use crate::config::as_number;

pub(super) fn square(name: &str, a: &M) -> mlua::Result<()> {
    if a.nrows() == a.ncols() {
        Ok(())
    } else {
        Err(error(
            name,
            format!("the matrix must be square, got {}", size(a)),
        ))
    }
}

fn eps_tolerance(a: &M, largest: f64) -> f64 {
    a.nrows().max(a.ncols()) as f64 * f64::EPSILON * largest
}

/// Fails when `U` has a pivot that is zero to working precision.
pub(super) fn check_lu(name: &str, lu: &PartialPivLu<f64>) -> mlua::Result<()> {
    let u = lu.U();
    let n = u.nrows().min(u.ncols());
    let largest = (0..n).map(|i| u[(i, i)].abs()).fold(0.0, f64::max);
    let tolerance = n as f64 * f64::EPSILON * largest;
    if n > 0 && (0..n).any(|i| u[(i, i)].abs() <= tolerance || u[(i, i)].is_nan()) {
        return Err(error(name, "the matrix is singular to working precision"));
    }
    Ok(())
}

/// `A \ B`: LU for square `A`, least squares (QR) for tall `A` and the
/// minimum-norm solution for wide `A`.
pub(super) fn solve_matrix(name: &str, a: &M, b: &M) -> mlua::Result<M> {
    if a.nrows() != b.nrows() {
        return Err(error(
            name,
            format!(
                "dimensions {} and {} do not agree (rows must match)",
                size(a),
                size(b)
            ),
        ));
    }
    if a.nrows() == a.ncols() {
        let lu = a.partial_piv_lu();
        check_lu(name, &lu)?;
        Ok(lu.solve(b))
    } else if a.nrows() > a.ncols() {
        let mut x = b.clone();
        a.col_piv_qr().solve_lstsq_in_place(x.as_mut());
        Ok(x.as_ref().subrows(0, a.ncols()).to_owned())
    } else {
        Ok(&pinv_of(name, a)? * b)
    }
}

fn svd_error(name: &str) -> mlua::Error {
    error(name, "the SVD did not converge")
}

fn pinv_of(name: &str, a: &M) -> mlua::Result<M> {
    if a.nrows() == 0 || a.ncols() == 0 {
        return Ok(M::zeros(a.ncols(), a.nrows()));
    }
    let svd = a.thin_svd().map_err(|_| svd_error(name))?;
    let s = svd.S().column_vector();
    let largest = s.iter().copied().fold(0.0, f64::max);
    let tolerance = eps_tolerance(a, largest);
    let (u, v) = (svd.U(), svd.V());
    Ok(M::from_fn(a.ncols(), a.nrows(), |i, j| {
        (0..s.nrows())
            .filter(|&k| s[k] > tolerance)
            .map(|k| v[(i, k)] * u[(j, k)] / s[k])
            .sum()
    }))
}

/// @brief Solves `A x = b` (MATLAB `A \ b`).
///
/// Square `A` uses an LU decomposition with partial pivoting and fails when
/// `A` is singular. A tall `A` gives the least-squares solution (QR with
/// column pivoting), a wide one the minimum-norm solution.
///
/// @lua mat.solve(A, b)
/// @lua A:solve(b)
/// @lua mat.mldivide(A, b)
/// @param A `Matrix|number|number[]|number[][]` Coefficients, `m x n`.
/// @param b `Matrix|number|number[]|number[][]` Right-hand sides, `m x k`.
/// @return `Matrix` `n x k`.
/// @code{.lua}
/// local x = mat{{2, 1}, {1, 3}}:solve{3, 5} -- { 0.8; 1.4 }
/// @endcode
fn solve(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    solve_matrix("mat.solve", &a.0, &b.0).map(Matrix)
}

/// @brief The inverse of a square matrix; fails when it is singular.
///
/// @lua mat.inv(A)
/// @lua A:inv()
/// @param A `Matrix|number|number[]|number[][]` Square matrix.
/// @return `Matrix`
fn inv(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    let a = a.0;
    square("mat.inv", &a)?;
    let lu = a.partial_piv_lu();
    check_lu("mat.inv", &lu)?;
    Ok(Matrix(lu.inverse()))
}

/// @brief Moore-Penrose pseudoinverse, from the SVD.
///
/// Singular values below `max(m, n) * eps * max(s)` count as zero.
///
/// @lua mat.pinv(A)
/// @lua A:pinv()
/// @param A `Matrix|number|number[]|number[][]` Any matrix, `m x n`.
/// @return `Matrix` `n x m`.
fn pinv(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    pinv_of("mat.pinv", &a.0).map(Matrix)
}

/// @brief Determinant of a square matrix.
///
/// @lua mat.det(A)
/// @lua A:det()
/// @param A `Matrix|number|number[]|number[][]` Square matrix.
/// @return `number`
fn det(_: &Lua, a: Arg) -> mlua::Result<f64> {
    square("mat.det", &a.0)?;
    Ok(if a.0.nrows() == 0 {
        1.0
    } else {
        a.0.determinant()
    })
}

/// @brief Sum of the diagonal.
///
/// @lua mat.trace(A)
/// @lua A:trace()
/// @param A `Matrix|number|number[]|number[][]` Any matrix.
/// @return `number`
fn trace(_: &Lua, a: Arg) -> mlua::Result<f64> {
    let a = a.0;
    Ok((0..a.nrows().min(a.ncols())).map(|i| a[(i, i)]).sum())
}

fn singular_values(name: &str, a: &M) -> mlua::Result<Vec<f64>> {
    if a.nrows() == 0 || a.ncols() == 0 {
        return Ok(Vec::new());
    }
    a.singular_values().map_err(|_| svd_error(name))
}

/// @brief Rank: the number of singular values above a tolerance.
///
/// @lua mat.rank(A, tol)
/// @lua A:rank(tol)
/// @param A `Matrix|number|number[]|number[][]` Any matrix.
/// @param tol `number?` Defaults to `max(m, n) * eps * max(s)`.
/// @return `integer`
fn rank(_: &Lua, (a, tol): (Arg, Option<f64>)) -> mlua::Result<usize> {
    let s = singular_values("mat.rank", &a.0)?;
    let largest = s.first().copied().unwrap_or(0.0);
    let tol = tol.unwrap_or_else(|| eps_tolerance(&a.0, largest));
    Ok(s.iter().filter(|&&x| x > tol).count())
}

/// @brief Condition number in the 2-norm, `max(s) / min(s)`.
///
/// @lua mat.cond(A)
/// @lua A:cond()
/// @param A `Matrix|number|number[]|number[][]` Any matrix.
/// @return `number` `inf` for a singular matrix.
fn cond(_: &Lua, a: Arg) -> mlua::Result<f64> {
    let s = singular_values("mat.cond", &a.0)?;
    match (s.first(), s.last()) {
        (Some(&hi), Some(&lo)) => Ok(if lo == 0.0 { f64::INFINITY } else { hi / lo }),
        _ => Ok(0.0),
    }
}

/// The `p` argument of `norm`: a number, `'inf'`, `'-inf'` or `'fro'`.
enum NormKind {
    P(f64),
    Fro,
}

fn norm_kind(p: &Value) -> mlua::Result<NormKind> {
    if p.is_nil() {
        return Ok(NormKind::P(2.0));
    }
    if let Some(p) = as_number(p) {
        return Ok(NormKind::P(p));
    }
    match p {
        Value::String(s) => match &*s.to_str()? {
            "fro" => Ok(NormKind::Fro),
            "inf" | "Inf" => Ok(NormKind::P(f64::INFINITY)),
            "-inf" | "-Inf" => Ok(NormKind::P(f64::NEG_INFINITY)),
            other => Err(error("mat.norm", format!("unknown norm '{other}'"))),
        },
        other => Err(error(
            "mat.norm",
            format!("p must be a number or 'fro', got {}", other.type_name()),
        )),
    }
}

/// @brief Vector or matrix norm.
///
/// Vectors: `p` = any number (`sum(abs(v)^p)^(1/p)`), `math.huge` or
/// `'inf'` (largest magnitude), `-math.huge` (smallest), `'fro'` (2-norm).
/// Matrices: `1` (largest column sum), `2` (largest singular value),
/// `math.huge` or `'inf'` (largest row sum), `'fro'` (Frobenius).
///
/// @lua mat.norm(A, p)
/// @lua A:norm(p)
/// @param A `Matrix|number|number[]|number[][]` Vector or matrix.
/// @param p `number|string?` Which norm, 2 by default.
/// @return `number`
fn norm(_: &Lua, (a, p): (Arg, Value)) -> mlua::Result<f64> {
    let a = a.0;
    let kind = norm_kind(&p)?;
    let values = super::matrix::elements(&a);
    let fro = || values.iter().map(|x| x * x).sum::<f64>().sqrt();
    if values.is_empty() {
        return Ok(0.0);
    }
    if is_vector(&a) {
        return Ok(match kind {
            NormKind::Fro => fro(),
            NormKind::P(p) if p == f64::INFINITY => {
                values.iter().fold(0.0, |m, x| f64::max(m, x.abs()))
            }
            NormKind::P(p) if p == f64::NEG_INFINITY => values
                .iter()
                .fold(f64::INFINITY, |m, x| f64::min(m, x.abs())),
            NormKind::P(2.0) => fro(),
            NormKind::P(p) => values
                .iter()
                .map(|x| x.abs().powf(p))
                .sum::<f64>()
                .powf(1.0 / p),
        });
    }
    match kind {
        NormKind::Fro => Ok(fro()),
        NormKind::P(1.0) => Ok((0..a.ncols())
            .map(|j| a.col_as_slice(j).iter().map(|x| x.abs()).sum::<f64>())
            .fold(0.0, f64::max)),
        NormKind::P(p) if p == f64::INFINITY => Ok((0..a.nrows())
            .map(|i| (0..a.ncols()).map(|j| a[(i, j)].abs()).sum::<f64>())
            .fold(0.0, f64::max)),
        NormKind::P(2.0) => Ok(singular_values("mat.norm", &a)?
            .first()
            .copied()
            .unwrap_or(0.0)),
        NormKind::P(p) => Err(error(
            "mat.norm",
            format!("matrix norms are 1, 2, inf and 'fro', got {p}"),
        )),
    }
}

/// @brief Dot product of two vectors of the same length.
///
/// @lua mat.dot(a, b)
/// @param a `Matrix|number|number[]|number[][]` Vector.
/// @param b `Matrix|number|number[]|number[][]` Vector.
/// @return `number`
fn dot(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<f64> {
    let (a, b) = (a.0, b.0);
    let (x, y) = (super::matrix::elements(&a), super::matrix::elements(&b));
    if !is_vector(&a) || !is_vector(&b) || x.len() != y.len() {
        return Err(error(
            "mat.dot",
            format!(
                "expected vectors of the same length, got {} and {}",
                size(&a),
                size(&b)
            ),
        ));
    }
    Ok(x.iter().zip(&y).map(|(x, y)| x * y).sum())
}

/// @brief Cross product of two 3-vectors, shaped like `a`.
///
/// @lua mat.cross(a, b)
/// @param a `Matrix|number|number[]|number[][]` 3-vector.
/// @param b `Matrix|number|number[]|number[][]` 3-vector.
/// @return `Matrix`
fn cross(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    let (a, b) = (a.0, b.0);
    let (x, y) = (super::matrix::elements(&a), super::matrix::elements(&b));
    if !is_vector(&a) || !is_vector(&b) || x.len() != 3 || y.len() != 3 {
        return Err(error(
            "mat.cross",
            format!("expected two 3-vectors, got {} and {}", size(&a), size(&b)),
        ));
    }
    let c = [
        x[1] * y[2] - x[2] * y[1],
        x[2] * y[0] - x[0] * y[2],
        x[0] * y[1] - x[1] * y[0],
    ];
    Ok(Matrix(super::matrix::shaped_like(&a, &c)))
}

/// @brief Kronecker product.
///
/// @lua mat.kron(A, B)
/// @lua A:kron(B)
/// @param A `Matrix|number|number[]|number[][]` `m x n`.
/// @param B `Matrix|number|number[]|number[][]` `p x q`.
/// @return `Matrix` `mp x nq`.
fn kron(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    Ok(Matrix(a.0.kron(&b.0)))
}

/// @brief LU decomposition with partial pivoting: `P * A = L * U`.
///
/// @lua mat.lu(A)
/// @lua A:lu()
/// @param A `Matrix|number|number[]|number[][]` `m x n`.
/// @return `Matrix` `L`, unit lower triangular, `m x min(m, n)`.
/// @return `Matrix` `U`, upper triangular, `min(m, n) x n`.
/// @return `Matrix` `P`, the row permutation, `m x m`.
/// @code{.lua}
/// local L, U, P = A:lu()
/// @endcode
fn lu(_: &Lua, a: Arg) -> mlua::Result<(Matrix, Matrix, Matrix)> {
    let a = a.0;
    let lu = a.partial_piv_lu();
    let (forward, _) = lu.P().arrays();
    let p = M::from_fn(a.nrows(), a.nrows(), |i, j| {
        if forward[i] == j { 1.0 } else { 0.0 }
    });
    Ok((
        Matrix(lu.L().to_owned()),
        Matrix(lu.U().to_owned()),
        Matrix(p),
    ))
}

fn economy(value: &Value) -> bool {
    match value {
        Value::String(s) => s.to_str().is_ok_and(|s| &*s == "econ"),
        other => as_number(other) == Some(0.0),
    }
}

/// @brief QR decomposition `A = Q * R`.
///
/// `Q` is orthogonal (`m x m`) and `R` upper triangular (`m x n`). With
/// `'econ'` (or `0`) and `m > n`, `Q` is `m x n` and `R` is `n x n`.
///
/// @lua mat.qr(A, mode)
/// @lua A:qr(mode)
/// @param A `Matrix|number|number[]|number[][]` `m x n`.
/// @param mode `string?` `'econ'` for the economy size.
/// @return `Matrix` `Q`.
/// @return `Matrix` `R`.
fn qr(_: &Lua, (a, mode): (Arg, Value)) -> mlua::Result<(Matrix, Matrix)> {
    let a = a.0;
    let qr = a.qr();
    if economy(&mode) {
        Ok((Matrix(qr.compute_thin_Q()), Matrix(qr.thin_R().to_owned())))
    } else {
        let r = qr.R();
        let full = M::from_fn(a.nrows(), a.ncols(), |i, j| {
            if i < r.nrows() { r[(i, j)] } else { 0.0 }
        });
        Ok((Matrix(qr.compute_Q()), Matrix(full)))
    }
}

/// @brief Cholesky factor: upper triangular `R` with `R' * R = A`.
///
/// Fails unless `A` is symmetric positive definite (only its lower
/// triangle is read).
///
/// @lua mat.chol(A)
/// @lua A:chol()
/// @param A `Matrix|number|number[]|number[][]` Symmetric positive definite matrix.
/// @return `Matrix` `R`.
fn chol(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    let a = a.0;
    square("mat.chol", &a)?;
    let llt = a
        .llt(Side::Lower)
        .map_err(|_| error("mat.chol", "the matrix must be positive definite"))?;
    Ok(Matrix(llt.L().transpose().to_owned()))
}

/// @brief Singular value decomposition `A = U * S * V'`.
///
/// `S` is `m x n` with the singular values on its diagonal in decreasing
/// order; the fourth result has them as a column vector. With `'econ'`
/// the factors are thin: `U` is `m x k`, `S` `k x k`, `V` `n x k` for
/// `k = min(m, n)`.
///
/// @lua mat.svd(A, mode)
/// @lua A:svd(mode)
/// @param A `Matrix|number|number[]|number[][]` `m x n`.
/// @param mode `string?` `'econ'` for the thin decomposition.
/// @return `Matrix` `U`.
/// @return `Matrix` `S`.
/// @return `Matrix` `V`.
/// @return `Matrix` `s`, the singular values.
/// @code{.lua}
/// local U, S, V, s = A:svd()
/// print(s) -- singular values
/// @endcode
fn svd(_: &Lua, (a, mode): (Arg, Value)) -> mlua::Result<(Matrix, Matrix, Matrix, Matrix)> {
    let a = a.0;
    let thin = economy(&mode);
    let svd = if thin { a.thin_svd() } else { a.svd() }.map_err(|_| svd_error("mat.svd"))?;
    let s: Vec<f64> = svd.S().column_vector().iter().copied().collect();
    let (rows, cols) = if thin {
        (s.len(), s.len())
    } else {
        (a.nrows(), a.ncols())
    };
    let big_s = M::from_fn(rows, cols, |i, j| if i == j { s[i] } else { 0.0 });
    Ok((
        Matrix(svd.U().to_owned()),
        Matrix(big_s),
        Matrix(svd.V().to_owned()),
        Matrix(column(&s)),
    ))
}

fn is_symmetric(a: &M) -> bool {
    let largest = super::matrix::elements(a)
        .iter()
        .fold(0.0, |m, x| f64::max(m, x.abs()));
    let tolerance = 1e-12 * largest;
    (0..a.nrows()).all(|i| (0..i).all(|j| (a[(i, j)] - a[(j, i)]).abs() <= tolerance))
}

/// @brief Eigenvalues and eigenvectors.
///
/// For a symmetric `A` (to `1e-12` relative): the real eigenvalues in
/// increasing order as a column `d` and the orthonormal eigenvectors as the
/// columns of `V`, so `A * V = V * diag(d)`. For any other square `A` the
/// eigenvalues may be complex: the results are their real parts, imaginary
/// parts (columns), then the real and imaginary parts of the eigenvectors;
/// a symmetric `A` has zero imaginary parts.
///
/// @lua mat.eig(A)
/// @lua A:eig()
/// @param A `Matrix|number|number[]|number[][]` Square matrix.
/// @return `Matrix` `d`, eigenvalues (real parts).
/// @return `Matrix` `V`, eigenvectors as columns (real parts).
/// @return `Matrix` Imaginary parts of the eigenvalues.
/// @return `Matrix` Imaginary parts of the eigenvectors.
/// @code{.lua}
/// local d, V = mat{{2, 1}, {1, 2}}:eig() -- d = { 1; 3 }
/// local re, V, im = mat{{0, -1}, {1, 0}}:eig() -- im = { 1; -1 }
/// @endcode
fn eig(_: &Lua, a: Arg) -> mlua::Result<(Matrix, Matrix, Matrix, Matrix)> {
    let a = a.0;
    square("mat.eig", &a)?;
    let n = a.nrows();
    let failed = |_| error("mat.eig", "the eigendecomposition did not converge");
    if is_symmetric(&a) {
        let evd = a.self_adjoint_eigen(Side::Lower).map_err(failed)?;
        let d: Vec<f64> = evd.S().column_vector().iter().copied().collect();
        return Ok((
            Matrix(column(&d)),
            Matrix(evd.U().to_owned()),
            Matrix(M::zeros(n, 1)),
            Matrix(M::zeros(n, n)),
        ));
    }
    let evd = faer::linalg::solvers::Eigen::new_from_real(a.as_ref()).map_err(failed)?;
    let s = evd.S().column_vector();
    let u = evd.U();
    Ok((
        Matrix(M::from_fn(n, 1, |i, _| s[i].re)),
        Matrix(M::from_fn(n, n, |i, j| u[(i, j)].re)),
        Matrix(M::from_fn(n, 1, |i, _| s[i].im)),
        Matrix(M::from_fn(n, n, |i, j| u[(i, j)].im)),
    ))
}

/// Right (`V`) or left (`U`) singular vectors past the rank.
fn subspace(name: &str, a: &M, null: bool) -> mlua::Result<M> {
    if a.nrows() == 0 || a.ncols() == 0 {
        return Ok(M::zeros(if null { a.ncols() } else { a.nrows() }, 0));
    }
    let svd = a.svd().map_err(|_| svd_error(name))?;
    let s = svd.S().column_vector();
    let largest = s.iter().copied().fold(0.0, f64::max);
    let tolerance = eps_tolerance(a, largest);
    let r = s.iter().filter(|&&x| x > tolerance).count();
    Ok(if null {
        let v = svd.V();
        v.subcols(r, v.ncols() - r).to_owned()
    } else {
        svd.U().subcols(0, r).to_owned()
    })
}

/// @brief Orthonormal basis of the null space: `A * Z` is zero.
///
/// @lua mat.null(A)
/// @lua A:null()
/// @param A `Matrix|number|number[]|number[][]` `m x n`.
/// @return `Matrix` `n x (n - rank)`.
fn null(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    subspace("mat.null", &a.0, true).map(Matrix)
}

/// @brief Orthonormal basis of the range (column space).
///
/// @lua mat.orth(A)
/// @lua A:orth()
/// @param A `Matrix|number|number[]|number[][]` `m x n`.
/// @return `Matrix` `m x rank`.
fn orth(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    subspace("mat.orth", &a.0, false).map(Matrix)
}

/// @brief Matrix exponential.
///
/// Scaling and squaring with a degree 6 Padé approximant, like MATLAB's
/// `expm` before 2009.
///
/// @lua mat.expm(A)
/// @lua A:expm()
/// @param A `Matrix|number|number[]|number[][]` Square matrix.
/// @return `Matrix`
fn expm(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    let a = a.0;
    square("mat.expm", &a)?;
    let n = a.nrows();
    let inf_norm = (0..n)
        .map(|i| (0..n).map(|j| a[(i, j)].abs()).sum::<f64>())
        .fold(0.0, f64::max);
    if !inf_norm.is_finite() {
        return Err(error("mat.expm", "the matrix must be finite"));
    }
    let squarings = if inf_norm > 0.5 {
        (inf_norm / 0.5).log2().ceil() as i32
    } else {
        0
    };
    let scaled = &a * faer::Scale(0.5f64.powi(squarings));
    let q = 6;
    let mut c = 1.0;
    let mut x = M::identity(n, n);
    let mut numerator = M::identity(n, n);
    let mut denominator = M::identity(n, n);
    for k in 1..=q {
        c *= f64::from(q - k + 1) / f64::from(k * (2 * q - k + 1));
        x = &scaled * &x;
        numerator += &x * faer::Scale(c);
        let sign = if k % 2 == 0 { c } else { -c };
        denominator += &x * faer::Scale(sign);
    }
    let mut e = denominator.partial_piv_lu().solve(&numerator);
    for _ in 0..squarings {
        e = &e * &e;
    }
    Ok(Matrix(e))
}

pub(super) fn register(lua: &Lua, t: &Table) -> mlua::Result<()> {
    t.raw_set("solve", function(lua, "mat.solve", solve)?)?;
    t.raw_set("mldivide", function(lua, "mat.mldivide", solve)?)?;
    t.raw_set("inv", function(lua, "mat.inv", inv)?)?;
    t.raw_set("pinv", function(lua, "mat.pinv", pinv)?)?;
    t.raw_set("det", function(lua, "mat.det", det)?)?;
    t.raw_set("trace", function(lua, "mat.trace", trace)?)?;
    t.raw_set("rank", function(lua, "mat.rank", rank)?)?;
    t.raw_set("cond", function(lua, "mat.cond", cond)?)?;
    t.raw_set("norm", function(lua, "mat.norm", norm)?)?;
    t.raw_set("dot", function(lua, "mat.dot", dot)?)?;
    t.raw_set("cross", function(lua, "mat.cross", cross)?)?;
    t.raw_set("kron", function(lua, "mat.kron", kron)?)?;
    t.raw_set("lu", function(lua, "mat.lu", lu)?)?;
    t.raw_set("qr", function(lua, "mat.qr", qr)?)?;
    t.raw_set("chol", function(lua, "mat.chol", chol)?)?;
    t.raw_set("svd", function(lua, "mat.svd", svd)?)?;
    t.raw_set("eig", function(lua, "mat.eig", eig)?)?;
    t.raw_set("null", function(lua, "mat.null", null)?)?;
    t.raw_set("orth", function(lua, "mat.orth", orth)?)?;
    t.raw_set("expm", function(lua, "mat.expm", expm)?)?;
    Ok(())
}
