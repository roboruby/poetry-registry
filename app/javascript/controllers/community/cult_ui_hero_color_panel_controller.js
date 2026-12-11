// Hero color panel: Paper's Color Panels shader on one of the hero's two
// visuals, the desktop pill or the phone's band behind the hero's foot.
// The server renders each visual with this controller on it and a canvas
// over a fallback (a soft chevron of the palette on the back colour). Only
// the visual the page shows draws: the other has no box, so it holds no
// WebGL context, and it takes one when a resize shows it, while the one
// hidden then lets its own go.
//
// The shader reads no image: the first frame draws as soon as the program
// is mounted, and the visual wears data-drawn then, which hides the
// fallback.
//
// The desktop pill shows the middle of the shader's box (the box value,
// 1280 by 720: never wider than the pill, centred on it); the phone's
// visual is its own box. The canvas is sized to its visual at twice the
// CSS pixels, or the screen's own ratio if higher. Colours are any CSS
// colour, theme tokens included, read through the canvas's computed style
// and read again when <html>'s class, style or data-theme changes.
//
// The frame loop advances the shader's clock by the time since the last
// frame times the speed value. It runs only while the visual is on screen,
// the tab is visible, the speed is not 0 and motion is not reduced; it
// stops where it is and carries on from there. Reduced motion (the
// visitor's setting, or data-motion on <html>, "reduce" or "full", as
// Poetry's motion policy reads it) draws one still frame. A Turbo morph
// puts the canvas's attributes and data-drawn back: the canvas is sized
// and drawn again, or mounted again when the morph gave a new one.
//
// The parts another shader changes are marked "Per shader".
//
// Adapted from cult-ui's hero-color-panel (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The fragment
// shader, the object's coordinates and the mount's sizing and timing are
// adapted from Paper Shaders, @paper-design/shaders 0.0.81 (Apache-2.0,
// Copyright 2026 Paper), https://github.com/paper-design/shaders - powered
// by Paper Shaders, https://shaders.paper.design. Changed here: the vertex
// shader keeps only the coordinates the fragment shader reads (fit
// contain, scale and rotation, no offset or origin), placed in the
// shader's box rather than the canvas; and the precision is high from the
// start, as Paper's mount raises it where medium falls short.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

// Per shader: the most colours Color Panels stacks.
const MAX_COLORS = 7
// Paper's mount renders at least two device pixels per CSS pixel, and no
// more than four 1080p screens' worth.
const MIN_PIXEL_RATIO = 2
const MAX_PIXEL_COUNT = 1920 * 1080 * 4
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// Per shader: Paper's Color Panels parameters, for any the element does
// not carry, and each one's uniform. edges is a switch.
const DEFAULTS = {
  density: 3,
  angle1: 0,
  angle2: 0,
  length: 1.1,
  edges: false,
  blur: 0,
  fadeIn: 1,
  fadeOut: 0.3,
  gradient: 0,
  scale: 0.8,
  rotation: 0
}
const PARAMS = {
  density: "u_density",
  angle1: "u_angle1",
  angle2: "u_angle2",
  length: "u_length",
  blur: "u_blur",
  fadeIn: "u_fadeIn",
  fadeOut: "u_fadeOut",
  gradient: "u_gradient",
  scale: "u_scale",
  rotation: "u_rotation"
}
const SWITCHES = { edges: "u_edges" }
const UNIFORMS = ["u_time", "u_resolution", "u_pixelRatio", "u_box", "u_colorBack", "u_colors", "u_colorsCount",
  ...Object.values(PARAMS), ...Object.values(SWITCHES)]

// Per shader (the coordinates it reads): Paper's object coordinates with
// fit contain, its scale and its rotation, for a pixel's place in the
// shader's box. The box is u_box in CSS pixels, centred on the canvas, or
// the canvas itself when u_box is 0.
const VERTEX = `#version 300 es
precision highp float;

layout(location = 0) in vec4 a_position;

uniform vec2 u_resolution;
uniform float u_pixelRatio;
uniform vec2 u_box;
uniform float u_scale;
uniform float u_rotation;

out vec2 v_objectUV;

void main() {
  gl_Position = a_position;
  vec2 size = u_resolution / u_pixelRatio;
  vec2 box = u_box.x > 0. ? u_box : size;
  vec2 uv = a_position.xy * .5 * size / box;

  float r = u_rotation * 3.14159265358979323846 / 180.;
  mat2 graphicRotation = mat2(cos(r), sin(r), -sin(r), cos(r));

  vec2 objectBoxSize = vec2(min(box.x, box.y));
  v_objectUV = uv * box / objectBoxSize;
  v_objectUV /= u_scale;
  v_objectUV = graphicRotation * v_objectUV;
}`

