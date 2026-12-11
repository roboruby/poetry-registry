// Fluted glass: Paper's Fluted Glass shader over an image. The server
// renders the image as a plain <img> in the box; this compiles the shader
// in WebGL2 on the canvas over it, loads the same address as a texture
// (asked for with CORS, as WebGL needs) and draws once the texture is in,
// then again on a resize or a change to any value: the glass stands still,
// so there is no frame loop. Once it has drawn, the root wears data-drawn,
// which fades the <img> out under the canvas (it stays for assistive
// technology). A new src keeps the drawn picture until the next one is in;
// an image that fails to load clears the canvas and leaves the <img>.
// Colours are any CSS colour, theme tokens included, read through the
// canvas's computed style, and read again when <html>'s class, style or
// data-theme changes.
//
// Page controls name the root by its id (data-cult-ui-fluted-glass-for)
// and an option by the helper's name (data-cult-ui-fluted-glass-option):
// a poetry_slider, poetry_select, poetry_toggle_group or input sets the
// option as it moves. A form with the -for attribute applies the option
// fields inside it when it is submitted, and never posts. A readout
// (data-cult-ui-fluted-glass-readout: an option, beside -for) shows the
// option's value in the form the server wrote it: as many decimals, and
// any unit after the number. A button with command "--set" and commandfor
// the root's id applies the JSON options in its value; "--reset" puts back
// the values the page rendered and resets the bound forms. Every bound
// control follows the values on the next frame.
//
// A Turbo morph puts the canvas's and the root's attributes back: the
// canvas is sized and drawn again (mounted again when the morph gave a new
// one) and data-drawn comes back. On disconnect the WebGL context is
// released and a fresh canvas takes the old one's place for the next
// connect. Without WebGL2 the <img> stays, and still follows src and fit.
//
// Adapted from cult-ui's fluted-glass (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The fragment
// shader, the image's coordinates and the mount's sizing are adapted from
// Paper Shaders, @paper-design/shaders 0.0.81 (Apache-2.0, Copyright 2026
// Paper), https://github.com/paper-design/shaders - powered by Paper
// Shaders, https://shaders.paper.design. Changed here: the vertex shader
// keeps only the image's coordinates (fit and scale; no rotation, offset
// or origin), and the precision is high from the start, as Paper's mount
// raises it where medium falls short.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// Paper's mount renders at least two device pixels per CSS pixel, and no
// more than four 1080p screens' worth.
const MIN_PIXEL_RATIO = 2
const MAX_PIXEL_COUNT = 1920 * 1080 * 4
const FOR = "data-cult-ui-fluted-glass-for"
const OPTION = "data-cult-ui-fluted-glass-option"
const READOUT = "data-cult-ui-fluted-glass-readout"
const TOGGLE_GROUP = "poetry--core--toggle-group"
const SLIDER_VALUE = "data-poetry--core--slider-value-value"
const SELECT_VALUE = "data-poetry--core--select-value-value"
// The events a control may report a new setting with.
const CONTROL_EVENTS = ["input", "change", "poetry:slider:change", "poetry:select:change", "poetry:toggle-group:change"]
// The shader's words for the fit, the ribs' course and their bend.
const ENUMS = {
  fit: { none: 0, contain: 1, cover: 2 },
  shape: { lines: 1, lines_irregular: 2, wave: 3, zigzag: 4, pattern: 5 },
  distortionShape: { prism: 1, lens: 2, contour: 3, cascade: 4, flat: 5 }
}
// Each option a control or a --set may name (the helper's), with its value's name.
const OPTIONS = {
  src: "src",
  fit: "fit",
  color_back: "colorBack",
  color_shadow: "colorShadow",
  color_highlight: "colorHighlight",
  size: "size",
  shadows: "shadows",
  highlights: "highlights",
  angle: "angle",
  shape: "shape",
  distortion_shape: "distortionShape",
  distortion: "distortion",
  shift: "shift",
  stretch: "stretch",
  blur: "blur",
  edges: "edges",
  margin: "margin",
  grain_mixer: "grainMixer",
  grain_overlay: "grainOverlay",
  scale: "scale"
}
// The original's numbers, for a value that is not one, with their uniforms.
const NUMBERS = {
  size: [0.5, "u_size"],
  shadows: [0.25, "u_shadows"],
  highlights: [0.1, "u_highlights"],
  angle: [0, "u_angle"],
  distortion: [0.5, "u_distortion"],
  shift: [0, "u_shift"],
  stretch: [0, "u_stretch"],
  blur: [0, "u_blur"],
  edges: [0.25, "u_edges"],
  grainMixer: [0, "u_grainMixer"],
  grainOverlay: [0, "u_grainOverlay"]
}
const COLORS = { colorBack: "u_colorBack", colorShadow: "u_colorShadow", colorHighlight: "u_colorHighlight" }
const MARGINS = ["u_marginLeft", "u_marginRight", "u_marginTop", "u_marginBottom"]
const UNIFORMS = [
  "u_resolution", "u_pixelRatio", "u_image", "u_imageAspectRatio", "u_fit", "u_scale", "u_shape", "u_distortionShape",
  ...Object.values(NUMBERS).map(([, uniform]) => uniform), ...Object.values(COLORS), ...MARGINS
]
// A readout's server text: the number, its decimals, and what follows it.
const FIGURE = /^\s*-?\d+(?:\.(\d+))?(.*?)\s*$/s

