// Hero dithering: Paper's Dithering shader on one of the hero's two
// visuals, the desktop pill or the phone's band behind the hero's foot.
// The server renders each visual with this controller on it and a canvas
// over a fallback (the back colour washed with the front colour). Only
// the visual the page shows draws: the other has no box, so it holds no
// WebGL context, and it takes one when a resize shows it, while the one
// hidden then lets its own go.
//
// The shader draws a shape (a swirl, a sphere, waves ...) in two colours
// only, the front where the shape's value passes an ordered (Bayer) or a
// random threshold and the back elsewhere, in square cells size CSS
// pixels across. It needs no image: the visual wears data-drawn from its
// first frame, which hides the fallback.
//
// The shader reads its coordinates from the pixel's place on the canvas,
// so the canvas is the shader's box. On the desktop pill that is the box
// value, 1280 by 720: never wider than the pill and centred on it, so the
// pill shows the box's middle and clips the rest. The phone's canvas is
// its visual. The drawing buffer is the canvas's box at twice the CSS
// pixels, or the screen's own ratio if higher. Colours are any CSS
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
// Adapted from cult-ui's hero-dithering (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The fragment
// shader, its shape and type tables, the sizing uniforms' values and the
// mount's sizing and timing are adapted from Paper Shaders,
// @paper-design/shaders 0.0.81 (Apache-2.0, Copyright 2026 Paper),
// https://github.com/paper-design/shaders - powered by Paper Shaders,
// https://shaders.paper.design. Changed here: the vertex shader only
// places the two triangles, since the fragment shader reads gl_FragCoord;
// the sizing uniforms are fixed at Paper's pattern defaults (fit none, no
// rotation, offset or world box, origin in the middle); and the precision
// is high from the start, as Paper's mount raises it where medium falls
// short.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

// Paper's mount renders at least two device pixels per CSS pixel, and no
// more than four 1080p screens' worth.
const MIN_PIXEL_RATIO = 2
const MAX_PIXEL_COUNT = 1920 * 1080 * 4
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// Per shader: Paper's Dithering shapes and types, as the shader numbers
// them.
const SHAPES = { simplex: 1, warp: 2, dots: 3, wave: 4, ripple: 5, swirl: 6, sphere: 7 }
const TYPES = { random: 1, "2x2": 2, "4x4": 3, "8x8": 4 }
// Per shader: Paper's Dithering parameters, for any the element does not
// carry, and each numeric one's uniform.
const DEFAULTS = { shape: "sphere", type: "4x4", size: 2, scale: 0.6 }
const PARAMS = {
  size: "u_pxSize",
  scale: "u_scale"
}
// Per shader: the sizing uniforms at Paper's pattern defaults (fit none,
// origin in the middle, no rotation, offset or world box).
const SIZING = {
  u_fit: 0,
  u_rotation: 0,
  u_offsetX: 0,
  u_offsetY: 0,
  u_originX: 0.5,
  u_originY: 0.5,
  u_worldWidth: 0,
  u_worldHeight: 0
}
const UNIFORMS = ["u_time", "u_resolution", "u_pixelRatio", "u_colorBack", "u_colorFront", "u_shape", "u_type",
  ...Object.values(PARAMS), ...Object.keys(SIZING)]

// Per shader: the fragment shader reads gl_FragCoord, so the vertex
// shader only places the two triangles over the canvas.
const VERTEX = `#version 300 es
precision highp float;

layout(location = 0) in vec4 a_position;

void main() {
  gl_Position = a_position;
}`