// Per shader: Paper's Color Panels fragment shader.
const FRAGMENT = `#version 300 es
precision highp float;

uniform float u_time;
uniform highp float u_scale;

uniform vec4 u_colors[${MAX_COLORS}];
uniform float u_colorsCount;
uniform vec4 u_colorBack;
uniform float u_density;
uniform float u_angle1;
uniform float u_angle2;
uniform float u_length;
uniform bool u_edges;
uniform float u_blur;
uniform float u_fadeIn;
uniform float u_fadeOut;
uniform float u_gradient;

in vec2 v_objectUV;

out vec4 fragColor;


#define TWO_PI 6.28318530718
#define PI 3.14159265358979323846


const float zLimit = .5;

vec2 getPanel(float angle, vec2 uv, float invLength, float aa) {
  float sinA = sin(angle);
  float cosA = cos(angle);

  float denom = sinA - uv.y * cosA;
  if (abs(denom) < .01) return vec2(0.);

  float z = uv.y / denom;

  if (z <= 0. || z > zLimit) return vec2(0.);

  float zRatio = z / zLimit;
  float panelMap = 1. - zRatio;
  float x = uv.x * (cosA * z + 1.) * invLength;

  float zOffset = zRatio - .5;
  float left = -.5 + zOffset * u_angle1;
  float right = .5 - zOffset * u_angle2;
  float blurX = aa + 2. * panelMap * u_blur;

  float leftEdge1 = left - blurX;
  float leftEdge2 = left + .25 * blurX;
  float rightEdge1 = right - .25 * blurX;
  float rightEdge2 = right + blurX;

  float panel = smoothstep(leftEdge1, leftEdge2, x) * (1.0 - smoothstep(rightEdge1, rightEdge2, x));
  panel *= mix(0., panel, smoothstep(0., .01 / u_scale, panelMap));

  float midScreen = abs(sinA);
  if (u_edges == true) {
    panelMap = mix(.99, panelMap, panel * clamp(panelMap / (.15 * (1. - pow(midScreen, .1))), 0.0, 1.0));
  } else if (midScreen < .07) {
    panel *= (midScreen * 15.);
  }

  return vec2(panel, panelMap);
}

vec4 blendColor(vec4 colorA, float panelMask, float panelMap) {
  float fade = 1. - smoothstep(.97 - .97 * u_fadeIn, 1., panelMap);

  fade *= smoothstep(-.2 * (1. - u_fadeOut), u_fadeOut, panelMap);

  vec3 blendedRGB = mix(vec3(0.), colorA.rgb, fade);
  float blendedAlpha = mix(0., colorA.a, fade);

  return vec4(blendedRGB, blendedAlpha) * panelMask;
}

void main() {
  vec2 uv = v_objectUV;
  uv *= 1.25;

  float t = .02 * u_time;
  t = fract(t);
  bool reverseTime = (t < 0.5);

  vec3 color = vec3(0.);
  float opacity = 0.;

  float aa = .005 / u_scale;
  int colorsCount = int(u_colorsCount);

  vec4 premultipliedColors[${MAX_COLORS}];
  for (int i = 0; i < ${MAX_COLORS}; i++) {
    if (i >= colorsCount) break;
    vec4 c = u_colors[i];
    c.rgb *= c.a;
    premultipliedColors[i] = c;
  }

  float invLength = 1.5 / max(u_length, .001);

  float totalColorWeight = 0.;
  int panelsNumber = 12;

  float densityNormalizer = 1.;
  if (colorsCount == 4) {
    panelsNumber = 16;
    densityNormalizer = 1.34;
  } else if (colorsCount == 5) {
    panelsNumber = 20;
    densityNormalizer = 1.67;
  } else if (colorsCount == 7) {
    panelsNumber = 14;
    densityNormalizer = 1.17;
  }

  float fPanelsNumber = float(panelsNumber);

  float totalPanelsShape = 0.;
  float panelGrad = 1. - clamp(u_gradient, 0., 1.);

  for (int set = 0; set < 2; set++) {
    bool isForward = (set == 0 && !reverseTime) || (set == 1 && reverseTime);
    if (!isForward) continue;

    for (int i = 0; i <= 20; i++) {
      if (i >= panelsNumber) break;

      int idx = panelsNumber - 1 - i;

      float offset = float(idx) / fPanelsNumber;
      if (set == 1) {
        offset += .5;
      }

      float densityFract = densityNormalizer * fract(t + offset);
      float angleNorm = densityFract / u_density;
      if (densityFract >= .5 || angleNorm >= .3) continue;

      float smoothDensity = clamp((.5 - densityFract) / .1, 0., 1.) * clamp(densityFract / .01, 0., 1.);
      float smoothAngle = clamp((.3 - angleNorm) / .05, 0., 1.);
      if (smoothDensity * smoothAngle < .001) continue;

      if (angleNorm > .5) {
        angleNorm = 0.5;
      }
      vec2 panel = getPanel(angleNorm * TWO_PI + PI, uv, invLength, aa);
      if (panel[0] <= .001) continue;
      float panelMask = panel[0] * smoothDensity * smoothAngle;
      float panelMap = panel[1];

      int colorIdx = idx % colorsCount;
      int nextColorIdx = (idx + 1) % colorsCount;

      vec4 colorA = premultipliedColors[colorIdx];
      vec4 colorB = premultipliedColors[nextColorIdx];

      colorA = mix(colorA, colorB, max(0., smoothstep(.0, .45, panelMap) - panelGrad));
      vec4 blended = blendColor(colorA, panelMask, panelMap);
      color = blended.rgb + color * (1. - blended.a);
      opacity = blended.a + opacity * (1. - blended.a);
    }


    for (int i = 0; i <= 20; i++) {
      if (i >= panelsNumber) break;

      int idx = panelsNumber - 1 - i;

      float offset = float(idx) / fPanelsNumber;
      if (set == 0) {
        offset += .5;
      }

      float densityFract = densityNormalizer * fract(-t + offset);
      float angleNorm = -densityFract / u_density;
      if (densityFract >= .5 || angleNorm < -.3) continue;

      float smoothDensity = clamp((.5 - densityFract) / .1, 0., 1.) * clamp(densityFract / .01, 0., 1.);
      float smoothAngle = clamp((angleNorm + .3) / .05, 0., 1.);
      if (smoothDensity * smoothAngle < .001) continue;

      vec2 panel = getPanel(angleNorm * TWO_PI + PI, uv, invLength, aa);
      float panelMask = panel[0] * smoothDensity * smoothAngle;
      if (panelMask <= .001) continue;
      float panelMap = panel[1];

      int colorIdx = (colorsCount - (idx % colorsCount)) % colorsCount;
      if (colorIdx < 0) colorIdx += colorsCount;
      int nextColorIdx = (colorIdx + 1) % colorsCount;

      vec4 colorA = premultipliedColors[colorIdx];
      vec4 colorB = premultipliedColors[nextColorIdx];

      colorA = mix(colorA, colorB, max(0., smoothstep(.0, .45, panelMap) - panelGrad));
      vec4 blended = blendColor(colorA, panelMask, panelMap);
      color = blended.rgb + color * (1. - blended.a);
      opacity = blended.a + opacity * (1. - blended.a);
    }
  }

  vec3 bgColor = u_colorBack.rgb * u_colorBack.a;
  color = color + bgColor * (1.0 - opacity);
  opacity = opacity + u_colorBack.a * (1.0 - opacity);


  color += 1. / 256. * (fract(sin(dot(.014 * gl_FragCoord.xy, vec2(12.9898, 78.233))) * 43758.5453123) - .5);


  fragColor = vec4(color, opacity);
}
`

