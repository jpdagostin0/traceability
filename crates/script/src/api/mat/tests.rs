use mlua::{Lua, StdLib, Value};

/// Helpers the test chunks share.
const PRELUDE: &str = r#"
function near(a, b, tol)
  tol = tol or 1e-9
  if type(a) == 'number' and type(b) == 'number' then
    return math.abs(a - b) <= tol
  end
  return mat.equals(mat.new(a), mat.new(b), tol)
end
function check(cond, ...)
  if not cond then error(table.concat({ ... }, ' '), 2) end
end
"#;

fn state() -> Lua {
    let lua = Lua::new_with(
        StdLib::TABLE | StdLib::STRING | StdLib::MATH,
        mlua::LuaOptions::default(),
    )
    .unwrap();
    lua.globals()
        .set("mat", super::create(&lua).unwrap())
        .unwrap();
    lua.load(PRELUDE).exec().unwrap();
    lua
}

/// Runs `code`, failing the test with Lua's message.
fn run(code: &str) {
    let lua = state();
    if let Err(e) = lua.load(code).set_name("=test").exec() {
        panic!("{e}");
    }
}

fn eval(code: &str) -> Value {
    state().load(code).eval().unwrap()
}

fn string(code: &str) -> String {
    state().load(code).eval::<String>().unwrap()
}

/// The message of the error `code` raises.
fn error(code: &str) -> String {
    match state().load(code).exec() {
        Ok(()) => panic!("expected an error from {code}"),
        Err(e) => e.to_string(),
    }
}