// The image's coordinates from Paper's vertex shader, for a box with no
// world size, rotation, offset or origin: the image covers the canvas,
// fits inside it, or (fit none) is drawn ten pixels wide, then zooms by
// the scale about its centre.
const VERTEX = `#version 300 es
precision highp float;

layout(location = 0) in vec4 a_position;

uniform vec2 u_resolution;
uniform float u_imageAspectRatio;
uniform float u_fit;
uniform float u_scale;

out vec2 v_imageUV;

void main() {
  gl_Position = a_position;
  vec2 uv = gl_Position.xy * .5;

  vec2 imageBoxSize;
  if (u_fit == 1.) {
    imageBoxSize.x = min(u_resolution.x / u_imageAspectRatio, u_resolution.y) * u_imageAspectRatio;
  } else if (u_fit == 2.) {
    imageBoxSize.x = max(u_resolution.x / u_imageAspectRatio, u_resolution.y) * u_imageAspectRatio;
  } else {
    imageBoxSize.x = min(10.0, 10.0 / u_imageAspectRatio * u_imageAspectRatio);
  }
  imageBoxSize.y = imageBoxSize.x / u_imageAspectRatio;
  vec2 imageBoxScale = u_resolution.xy / imageBoxSize;

  v_imageUV = uv * imageBoxScale;
  v_imageUV /= u_scale;
  v_imageUV += .5;
  v_imageUV.y = 1. - v_imageUV.y;
}`

