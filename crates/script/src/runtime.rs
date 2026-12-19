//! The script runtime: one Lua state per loaded script.

use std::cell::RefCell;
use std::rc::Rc;

use mlua::chunk::ChunkMode;
use mlua::state::{GcIncParams, GcMode};
use mlua::{AnyUserData, Lua, LuaOptions, StdLib, Table};

use crate::annotate;
use crate::api::{self, Pass, Shared};
use crate::camera_path;
use crate::config::{self, Config, ParamValue};
use crate::error::{CHUNK, ScriptError};
use crate::files::Files;
use crate::frame::Frame;
use crate::logs::Logs;
use crate::measure::measure;
use crate::obj;
use crate::timeline::Track;

/// Memory the Lua heap may use, so runaway allocation fails with an error.
const MEMORY_LIMIT: usize = 256 << 20;
/// The collector starts a cycle when the heap reaches this percentage of
/// what the last one left (Lua's default is 200). Lua 5.1 does not collect
/// when an allocation fails, so with the default a long scene (tens of MiB
/// of timeline) could hit the limit with half the heap garbage while it
/// plays.
const GC_PAUSE: i32 = 130;
/// Most frames one `sample` call evaluates.
pub const MAX_SAMPLES: u32 = 4096;

/// What a successfully loaded script declared.
#[derive(Clone, Debug)]
pub struct ScriptInfo {
    /// Settings after `pipeline.conf`.
    pub config: Config,
    /// Tracks declared by `pipeline.conf` and `pipeline.load`.
    pub tracks: Vec<Rc<Track>>,
}

/// Volume and area measured at evenly spaced times.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct TimelineSamples {
    /// Sample times in seconds, from 0 to the duration.
    pub times: Vec<f64>,
    /// Volume at each time.
    pub volumes: Vec<f64>,
    /// Area at each time.
    pub areas: Vec<f64>,
}

/// An exported Wavefront OBJ file.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ObjFile {
    /// Suggested file name, `<slug of the title>.obj`.
    pub name: String,
    /// The OBJ text.
    pub data: String,
}

struct Script {
    // Declared before `lua` so the handles are released first.
    pipeline: Table,
    /// `pipeline.params`.
    params: Table,
    pass: AnyUserData,
    shared: Rc<Shared>,
    info: ScriptInfo,
    _lua: Lua,
}

/// Runs one script at a time and evaluates it at any time on its timeline.
///
/// A failed [`Runtime::load`] keeps the previously loaded script, so the
/// scene stays usable while the source is being edited.
pub struct Runtime {
    logs: Rc<RefCell<Logs>>,
    files: Rc<Files>,
    script: Option<Script>,
    frame: Frame,
    /// Parameter values set by the page, by name; see [`Runtime::set_params`].
    params: Vec<(String, ParamValue)>,
}

impl Default for Runtime {
    fn default() -> Runtime {
        Runtime::new()
    }
}

impl Runtime {
    /// A runtime with no script loaded.
    pub fn new() -> Runtime {
        Runtime {
            logs: Rc::default(),
            files: Rc::default(),
            script: None,
            frame: Frame::default(),
            params: Vec::new(),
        }
    }

    /// Compiles `source` in a fresh Lua state and runs the chunk,
    /// `pipeline.conf` and `pipeline.load`.
    pub fn load(&mut self, source: &str) -> Result<&ScriptInfo, ScriptError> {
        let script = Script::new(source, &self.logs, &self.files)?;
        Ok(&self.script.insert(script).info)
    }

    /// Replaces the project files that later loads see through `require` and
    /// `pipeline.fs`. The loaded script keeps the files it was loaded with.
    pub fn set_files(&mut self, files: Files) {
        self.files = Rc::new(files);
    }