#[test]
fn constructs_from_tables() {
    run(r#"
      local A = mat{{1, 2}, {3, 4}}
      check(A:rows() == 2 and A:cols() == 2)
      check(A:get(2, 1) == 3)
      local v = mat{1, 2, 3}
      local m, n = v:size()
      check(m == 3 and n == 1, 'column vector')
      check(mat.new(A) == A, 'copy')
      local B = mat{{A, mat{5, 6}}}
      check(B:cols() == 3 and B:get(2, 3) == 6, 'horizontal blocks')
      local C = mat{A, {7, 8}}
      check(C:rows() == 3 and C:get(3, 2) == 8, 'stacked')
      check(mat{}:isempty())
      check(mat.zeros(2, 3):numel() == 6 and #mat.ones(3) == 9)
      check(mat.eye(3) == mat{{1, 0, 0}, {0, 1, 0}, {0, 0, 1}})
      check(mat.diag{1, 2}:get(2, 2) == 2 and mat.diag(mat.magic(3)) == mat{8, 5, 2})
      check(mat.diag({1, 2}, 1):rows() == 3 and mat.diag({1, 2}, 1):get(1, 2) == 1)
      check(near(mat.linspace(0, 1, 5), {{0, 0.25, 0.5, 0.75, 1}}))
      check(mat.range(1, 4) == mat{{1, 2, 3, 4}})
      check(mat.range(0, 0.1, 1):numel() == 11, 'tolerates rounding')
      check(mat.range(5, 1):isempty())
      check(mat.colon(3, -1, 1) == mat{{3, 2, 1}})
      check(mat.repmat({{1, 2}}, 2, 2) == mat{{1, 2, 1, 2}, {1, 2, 1, 2}})
      check(mat.reshape(mat.range(1, 6), 2, 3) == mat{{1, 3, 5}, {2, 4, 6}})
      check(mat.horzcat(1, 2, 3) == mat{{1, 2, 3}} and mat.vertcat(1, 2) == mat{1, 2})
      check(A:hcat(A):cols() == 4 and A:vcat(A):rows() == 4)
      local X, Y = mat.meshgrid({1, 2, 3}, {4, 5})
      check(X == mat{{1, 2, 3}, {1, 2, 3}} and Y == mat{{4, 4, 4}, {5, 5, 5}})
      check(mat.fromPoints({1, 2, 3, 4, 5, 6}) == mat{{1, 2}, {3, 4}, {5, 6}})
      check(mat.fromPoints({1, 2, 3, 4, 5, 6}, 3):rows() == 2)
      check(mat.fromPoints({{1, 2, 3}, {4, 5, 6}}):cols() == 3)
    "#);
}

#[test]
fn magic_squares_match_matlab() {
    run(r#"
      check(mat.magic(3) == mat{{8, 1, 6}, {3, 5, 7}, {4, 9, 2}})
      check(mat.magic(4) == mat{{16, 2, 3, 13}, {5, 11, 10, 8}, {9, 7, 6, 12}, {4, 14, 15, 1}})
      check(mat.magic(6):row(1) == mat{{35, 1, 6, 26, 19, 24}}, 'singly even like MATLAB')
      for n = 3, 10 do
        local M = mat.magic(n)
        local s = n * (n * n + 1) / 2
        check(M:sum() == s * mat.ones(1, n), 'columns', n)
        check(M:sum(2) == s * mat.ones(n, 1), 'rows', n)
        check(M:trace() == s and M:fliplr():trace() == s, 'diagonals', n)
        check(M:unique() == mat.range(1, n * n).T, 'entries', n)
      end
    "#);
}

#[test]
fn random_numbers_are_seeded() {
    run(r#"
      local a = mat.rand(3)
      check(a:max():max() < 1 and a:min():min() >= 0)
      mat.seed(7)
      local b = mat.rand(2, 3)
      mat.seed(7)
      check(mat.rand(2, 3) == b, 'reseeding repeats')
      check(type(mat.rand()) == 'number')
      mat.seed(1)
      local n = mat.randn(1, 20000)
      check(math.abs(n:mean()) < 0.05 and math.abs(n:std() - 1) < 0.05)
    "#);
    // Every load starts from the same seed.
    let first = string("return tostring(mat.rand(2))");
    assert_eq!(first, string("return tostring(mat.rand(2))"));
}

#[test]
fn indexes_and_slices() {
    run(r#"
      local A = mat.magic(4)
      check(A(2, 3) == 10 and A:get(2, 3) == 10)
      check(A[2] == 5 and A(2) == 5 and A:get(5) == 2, 'linear, column-major')
      check(A:row(2) == mat{{5, 11, 10, 8}} and A:col(1) == mat{16, 5, 9, 4})
      check(A:sub(mat.range(2, 3), ':') == mat{{5, 11, 10, 8}, {9, 7, 6, 12}})
      check(A(':', {1, 4}) == mat{{16, 13}, {5, 8}, {9, 12}, {4, 1}})
      check(A:sub(':', A:cols()) == mat{13, 8, 12, 1}, 'end')
      check(A:sub({1, 2, 3}) == mat{16, 5, 9}, 'linear list')
      local B = A:copy()
      B:set(1, 1, 0)
      check(A:get(1, 1) == 16 and B:get(1, 1) == 0, 'copies are independent')
      local C = A
      C:set(1, 1, -1)
      check(A:get(1, 1) == -1, 'assignment shares')
      B[16] = 99
      check(B:get(4, 4) == 99)
      B:set(3, 42)
      check(B:get(3, 1) == 42)
      B:setsub(1, ':', 0)
      check(B:row(1) == mat.zeros(1, 4))
      B:setsub({1, 2}, {1, 2}, mat.eye(2))
      check(B:sub({1, 2}, {1, 2}) == mat.eye(2))
      B:setsub({1, 2}, mat{7, 8})
      check(B[1] == 7 and B[2] == 8)
      check(A.T == A:t() and A:transpose():get(1, 2) == A:get(2, 1))
      local m, n = mat.size(mat.zeros(2, 5))
      check(m == 2 and n == 5 and mat.size(mat.zeros(2, 5), 2) == 5)
      check(mat.length(mat.zeros(2, 5)) == 5 and mat.length(mat.zeros(0, 5)) == 0)
      local t = mat{{1, 2}, {3, 4}}:totable()
      check(t[2][1] == 3 and #t == 2)
      local l = mat{{1, 2, 3}}:tolist()
      check(#l == 3 and l[3] == 3)
      local p = mat{{1, 2}, {3, 4}}:points()
      check(p[1] == 1 and p[2] == 2 and p[3] == 3)
      check(A:equals(A + 1e-12, 1e-9) and not A:equals(A + 1))
      check(not A:equals(A:sub(1, ':')))
    "#);
}

#[test]
fn index_errors_name_sizes() {
    let cases = [
        (
            "local A = mat.zeros(3, 3); return A:get(4, 1)",
            "mat.get: row index 4 is out of range for 3x3 (1 to 3)",
        ),
        (
            "return mat.zeros(2)[5]",
            "index 5 is out of range for 2x2 (1 to 4)",
        ),
        ("return mat.zeros(2)(1, 1.5)", "column index 1.5"),
        (
            "local A = mat.zeros(3); A:setsub({1, 2}, ':', mat.ones(2))",
            "cannot assign 2x2 to a 2x3 selection",
        ),
        (
            "return mat{{1, 2}, {3}}",
            "dimensions 1x2 and 1x1 are not consistent",
        ),
        (
            "return mat.reshape(mat.zeros(2, 3), 4, 2)",
            "cannot reshape 2x3 (6 elements) into 4x2",
        ),
        (
            "return mat{{1, 2}}:tolist() and mat.eye(2):tolist()",
            "expected a vector, got 2x2",
        ),
        ("return mat.zeros(1e5, 1e5)", "too large"),
    ];
    for (code, message) in cases {
        let e = error(code);
        assert!(e.contains(message), "{code}: {e}");
    }
}

#[test]
fn operators_follow_matlab() {
    run(r#"
      local A = mat{{1, 2}, {3, 4}}
      local B = mat{{5, 6}, {7, 8}}
      check(A + B == mat{{6, 8}, {10, 12}} and A - 1 == mat{{0, 1}, {2, 3}})
      check(1 - A == -(A - 1), 'scalar on the left, unary minus')
      check(A * B == mat{{19, 22}, {43, 50}}, 'matrix product')
      check(2 * A == A + A and A * 2 == A + A)
      check(A + mat{{10, 20}} == mat{{11, 22}, {13, 24}}, 'implicit expansion')
      check(A + mat{10, 20} == mat{{11, 12}, {23, 24}})
      check(near(A / B * B, A, 1e-12), 'right division')
      check(A / 2 == mat{{0.5, 1}, {1.5, 2}})
      check(A ^ 2 == A * A and A ^ 0 == mat.eye(2))
      check(near(A ^ -1, A:inv(), 1e-12))
      check(A % 3 == mat{{1, 2}, {0, 1}} and mat.mod(-1, 3) == mat{2} and mat.rem(-1, 3) == mat{-1})
      check(A:emul(B) == mat{{5, 12}, {21, 32}} and A:ediv(A) == mat.ones(2))
      check(A:epow(2) == mat{{1, 4}, {9, 16}})
      check(A == mat{{1, 2}, {3, 4}} and A ~= B)
      check(mat.map(A, function(x, i, j) return x * 10 + i + j end) == mat{{12, 23}, {33, 44}})
      check(mat.sqrt(4) == 2 and mat.abs(mat{-1, 2}) == mat{1, 2})
      check(near(mat.atan2(1, 1), {math.pi / 4}))
      check(mat.round(mat{0.5, -0.5, 1.4}) == mat{1, -1, 1})
      check(mat.sign(mat{-3, 0, 2}) == mat{-1, 0, 1} and mat.fix(-2.5) == -2)
      check(near(mat.exp(mat.log(mat{1, 2, 3})), {1, 2, 3}, 1e-12))
      check(mat.max(A, 2.5) == mat{{2.5, 2.5}, {3, 4}} and mat.min(A, B) == A)
      check(mat.plus(A, 1) == A + 1 and mat.minus(A, 1) == A - 1 and mat.mul(A, B) == A * B)
    "#);
}

#[test]
fn operator_errors_name_sizes() {
    let cases = [
        (
            "return mat.ones(3, 2) * mat.ones(3, 2)",
            "mat.mul: inner dimensions 3x2 and 3x2 do not agree",
        ),
        (
            "return mat.ones(3, 2) + mat.ones(2, 3)",
            "mat.plus: sizes 3x2 and 2x3 are not compatible",
        ),
        (
            "return mat.ones(2, 3) ^ 2",
            "mat.mpower: the matrix must be square, got 2x3",
        ),
        ("return mat.eye(2) ^ 0.5", "exponent must be an integer"),
        (
            "return mat.ones(2, 3) / mat.ones(2, 2)",
            "mat.div: dimensions 2x3 and 2x2 do not agree",
        ),
        ("return mat.ones(2) + 'x'", "Matrix"),
    ];
    for (code, message) in cases {
        let e = error(code);
        assert!(e.contains(message), "{code}: {e}");
    }
}

#[test]
fn reduces_along_dimensions() {
    run(r#"
      local A = mat{{1, 2, 3}, {4, 5, 6}}
      check(A:sum() == mat{{5, 7, 9}} and A:sum(2) == mat{6, 15})
      check(A:sum():sum() == 21 and mat.sum{1, 2, 3} == 6 and mat.sum(mat{{1, 2, 3}}) == 6)
      check(mat.sum(mat.zeros(0, 0)) == 0)
      check(A:prod() == mat{{4, 10, 18}} and A:prod(2) == mat{6, 120})
      check(A:mean() == mat{{2.5, 3.5, 4.5}} and A:mean(2) == mat{2, 5})
      check(mat.median{3, 1, 2} == 2 and mat.median{4, 1, 2, 3} == 2.5)
      check(near(mat.var{1, 2, 3, 4}, 5 / 3) and near(mat.var({1, 2, 3, 4}, 1), 1.25))
      check(near(mat.std(A), {{math.sqrt(4.5), math.sqrt(4.5), math.sqrt(4.5)}}))
      check(mat.std(A, 0, 2) == mat{1, 1})
      local m, i = A:max()
      check(m == mat{{4, 5, 6}} and i == mat{{2, 2, 2}})
      m, i = A:max(nil, 2)
      check(m == mat{3, 6} and i == mat{3, 3})
      m, i = mat{3, 9, 4}:min()
      check(m == 3 and i == 1)
      m, i = mat{3, 9, 4}:max()
      check(m == 9 and i == 2)
      check(A:cumsum() == mat{{1, 2, 3}, {5, 7, 9}} and A:cumsum(2) == mat{{1, 3, 6}, {4, 9, 15}})
      check(mat{{1, 2, 3}}:cumprod() == mat{{1, 2, 6}})
      check(mat.any{0, 0, 1} == true and mat.all{0, 1} == false)
      check(mat.any(mat{{0, 1}, {0, 0}}) == mat{{0, 1}} and mat.all(mat.ones(2), 2) == mat{1, 1})
    "#);
    assert!(error("return mat.sum(mat.ones(2), 3)").contains("mat.sum: dim must be 1 or 2, got 3"));
}

#[test]
fn norms_and_products() {
    run(r#"
      local v = mat{3, 4}
      check(v:norm() == 5 and v:norm(1) == 7 and v:norm(math.huge) == 4 and v:norm('inf') == 4)
      check(near(v:norm(3), (27 + 64) ^ (1 / 3)))
      local A = mat{{1, -2}, {3, 4}}
      check(A:norm(1) == 6 and A:norm('inf') == 7 and near(A:norm('fro'), math.sqrt(30)))
      local _, _, _, s = A:svd()
      check(near(A:norm(2), s[1], 1e-12))
      check(mat.dot({1, 2, 3}, {4, 5, 6}) == 32)
      check(mat.cross({1, 0, 0}, {0, 1, 0}) == mat{0, 0, 1})
      check(mat{{1, 0, 0}}:cross{0, 1, 0} == mat{{0, 0, 1}}, 'keeps the shape of a')
      check(mat.trace(mat.magic(3)) == 15)
      check(mat.kron(mat.eye(2), mat{{1, 2}}) == mat{{1, 2, 0, 0}, {0, 0, 1, 2}})
    "#);
    assert!(
        error("return mat.dot({1, 2}, {1, 2, 3})")
            .contains("expected vectors of the same length, got 2x1 and 3x1")
    );
}

#[test]
fn solves_and_inverts() {
    run(r#"
      local A = mat{{4, -2, 1}, {-2, 4, -2}, {1, -2, 4}}
      check(near(A:inv() * A, mat.eye(3), 1e-12), 'inv * A = I')
      check(near(A:det(), 36, 1e-9))
      check(near(mat.det(mat.magic(3)), -360, 1e-9))
      local b = mat{11, -16, 17}
      local x = A:solve(b)
      check(near(A * x, b, 1e-12), 'solve')
      check(near(mat.mldivide(A, b), x, 1e-12))
      check(near(mat{{2, 1}, {1, 3}}:solve{3, 5}, {0.8, 1.4}, 1e-12))
      -- Least squares: the line through three points.
      local M = mat{{1, 0}, {1, 1}, {1, 2}}
      check(near(M:solve{1, 2, 4}, {5 / 6, 1.5}, 1e-12), 'least squares')
      -- Minimum norm for a wide system.
      check(near(mat{{1, 1}}:solve(2), {1, 1}, 1e-12))
      check(near(mat.pinv(M), (M.T * M):inv() * M.T, 1e-12), 'pinv')
      check(mat.rank(mat.magic(4)) == 3 and mat.rank(mat.eye(3)) == 3)
      check(near(mat.cond(mat.diag{1, 10}), 10, 1e-12) and mat.cond(mat{{1, 1}, {1, 1}}) > 1e15)
    "#);
    let cases = [
        (
            "return mat{{1, 2}, {2, 4}}:inv()",
            "mat.inv: the matrix is singular",
        ),
        (
            "return mat.solve(mat.ones(2), {1, 2, 3})",
            "mat.solve: dimensions 2x2 and 3x1 do not agree",
        ),
        (
            "return mat.det(mat.ones(2, 3))",
            "mat.det: the matrix must be square, got 2x3",
        ),
    ];
    for (code, message) in cases {
        let e = error(code);
        assert!(e.contains(message), "{code}: {e}");
    }
}

#[test]
fn decomposes() {
    run(r#"
      local A = mat{{1, 2, 0}, {3, 4, 4}, {5, 6, 3}}
      local L, U, P = A:lu()
      check(near(P * A, L * U, 1e-12), 'P A = L U')
      check(P:get(1, 3) == 1, 'pivots the largest first')
      check(L:get(1, 2) == 0 and U:get(2, 1) == 0 and L:get(1, 1) == 1)

      local T = mat{{1, 2}, {3, 4}, {5, 6}}
      local Q, R = T:qr()
      check(Q:rows() == 3 and Q:cols() == 3 and R:rows() == 3 and R:cols() == 2)
      check(near(Q * R, T, 1e-12) and near(Q.T * Q, mat.eye(3), 1e-12), 'qr')
      check(R:get(2, 1) == 0 and R:get(3, 2) == 0)
      local q, r = T:qr('econ')
      check(q:cols() == 2 and r:rows() == 2 and near(q * r, T, 1e-12))

      local S = mat{{4, 2}, {2, 3}}
      local C = S:chol()
      check(near(C.T * C, S, 1e-12) and C:get(2, 1) == 0, 'chol is upper')

      local U2, S2, V2, s = T:svd()
      check(S2:rows() == 3 and S2:cols() == 2 and near(U2 * S2 * V2.T, T, 1e-12), 'svd')
      check(s[1] >= s[2] and near(s, S2:diag(), 0))
      local u, sv, v = T:svd('econ')
      check(u:cols() == 2 and near(u * sv * v.T, T, 1e-12))

      local d, V = mat{{2, 1}, {1, 2}}:eig()
      check(near(d, {1, 3}, 1e-12), 'symmetric eigenvalues ascend')
      check(near(mat{{2, 1}, {1, 2}} * V, V * mat.diag(d), 1e-12))
      check(near(V.T * V, mat.eye(2), 1e-12))
      local re, _, im = mat{{0, -1}, {1, 0}}:eig()
      check(near(re, {0, 0}, 1e-12) and near(mat.sort(im), {-1, 1}, 1e-12), 'rotation')
      local g = mat{{2, 0}, {1, 3}}
      local gr, gv = g:eig()
      check(near(mat.sort(gr), {2, 3}, 1e-12))
      check(near(g * gv, gv * mat.diag(gr), 1e-12), 'general, real eigenvalues')

      local N = mat.null(mat{{1, 1}, {1, 1}})
      check(N:cols() == 1 and near(mat{{1, 1}, {1, 1}} * N, {0, 0}, 1e-12))
      local O = mat.orth(mat{{1, 1}, {1, 1}})
      check(O:cols() == 1 and near(math.abs(O[1]), math.sqrt(0.5), 1e-12))
      check(near(mat.expm(mat.zeros(2)), mat.eye(2)))
      check(near(mat.expm(mat{{0, 1}, {-1, 0}}), {{math.cos(1), math.sin(1)}, {-math.sin(1), math.cos(1)}}, 1e-12))
      check(near(mat.expm(mat.diag{1, 2}), mat.diag{math.exp(1), math.exp(2)}, 1e-12))
      check(near(mat.expm(mat.diag{5, 0}):get(1, 1), math.exp(5), 1e-9))
    "#);
    assert!(
        error("return mat{{1, 2}, {2, 1}}:chol()")
            .contains("mat.chol: the matrix must be positive definite")
    );
}

#[test]
fn utilities() {
    run(r#"
      check(mat.find{0, 3, 0, 4} == mat{2, 4} and mat.find(mat{{0, 1, 1}}) == mat{{2, 3}})
      check(mat.find({1, 1, 1}, 2) == mat{1, 2})
      local s, i = mat{3, 1, 2}:sort()
      check(s == mat{1, 2, 3} and i == mat{2, 3, 1})
      s, i = mat{{3, 1, 2}}:sort(nil, 'descend')
      check(s == mat{{3, 2, 1}} and i == mat{{1, 3, 2}})
      check(mat{{3, 1}, {1, 2}}:sort(2) == mat{{1, 3}, {1, 2}})
      check(mat.unique{3, 1, 3, 2} == mat{1, 2, 3})
      check(mat{{1, 2, 3}}:fliplr() == mat{{3, 2, 1}} and mat{1, 2}:flipud() == mat{2, 1})
      check(mat{{1, 2, 3}}:circshift(1) == mat{{3, 1, 2}} and mat{1, 2, 3}:circshift(-1) == mat{2, 3, 1})
      check(mat.trapz{1, 2, 3} == 4 and mat.trapz({0, 2, 4}, {1, 2, 3}) == 8)
      local x = mat.linspace(0, math.pi, 201)
      check(near(mat.trapz(x, mat.sin(x)), 2, 1e-4))
      check(mat.cumtrapz{1, 2, 3} == mat{0, 1.5, 4})
      check(mat{1, 4, 9, 16}:diff() == mat{3, 5, 7} and mat{1, 4, 9, 16}:diff(2) == mat{2, 2})
      check(mat{{1, 2}, {4, 8}}:diff() == mat{{3, 6}} and mat{{1, 2}, {4, 8}}:diff(1, 2) == mat{1, 4})
      check(mat.interp1({0, 1, 2}, {0, 10, 0}, 0.25) == 2.5)
      local q = mat.interp1({2, 1, 0}, {0, 10, 0}, mat{{0.5, 1.5, 3}})
      check(q:get(1, 1) == 5 and q:get(1, 2) == 5 and q:get(1, 3) ~= q:get(1, 3), 'NaN outside')
      local p = mat.polyfit({0, 1, 2, 3}, {1, 3, 7, 13}, 2)
      check(near(p, {{1, 1, 1}}, 1e-10), 'exact quadratic')
      local xs = mat.linspace(-2, 2, 9)
      local ys = mat.polyval({2, 0, -3, 1}, xs)
      check(near(mat.polyfit(xs, ys, 3), {{2, 0, -3, 1}}, 1e-9), 'exact cubic')
      check(mat.polyval({1, 2, 3}, 2) == 11)
      local re, im = mat.roots{1, -3, 2}
      check(near(mat.sort(re), {1, 2}, 1e-12) and near(im, {0, 0}, 1e-12))
      re, im = mat.roots{1, 0, 1}
      check(near(re, {0, 0}, 1e-12) and near(mat.sort(im), {-1, 1}, 1e-12))
      re = mat.roots{1, -1, 0, 0}
      check(near(mat.sort(re), {0, 0, 1}, 1e-12), 'trailing zeros are roots')
    "#);
}

#[test]
fn prints_like_matlab() {
    assert_eq!(
        string("return tostring(mat{{1, 2}, {3, 40}})"),
        "    1    2\n    3   40"
    );
    assert_eq!(
        string("return tostring(mat{{1.5, -2}, {0, 3.25}})"),
        "    1.5000   -2.0000\n    0.0000    3.2500"
    );
    assert_eq!(
        string("return tostring(mat{123456.7, 2})"),
        "  1.0e+05 *\n\n   1.2346\n   0.0000"
    );
    assert_eq!(string("return tostring(mat.zeros(0, 3))"), "[] (0x3)");
    assert_eq!(string("return tostring(mat{0.5})"), "0.5000");
    assert_eq!(string("return tostring(mat{0/0, 1/0})"), "   NaN\n   Inf");
    let big = string("return tostring(mat.zeros(30, 12))");
    assert!(big.ends_with("(30x12)"), "{big}");
    assert_eq!(big.lines().count(), 22, "{big}");
    assert!(big.contains("..."));
}

#[test]
fn globals_are_opt_in() {
    assert_eq!(eval("return zeros == nil"), Value::Boolean(true));
    run(r#"
      mat.globals()
      local A = magic(4)
      check(rank(A) == 3 and near(det(magic(3)), -360, 1e-9))
      check(type(1) == 'number' and print ~= nil, 'existing globals stay')
    "#);
}

#[test]
fn methods_are_module_functions() {
    run(r#"
      local A = mat.magic(3)
      check(A:inv() == mat.inv(A) and A:sum() == mat.sum(A))
      check(A.zeros == nil and A.magic == nil, 'constructors are not methods')
      check(A.nothing == nil)
    "#);
}
