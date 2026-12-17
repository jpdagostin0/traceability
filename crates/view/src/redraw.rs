//! Keeps the sleeping app rendering while the GPU side still has work queued.

use bevy::prelude::*;
use bevy::render::render_resource::PipelineCache;
use bevy::render::{Render, RenderApp, RenderSystems};

use crate::bridge;

pub fn plugin(app: &mut App) {
    if let Some(render_app) = app.get_sub_app_mut(RenderApp) {
        render_app.add_systems(Render, wake_while_compiling.in_set(RenderSystems::Cleanup));
    }
}

/// Pipelines compile over several frames, and anything using one that is not
/// ready yet is skipped. Without another frame a new model would stay
/// invisible until the next input.
fn wake_while_compiling(cache: Res<PipelineCache>) {
    if cache.waiting_pipelines().next().is_some() {
        bridge::wake();
    }
}