// Paper's Fluted Glass fragment shader, its helpers written in.
const FRAGMENT = `#version 300 es
precision highp float;

uniform vec2 u_resolution;
uniform float u_pixelRatio;

uniform vec4 u_colorBack;
uniform vec4 u_colorShadow;
uniform vec4 u_colorHighlight;

uniform sampler2D u_image;
uniform float u_imageAspectRatio;

uniform float u_size;
uniform float u_shadows;
uniform float u_angle;
uniform float u_stretch;
uniform float u_shape;
uniform float u_distortion;
uniform float u_highlights;
uniform float u_distortionShape;
uniform float u_shift;
uniform float u_blur;
uniform float u_edges;
uniform float u_marginLeft;
uniform float u_marginRight;
uniform float u_marginTop;
uniform float u_marginBottom;
uniform float u_grainMixer;
uniform float u_grainOverlay;

in vec2 v_imageUV;

out vec4 fragColor;

#define TWO_PI 6.28318530718
#define PI 3.14159265358979323846

vec2 rotate(vec2 uv, float th) {
  return mat2(cos(th), sin(th), -sin(th), cos(th)) * uv;
}

float hash21(vec2 p) {
  p = fract(p * vec2(0.3183099, 0.3678794)) + 0.1;
  p += dot(p, p + 19.19);
  return fract(p.x * p.y);
}

float valueNoise(vec2 st) {
  vec2 i = floor(st);
  vec2 f = fract(st);
  float a = hash21(i);
  float b = hash21(i + vec2(1.0, 0.0));
  float c = hash21(i + vec2(0.0, 1.0));
  float d = hash21(i + vec2(1.0, 1.0));
  vec2 u = f * f * (3.0 - 2.0 * f);
  float x1 = mix(a, b, u.x);
  float x2 = mix(c, d, u.x);
  return mix(x1, x2, u.y);
}

float getUvFrame(vec2 uv, float softness) {
  float aax = 2. * fwidth(uv.x);
  float aay = 2. * fwidth(uv.y);
  float left   = smoothstep(0., aax + softness, uv.x);
  float right  = 1. - smoothstep(1. - softness - aax, 1., uv.x);
  float bottom = smoothstep(0., aay + softness, uv.y);
  float top    = 1. - smoothstep(1. - softness - aay, 1., uv.y);
  return left * right * bottom * top;
}

const int MAX_RADIUS = 50;
vec4 samplePremultiplied(sampler2D tex, vec2 uv) {
  vec4 c = texture(tex, uv);
  c.rgb *= c.a;
  return c;
}
vec4 getBlur(sampler2D tex, vec2 uv, vec2 texelSize, vec2 dir, float sigma) {
  if (sigma <= .5) return texture(tex, uv);
  int radius = int(min(float(MAX_RADIUS), ceil(3.0 * sigma)));

  float twoSigma2 = 2.0 * sigma * sigma;
  float gaussianNorm = 1.0 / sqrt(TWO_PI * sigma * sigma);

  vec4 sum = samplePremultiplied(tex, uv) * gaussianNorm;
  float weightSum = gaussianNorm;

  for (int i = 1; i <= MAX_RADIUS; i++) {
    if (i > radius) break;

    float x = float(i);
    float w = exp(-(x * x) / twoSigma2) * gaussianNorm;

    vec2 offset = dir * texelSize * x;
    vec4 s1 = samplePremultiplied(tex, uv + offset);
    vec4 s2 = samplePremultiplied(tex, uv - offset);

    sum += (s1 + s2) * w;
    weightSum += 2.0 * w;
  }

  vec4 result = sum / weightSum;
  if (result.a > 0.) {
    result.rgb /= result.a;
  }

  return result;
}

vec2 rotateAspect(vec2 p, float a, float aspect) {
  p.x *= aspect;
  p = rotate(p, a);
  p.x /= aspect;
  return p;
}

float smoothFract(float x) {
  float f = fract(x);
  float w = fwidth(x);

  float edge = abs(f - 0.5) - 0.5;
  float band = smoothstep(-w, w, edge);

  return mix(f, 1.0 - f, band);
}

void main() {

  float patternRotation = -u_angle * PI / 180.;
  float patternSize = mix(200., 5., u_size);

  vec2 uv = v_imageUV;

  vec2 uvMask = gl_FragCoord.xy / u_resolution.xy;
  vec2 sw = vec2(.005);
  vec4 margins = vec4(u_marginLeft, u_marginTop, u_marginRight, u_marginBottom);
  float mask =
  smoothstep(margins[0], margins[0] + sw.x, uvMask.x + sw.x) *
  smoothstep(margins[2], margins[2] + sw.x, 1.0 - uvMask.x + sw.x) *
  smoothstep(margins[1], margins[1] + sw.y, uvMask.y + sw.y) *
  smoothstep(margins[3], margins[3] + sw.y, 1.0 - uvMask.y + sw.y);
  float maskOuter =
  smoothstep(margins[0] - sw.x, margins[0], uvMask.x + sw.x) *
  smoothstep(margins[2] - sw.x, margins[2], 1.0 - uvMask.x + sw.x) *
  smoothstep(margins[1] - sw.y, margins[1], uvMask.y + sw.y) *
  smoothstep(margins[3] - sw.y, margins[3], 1.0 - uvMask.y + sw.y);
  float maskStroke = maskOuter - mask;
  float maskInner =
  smoothstep(margins[0] - 2. * sw.x, margins[0], uvMask.x) *
  smoothstep(margins[2] - 2. * sw.x, margins[2], 1.0 - uvMask.x) *
  smoothstep(margins[1] - 2. * sw.y, margins[1], uvMask.y) *
  smoothstep(margins[3] - 2. * sw.y, margins[3], 1.0 - uvMask.y);
  float maskStrokeInner = maskInner - mask;

  uv -= .5;
  uv *= patternSize;
  uv = rotateAspect(uv, patternRotation, u_imageAspectRatio);

  float curve = 0.;
  float patternY = uv.y / u_imageAspectRatio;
  if (u_shape > 4.5) {
    // pattern
    curve = .5 + .5 * sin(.5 * PI * uv.x) * cos(.5 * PI * patternY);
  } else if (u_shape > 3.5) {
    // zigzag
    curve = 10. * abs(fract(.1 * patternY) - .5);
  } else if (u_shape > 2.5) {
    // wave
    curve = 4. * sin(.23 * patternY);
  } else if (u_shape > 1.5) {
    // lines irregular
    curve = .5 + .5 * sin(.5 * uv.x) * sin(1.7 * uv.x);
  } else {
    // lines
  }

  vec2 UvToFract = uv + curve;
  vec2 fractOrigUV = fract(uv);
  vec2 floorOrigUV = floor(uv);

  float x = smoothFract(UvToFract.x);
  float xNonSmooth = fract(UvToFract.x) + .0001;

  float highlightsWidth = 2. * max(.001, fwidth(UvToFract.x));
  highlightsWidth += 2. * maskStrokeInner;
  float highlights = smoothstep(0., highlightsWidth, xNonSmooth);
  highlights *= smoothstep(1., 1. - highlightsWidth, xNonSmooth);
  highlights = 1. - highlights;
  highlights *= u_highlights;
  highlights = clamp(highlights, 0., 1.);
  highlights *= mask;

  float shadows = pow(x, 1.3);
  float distortion = 0.;
  float fadeX = 1.;
  float frameFade = 0.;

  float aa = fwidth(xNonSmooth);
  aa = max(aa, fwidth(uv.x));
  aa = max(aa, fwidth(UvToFract.x));
  aa = max(aa, .0001);

  if (u_distortionShape == 1.) {
    distortion = -pow(1.5 * x, 3.);
    distortion += (.5 - u_shift);

    frameFade = pow(1.5 * x, 3.);
    aa = max(.2, aa);
    aa += mix(.2, 0., u_size);
    fadeX = smoothstep(0., aa, xNonSmooth) * smoothstep(1., 1. - aa, xNonSmooth);
    distortion = mix(.5, distortion, fadeX);
  } else if (u_distortionShape == 2.) {
    distortion = 2. * pow(x, 2.);
    distortion -= (.5 + u_shift);

    frameFade = pow(abs(x - .5), 4.);
    aa = max(.2, aa);
    aa += mix(.2, 0., u_size);
    fadeX = smoothstep(0., aa, xNonSmooth) * smoothstep(1., 1. - aa, xNonSmooth);
    distortion = mix(.5, distortion, fadeX);
    frameFade = mix(1., frameFade, .5 * fadeX);
  } else if (u_distortionShape == 3.) {
    distortion = pow(2. * (xNonSmooth - .5), 6.);
    distortion -= .25;
    distortion -= u_shift;

    frameFade = 1. - 2. * pow(abs(x - .4), 2.);
    aa = .15;
    aa += mix(.1, 0., u_size);
    fadeX = smoothstep(0., aa, xNonSmooth) * smoothstep(1., 1. - aa, xNonSmooth);
    frameFade = mix(1., frameFade, fadeX);

  } else if (u_distortionShape == 4.) {
    x = xNonSmooth;
    distortion = sin((x + .25) * TWO_PI);
    shadows = .5 + .5 * asin(distortion) / (.5 * PI);
    distortion *= .5;
    distortion -= u_shift;
    frameFade = .5 + .5 * sin(x * TWO_PI);
  } else if (u_distortionShape == 5.) {
    distortion -= pow(abs(x), .2) * x;
    distortion += .33;
    distortion -= 3. * u_shift;
    distortion *= .33;

    frameFade = .3 * (smoothstep(.0, 1., x));
    shadows = pow(x, 2.5);

    aa = max(.1, aa);
    aa += mix(.1, 0., u_size);
    fadeX = smoothstep(0., aa, xNonSmooth) * smoothstep(1., 1. - aa, xNonSmooth);
    distortion *= fadeX;
  }

  vec2 dudx = dFdx(v_imageUV);
  vec2 dudy = dFdy(v_imageUV);
  vec2 grainUV = v_imageUV - .5;
  grainUV *= (.8 / vec2(length(dudx), length(dudy)));
  grainUV += .5;
  if (u_grainMixer > 0.) {
    float grain = valueNoise(grainUV);
    grain = smoothstep(.4, .7, grain);
    grain *= u_grainMixer;
    distortion = mix(distortion, 0., grain);
  }

  shadows = min(shadows, 1.);
  shadows += maskStrokeInner;
  shadows *= mask;
  shadows = min(shadows, 1.);
  shadows *= pow(u_shadows, 2.);
  shadows = clamp(shadows, 0., 1.);

  distortion *= 3. * u_distortion;
  frameFade *= u_distortion;

  fractOrigUV.x += distortion;
  floorOrigUV = rotateAspect(floorOrigUV, -patternRotation, u_imageAspectRatio);
  fractOrigUV = rotateAspect(fractOrigUV, -patternRotation, u_imageAspectRatio);

  uv = (floorOrigUV + fractOrigUV) / patternSize;
  uv += pow(maskStroke, 4.);

  uv += vec2(.5);

  uv = mix(v_imageUV, uv, smoothstep(0., .7, mask));
  float blur = mix(0., 50., u_blur);
  blur = mix(0., blur, smoothstep(.5, 1., mask));

  float edgeDistortion = mix(.0, .04, u_edges);
  edgeDistortion += .06 * frameFade * u_edges;
  edgeDistortion *= mask;
  float frame = getUvFrame(uv, edgeDistortion);

  float stretch = 1. - smoothstep(0., .5, xNonSmooth) * smoothstep(1., 1. - .5, xNonSmooth);
  stretch = pow(stretch, 2.);
  stretch *= mask;
  stretch *= getUvFrame(uv, .1 + .05 * mask * frameFade);
  uv.y = mix(uv.y, .5, u_stretch * stretch);

  vec4 image = getBlur(u_image, uv, 1. / u_resolution / u_pixelRatio, vec2(0., 1.), blur);
  image.rgb *= image.a;
  vec4 backColor = u_colorBack;
  backColor.rgb *= backColor.a;
  vec4 highlightColor = u_colorHighlight;
  highlightColor.rgb *= highlightColor.a;
  vec4 shadowColor = u_colorShadow;

  vec3 color = highlightColor.rgb * highlights;
  float opacity = highlightColor.a * highlights;

  shadows = mix(shadows * shadowColor.a, 0., highlights);
  color = mix(color, shadowColor.rgb * shadowColor.a, .5 * shadows);
  color += .5 * pow(shadows, .5) * shadowColor.rgb;
  opacity += shadows;
  color = clamp(color, vec3(0.), vec3(1.));
  opacity = clamp(opacity, 0., 1.);

  color += image.rgb * (1. - opacity) * frame;
  opacity += image.a * (1. - opacity) * frame;

  color += backColor.rgb * (1. - opacity);
  opacity += backColor.a * (1. - opacity);

  if (u_grainOverlay > 0.) {
    float grainOverlay = valueNoise(rotate(grainUV, 1.) + vec2(3.));
    grainOverlay = mix(grainOverlay, valueNoise(rotate(grainUV, 2.) + vec2(-1.)), .5);
    grainOverlay = pow(grainOverlay, 1.3);

    float grainOverlayV = grainOverlay * 2. - 1.;
    vec3 grainOverlayColor = vec3(step(0., grainOverlayV));
    float grainOverlayStrength = u_grainOverlay * abs(grainOverlayV);
    grainOverlayStrength = pow(grainOverlayStrength, .8);
    grainOverlayStrength *= mask;
    color = mix(color, grainOverlayColor, .35 * grainOverlayStrength);

    opacity += .5 * grainOverlayStrength;
  }
  opacity = clamp(opacity, 0., 1.);

  fragColor = vec4(color, opacity);
}`

