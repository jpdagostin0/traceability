import { describe, expect, it } from 'vitest';
import { evenSize, fileName, frameCount, frameTime, validate, type VideoSettings } from './settings';

const settings: VideoSettings = {
  start: 0,
  end: 8,
  fps: 24,
  size: { width: 1920, height: 1080 },
  format: 'mp4',
  quality: 'high',
  annotations: true,
};

describe('video settings', () => {
  it('steps the timeline by exactly 1/fps', () => {
    expect(frameCount(0, 8, 24)).toBe(192);
    expect(frameTime(0, 24, 0)).toBe(0);
    expect(frameTime(0, 24, 24)).toBe(1);
    expect(frameTime(2, 24, 191)).toBeCloseTo(2 + 191 / 24, 12);
  });

  it('renders at least one frame', () => {
    expect(frameCount(3, 3, 24)).toBe(1);
  });

  it('rounds sizes to even numbers', () => {
    expect(evenSize(1001, 601)).toEqual({ width: 1002, height: 602 });
    expect(evenSize(1, 1)).toEqual({ width: 2, height: 2 });
  });

  it('rejects ranges outside the timeline', () => {
    expect(validate(settings, 8)).toBeNull();
    expect(validate({ ...settings, end: 9 }, 8)).toMatch(/range/);
    expect(validate({ ...settings, start: 5, end: 4 }, 8)).toMatch(/after/);
    expect(validate({ ...settings, fps: 0 }, 8)).toMatch(/frame rate/);
  });

  it('names the file after the script title', () => {
    expect(fileName('Breathing torus', 'mp4')).toBe('breathing-torus.mp4');
    expect(fileName('***', 'webm')).toBe('video.webm');
  });
});
