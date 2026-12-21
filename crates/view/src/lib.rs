//! Bevy WebGPU viewport stage of the pipeline.

mod bridge;
mod camera;
mod commands;
mod events;
mod model;
mod panic;
mod parts;
mod pick;
mod redraw;
mod scene;
mod still;
mod style;

use std::time::Duration;

use bevy::app::PanicHandlerPlugin;
use bevy::log::{Level, LogPlugin};
use bevy::prelude::*;
use bevy::render::RenderPlugin;
use bevy::render::settings::{PowerPreference, RenderCreation, WgpuSettings};
use bevy::winit::{EventLoopProxyWrapper, UpdateMode, WinitSettings};
use wasm_bindgen::prelude::*;

/// Starts the view on the canvas matched by `canvas` (a CSS selector).
/// `on_event` receives every `ViewEvent` buffer as a `Uint8Array`.
/// `low_power` asks for the integrated GPU on machines with two.
#[wasm_bindgen]
pub fn run(canvas: &str, on_event: js_sys::Function, low_power: bool) {
    if bridge::connected() {
        return;
    }
    panic::install();

    let window = Window {
        canvas: Some(canvas.to_owned()),
        fit_canvas_to_parent: true,
        ..default()
    };
    // The view only has work to do when the page hands it something or the
    // pointer touches the canvas, so it sleeps in between.
    let idle = UpdateMode::reactive_low_power(Duration::MAX);

    let mut app = App::new();
    app.add_plugins(
        DefaultPlugins
            .build()
            .disable::<PanicHandlerPlugin>()
            .set(WindowPlugin {
                primary_window: Some(window),
                ..default()
            })
            .set(LogPlugin {
                level: Level::WARN,
                ..default()
            })
            .set(RenderPlugin {
                render_creation: RenderCreation::Automatic(Box::new(WgpuSettings {
                    power_preference: if low_power {
                        PowerPreference::LowPower
                    } else {
                        PowerPreference::HighPerformance
                    },
                    ..default()
                })),
                ..default()
            }),
    )
    .insert_resource(WinitSettings {
        focused_mode: idle,
        unfocused_mode: idle,
    })
    .add_plugins((
        scene::plugin,
        model::plugin,
        camera::plugin,
        commands::plugin,
        pick::plugin,
        redraw::plugin,
        still::plugin,
        style::plugin,
    ))
    .add_systems(Update, events::announce);

    let proxy = (**app.world().resource::<EventLoopProxyWrapper>()).clone();
    bridge::connect(on_event, proxy);
    app.run();
}

/// Shows a frame: a `ScriptResponse` buffer whose body is a `Frame`.
#[wasm_bindgen]
pub fn frame(response: &[u8]) {
    bridge::push_frame(response);
}

/// Tells the view it renders at `scale` (at most 1) of the canvas host's
/// device pixels: the page shrinks the canvas and stretches it back.
#[wasm_bindgen]
pub fn render_scale(scale: f32) {
    bridge::set_render_scale(scale);
}

/// Applies one `ViewCommand` buffer.
#[wasm_bindgen]
pub fn command(command: &[u8]) {
    bridge::push_command(command);
}
