import { describe, expect, it, vi } from 'vitest';
import { createOverlayStack } from './overlayStack';

describe('overlay stack', () => {
  it('shows the newest overlay and falls back when it unmounts', () => {
    const stack = createOverlayStack();
    const changed = vi.fn();
    stack.subscribe(changed);
    const playground = Symbol('playground');
    const reader = Symbol('reader');
    expect(stack.top()).toBeNull();
    const leavePlayground = stack.push(playground);
    const leaveReader = stack.push(reader);
    expect(stack.top()).toBe(reader);
    leaveReader();
    expect(stack.top()).toBe(playground);
    leavePlayground();
    expect(stack.top()).toBeNull();
    expect(changed).toHaveBeenCalledTimes(4);
  });
});