let painter = null
const formats = new WeakMap()

/**
 * A CSS colour as the shader's RGBA, 0 to 1: a token is resolved where the
 * canvas sits (its theme, its scheme), and the colour is painted on a
 * one-pixel 2D canvas to read its channels. A colour the browser cannot
 * read is Paper's grey.
 *
 * @param {HTMLCanvasElement} canvas the canvas whose style resolves a var()
 * @param {string} color
 * @returns {number[]}
 */
function rgba(canvas, color) {
  canvas.style.color = String(color)
  const computed = canvas.style.color ? getComputedStyle(canvas).color : ""
  canvas.style.removeProperty("color")
  if (!computed) return [0.5, 0.5, 0.5, 1]

  painter ||= document.createElement("canvas").getContext("2d", { willReadFrequently: true })
  painter.clearRect(0, 0, 1, 1)
  painter.fillStyle = computed
  painter.fillRect(0, 0, 1, 1)
  return Array.from(painter.getImageData(0, 0, 1, 1).data, (channel) => channel / 255)
}

/**
 * Compiles one shader; null (and the log on the console) when it fails.
 *
 * @param {WebGL2RenderingContext} gl
 * @param {number} type
 * @param {string} source
 * @returns {WebGLShader|null}
 */
function compile(gl, type, source) {
  const shader = gl.createShader(type)
  if (!shader) return null
  gl.shaderSource(shader, source)
  gl.compileShader(shader)
  if (gl.getShaderParameter(shader, gl.COMPILE_STATUS)) return shader
  if (!gl.isContextLost()) console.error(`fluted-glass: the shader did not compile: ${gl.getShaderInfoLog(shader)}`)
  gl.deleteShader(shader)
  return null
}

