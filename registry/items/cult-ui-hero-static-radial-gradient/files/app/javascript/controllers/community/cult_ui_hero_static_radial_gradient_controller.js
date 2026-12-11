// Hero static radial gradient: Paper's Static Radial Gradient shader on one
// of the hero's two visuals, the desktop pill or the phone's band behind the
// hero's foot. The server renders each visual with this controller on it and
// a canvas over a fallback (a soft round blob of the palette on the back
// colour). Only the visual the page shows draws: the other has no box, so it
// holds no WebGL context, and it takes one when a resize shows it, while the
// one hidden then lets its own go.
//
// The shader reads no image and no clock: it draws as soon as the program is
// mounted, and the visual wears data-drawn then, which hides the fallback.
// There is no frame loop. It draws again when the visual is resized, when a
// setting changes, when a token colour resolves to another colour, and when a
// Turbo morph resets the canvas.
//
// The desktop pill shows the middle of the shader's box (the box value,
// 1280 by 720: never wider than the pill, centred on it); the phone's
// visual is its own box. The canvas is sized to its visual at twice the
// CSS pixels, or the screen's own ratio if higher. Colours are any CSS
// colour, theme tokens included, read through the canvas's computed style
// and read again when <html>'s class, style or data-theme changes.
//
// The parts another shader changes are marked "Per shader".
//
// Adapted from cult-ui's hero-static-radial-gradient (MIT, Copyright (c)
// 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
// fragment shader, the object's coordinates and the mount's sizing are
// adapted from Paper Shaders, @paper-design/shaders 0.0.81 (Apache-2.0,
// Copyright 2026 Paper), https://github.com/paper-design/shaders - powered
// by Paper Shaders, https://shaders.paper.design. Changed here: the vertex
// shader keeps only the coordinates the fragment shader reads (fit
// contain, scale 1 and no rotation, offset or origin), placed in the
// shader's box rather than the canvas; and the precision is high from the
// start, as Paper's mount raises it where medium falls short.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// Per shader: the most colours Static Radial Gradient blends.
const MAX_COLORS = 10
// Paper's mount renders at least two device pixels per CSS pixel, and no
// more than four 1080p screens' worth.
const MIN_PIXEL_RATIO = 2
const MAX_PIXEL_COUNT = 1920 * 1080 * 4
// Per shader: the parameters, for any the element does not carry, and each
// one's uniform.
const DEFAULTS = {
  radius: 0.98,
  focalDistance: 0,
  focalAngle: 0,
  falloff: 0.9,
  mixing: 0.7,
  distortion: 0,
  distortionShift: 0,
  distortionFreq: 12,
  grainMixer: 1,
  grainOverlay: 0.5
}
const PARAMS = {
  radius: "u_radius",
  focalDistance: "u_focalDistance",
  focalAngle: "u_focalAngle",
  falloff: "u_falloff",
  mixing: "u_mixing",
  distortion: "u_distortion",
  distortionShift: "u_distortionShift",
  distortionFreq: "u_distortionFreq",
  grainMixer: "u_grainMixer",
  grainOverlay: "u_grainOverlay"
}
const UNIFORMS = ["u_resolution", "u_pixelRatio", "u_box", "u_colorBack", "u_colors", "u_colorsCount",
  ...Object.values(PARAMS)]

// Per shader (the coordinates it reads): Paper's object coordinates with
// fit contain, for a pixel's place in the shader's box. The box is u_box in
// CSS pixels, centred on the canvas, or the canvas itself when u_box is 0.
const VERTEX = `#version 300 es
precision highp float;

layout(location = 0) in vec4 a_position;

uniform vec2 u_resolution;
uniform float u_pixelRatio;
uniform vec2 u_box;

out vec2 v_objectUV;

void main() {
  gl_Position = a_position;
  vec2 size = u_resolution / u_pixelRatio;
  vec2 box = u_box.x > 0. ? u_box : size;
  vec2 uv = a_position.xy * .5 * size / box;

  vec2 objectBoxSize = vec2(min(box.x, box.y));
  v_objectUV = uv * box / objectBoxSize;
}`

