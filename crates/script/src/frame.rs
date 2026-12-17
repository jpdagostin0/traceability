//! What one evaluation of the script produces.

use std::rc::Rc;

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
    /// Enclosed volume (divergence theorem over the mesh).
    pub volume: f64,
    /// Surface area.
    pub area: f64,
    /// Every declared track with its value at `time`, in declaration order.
    pub values: Vec<(Rc<Track>, f64)>,
}
