//! Wavefront OBJ export.

use wavefront_obj_io::{IoObjWriter, ObjWriter};

use crate::mesh::Mesh;

/// A file name stem derived from a title: lowercase words joined by `-`,
/// `model` when nothing usable is left.
pub fn slug(title: &str) -> String {
    let mut slug = String::with_capacity(title.len());
    for word in title
        .split(|c: char| !c.is_alphanumeric())
        .filter(|w| !w.is_empty())
    {
        if !slug.is_empty() {
            slug.push('-');
        }
        slug.extend(word.chars().flat_map(char::to_lowercase));
    }
    if slug.is_empty() {
        slug.push_str("model");
    }
    slug
}

/// Serialises `mesh` as one OBJ object named after `title`.
///
/// Positions, texture coordinates and normals share indices, so every face
/// corner reads `i/i/i` (1-based). OBJ puts the texture origin bottom left
/// while mesh UVs run top to bottom, so `v` is flipped.
pub fn write(title: &str, mesh: &Mesh) -> String {
    let mut out = IoObjWriter::<_, f32>::new(Vec::with_capacity(mesh.vertex_count() * 96));
    // Writing into a Vec cannot fail.
    let _ = write_into(&mut out, title, mesh);
    String::from_utf8(out.into_inner()).unwrap_or_default()
}

fn write_into(out: &mut impl ObjWriter<f32>, title: &str, mesh: &Mesh) -> std::io::Result<()> {
    out.write_comment(title.lines().next().unwrap_or_default())?;
    out.write_object_name(slug(title))?;
    for &[x, y, z] in &mesh.positions {
        out.write_vertex(x, y, z, None)?;
    }
    for &[u, v] in &mesh.uvs {
        out.write_texture_coordinate(u, Some(1.0 - v), None)?;
    }
    for &[x, y, z] in &mesh.normals {
        out.write_normal(x, y, z)?;
    }
    let corner = |i: u32| (i as usize + 1, Some(i as usize + 1), Some(i as usize + 1));
    for &[i, j, k] in mesh.indices.as_chunks::<3>().0 {
        out.write_face(&[corner(i), corner(j), corner(k)])?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn slugs() {
        assert_eq!(slug("Breathing torus"), "breathing-torus");
        assert_eq!(slug("  A/B -- c!  "), "a-b-c");
        assert_eq!(slug("Tore Élastique"), "tore-élastique");
        assert_eq!(slug("?!"), "model");
    }

    #[test]
    fn writes_one_based_faces() {
        let mesh = Mesh {
            positions: vec![[0.0, 0.0, 0.0], [1.0, 0.0, 0.0], [0.0, 1.0, 0.5]],
            normals: vec![[0.0, 0.0, 1.0]; 3],
            uvs: vec![[0.0, 0.0], [1.0, 0.0], [0.0, 0.25]],
            colors: vec![[1.0; 4]; 3],
            indices: vec![0, 1, 2],
            unlit: Vec::new(),
        };
        let obj = write("Tri angle", &mesh);
        let lines: Vec<&str> = obj.lines().collect();
        assert_eq!(
            lines,
            [
                "# Tri angle",
                "o tri-angle",
                "v 0 0 0",
                "v 1 0 0",
                "v 0 1 0.5",
                "vt 0 1",
                "vt 1 1",
                "vt 0 0.75",
                "vn 0 0 1",
                "vn 0 0 1",
                "vn 0 0 1",
                "f 1/1/1 2/2/2 3/3/3",
            ]
        );
    }
}