    /// Sets the scene parameters later frames are evaluated with. Every
    /// parameter the script declares takes its value from `values` when it
    /// names it with a value of the right kind (numbers clamped to the range
    /// and snapped to the step), else its default; other names are ignored,
    /// so values from an older version of the script are harmless.
    pub fn set_params(&mut self, values: Vec<(String, ParamValue)>) {
        self.params = values;
    }

    /// The values the loaded script's parameters take under
    /// [`Runtime::set_params`], in declaration order.
    pub fn param_values(&self) -> Vec<ParamValue> {
        self.info()
            .map(|info| resolve(&info.config.params, &self.params))
            .unwrap_or_default()
    }

    /// The loaded script's configuration and tracks.
    pub fn info(&self) -> Option<&ScriptInfo> {
        self.script.as_ref().map(|s| &s.info)
    }

    /// Evaluates the scene at `time`: `pipeline.update(time)`, then
    /// `pipeline.draw(pl)` and `pipeline.annotate(pl)`, then the
    /// measurements and automatic annotations.
    ///
    /// The returned frame is reused by the next call.
    pub fn frame(&mut self, time: f64) -> Result<&Frame, ScriptError> {
        let script = self.script.as_ref().ok_or_else(not_loaded)?;
        if !time.is_finite() {
            return Err(ScriptError::new(format!(
                "time must be a finite number, got {time}"
            )));
        }
        script.evaluate(time, &self.params, &mut self.frame)?;
        Ok(&self.frame)
    }

    /// Measures the scene at `samples` evenly spaced times from 0 to the
    /// duration, both ends included.
    pub fn sample(&mut self, samples: u32) -> Result<TimelineSamples, ScriptError> {
        let script = self.script.as_ref().ok_or_else(not_loaded)?;
        if samples > MAX_SAMPLES {
            return Err(ScriptError::new(format!(
                "at most {MAX_SAMPLES} samples, got {samples}"
            )));
        }
        let n = samples as usize;
        let duration = script.info.config.duration;
        let mut out = TimelineSamples {
            times: Vec::with_capacity(n),
            volumes: Vec::with_capacity(n),
            areas: Vec::with_capacity(n),
        };
        for i in 0..n {
            let time = if n > 1 {
                duration * i as f64 / (n - 1) as f64
            } else {
                0.0
            };
            script.evaluate(time, &self.params, &mut self.frame)?;
            out.times.push(time);
            out.volumes.push(self.frame.volume);
            out.areas.push(self.frame.area);
        }
        Ok(out)
    }

    /// Evaluates the scene at `time` and serialises its mesh as OBJ.
    pub fn export_obj(&mut self, time: f64) -> Result<ObjFile, ScriptError> {
        self.frame(time)?;
        let title = self.info().map_or("model", |i| i.config.title.as_str());
        Ok(ObjFile {
            name: format!("{}.obj", obj::slug(title)),
            data: obj::write(title, &self.frame.mesh),
        })
    }

    /// Bytes the loaded script's Lua heap uses now (0 with no script); the
    /// heap may grow to 256 MiB.
    pub fn memory(&self) -> usize {
        self.script.as_ref().map_or(0, |s| s._lua.used_memory())
    }

    /// Lines printed since the last call.
    pub fn take_logs(&mut self) -> Vec<String> {
        self.logs
            .try_borrow_mut()
            .map(|mut l| l.take())
            .unwrap_or_default()
    }
}

/// The value of each of `params` under the page's `values`.
fn resolve(params: &[config::Param], values: &[(String, ParamValue)]) -> Vec<ParamValue> {
    params
        .iter()
        .map(|param| {
            values
                .iter()
                .find(|(name, _)| *name == param.name)
                .and_then(|(_, value)| param.accept(value))
                .unwrap_or_else(|| param.default_value())
        })
        .collect()
}

fn not_loaded() -> ScriptError {
    ScriptError::new("no script is loaded")
}