/**
 * The canvas's WebGL2 context with the Fluted Glass program in use, the
 * full-canvas pair of triangles bound and the uniforms' locations; null
 * where WebGL2 is missing or the program fails.
 *
 * @param {HTMLCanvasElement} canvas
 * @returns {Object|null}
 */
function mount(canvas) {
  const gl = canvas.getContext?.("webgl2")
  if (!gl) return null

  const vertex = compile(gl, gl.VERTEX_SHADER, VERTEX)
  const fragment = compile(gl, gl.FRAGMENT_SHADER, FRAGMENT)
  if (!vertex || !fragment) return null
  const program = gl.createProgram()
  gl.attachShader(program, vertex)
  gl.attachShader(program, fragment)
  gl.linkProgram(program)
  gl.deleteShader(vertex)
  gl.deleteShader(fragment)
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) return null
  gl.useProgram(program)

  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer())
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, -1, 1, 1, -1, 1, 1]), gl.STATIC_DRAW)
  gl.enableVertexAttribArray(0)
  gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0)

  const uniforms = {}
  for (const name of UNIFORMS) uniforms[name] = gl.getUniformLocation(program, name)
  gl.uniform1f(uniforms.u_imageAspectRatio, 1)
  return { canvas, gl, uniforms, src: null, texture: null, textured: false, resizer: null }
}

/**
 * The setting a control reports: a Poetry event's value (a slider's
 * first), else the field's own.
 *
 * @param {Event} event
 * @returns {*}
 */
function reading(event) {
  const detail = event.detail
  if (detail && typeof detail === "object" && "value" in detail) {
    return Array.isArray(detail.value) ? detail.value[0] : detail.value
  }
  return event.target?.value
}

export default class extends Controller {
  static targets = ["image", "canvas"]

  static values = {
    // The image's address.
    src: String,
    // cover, contain or none.
    fit: { type: String, default: "cover" },
    // Any CSS colour, a theme's var() included.
    colorBack: { type: String, default: "#00000000" },
    colorShadow: { type: String, default: "#000000" },
    colorHighlight: { type: String, default: "#ffffff" },
    // The shader's numbers, as the helper's options say.
    size: { type: Number, default: 0.5 },
    shadows: { type: Number, default: 0.25 },
    highlights: { type: Number, default: 0.1 },
    angle: { type: Number, default: 0 },
    // lines, lines_irregular, wave, zigzag or pattern.
    shape: { type: String, default: "lines" },
    // prism, lens, contour, cascade or flat.
    distortionShape: { type: String, default: "prism" },
    distortion: { type: Number, default: 0.5 },
    shift: { type: Number, default: 0 },
    stretch: { type: Number, default: 0 },
    blur: { type: Number, default: 0 },
    edges: { type: Number, default: 0.25 },
    margin: { type: Number, default: 0 },
    grainMixer: { type: Number, default: 0 },
    grainOverlay: { type: Number, default: 0 },
    scale: { type: Number, default: 1 }
  }

