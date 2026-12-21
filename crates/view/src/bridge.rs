//! Hand-off between calls from JavaScript and the Bevy schedule.
//!
//! JavaScript calls arrive outside the schedule, so they are queued here and
//! the event loop is woken to let systems pick them up.

use std::cell::{Cell, RefCell};
use std::rc::Rc;

use bevy::winit::EventLoopProxy;
use bevy::winit::WinitUserEvent;
use js_sys::{Function, Uint8Array};
use wasm_bindgen::JsValue;

struct Link {
    on_event: Function,
    proxy: EventLoopProxy<WinitUserEvent>,
}

#[derive(Default)]
struct Inbox {
    frame: Option<Rc<[u8]>>,
    /// The frame pushed last, queued or already shown.
    last: Option<Rc<[u8]>>,
    commands: Vec<Vec<u8>>,
}

thread_local! {
    static LINK: RefCell<Option<Link>> = const { RefCell::new(None) };
    static INBOX: RefCell<Inbox> = RefCell::new(Inbox::default());
    static RENDER_SCALE: Cell<f32> = const { Cell::new(1.0) };
}

/// Whether `connect` has run.
pub fn connected() -> bool {
    LINK.with_borrow(Option::is_some)
}

/// Links the page callback and the event loop that `wake` nudges.
pub fn connect(on_event: Function, proxy: EventLoopProxy<WinitUserEvent>) {
    LINK.set(Some(Link { on_event, proxy }));
}

/// Asks the event loop for another update, even while the app sleeps.
pub fn wake() {
    LINK.with_borrow(|link| {
        if let Some(link) = link {
            let _ = link.proxy.send_event(WinitUserEvent::WakeUp);
        }
    });
}

/// Queues a frame. Only the newest one is kept: older frames are already
/// stale. A frame showing the same picture as the one before it (a scene
/// holding still while its clock runs) is dropped without waking the app,
/// so nothing is rendered for it.
pub fn push_frame(bytes: &[u8]) {
    let same = INBOX.with_borrow(|inbox| {
        inbox
            .last
            .as_deref()
            .is_some_and(|last| crate::model::same_picture(last, bytes))
    });
    if same {
        return;
    }
    let frame: Rc<[u8]> = bytes.into();
    INBOX.with_borrow_mut(|inbox| {
        inbox.frame = Some(frame.clone());
        inbox.last = Some(frame);
    });
    wake();
}

/// Queues a command; every one is applied, in order.
pub fn push_command(bytes: &[u8]) {
    INBOX.with_borrow_mut(|inbox| inbox.commands.push(bytes.to_vec()));
    wake();
}

/// The newest queued frame, if any.
pub fn take_frame() -> Option<Rc<[u8]>> {
    INBOX.with_borrow_mut(|inbox| inbox.frame.take())
}

/// The commands queued since the last call.
pub fn take_commands() -> Vec<Vec<u8>> {
    INBOX.with_borrow_mut(|inbox| std::mem::take(&mut inbox.commands))
}

/// See [`crate::render_scale`].
pub fn set_render_scale(scale: f32) {
    let scale = if scale.is_finite() && scale > 0.0 {
        scale.min(1.0)
    } else {
        1.0
    };
    if RENDER_SCALE.replace(scale) != scale {
        wake();
    }
}

/// The share of the host's device pixels the canvas has (1 = all of them).
pub fn render_scale() -> f32 {
    RENDER_SCALE.get()
}

/// Hands a `ViewEvent` buffer to the JavaScript callback.
pub fn emit(event: &[u8]) {
    // The callback may call `frame` or `command`, so no borrow is held across it.
    let Some(on_event) = LINK.with_borrow(|link| link.as_ref().map(|link| link.on_event.clone()))
    else {
        return;
    };
    let _ = on_event.call1(&JsValue::NULL, &Uint8Array::from(event));
}
