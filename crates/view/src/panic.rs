//! Makes a panic visible to the page instead of leaving a frozen canvas.

use std::panic::PanicHookInfo;

use web_sys::{CustomEvent, CustomEventInit};

/// Name of the DOM event dispatched on `window` when the view panics.
/// Its `detail` is the panic message.
const EVENT: &str = "pipeline-view-panic";

/// Reports panics to the console and the page.
pub fn install() {
    std::panic::set_hook(Box::new(hook));
}

fn hook(info: &PanicHookInfo) {
    console_error_panic_hook::hook(info);

    let Some(window) = web_sys::window() else {
        return;
    };
    let init = CustomEventInit::new();
    init.set_detail(&info.to_string().into());
    if let Ok(event) = CustomEvent::new_with_event_init_dict(EVENT, &init) {
        let _ = window.dispatch_event(&event);
    }
}
