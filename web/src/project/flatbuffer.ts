import { Builder, ByteBuffer } from 'flatbuffers';
import { decodeParamValue, paramValues } from '../engine/messages';
import type { Annotations, CameraPose, ParamValues, ProjectFile, Stroke, UserLabel } from '../engine/types';
import {
  CameraPose as CameraPoseFb,
  Project,
  ProjectFile as ProjectFileFb,
  Stroke as StrokeFb,
  UserLabel as UserLabelFb,
} from '../proto/pipeline';
import { ProjectError, projectVersion, type SharedProject } from './types';

/** Serialises `project` as a finished `schema/project.fbs` `Project` buffer. */
export function encodeProject(project: SharedProject): Uint8Array {
  const textBytes = project.latex.length + project.lua.length;
  const fileBytes = project.files.reduce((sum, file) => sum + file.data.length + file.path.length, 0);
  // Sized up front so large files are not copied while the buffer grows.
  const builder = new Builder(Math.max(1024, 3 * textBytes + fileBytes + 1024));

  const files = project.files.map((file) => {
    const path = builder.createString(file.path);
    const data = builder.createByteVector(file.data);
    return ProjectFileFb.createProjectFile(builder, path, data);
  });
  const strokes = project.annotations.strokes.map((stroke) => encodeStroke(builder, stroke));
  const labels = project.annotations.labels.map((label) => encodeLabel(builder, label));
  const latex = builder.createString(project.latex);
  const lua = builder.createString(project.lua);
  const filesVector = Project.createFilesVector(builder, files);
  const strokesVector = Project.createStrokesVector(builder, strokes);
  const labelsVector = Project.createLabelsVector(builder, labels);
  const paramsVector = Project.createParamsVector(builder, builder.createObjectOffsetList(paramValues(project.params)));

  Project.startProject(builder);
  Project.addVersion(builder, projectVersion);
  Project.addLatex(builder, latex);
  Project.addLua(builder, lua);
  Project.addFiles(builder, filesVector);
  Project.addStrokes(builder, strokesVector);
  Project.addLabels(builder, labelsVector);
  Project.addTime(builder, project.time);
  if (project.camera) Project.addCamera(builder, encodeCamera(builder, project.camera));
  Project.addParams(builder, paramsVector);
  builder.finish(Project.endProject(builder));
  return builder.asUint8Array();
}

function encodeStroke(builder: Builder, stroke: Stroke) {
  const color = builder.createString(stroke.color);
  builder.startVector(4, stroke.points.length, 4);
  for (let i = stroke.points.length - 1; i >= 0; i--) builder.addFloat32(stroke.points[i]!);
  const points = builder.endVector();
  return StrokeFb.createStroke(builder, color, stroke.width, points);
}

function encodeLabel(builder: Builder, label: UserLabel) {
  const text = builder.createString(label.text);
  const color = builder.createString(label.color);
  return UserLabelFb.createUserLabel(builder, label.u, label.v, text, color);
}

function encodeCamera(builder: Builder, camera: CameraPose) {
  const [x, y, z] = camera.focus;
  return CameraPoseFb.createCameraPose(builder, x, y, z, camera.yaw, camera.pitch, camera.radius);
}

/** Reads a `Project` buffer. Throws `ProjectError` for damaged or newer buffers. */
export function decodeProject(bytes: Uint8Array): SharedProject {
  if (bytes.length < 8) throw new ProjectError('The shared project is empty or cut off.');
  try {
    const buffer = new ByteBuffer(bytes);
    const root = buffer.readUint32(0);
    if (root < 4 || root > bytes.length - 4) throw new RangeError('Root table out of bounds.');
    const project = Project.getRootAsProject(buffer);
    const version = project.version();
    if (version > projectVersion) {
      throw new ProjectError(
        `This link was made by a newer version of Traceability (project format ${version}; this page reads up to ${projectVersion}). Reload the page to update it.`,
      );
    }
    return {
      latex: project.latex() ?? '',
      lua: project.lua() ?? '',
      files: decodeList(project.filesLength(), (i) => decodeFile(project.files(i)!)),
      annotations: decodeAnnotations(project),
      time: project.time(),
      camera: decodeCamera(project.camera()),
      params: decodeParams(project),
    };
  } catch (error) {
    if (error instanceof ProjectError) throw error;
    throw new ProjectError('The shared project is damaged and cannot be read.', { cause: error });
  }
}

function decodeList<T>(length: number, item: (index: number) => T): T[] {
  return Array.from({ length }, (_, index) => item(index));
}

function decodeFile(file: ProjectFileFb): ProjectFile {
  // A copy, so the file does not keep the whole decompressed payload alive.
  return { path: file.path(), data: file.dataArray()?.slice() ?? new Uint8Array() };
}

function decodeAnnotations(project: Project): Annotations {
  return {
    strokes: decodeList(project.strokesLength(), (i) => {
      const stroke = project.strokes(i)!;
      return {
        color: stroke.color() ?? '',
        width: stroke.width(),
        // Element by element: a Float32Array view needs 4-byte alignment the buffer may lack.
        points: decodeList(stroke.pointsLength(), (j) => stroke.points(j)!),
      };
    }),
    labels: decodeList(project.labelsLength(), (i) => {
      const label = project.labels(i)!;
      return { u: label.u(), v: label.v(), text: label.text() ?? '', color: label.color() ?? '' };
    }),
  };
}

function decodeParams(project: Project): ParamValues {
  const params: ParamValues = {};
  for (let i = 0; i < project.paramsLength(); i++) {
    const value = project.params(i)!;
    params[value.name()] = decodeParamValue(value);
  }
  return params;
}

function decodeCamera(camera: CameraPoseFb | null): CameraPose | null {
  if (!camera) return null;
  // A struct inside a struct is stored inline, so it is always there.
  const focus = camera.focus()!;
  return {
    focus: [focus.x(), focus.y(), focus.z()],
    yaw: camera.yaw(),
    pitch: camera.pitch(),
    radius: camera.radius(),
  };
}