// Per shader: Paper's Static Radial Gradient fragment shader.
const FRAGMENT = `#version 300 es
precision highp float;

uniform vec4 u_colorBack;
uniform vec4 u_colors[${MAX_COLORS}];
uniform float u_colorsCount;

uniform float u_radius;
uniform float u_focalDistance;
uniform float u_focalAngle;
uniform float u_falloff;
uniform float u_mixing;
uniform float u_distortion;
uniform float u_distortionShift;
uniform float u_distortionFreq;
uniform float u_grainMixer;
uniform float u_grainOverlay;

in vec2 v_objectUV;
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

float noise(vec2 n, vec2 seedOffset) {
  return valueNoise(n + seedOffset);
}

vec2 getPosition(int i, float t) {
  float a = float(i) * .37;
  float b = .6 + mod(float(i), 3.) * .3;
  float c = .8 + mod(float(i + 1), 4.) * 0.25;

  float x = sin(t * b + a);
  float y = cos(t * c + a * 1.5);

  return .5 + .5 * vec2(x, y);
}

void main() {
  vec2 uv = 2. * v_objectUV;
  vec2 grainUV = uv * 1000.;

  vec2 center = vec2(0.);
  float angleRad = -radians(u_focalAngle + 90.);
  vec2 focalPoint = vec2(cos(angleRad), sin(angleRad)) * u_focalDistance;
  float radius = u_radius;

  vec2 c_to_uv = uv - center;
  vec2 f_to_uv = uv - focalPoint;
  vec2 f_to_c = center - focalPoint;
  float r = length(c_to_uv);

  float fragAngle = atan(c_to_uv.y, c_to_uv.x);
  float angleDiff = fract((fragAngle - angleRad + PI) / TWO_PI) * TWO_PI - PI;

  float halfAngle = acos(clamp(radius / max(u_focalDistance, 1e-4), 0.0, 1.0));
  float e0 = 0.6 * PI, e1 = halfAngle;
  float lo = min(e0, e1), hi = max(e0, e1);
  float s  = smoothstep(lo, hi, abs(angleDiff));
  float isInSector = (e1 >= e0) ? (1.0 - s) : s;

  float a = dot(f_to_uv, f_to_uv);
  float b = -2.0 * dot(f_to_uv, f_to_c);
  float c = dot(f_to_c, f_to_c) - radius * radius;

  float discriminant = b * b - 4.0 * a * c;
  float t = 1.0;

  if (discriminant >= 0.0) {
    float sqrtD = sqrt(discriminant);
    float div = max(1e-4, 2.0 * a);
    float t0 = (-b - sqrtD) / div;
    float t1 = (-b + sqrtD) / div;
    t = max(t0, t1);
    if (t < 0.0) t = 0.0;
  }

  float dist = length(f_to_uv);
  float normalized = dist / max(1e-4, length(f_to_uv * t));
  float shape = clamp(normalized, 0.0, 1.0);

  float falloffMapped = mix(.2 + .8 * max(0., u_falloff + 1.), mix(1., 15., u_falloff * u_falloff), step(.0, u_falloff));

  float falloffExp = mix(falloffMapped, 1., shape);
  shape = pow(shape, falloffExp);
  shape = 1. - clamp(shape, 0., 1.);


  float outerMask = .002;
  float outer = 1.0 - smoothstep(radius - outerMask, radius + outerMask, r);
  outer = mix(outer, 1., isInSector);

  shape = mix(0., shape, outer);
  shape *= 1. - smoothstep(radius - .01, radius, r);

  float angle = atan(f_to_uv.y, f_to_uv.x);
  shape -= pow(u_distortion, 2.) * shape * pow(abs(sin(PI * clamp(length(f_to_uv) - 0.2 + u_distortionShift, 0.0, 1.0))), 4.0) * (sin(u_distortionFreq * angle) + cos(floor(0.65 * u_distortionFreq) * angle));

  float mixerGrain = 0.;
  if (u_grainMixer > 0.) {
    mixerGrain = .4 * u_grainMixer * (noise(grainUV, vec2(0.)) - .5);
  }

  float mixer = shape * u_colorsCount + mixerGrain;
  vec4 gradient = u_colors[0];
  gradient.rgb *= gradient.a;

  float outerShape = 0.;
  for (int i = 1; i < ${MAX_COLORS + 1}; i++) {
    if (i > int(u_colorsCount)) break;
    float mLinear = clamp(mixer - float(i - 1), 0.0, 1.0);

    float aa = fwidth(mLinear);
    float width = min(u_mixing, 0.5);
    float t = clamp((mLinear - (0.5 - width - aa)) / (2. * width + 2. * aa), 0., 1.);
    float p = mix(2., 1., clamp((u_mixing - 0.5) * 2., 0., 1.));
    float m = t < 0.5
      ? 0.5 * pow(2. * t, p)
      : 1. - 0.5 * pow(2. * (1. - t), p);

    float quadBlend = clamp((u_mixing - 0.5) * 2., 0., 1.);
    m = mix(m, m * m, 0.5 * quadBlend);
    
    if (i == 1) {
      outerShape = m;
    }

    vec4 c = u_colors[i - 1];
    c.rgb *= c.a;
    gradient = mix(gradient, c, m);
  }

  vec3 color = gradient.rgb * outerShape;
  float opacity = gradient.a * outerShape;

  vec3 bgColor = u_colorBack.rgb * u_colorBack.a;
  color = color + bgColor * (1.0 - opacity);
  opacity = opacity + u_colorBack.a * (1.0 - opacity);

  if (u_grainOverlay > 0.) {
    float grainOverlay = valueNoise(rotate(grainUV, 1.) + vec2(3.));
    grainOverlay = mix(grainOverlay, valueNoise(rotate(grainUV, 2.) + vec2(-1.)), .5);
    grainOverlay = pow(grainOverlay, 1.3);

    float grainOverlayV = grainOverlay * 2. - 1.;
    vec3 grainOverlayColor = vec3(step(0., grainOverlayV));
    float grainOverlayStrength = u_grainOverlay * abs(grainOverlayV);
    grainOverlayStrength = pow(grainOverlayStrength, .8);
    color = mix(color, grainOverlayColor, .35 * grainOverlayStrength);

    opacity += .5 * grainOverlayStrength;
  }
  opacity = clamp(opacity, 0., 1.);

  fragColor = vec4(color, opacity);
}
`