let painter = null

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return window.matchMedia?.(REDUCE_QUERY).matches ?? false
}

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
  if (!gl.isContextLost()) console.error(`hero-color-panel: the shader did not compile: ${gl.getShaderInfoLog(shader)}`)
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
    // The panels' palette: CSS colours, a theme's var() included.
    colors: Array,
    // The colour behind the panels.
    back: { type: String, default: "#ffffff00" },
    // How fast the clock runs: 1 is Paper's, 0 holds it.
    speed: { type: Number, default: 1 },
    // Per shader: the parameters, by name (density, angle1, angle2,
    // length, edges, blur, fadeIn, fadeOut, gradient, scale, rotation).
    params: Object,
    // The shader's box in CSS pixels, [width, height], centred on the
    // visual and never wider than it; empty for the visual's own box.
    box: Array
  }

  #booted = false
  #drawing = null
  #speed = 1
  #visible = false
  #time = 0
  #last = null
  #frame = null
  #restoreQueued = false

  connect() {
    this.#speed = this.speedValue
    this.#visible = false
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    scope.listen(document, "visibilitychange", () => this.#sync())
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#sync())
    // data-motion turns motion on and off; a class or a theme attribute
    // may change what a token colour resolves to.
    const page = new MutationObserver(() => this.#pageChanged())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion", "class", "data-theme", "style"] })
    scope.defer(() => page.disconnect())
    // The visual's box: none while the breakpoint hides it.
    const resizer = new ResizeObserver(() => this.#fit())
    resizer.observe(this.element)
    scope.defer(() => resizer.disconnect())
    useInView(this, this.element, (inView) => {
      this.#visible = inView
      this.#sync()
    })
    this.#booted = true
    this.#fit()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
    this.#stop()
    this.#unmount()
  }

  colorsValueChanged() {
    if (this.#booted && this.#applyColors()) this.#draw()
  }

  backValueChanged() {
    if (this.#booted && this.#applyColors()) this.#draw()
  }

  speedValueChanged(speed) {
    this.#speed = Number.isFinite(speed) ? speed : 1
    if (this.#booted) this.#sync()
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
      this.#stop()
      this.#unmount()
    } else if (this.#resize()) {
      this.#draw()
    }
  }

  /**
   * Per shader: mounts the shader on the canvas target and draws its first
   * frame at once, as it reads no image; without WebGL2 nothing is
   * mounted and the fallback stays.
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
    this.#sync()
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
   * Per shader: sends the parameters to the shader, Paper's for any not
   * given; edges goes as a switch.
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
    for (const [name, uniform] of Object.entries(SWITCHES)) gl.uniform1i(uniforms[uniform], params[name] ? 1 : 0)
  }

  /**
   * Per shader: draws one frame at the clock's time and says on the
   * visual that the shader shows.
   *
   * @returns {void}
   */
  #draw() {
    const drawing = this.#drawing
    if (!drawing) return
    const { gl, uniforms } = drawing
    gl.uniform1f(uniforms.u_time, this.#time / 1000)
    gl.clear(gl.COLOR_BUFFER_BIT)
    gl.drawArrays(gl.TRIANGLES, 0, 6)
    if (!this.element.hasAttribute("data-drawn")) this.element.toggleAttribute("data-drawn", true)
  }

  // One frame of the loop: the clock moves by the time since the last
  // frame times the speed (milliseconds), then the frame is drawn.
  #tick = (now) => {
    this.#time += (this.#last === null ? 0 : now - this.#last) * this.#speed
    this.#last = now
    this.#draw()
    this.#frame = requestAnimationFrame(this.#tick)
  }

  /**
   * Starts the loop when it may run and stops it when it may not: the
   * shader is mounted, the speed is not 0, the visual is on screen, the
   * tab is visible and motion is not reduced.
   *
   * @returns {void}
   */
  #sync() {
    const run = Boolean(this.#drawing) && this.#speed !== 0 && this.#visible && !document.hidden && !reducedMotion()
    if (run && this.#frame === null) {
      this.#last = null
      this.#frame = requestAnimationFrame(this.#tick)
    } else if (!run) {
      this.#stop()
    }
  }

  /**
   * Cancels the next frame.
   *
   * @returns {void}
   */
  #stop() {
    if (this.#frame !== null) cancelAnimationFrame(this.#frame)
    this.#frame = null
  }

  /**
   * The page's root changed: motion may have turned on or off, and a
   * token colour may resolve to another colour.
   *
   * @returns {void}
   */
  #pageChanged() {
    if (!this.#booted) return
    if (this.#applyColors()) this.#draw()
    this.#sync()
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
      if (this.#drawing && this.hasCanvasTarget && this.#drawing.canvas !== this.canvasTarget) {
        this.#stop()
        this.#unmount()
      }
      this.#fit()
      this.#draw()
      this.#sync()
    })
  }
}
