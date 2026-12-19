//! Routes Rust allocations through WASI libc.
//!
//! WORLD is C++ and allocates with libc's `malloc` (via `new`). Both allocators would
//! otherwise grow the same linear memory without knowing about each other.

use std::alloc::{GlobalAlloc, Layout};
use std::ffi::c_void;

struct LibcAllocator;

unsafe extern "C" {
    fn posix_memalign(ptr: *mut *mut c_void, align: usize, size: usize) -> i32;
    fn free(ptr: *mut c_void);
}

unsafe impl GlobalAlloc for LibcAllocator {
    unsafe fn alloc(&self, layout: Layout) -> *mut u8 {
        let mut ptr = std::ptr::null_mut();
        let align = layout.align().max(size_of::<usize>());
        if unsafe { posix_memalign(&mut ptr, align, layout.size()) } != 0 {
            return std::ptr::null_mut();
        }
        ptr.cast()
    }

    unsafe fn dealloc(&self, ptr: *mut u8, _: Layout) {
        unsafe { free(ptr.cast()) };
    }
}

#[global_allocator]
static ALLOCATOR: LibcAllocator = LibcAllocator;