// Per shader: Paper's Dithering fragment shader, its helpers written in.
const FRAGMENT = `#version 300 es
precision highp float;

uniform float u_time;

uniform vec2 u_resolution;
uniform float u_pixelRatio;
uniform float u_originX;
uniform float u_originY;
uniform float u_worldWidth;
uniform float u_worldHeight;
uniform float u_fit;
uniform float u_scale;
uniform float u_rotation;
uniform float u_offsetX;
uniform float u_offsetY;

uniform float u_pxSize;
uniform vec4 u_colorBack;
uniform vec4 u_colorFront;
uniform float u_shape;
uniform float u_type;

out vec4 fragColor;


vec3 permute(vec3 x) { return mod(((x * 34.0) + 1.0) * x, 289.0); }
float snoise(vec2 v) {
  const vec4 C = vec4(0.211324865405187, 0.366025403784439,
    -0.577350269189626, 0.024390243902439);
  vec2 i = floor(v + dot(v, C.yy));
  vec2 x0 = v - i + dot(i, C.xx);
  vec2 i1;
  i1 = (x0.x > x0.y) ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
  vec4 x12 = x0.xyxy + C.xxzz;
  x12.xy -= i1;
  i = mod(i, 289.0);
  vec3 p = permute(permute(i.y + vec3(0.0, i1.y, 1.0))
    + i.x + vec3(0.0, i1.x, 1.0));
  vec3 m = max(0.5 - vec3(dot(x0, x0), dot(x12.xy, x12.xy),
      dot(x12.zw, x12.zw)), 0.0);
  m = m * m;
  m = m * m;
  vec3 x = 2.0 * fract(p * C.www) - 1.0;
  vec3 h = abs(x) - 0.5;
  vec3 ox = floor(x + 0.5);
  vec3 a0 = x - ox;
  m *= 1.79284291400159 - 0.85373472095314 * (a0 * a0 + h * h);
  vec3 g;
  g.x = a0.x * x0.x + h.x * x0.y;
  g.yz = a0.yz * x12.xz + h.yz * x12.yw;
  return 130.0 * dot(m, g);
}


#define TWO_PI 6.28318530718
#define PI 3.14159265358979323846


  float hash11(float p) {
    p = fract(p * 0.3183099) + 0.1;
    p *= p + 19.19;
    return fract(p * p);
  }


  float hash21(vec2 p) {
    p = fract(p * vec2(0.3183099, 0.3678794)) + 0.1;
    p += dot(p, p + 19.19);
    return fract(p.x * p.y);
  }


float getSimplexNoise(vec2 uv, float t) {
  float noise = .5 * snoise(uv - vec2(0., .3 * t));
  noise += .5 * snoise(2. * uv + vec2(0., .32 * t));

  return noise;
}

const int bayer2x2[4] = int[4](0, 2, 3, 1);
const int bayer4x4[16] = int[16](
0, 8, 2, 10,
12, 4, 14, 6,
3, 11, 1, 9,
15, 7, 13, 5
);

const int bayer8x8[64] = int[64](
0, 32, 8, 40, 2, 34, 10, 42,
48, 16, 56, 24, 50, 18, 58, 26,
12, 44, 4, 36, 14, 46, 6, 38,
60, 28, 52, 20, 62, 30, 54, 22,
3, 35, 11, 43, 1, 33, 9, 41,
51, 19, 59, 27, 49, 17, 57, 25,
15, 47, 7, 39, 13, 45, 5, 37,
63, 31, 55, 23, 61, 29, 53, 21
);

float getBayerValue(vec2 uv, int size) {
  ivec2 pos = ivec2(fract(uv / float(size)) * float(size));
  int index = pos.y * size + pos.x;

  if (size == 2) {
    return float(bayer2x2[index]) / 4.0;
  } else if (size == 4) {
    return float(bayer4x4[index]) / 16.0;
  } else if (size == 8) {
    return float(bayer8x8[index]) / 64.0;
  }
  return 0.0;
}


void main() {
  float t = .5 * u_time;

  float pxSize = u_pxSize * u_pixelRatio;
  vec2 pxSizeUV = gl_FragCoord.xy - .5 * u_resolution;
  pxSizeUV /= pxSize;
  vec2 canvasPixelizedUV = (floor(pxSizeUV) + .5) * pxSize;
  vec2 normalizedUV = canvasPixelizedUV / u_resolution;

  vec2 ditheringNoiseUV = canvasPixelizedUV;
  vec2 shapeUV = normalizedUV;

  vec2 boxOrigin = vec2(.5 - u_originX, u_originY - .5);
  vec2 givenBoxSize = vec2(u_worldWidth, u_worldHeight);
  givenBoxSize = max(givenBoxSize, vec2(1.)) * u_pixelRatio;
  float r = u_rotation * PI / 180.;
  mat2 graphicRotation = mat2(cos(r), sin(r), -sin(r), cos(r));
  vec2 graphicOffset = vec2(-u_offsetX, u_offsetY);

  float patternBoxRatio = givenBoxSize.x / givenBoxSize.y;
  vec2 boxSize = vec2(
  (u_worldWidth == 0.) ? u_resolution.x : givenBoxSize.x,
  (u_worldHeight == 0.) ? u_resolution.y : givenBoxSize.y
  );

  if (u_shape > 3.5) {
    vec2 objectBoxSize = vec2(0.);
    // fit = none
    objectBoxSize.x = min(boxSize.x, boxSize.y);
    if (u_fit == 1.) { // fit = contain
      objectBoxSize.x = min(u_resolution.x, u_resolution.y);
    } else if (u_fit == 2.) { // fit = cover
      objectBoxSize.x = max(u_resolution.x, u_resolution.y);
    }
    objectBoxSize.y = objectBoxSize.x;
    vec2 objectWorldScale = u_resolution.xy / objectBoxSize;

    shapeUV *= objectWorldScale;
    shapeUV += boxOrigin * (objectWorldScale - 1.);
    shapeUV += vec2(-u_offsetX, u_offsetY);
    shapeUV /= u_scale;
    shapeUV = graphicRotation * shapeUV;
  } else {
    vec2 patternBoxSize = vec2(0.);
    // fit = none
    patternBoxSize.x = patternBoxRatio * min(boxSize.x / patternBoxRatio, boxSize.y);
    float patternWorldNoFitBoxWidth = patternBoxSize.x;
    if (u_fit == 1.) { // fit = contain
      patternBoxSize.x = patternBoxRatio * min(u_resolution.x / patternBoxRatio, u_resolution.y);
    } else if (u_fit == 2.) { // fit = cover
      patternBoxSize.x = patternBoxRatio * max(u_resolution.x / patternBoxRatio, u_resolution.y);
    }
    patternBoxSize.y = patternBoxSize.x / patternBoxRatio;
    vec2 patternWorldScale = u_resolution.xy / patternBoxSize;

    shapeUV += vec2(-u_offsetX, u_offsetY) / patternWorldScale;
    shapeUV += boxOrigin;
    shapeUV -= boxOrigin / patternWorldScale;
    shapeUV *= u_resolution.xy;
    shapeUV /= u_pixelRatio;
    if (u_fit > 0.) {
      shapeUV *= (patternWorldNoFitBoxWidth / patternBoxSize.x);
    }
    shapeUV /= u_scale;
    shapeUV = graphicRotation * shapeUV;
    shapeUV += boxOrigin / patternWorldScale;
    shapeUV -= boxOrigin;
    shapeUV += .5;
  }

  float shape = 0.;
  if (u_shape < 1.5) {
    // Simplex noise
    shapeUV *= .001;

    shape = 0.5 + 0.5 * getSimplexNoise(shapeUV, t);
    shape = smoothstep(0.3, 0.9, shape);

  } else if (u_shape < 2.5) {
    // Warp
    shapeUV *= .003;

    for (float i = 1.0; i < 6.0; i++) {
      shapeUV.x += 0.6 / i * cos(i * 2.5 * shapeUV.y + t);
      shapeUV.y += 0.6 / i * cos(i * 1.5 * shapeUV.x + t);
    }

    shape = .15 / max(0.001, abs(sin(t - shapeUV.y - shapeUV.x)));
    shape = smoothstep(0.02, 1., shape);

  } else if (u_shape < 3.5) {
    // Dots
    shapeUV *= .05;

    float stripeIdx = floor(2. * shapeUV.x / TWO_PI);
    float rand = hash11(stripeIdx * 10.);
    rand = sign(rand - .5) * pow(.1 + abs(rand), .4);
    shape = sin(shapeUV.x) * cos(shapeUV.y - 5. * rand * t);
    shape = pow(abs(shape), 6.);

  } else if (u_shape < 4.5) {
    // Sine wave
    shapeUV *= 4.;

    float wave = cos(.5 * shapeUV.x - 2. * t) * sin(1.5 * shapeUV.x + t) * (.75 + .25 * cos(3. * t));
    shape = 1. - smoothstep(-1., 1., shapeUV.y + wave);

  } else if (u_shape < 5.5) {
    // Ripple

    float dist = length(shapeUV);
    float waves = sin(pow(dist, 1.7) * 7. - 3. * t) * .5 + .5;
    shape = waves;

  } else if (u_shape < 6.5) {
    // Swirl

    float l = length(shapeUV);
    float angle = 6. * atan(shapeUV.y, shapeUV.x) + 4. * t;
    float twist = 1.2;
    float offset = 1. / pow(max(l, 1e-6), twist) + angle / TWO_PI;
    float mid = smoothstep(0., 1., pow(l, twist));
    shape = mix(0., fract(offset), mid);

  } else {
    // Sphere
    shapeUV *= 2.;

    float d = 1. - pow(length(shapeUV), 2.);
    vec3 pos = vec3(shapeUV, sqrt(max(0., d)));
    vec3 lightPos = normalize(vec3(cos(1.5 * t), .8, sin(1.25 * t)));
    shape = .5 + .5 * dot(lightPos, pos);
    shape *= step(0., d);
  }


  int type = int(floor(u_type));
  float dithering = 0.0;

  switch (type) {
    case 1: {
      dithering = step(hash21(ditheringNoiseUV), shape);
    } break;
    case 2:
    dithering = getBayerValue(pxSizeUV, 2);
    break;
    case 3:
    dithering = getBayerValue(pxSizeUV, 4);
    break;
    default :
    dithering = getBayerValue(pxSizeUV, 8);
    break;
  }

  dithering -= .5;
  float res = step(.5, shape + dithering);

  vec3 fgColor = u_colorFront.rgb * u_colorFront.a;
  float fgOpacity = u_colorFront.a;
  vec3 bgColor = u_colorBack.rgb * u_colorBack.a;
  float bgOpacity = u_colorBack.a;

  vec3 color = fgColor * res;
  float opacity = fgOpacity * res;

  color += bgColor * (1. - opacity);
  opacity += bgOpacity * (1. - opacity);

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
  if (!gl.isContextLost()) console.error(`hero-dithering: the shader did not compile: ${gl.getShaderInfoLog(shader)}`)
  gl.deleteShader(shader)
  return null
}

/**
 * The canvas's WebGL2 context with the program in use, the full-canvas
 * pair of triangles bound, the uniforms' locations and the fixed sizing
 * uniforms sent; null where WebGL2 is missing or the program fails.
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
  for (const [name, value] of Object.entries(SIZING)) gl.uniform1f(uniforms[name], value)
  return { canvas, gl, uniforms, colors: "" }
}

export default class extends Controller {
  static targets = ["canvas"]

  static values = {
    // Per shader: the colour of the shape's cells, any CSS colour, a
    // theme's var() included.
    front: { type: String, default: "#00b2ff" },
    // The colour round them.
    back: { type: String, default: "#000000" },
    // How fast the clock runs: 1 is Paper's, 0 holds it.
    speed: { type: Number, default: 1 },
    // Per shader: the parameters, by name (shape, type, size, scale).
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

  frontValueChanged() {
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
   * Mounts the shader on the canvas target, draws the first frame and
   * starts the loop if it may run; without WebGL2 nothing is mounted and
   * the fallback stays.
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
      fresh.removeAttribute("style")
      canvas.replaceWith(fresh)
    }
  }

  /**
   * Per shader: gives the canvas the shader's box, the box value no wider
   * than the visual (centred on it by its classes) or the visual itself,
   * and sizes the drawing buffer to it as Paper's mount does. Answers
   * whether the canvas has a size.
   *
   * @returns {boolean}
   */
  #resize() {
    const drawing = this.#drawing
    if (!drawing) return false
    const { canvas, gl, uniforms } = drawing
    const [boxWidth, boxHeight] = this.boxValue.map(Number)
    if (boxWidth > 0 && boxHeight > 0) {
      const width = `${Math.min(boxWidth, this.element.clientWidth)}px`
      const height = `${boxHeight}px`
      if (canvas.style.width !== width) canvas.style.width = width
      if (canvas.style.height !== height) canvas.style.height = height
    } else if (canvas.style.width || canvas.style.height) {
      canvas.style.removeProperty("width")
      canvas.style.removeProperty("height")
    }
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
   * Per shader: sends the front and back colours to the shader (the back
   * colour is also what the canvas clears to). Answers whether they
   * changed.
   *
   * @returns {boolean}
   */
  #applyColors() {
    const drawing = this.#drawing
    if (!drawing) return false
    const { canvas, gl, uniforms } = drawing
    const front = rgba(canvas, this.frontValue)
    const back = rgba(canvas, this.backValue)
    const key = `${front.join(",")}:${back.join(",")}`
    if (key === drawing.colors) return false

    drawing.colors = key
    gl.uniform4fv(uniforms.u_colorFront, front)
    gl.uniform4fv(uniforms.u_colorBack, back)
    gl.clearColor(back[0] * back[3], back[1] * back[3], back[2] * back[3], back[3])
    return true
  }

  /**
   * Per shader: sends the parameters to the shader, Paper's for any not
   * given; the shape and the type by Paper's numbers.
   *
   * @returns {void}
   */
  #applyParams() {
    const { gl, uniforms } = this.#drawing
    const params = { ...DEFAULTS, ...this.paramsValue }
    gl.uniform1f(uniforms.u_shape, SHAPES[params.shape] ?? SHAPES[DEFAULTS.shape])
    gl.uniform1f(uniforms.u_type, TYPES[params.type] ?? TYPES[DEFAULTS.type])
    for (const [name, uniform] of Object.entries(PARAMS)) {
      const number = Number(params[name])
      gl.uniform1f(uniforms[uniform], Number.isFinite(number) ? number : DEFAULTS[name])
    }
  }

  /**
   * Draws one frame at the clock's time; the visual wears data-drawn from
   * the first.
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
    if (!this.element.hasAttribute("data-drawn")) this.element.setAttribute("data-drawn", "")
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
    const run = Boolean(this.#drawing) && this.#speed !== 0 && this.#visible &&
      !document.hidden && !reducedMotion()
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
   * puts data-drawn and the canvas's box back).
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