impl Script {
    fn new(
        source: &str,
        logs: &Rc<RefCell<Logs>>,
        files: &Rc<Files>,
    ) -> Result<Script, ScriptError> {
        let lua = Lua::new_with(
            StdLib::TABLE | StdLib::STRING | StdLib::MATH,
            LuaOptions::default(),
        )?;
        lua.set_memory_limit(MEMORY_LIMIT)?;
        lua.gc_set_mode(GcMode::Incremental(GcIncParams::default().pause(GC_PAUSE)));
        let shared = Rc::new(Shared {
            duration: Config::default().duration.into(),
            logs: Rc::clone(logs),
            files: Rc::clone(files),
            ..Shared::default()
        });
        let pipeline = api::install(&lua, &shared)?;
        let params: Table = pipeline.get("params")?;
        lua.load(source)
            .set_name(format!("={CHUNK}"))
            .set_mode(ChunkMode::Text)
            .exec()?;

        let t = Config::default().to_table(&lua)?;
        api::conf(&pipeline, &t)?;
        let config = Config::from_table(&t).map_err(|e| config::conf_error(e, &pipeline))?;
        shared.duration.set(config.duration);
        let defaults: Vec<_> = config.params.iter().map(|p| p.default_value()).collect();
        api::assign_params(&params, &config.params, &defaults)?;
        api::load(&pipeline)?;
        api::check(&pipeline)?;

        let pass = lua.create_userdata(Pass::new(
            config.segments,
            config.annotations.clone(),
            config.view,
        ))?;
        let tracks = shared.tracks.borrow().clone();
        Ok(Script {
            pipeline,
            params,
            pass,
            shared,
            info: ScriptInfo { config, tracks },
            _lua: lua,
        })
    }

    fn evaluate(
        &self,
        time: f64,
        params: &[(String, ParamValue)],
        frame: &mut Frame,
    ) -> Result<(), ScriptError> {
        let declared = &self.info.config.params;
        api::assign_params(&self.params, declared, &resolve(declared, params))?;
        self.shared.time.set(time);
        let camera = camera_path::pose_at(&self.info.config.camera, time);
        self.pass.borrow_mut::<Pass>()?.reset(camera.as_ref());
        api::update(&self.pipeline, time)?;
        api::draw(&self.pipeline, &self.pass)?;
        self.pass.borrow_mut::<Pass>()?.reset_state();
        api::annotate(&self.pipeline, &self.pass)?;

        let mut pass = self.pass.borrow_mut::<Pass>()?;
        std::mem::swap(&mut frame.mesh, &mut pass.mesh);
        std::mem::swap(&mut frame.labels, &mut pass.labels);
        std::mem::swap(&mut frame.strokes, &mut pass.strokes);
        std::mem::swap(&mut frame.callouts, &mut pass.callouts);
        std::mem::swap(&mut frame.shapes, &mut pass.shapes);
        std::mem::swap(&mut frame.drawing, &mut pass.drawing);
        let measures = measure(&frame.mesh.positions, &frame.mesh.indices);
        frame.time = time;
        frame.volume = measures.volume - pass.flat_volume;
        frame.area = measures.area;
        frame.camera = camera;
        frame.view = self.info.config.view;
        frame.values.clear();
        let tracks = self
            .shared
            .tracks
            .try_borrow()
            .map_err(|e| ScriptError::new(e.to_string()))?;
        frame
            .values
            .extend(tracks.iter().map(|t| (Rc::clone(t), t.value(time))));

        let config = &self.info.config;
        let auto = match pass.auto.take() {
            Some(choice) => choice,
            None => config.auto_annotate.then(|| config.annotations.clone()),
        };
        if let Some(options) = auto {
            let unit = if options.unit.is_empty() {
                tracks
                    .iter()
                    .map(|t| annotate::length_unit(&t.unit))
                    .find(|u| !u.is_empty())
                    .unwrap_or("")
            } else {
                options.unit.as_str()
            };
            annotate::annotate(frame, &options, unit);
        }
        Ok(())
    }
}
