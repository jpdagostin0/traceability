//! Volume and area of a triangle mesh.

use glam::DVec3;

/// Volume and surface area of a mesh, in script units.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Measures {
    /// Signed volume enclosed by the triangles (divergence theorem).
    ///
    /// Positive for closed, outward-facing surfaces; meaningless for open ones.
    pub volume: f64,
    /// Sum of the triangle areas.
    pub area: f64,
}

/// Measures an indexed triangle list.
///
/// Each triangle contributes the signed volume of the tetrahedron it spans
/// with the origin, `p0 · (p1 × p2) / 6`; on a closed surface the origin
/// terms cancel and the sum is the enclosed volume.
pub fn measure(positions: &[[f32; 3]], indices: &[u32]) -> Measures {
    let at = |i: u32| {
        positions.get(i as usize).map_or(DVec3::ZERO, |p| {
            DVec3::new(p[0].into(), p[1].into(), p[2].into())
        })
    };
    let mut volume = 0.0;
    let mut area = 0.0;
    for &[i, j, k] in indices.as_chunks::<3>().0 {
        let (a, b, c) = (at(i), at(j), at(k));
        volume += a.dot(b.cross(c));
        area += (b - a).cross(c - a).length();
    }
    Measures {
        volume: volume / 6.0,
        area: area / 2.0,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn unit_cube() {
        let p = [
            [0.0, 0.0, 0.0],
            [1.0, 0.0, 0.0],
            [1.0, 1.0, 0.0],
            [0.0, 1.0, 0.0],
            [0.0, 0.0, 1.0],
            [1.0, 0.0, 1.0],
            [1.0, 1.0, 1.0],
            [0.0, 1.0, 1.0],
        ];
        #[rustfmt::skip]
        let i = [
            0, 2, 1, 0, 3, 2, // z = 0, facing -z
            4, 5, 6, 4, 6, 7, // z = 1
            0, 1, 5, 0, 5, 4, // y = 0
            3, 7, 6, 3, 6, 2, // y = 1
            0, 4, 7, 0, 7, 3, // x = 0
            1, 2, 6, 1, 6, 5, // x = 1
        ];
        let m = measure(&p, &i);
        assert!((m.volume - 1.0).abs() < 1e-12, "{m:?}");
        assert!((m.area - 6.0).abs() < 1e-12, "{m:?}");
    }

    #[test]
    fn empty_mesh() {
        assert_eq!(measure(&[], &[]), Measures::default());
    }
}