  #booted = false
  #drawing = null
  #frame = null
  #initial = null
  #restoreQueued = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    for (const type of CONTROL_EVENTS) scope.listen(document, type, (event) => this.#tune(event))
    // Ahead of Turbo's own listener, so a bound form never posts.
    scope.listen(document, "submit", (event) => this.#submitted(event), { capture: true })
    // A class or a theme attribute may change what a token colour resolves to.
    const page = new MutationObserver(() => this.#queue())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["class", "data-theme", "style"] })
    scope.defer(() => page.disconnect())
    scope.defer(() => {
      if (this.#frame !== null) cancelAnimationFrame(this.#frame)
      this.#frame = null
    })
    this.#initial ||= this.#settings()
    this.#booted = true
    this.#mountCanvas()
    this.#queue()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
    this.#unmount()
  }

  srcValueChanged() { this.#changed() }
  fitValueChanged() { this.#changed() }
  colorBackValueChanged() { this.#changed() }
  colorShadowValueChanged() { this.#changed() }
  colorHighlightValueChanged() { this.#changed() }
  sizeValueChanged() { this.#changed() }
  shadowsValueChanged() { this.#changed() }
  highlightsValueChanged() { this.#changed() }
  angleValueChanged() { this.#changed() }
  shapeValueChanged() { this.#changed() }
  distortionShapeValueChanged() { this.#changed() }
  distortionValueChanged() { this.#changed() }
  shiftValueChanged() { this.#changed() }
  stretchValueChanged() { this.#changed() }
  blurValueChanged() { this.#changed() }
  edgesValueChanged() { this.#changed() }
  marginValueChanged() { this.#changed() }
  grainMixerValueChanged() { this.#changed() }
  grainOverlayValueChanged() { this.#changed() }
  scaleValueChanged() { this.#changed() }

  // A button's command (commandfor this element): --set applies the JSON
  // options in the button's value, --reset puts back the page's values
  // and resets the bound forms.
  command(event) {
    if (event.command === "--set") {
      let options
      try {
        options = JSON.parse(event.source?.value ?? "")
      } catch (_error) {
        return
      }
      if (options && typeof options === "object") this.#assign(options)
    } else if (event.command === "--reset") {
      this.#assign(this.#initial)
      for (const element of this.#bound()) if (element instanceof HTMLFormElement) element.reset()
    } else {
      return
    }
    this.#queue()
  }

  /**
   * A value changed: draw (and move the bound controls) on the next frame.
   *
   * @returns {void}
   */
  #changed() {
    if (this.#booted) this.#queue()
  }

  /**
   * Asks for one frame that brings everything in line with the values.
   *
   * @returns {void}
   */
  #queue() {
    if (this.#frame !== null || !this.#booted) return
    this.#frame = requestAnimationFrame(() => this.#render())
  }

  /**
   * The frame: the <img> takes src and fit, the bound controls the
   * values, and the shader its uniforms (a new src starts its texture's
   * load) and draws.
   *
   * @returns {void}
   */
  #render() {
    this.#frame = null
    if (!this.#booted) return
    this.#reflectImage()
    this.#reflectControls()
    const drawing = this.#drawing
    if (!drawing) return
    if (drawing.src !== this.srcValue) this.#load(drawing, this.srcValue)
    this.#applyUniforms(drawing)
    this.#draw()
  }

  /**
   * Mounts the shader on the canvas target and sizes it; the frame after
   * loads the texture. Without WebGL2 nothing is mounted and the <img>
   * stays.
   *
   * @returns {void}
   */
  #mountCanvas() {
    if (!this.hasCanvasTarget) return
    const drawing = mount(this.canvasTarget)
    if (!drawing) return

    this.#drawing = drawing
    drawing.resizer = new ResizeObserver(() => {
      if (this.#resize()) this.#draw()
    })
    drawing.resizer.observe(drawing.canvas)
    this.#resize()
  }

  /**
   * Loads an image as the shader's texture, with CORS; the drawing keeps
   * its last picture meanwhile. A load that a newer src overtook is
   * dropped; one that fails clears the canvas.
   *
   * @param {Object} drawing the mount the texture is for
   * @param {string} src
   * @returns {void}
   */
  #load(drawing, src) {
    drawing.src = src
    if (!src) return
    const image = new Image()
    image.crossOrigin = "anonymous"
    image.decoding = "async"
    const current = () => this.#drawing === drawing && drawing.src === src
    image.addEventListener("load", () => {
      if (current()) this.#upload(drawing, image)
    }, { once: true })
    image.addEventListener("error", () => {
      if (!current()) return
      drawing.textured = false
      this.#queue()
    }, { once: true })
    image.src = src
  }

  /**
   * Uploads a loaded image to texture unit 0 with its mipmaps, as Paper's
   * mount does, tells the shader its aspect ratio, and draws.
   *
   * @param {Object} drawing
   * @param {HTMLImageElement} image
   * @returns {void}
   */
  #upload(drawing, image) {
    const { gl, uniforms } = drawing
    gl.activeTexture(gl.TEXTURE0)
    if (drawing.texture) gl.deleteTexture(drawing.texture)
    drawing.texture = gl.createTexture()
    gl.bindTexture(gl.TEXTURE_2D, drawing.texture)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)
    try {
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, image)
    } catch (_error) {
      drawing.textured = false
      this.#queue()
      return
    }
    gl.generateMipmap(gl.TEXTURE_2D)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR_MIPMAP_LINEAR)
    gl.uniform1i(uniforms.u_image, 0)
    gl.uniform1f(uniforms.u_imageAspectRatio, image.naturalWidth / image.naturalHeight)
    drawing.textured = true
    this.#queue()
  }

  /**
   * Releases the context and puts a fresh canvas in the old one's place:
   * a lost context never comes back to the same canvas.
   *
   * @returns {void}
   */
  #unmount() {
    const drawing = this.#drawing
    this.#drawing = null
    if (!drawing) return

    drawing.resizer?.disconnect()
    drawing.gl.getExtension("WEBGL_lose_context")?.loseContext()
    const { canvas } = drawing
    if (canvas.parentNode) {
      const fresh = canvas.cloneNode(false)
      fresh.removeAttribute("width")
      fresh.removeAttribute("height")
      canvas.replaceWith(fresh)
    }
  }

  /**
   * Sizes the drawing buffer to the canvas's box as Paper's mount does,
   * and tells the shader. Answers whether the box has a size.
   *
   * @returns {boolean}
   */
  #resize() {
    const drawing = this.#drawing
    if (!drawing) return false
    const { canvas, gl, uniforms } = drawing
    const width = canvas.clientWidth
    const height = canvas.clientHeight
    if (!width || !height) return false

    const ratio = Math.max(window.devicePixelRatio || 1, MIN_PIXEL_RATIO)
    const room = Math.min(1, Math.sqrt(MAX_PIXEL_COUNT / (width * ratio * height * ratio)))
    const pixelWidth = Math.round(width * ratio * room)
    const pixelHeight = Math.round(height * ratio * room)
    if (canvas.width !== pixelWidth) canvas.width = pixelWidth
    if (canvas.height !== pixelHeight) canvas.height = pixelHeight
    gl.viewport(0, 0, pixelWidth, pixelHeight)
    gl.uniform2f(uniforms.u_resolution, pixelWidth, pixelHeight)
    gl.uniform1f(uniforms.u_pixelRatio, pixelWidth / width)
    return true
  }

  /**
   * Sends every value to the shader: the numbers (the original's for one
   * that is not a number), the margin on all four sides, the fit, the
   * ribs' course and bend, the scale and the three colours.
   *
   * @param {Object} drawing
   * @returns {void}
   */
  #applyUniforms(drawing) {
    const { canvas, gl, uniforms } = drawing
    for (const [name, [fallback, uniform]] of Object.entries(NUMBERS)) {
      const number = this[`${name}Value`]
      gl.uniform1f(uniforms[uniform], Number.isFinite(number) ? number : fallback)
    }
    const margin = Number.isFinite(this.marginValue) ? this.marginValue : 0
    for (const uniform of MARGINS) gl.uniform1f(uniforms[uniform], margin)
    gl.uniform1f(uniforms.u_scale, this.scaleValue > 0 ? this.scaleValue : 1)
    gl.uniform1f(uniforms.u_fit, ENUMS.fit[this.fitValue] ?? ENUMS.fit.cover)
    gl.uniform1f(uniforms.u_shape, ENUMS.shape[this.shapeValue] ?? ENUMS.shape.lines)
    gl.uniform1f(uniforms.u_distortionShape, ENUMS.distortionShape[this.distortionShapeValue] ?? ENUMS.distortionShape.prism)
    for (const [name, uniform] of Object.entries(COLORS)) gl.uniform4fv(uniforms[uniform], rgba(canvas, this[`${name}Value`]))
  }

  /**
   * Draws one frame once the texture is in, or clears the canvas, and
   * says on the root whether the shader shows.
   *
   * @returns {void}
   */
  #draw() {
    const drawing = this.#drawing
    if (!drawing) return
    const { gl } = drawing
    gl.clear(gl.COLOR_BUFFER_BIT)
    if (drawing.textured) gl.drawArrays(gl.TRIANGLES, 0, 6)
    if (this.element.hasAttribute("data-drawn") !== drawing.textured) {
      this.element.toggleAttribute("data-drawn", drawing.textured)
    }
  }

  /**
   * The <img> follows src and fit, so it is right without WebGL2 and
   * before the texture is in.
   *
   * @returns {void}
   */
  #reflectImage() {
    if (!this.hasImageTarget) return
    const image = this.imageTarget
    if (this.srcValue && image.getAttribute("src") !== this.srcValue) image.setAttribute("src", this.srcValue)
    if (image.dataset.fit !== this.fitValue) image.dataset.fit = this.fitValue
  }

  /**
   * Moves every control bound to this element to its option's value: a
   * readout's text, a slider's or a select's value, a toggle group's
   * pressed item (none when the value is none of its items), a field's
   * text unless it has focus. Each is written only when it differs.
   *
   * @returns {void}
   */
  #reflectControls() {
    for (const element of this.#bound()) {
      const readout = element.getAttribute(READOUT)
      if (readout) {
        this.#writeReadout(element, readout)
        continue
      }
      const name = OPTIONS[element.getAttribute(OPTION)]
      if (!name || element instanceof HTMLFormElement) continue
      const value = this[`${name}Value`]
      const slot = element.dataset.slot
      if (slot === "slider") {
        const current = element.getAttribute(SLIDER_VALUE)
        if (current !== JSON.stringify([value])) element.setAttribute(SLIDER_VALUE, JSON.stringify([value]))
      } else if (slot === "select") {
        if (element.getAttribute(SELECT_VALUE) !== String(value)) element.setAttribute(SELECT_VALUE, String(value))
      } else if (slot === "toggle-group") {
        this.#pressOnly(element, String(value))
      } else if ("value" in element && element !== document.activeElement && element.value !== String(value)) {
        element.value = String(value)
      }
    }
  }

  /**
   * Presses the toggle group's item whose value is the option's, through
   * the group's own controller, or none.
   *
   * @param {Element} group
   * @param {string} value
   * @returns {void}
   */
  #pressOnly(group, value) {
    const items = Array.from(group.querySelectorAll('[data-slot="toggle-group-item"]'))
    const pressed = items.find((item) => item.hasAttribute("data-pressed"))?.dataset.value ?? ""
    const wanted = items.some((item) => item.dataset.value === value) ? value : ""
    if (pressed === wanted) return
    this.application.getControllerForElementAndIdentifier(group, TOGGLE_GROUP)?.setValue(wanted)
  }

  /**
   * Writes a readout in the form the server wrote it.
   *
   * @param {Element} element
   * @param {string} option
   * @returns {void}
   */
  #writeReadout(element, option) {
    const name = OPTIONS[option]
    if (!name) return
    let format = formats.get(element)
    if (!format) {
      const match = FIGURE.exec(element.textContent)
      format = { decimals: match?.[1]?.length ?? 0, unit: match?.[2] ?? "" }
      formats.set(element, format)
    }
    const value = this[`${name}Value`]
    const text = typeof value === "number" ? `${value.toFixed(format.decimals)}${format.unit}` : String(value)
    if (element.textContent !== text) element.textContent = text
  }

  /**
   * The elements on the page bound to this one by its id.
   *
   * @returns {Element[]}
   */
  #bound() {
    const id = this.element.id
    if (!id) return []
    return Array.from(document.querySelectorAll(`[${FOR}]`)).filter((element) => element.getAttribute(FOR) === id)
  }

  /**
   * Every option's value, by the helper's names.
   *
   * @returns {Object}
   */
  #settings() {
    return Object.fromEntries(Object.entries(OPTIONS).map(([option, name]) => [option, this[`${name}Value`]]))
  }

  /**
   * Sets the values the options name, each as its value's kind; a word
   * the shader does not know, a blank address or a number that is not one
   * is left out.
   *
   * @param {Object} options by the helper's names
   * @returns {void}
   */
  #assign(options) {
    for (const [option, setting] of Object.entries(options)) {
      const name = OPTIONS[option]
      if (!name) continue
      const next = this.#coerce(name, setting)
      if (next !== undefined && next !== this[`${name}Value`]) this[`${name}Value`] = next
    }
  }

  /**
   * A setting as the value's kind, or undefined when it is not one.
   *
   * @param {string} name the value's name
   * @param {*} setting
   * @returns {number|string|undefined}
   */
  #coerce(name, setting) {
    if (typeof this[`${name}Value`] === "number") {
      const number = Number(setting)
      return setting === "" || setting === null || !Number.isFinite(number) ? undefined : number
    }
    const text = String(setting ?? "")
    if (name === "src") return text.trim() || undefined
    if (ENUMS[name]) return text in ENUMS[name] ? text : undefined
    return text
  }

  /**
   * A control naming this element and one of its options moved: take its
   * setting, then bring the bound controls in line (a toggle group let go
   * of its only pressed item is pressed again).
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const id = this.element.id
    const control = id && event.target?.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const option = control.getAttribute(OPTION)
    if (!option) return
    this.#assign({ [option]: reading(event) })
    this.#queue()
  }

  /**
   * A form bound to this element was submitted: it applies the option
   * fields inside it and does not post.
   *
   * @param {SubmitEvent} event
   * @returns {void}
   */
  #submitted(event) {
    const form = event.target
    const id = this.element.id
    if (!id || !(form instanceof HTMLFormElement) || form.getAttribute(FOR) !== id) return
    event.preventDefault()
    const options = {}
    for (const field of form.querySelectorAll(`[${OPTION}]`)) options[field.getAttribute(OPTION)] = field.value
    this.#assign(options)
    this.#queue()
  }

  /**
   * A morph touched the element: once its burst settles, mount again on a
   * canvas the morph replaced, or size the one it reset; the frame after
   * draws and puts back what the morph took.
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      if (this.hasCanvasTarget && this.#drawing?.canvas !== this.canvasTarget) {
        this.#unmount()
        this.#mountCanvas()
      } else {
        this.#resize()
      }
      this.#queue()
    })
  }
}
