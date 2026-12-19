//! Depth for translucent surfaces. Blended triangles do not write depth, so
//! within one mesh they paint over each other in buffer order: a spike behind
//! another shows through it, or hides it, depending on which came first. A
//! depth-only copy of the translucent model mesh drawn just before it fixes
//! that: only the front-most layer of the surface blends, over whatever
//! opaque geometry lies behind.

use bevy::mesh::MeshVertexBufferLayoutRef;
use bevy::pbr::{
    ExtendedMaterial, MaterialExtension, MaterialExtensionKey, MaterialExtensionPipeline,
};
use bevy::prelude::*;
use bevy::render::render_resource::{
    AsBindGroup, ColorWrites, Face, RenderPipelineDescriptor, SpecializedMeshPipelineError,
};

/// Writes depth and no colour.
#[derive(Asset, TypePath, AsBindGroup, Clone, Default)]
pub struct DepthOnly {}

impl MaterialExtension for DepthOnly {
    fn specialize(
        _pipeline: &MaterialExtensionPipeline,
        descriptor: &mut RenderPipelineDescriptor,
        _layout: &MeshVertexBufferLayoutRef,
        _key: MaterialExtensionKey<Self>,
    ) -> Result<(), SpecializedMeshPipelineError> {
        if let Some(fragment) = descriptor.fragment.as_mut() {
            for target in fragment.targets.iter_mut().flatten() {
                target.write_mask = ColorWrites::empty();
            }
        }
        if let Some(depth) = descriptor.depth_stencil.as_mut() {
            depth.depth_write_enabled = Some(true);
        }
        Ok(())
    }
}

pub type DepthMaterial = ExtendedMaterial<StandardMaterial, DepthOnly>;

/// How much later the translucent model sorts (and how much nearer it
/// rasterises) than its depth copy: the copy must come first, and the surface
/// must pass the depth test against its own depth.
pub const BLEND_AFTER_DEPTH: f32 = 1.0;

pub fn plugin(app: &mut App) {
    app.add_plugins(MaterialPlugin::<DepthMaterial>::default());
}

/// The depth-only material. It blends so it draws in the transparent phase,
/// after every opaque mesh, which must stay visible behind the surface.
pub fn material(materials: &mut Assets<DepthMaterial>) -> Handle<DepthMaterial> {
    materials.add(DepthMaterial {
        base: StandardMaterial {
            unlit: true,
            double_sided: true,
            cull_mode: None::<Face>,
            alpha_mode: AlphaMode::Blend,
            ..default()
        },
        extension: DepthOnly {},
    })
}
