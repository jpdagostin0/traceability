//! The camera path of `t.camera`: a spline through every keyframe.

use std::f64::consts::{FRAC_PI_2, PI, TAU};

use crate::config::CameraKey;

/// Pitch stays this far short of straight up or down, where yaw is undefined.
const PITCH_MARGIN: f64 = 1e-3;
/// The closest the camera may come to its focus.
const MIN_RADIUS: f64 = 1e-3;

/// `angle` wrapped into [-pi, pi).
fn wrap(angle: f64) -> f64 {
    (angle + PI).rem_euclid(TAU) - PI
}

/// The camera at `time` along `keys` (sorted by time), or `None` without keys.
///
/// Each of focus, yaw, pitch and radius follows a cubic Hermite spline
/// through the keys with Catmull-Rom tangents, so the camera passes every key
/// without stopping. The first and last keys have zero tangents, so the path
/// eases in and out, and the end poses hold outside the keys. Yaw turns the
/// short way round between neighbouring keys.
pub fn pose_at(keys: &[CameraKey], time: f64) -> Option<CameraKey> {
    let first = keys.first()?;
    let last = keys.last()?;
    if keys.len() == 1 || time <= first.time {
        return Some(CameraKey { time, ..*first });
    }
    if time >= last.time {
        return Some(CameraKey { time, ..*last });
    }
    let next = keys.iter().position(|key| key.time > time)?;
    let i = next - 1;

    // Unwrapped yaw: each key turns the short way from the one before it.
    let mut yaws = Vec::with_capacity(keys.len());
    let mut yaw = first.yaw;
    for (n, key) in keys.iter().enumerate() {
        if n > 0 {
            yaw += wrap(key.yaw - keys[n - 1].yaw);
        }
        yaws.push(yaw);
    }

    let channel = |value: &dyn Fn(usize) -> f64| hermite(keys, i, time, value);
    let [x, y, z] = [0, 1, 2].map(|axis| channel(&|n| keys[n].focus[axis]));
    let limit = FRAC_PI_2 - PITCH_MARGIN;
    Some(CameraKey {
        time,
        focus: [x, y, z],
        yaw: wrap(channel(&|n| yaws[n])),
        pitch: channel(&|n| keys[n].pitch).clamp(-limit, limit),
        radius: channel(&|n| keys[n].radius).max(MIN_RADIUS),
    })
}

/// One channel of the spline on the segment from key `i` to key `i + 1`.
fn hermite(keys: &[CameraKey], i: usize, time: f64, value: &dyn Fn(usize) -> f64) -> f64 {
    let (t0, t1) = (keys[i].time, keys[i + 1].time);
    let h = t1 - t0;
    if h <= 0.0 {
        return value(i + 1);
    }
    let s = (time - t0) / h;
    let tangent = |n: usize| {
        if n == 0 || n == keys.len() - 1 {
            return 0.0;
        }
        let span = keys[n + 1].time - keys[n - 1].time;
        if span > 0.0 {
            (value(n + 1) - value(n - 1)) / span
        } else {
            0.0
        }
    };
    let (p0, p1) = (value(i), value(i + 1));
    let (m0, m1) = (tangent(i) * h, tangent(i + 1) * h);
    let (s2, s3) = (s * s, s * s * s);
    (2.0 * s3 - 3.0 * s2 + 1.0) * p0
        + (s3 - 2.0 * s2 + s) * m0
        + (-2.0 * s3 + 3.0 * s2) * p1
        + (s3 - s2) * m1
}

#[cfg(test)]
mod tests {
    use super::*;

    fn key(time: f64, yaw: f64, pitch: f64, radius: f64) -> CameraKey {
        CameraKey {
            time,
            focus: [0.0; 3],
            yaw,
            pitch,
            radius,
        }
    }

    #[test]
    fn no_keys_give_no_camera() {
        assert_eq!(pose_at(&[], 1.0), None);
    }

    #[test]
    fn holds_the_end_poses() {
        let keys = [key(1.0, 0.1, 0.2, 3.0), key(3.0, 0.5, 0.4, 5.0)];
        assert_eq!(pose_at(&keys, 0.0).unwrap().radius, 3.0);
        assert_eq!(pose_at(&keys, 9.0).unwrap().radius, 5.0);
        assert_eq!(pose_at(&keys[..1], 9.0).unwrap().yaw, 0.1);
    }

    #[test]
    fn passes_through_every_key() {
        let keys = [
            key(0.0, 0.0, 0.0, 4.0),
            key(1.0, 1.0, 0.5, 6.0),
            key(3.0, 2.0, -0.3, 5.0),
            key(4.0, 0.5, 0.2, 8.0),
        ];
        for k in &keys {
            let pose = pose_at(&keys, k.time).unwrap();
            assert!(
                (pose.radius - k.radius).abs() < 1e-9,
                "{pose:?} at {}",
                k.time
            );
            assert!((pose.pitch - k.pitch).abs() < 1e-9);
            assert!((wrap(pose.yaw - k.yaw)).abs() < 1e-9);
        }
    }

    #[test]
    fn keeps_moving_through_inner_keys() {
        // A spline, not easing per segment: the radius still grows at the
        // middle key instead of stopping there.
        let keys = [
            key(0.0, 0.0, 0.0, 2.0),
            key(1.0, 0.0, 0.0, 4.0),
            key(2.0, 0.0, 0.0, 6.0),
        ];
        let before = pose_at(&keys, 0.99).unwrap().radius;
        let after = pose_at(&keys, 1.01).unwrap().radius;
        assert!(
            (after - before) / 0.02 > 1.5,
            "speed {}",
            (after - before) / 0.02
        );
        // The ends ease in and out.
        let start = pose_at(&keys, 0.01).unwrap().radius - 2.0;
        assert!(start < 0.01, "{start}");
    }

    #[test]
    fn turns_the_short_way_round() {
        let keys = [key(0.0, 3.0, 0.0, 5.0), key(1.0, -3.0, 0.0, 5.0)];
        let yaw = pose_at(&keys, 0.5).unwrap().yaw;
        assert!(yaw.abs() > 3.0, "{yaw}");
    }

    #[test]
    fn keys_at_the_same_time_jump() {
        let keys = [
            key(0.0, 0.0, 0.0, 2.0),
            key(1.0, 0.0, 0.0, 3.0),
            key(1.0, 0.0, 0.0, 9.0),
        ];
        assert_eq!(pose_at(&keys, 1.0).unwrap().radius, 9.0);
    }
}
