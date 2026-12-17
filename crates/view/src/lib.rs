//! Bevy WebGPU viewport stage of the pipeline.

mod bridge;
mod camera;
mod commands;
mod events;
mod model;
mod panic;
mod pick;
mod redraw;
mod scene;

use std::time::Duration;

use bevy::app::PanicHandlerPlugin;
use bevy::log::{Level, LogPlugin};
use bevy::prelude::*;
use bevy::render::RenderPlugin;
use bevy::render::settings::{PowerPreference, WgpuSettings};
use bevy::winit::{EventLoopProxyWrapper, UpdateMode, WinitSettings};
use wasm_bindgen::prelude::*;

/// Starts the view on the canvas matched by `canvas` (a CSS selector).
/// `on_event` receives every `ViewEvent` buffer as a `Uint8Array`.
#[wasm_bindgen]
pub fn run(canvas: &str, on_event: js_sys::Function) {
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
                // On hybrid laptops the browser composites on the integrated
                // GPU; rendering on the discrete one makes the canvas come out
                // black in Chromium. The scene is small, so the integrated GPU
                // is also the better choice for battery life.
                render_creation: WgpuSettings {
                    power_preference: PowerPreference::LowPower,
                    ..default()
                }
                .into(),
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

/// Applies one `ViewCommand` buffer.
#[wasm_bindgen]
pub fn command(command: &[u8]) {
    bridge::push_command(command);
}