let painter = null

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
  if (!gl.isContextLost()) console.error(`hero-static-radial-gradient: the shader did not compile: ${gl.getShaderInfoLog(shader)}`)
  gl.deleteShader(shader)
  return null
}

/**
 * The canvas's WebGL2 context with the program in use, the full-canvas
 * pair of triangles bound and the uniforms' locations; null where WebGL2
 * is missing or the program fails.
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
  return { canvas, gl, uniforms, colors: "" }
}

export default class extends Controller {
  static targets = ["canvas"]

  static values = {
    // The blob's palette, rim first: CSS colours, a theme's var() included.
    colors: Array,
    // The colour behind the blob.
    back: { type: String, default: "#ffffff00" },
    // Per shader: the parameters, by name (radius, focalDistance,
    // focalAngle, falloff, mixing, distortion, distortionShift,
    // distortionFreq, grainMixer, grainOverlay).
    params: Object,
    // The shader's box in CSS pixels, [width, height], centred on the
    // visual and never wider than it; empty for the visual's own box.
    box: Array
  }

  #booted = false
  #drawing = null
  #restoreQueued = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    // A class or a theme attribute may change what a token colour resolves to.
    const page = new MutationObserver(() => this.#pageChanged())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["class", "data-theme", "style"] })
    scope.defer(() => page.disconnect())
    // The visual's box: none while the breakpoint hides it.
    const resizer = new ResizeObserver(() => this.#fit())
    resizer.observe(this.element)
    scope.defer(() => resizer.disconnect())
    this.#booted = true
    this.#fit()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
    this.#unmount()
  }

  colorsValueChanged() {
    if (this.#booted && this.#applyColors()) this.#draw()
  }

  backValueChanged() {
    if (this.#booted && this.#applyColors()) this.#draw()
  }

  paramsValueChanged() {
    if (!this.#booted || !this.#drawing) return
    this.#applyParams()
    this.#draw()
  }

  boxValueChanged() {
    if (this.#booted && this.#resize()) this.#draw()
  }

  /**
   * Mounts the shader when the visual has a box and lets it go when the
   * visual loses its box; otherwise sizes it again and draws.
   *
   * @returns {void}
   */
  #fit() {
    if (!this.#booted) return
    const shown = this.element.clientWidth > 0 && this.element.clientHeight > 0
    if (shown && !this.#drawing) {
      this.#mountCanvas()
    } else if (!shown && this.#drawing) {
      this.#unmount()
    } else if (this.#resize()) {
      this.#draw()
    }
  }

  /**
   * Per shader: mounts the shader on the canvas target and draws it at
   * once, as it reads no image; without WebGL2 nothing is mounted and the
   * fallback stays.
   *
   * @returns {void}
   */
  #mountCanvas() {
    if (!this.hasCanvasTarget) return
    const drawing = mount(this.canvasTarget)
    if (!drawing) return

    this.#drawing = drawing
    this.#applyColors()
    this.#applyParams()
    this.#resize()
    this.#draw()
  }

  /**
   * Releases the context and puts a fresh canvas in the old one's place
   * (a lost context never comes back to the same canvas); the fallback
   * shows again.
   *
   * @returns {void}
   */
  #unmount() {
    const drawing = this.#drawing
    this.#drawing = null
    this.element.removeAttribute("data-drawn")
    if (!drawing) return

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
   * and tells the shader its box: the box value, no wider than the
   * canvas, or the canvas itself. Answers whether the canvas has a size.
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
    const [boxWidth, boxHeight] = this.boxValue.map(Number)
    const boxed = boxWidth > 0 && boxHeight > 0
    gl.uniform2f(uniforms.u_box, boxed ? Math.min(boxWidth, width) : 0, boxed ? boxHeight : 0)
    return true
  }

  /**
   * Sends the palette and the back colour to the shader (the back colour
   * is also what the canvas clears to). Answers whether they changed.
   *
   * @returns {boolean}
   */
  #applyColors() {
    const drawing = this.#drawing
    if (!drawing) return false
    const { canvas, gl, uniforms } = drawing
    const colors = this.colorsValue.slice(0, MAX_COLORS)
    const flat = new Float32Array(MAX_COLORS * 4)
    colors.forEach((color, index) => flat.set(rgba(canvas, color), index * 4))
    const back = rgba(canvas, this.backValue)
    const key = `${colors.length}:${flat.join(",")}:${back.join(",")}`
    if (key === drawing.colors) return false

    drawing.colors = key
    gl.uniform4fv(uniforms.u_colors, flat)
    gl.uniform1f(uniforms.u_colorsCount, colors.length)
    gl.uniform4fv(uniforms.u_colorBack, back)
    gl.clearColor(back[0] * back[3], back[1] * back[3], back[2] * back[3], back[3])
    return true
  }

  /**
   * Per shader: sends the parameters to the shader, Paper's (the
   * original's) for any not given.
   *
   * @returns {void}
   */
  #applyParams() {
    const { gl, uniforms } = this.#drawing
    const params = { ...DEFAULTS, ...this.paramsValue }
    for (const [name, uniform] of Object.entries(PARAMS)) {
      const number = Number(params[name])
      gl.uniform1f(uniforms[uniform], Number.isFinite(number) ? number : DEFAULTS[name])
    }
  }

  /**
   * Draws the shader once and says on the visual that it shows.
   *
   * @returns {void}
   */
  #draw() {
    const drawing = this.#drawing
    if (!drawing) return
    const { gl } = drawing
    gl.clear(gl.COLOR_BUFFER_BIT)
    gl.drawArrays(gl.TRIANGLES, 0, 6)
    if (!this.element.hasAttribute("data-drawn")) this.element.toggleAttribute("data-drawn", true)
  }

  /**
   * The page's root changed: a token colour may resolve to another colour.
   *
   * @returns {void}
   */
  #pageChanged() {
    if (this.#booted && this.#applyColors()) this.#draw()
  }

  /**
   * A morph touched the visual: once its burst settles, mount again on a
   * canvas the morph replaced, or size and draw the one it reset (which
   * puts data-drawn back).
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      if (this.#drawing && this.hasCanvasTarget && this.#drawing.canvas !== this.canvasTarget) this.#unmount()
      this.#fit()
      this.#draw()
    })
  }
}
