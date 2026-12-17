//! What one evaluation of the script produces.

use std::rc::Rc;

use crate::config::{CameraKey, ViewOptions};
use crate::mesh::Mesh;
use crate::timeline::Track;

/// An annotation pinned to the surface at a point in UV space.
#[derive(Clone, Debug, PartialEq)]
pub struct Label {
    /// Horizontal position in `[0, 1]`.
    pub u: f32,
    /// Vertical position in `[0, 1]`, top to bottom.
    pub v: f32,
    /// Text with inline TeX between dollar signs.
    pub text: String,
    /// Border colour as `#rrggbb`, if set.
    pub color: Option<String>,
}

/// A freehand stroke in UV space, drawn into the annotation texture.
#[derive(Clone, Debug, PartialEq)]
pub struct Stroke {
    /// `#rrggbb`.
    pub color: String,
    /// Line width in annotation texture pixels (the texture is 1024 wide).
    pub width: f32,
    /// `u, v` pairs.
    pub points: Vec<f32>,
}

/// A label floating beside the model, joined to its anchor by a leader line.
#[derive(Clone, Debug, PartialEq)]
pub struct Callout {
    /// The anchor in world space.
    pub anchor: [f32; 3],
    /// Where the text floats, relative to the anchor, in world units;
    /// `None` leaves it to the viewport (up and to the right on screen).
    pub offset: Option<[f32; 3]>,
    /// Text with inline TeX between dollar signs.
    pub text: String,
    /// Border and leader colour as `#rrggbb`, if set.
    pub color: Option<String>,
    /// Made by automatic annotation rather than by the script.
    pub auto: bool,
}

/// One built-in shape or surface of a frame.
#[derive(Clone, Debug, PartialEq)]
pub struct Shape {
    /// `sphere`, `box`, `surface`, ...
    pub kind: &'static str,
    /// The `name` option, or the kind.
    pub name: String,
    /// First triangle of the shape in the frame mesh.
    pub first_triangle: u32,
    /// Number of triangles of the shape.
    pub triangle_count: u32,
    /// Key dimensions as given, times the transform's mean scale.
    pub dimensions: Vec<(&'static str, f64)>,
    /// World-space lower bound.
    pub min: [f32; 3],
    /// World-space upper bound.
    pub max: [f32; 3],
    /// Enclosed volume; 0 for flat shapes, which the frame volume leaves out.
    pub volume: f64,
}

/// The scene at one point on the timeline.
#[derive(Clone, Debug, Default)]
pub struct Frame {
    /// Seconds from the start of the timeline.
    pub time: f64,
    /// Every surface drawn, in one indexed triangle list.
    pub mesh: Mesh,
    /// Annotations in draw order.
    pub labels: Vec<Label>,
    /// Strokes from `pl:stroke`, in draw order.
    pub strokes: Vec<Stroke>,
    /// Floating labels: `pl:callout` and automatic annotations.
    pub callouts: Vec<Callout>,
    /// What was drawn, in draw order.
    pub shapes: Vec<Shape>,
    /// Enclosed volume (divergence theorem over the mesh), without flat shapes.
    pub volume: f64,
    /// Surface area.
    pub area: f64,
    /// Every declared track with its value at `time`, in declaration order.
    pub values: Vec<(Rc<Track>, f64)>,
    /// Where `t.camera` puts the camera at `time`; `None` without keyframes.
    pub camera: Option<CameraKey>,
    /// Lines, polygons and text, drawn untextured and left out of picking,
    /// measurements and OBJ export. UVs are all zero.
    pub drawing: Mesh,
    /// `t.view`.
    pub view: ViewOptions,
}
