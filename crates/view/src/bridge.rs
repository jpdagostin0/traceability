//! Hand-off between calls from JavaScript and the Bevy schedule.
//!
//! JavaScript calls arrive outside the schedule, so they are queued here and
//! the event loop is woken to let systems pick them up.

use std::cell::RefCell;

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
    frame: Option<Vec<u8>>,
    commands: Vec<Vec<u8>>,
}

thread_local! {
    static LINK: RefCell<Option<Link>> = const { RefCell::new(None) };
    static INBOX: RefCell<Inbox> = RefCell::new(Inbox::default());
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

/// Queues a frame. Only the newest one is kept: older frames are already stale.
pub fn push_frame(bytes: &[u8]) {
    INBOX.with_borrow_mut(|inbox| inbox.frame = Some(bytes.to_vec()));
    wake();
}

/// Queues a command; every one is applied, in order.
pub fn push_command(bytes: &[u8]) {
    INBOX.with_borrow_mut(|inbox| inbox.commands.push(bytes.to_vec()));
    wake();
}

/// The newest queued frame, if any.
pub fn take_frame() -> Option<Vec<u8>> {
    INBOX.with_borrow_mut(|inbox| inbox.frame.take())
}

/// The commands queued since the last call.
pub fn take_commands() -> Vec<Vec<u8>> {
    INBOX.with_borrow_mut(|inbox| std::mem::take(&mut inbox.commands))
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
