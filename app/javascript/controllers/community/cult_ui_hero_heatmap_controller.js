// Hero heatmap: Paper's Heatmap shader on one of the hero's two visuals,
// the desktop pill or the phone's glow behind the hero's foot. The server
// renders each visual with this controller on it and a canvas over a
// fallback (the plain image on the back colour). Only the visual the page
// shows draws: the other has no box, so it holds no WebGL context, and it
// takes one when a resize shows it, while the one hidden then lets its
// own go.
//
// The image is prepared the way the shader reads it, once per address on
// the page: drawn over white with room round it, turned grey, and blurred
// three ways into the red (its contour), green (the wide glow) and blue
// (the inner glow) channels. That goes up as the texture with its
// mipmaps; the frame then draws and the visual wears data-drawn, which
// hides the fallback. Until then the canvas shows the back colour, as the
// original's does before its image is in. An image that fails (no CORS, a
// missing file) leaves the fallback.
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
// Adapted from cult-ui's hero-heatmap (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The fragment
// shader, the image's preparation, the image's and the object's
// coordinates and the mount's sizing and timing are adapted from Paper
// Shaders, @paper-design/shaders 0.0.81 (Apache-2.0, Copyright 2026
// Paper), https://github.com/paper-design/shaders - powered by Paper
// Shaders, https://shaders.paper.design. Changed here: the vertex shader
// keeps only the two coordinates the fragment shader reads (fit contain,
// no rotation, offset or origin), placed in the shader's box rather than
// the canvas; the prepared image goes to the texture as pixels rather
// than through a PNG; and the precision is high from the start, as
// Paper's mount raises it where medium falls short.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const MAX_COLORS = 10
// Paper's mount renders at least two device pixels per CSS pixel, and no
// more than four 1080p screens' worth.
const MIN_PIXEL_RATIO = 2
const MAX_PIXEL_COUNT = 1920 * 1080 * 4
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// Per shader: Paper's Heatmap parameters, for any the element does not
// carry, and each one's uniform.
const DEFAULTS = { contour: 0.5, angle: 0, noise: 0, innerGlow: 0.5, outerGlow: 0.5, scale: 0.75 }
const PARAMS = {
  contour: "u_contour",
  angle: "u_angle",
  noise: "u_noise",
  innerGlow: "u_innerGlow",
  outerGlow: "u_outerGlow",
  scale: "u_scale"
}
const UNIFORMS = ["u_time", "u_resolution", "u_pixelRatio", "u_box", "u_image", "u_imageAspectRatio", "u_colorBack",
  "u_colors", "u_colorsCount", ...Object.values(PARAMS)]

// Per shader (the coordinates it reads): Paper's object and image
// coordinates with fit contain, for a pixel's place in the shader's box.
// The box is u_box in CSS pixels, centred on the canvas, or the canvas
// itself when u_box is 0.
const VERTEX = `#version 300 es
precision highp float;

layout(location = 0) in vec4 a_position;

uniform vec2 u_resolution;
uniform float u_pixelRatio;
uniform vec2 u_box;
uniform float u_imageAspectRatio;
uniform float u_scale;

out vec2 v_objectUV;
out vec2 v_imageUV;

void main() {
  gl_Position = a_position;
  vec2 size = u_resolution / u_pixelRatio;
  vec2 box = u_box.x > 0. ? u_box : size;
  vec2 uv = a_position.xy * .5 * size / box;

  vec2 objectBoxSize = vec2(min(box.x, box.y));
  v_objectUV = uv * box / objectBoxSize / u_scale;

  vec2 imageBoxSize;
  imageBoxSize.x = min(box.x / u_imageAspectRatio, box.y) * u_imageAspectRatio;
  imageBoxSize.y = imageBoxSize.x / u_imageAspectRatio;
  v_imageUV = uv * box / imageBoxSize / u_scale;
  v_imageUV += .5;
  v_imageUV.y = 1. - v_imageUV.y;
}`

// Per shader: Paper's Heatmap fragment shader.
const FRAGMENT = `#version 300 es
precision highp float;

in mediump vec2 v_imageUV;
in mediump vec2 v_objectUV;
out vec4 fragColor;

uniform sampler2D u_image;
uniform float u_time;

uniform vec4 u_colorBack;
uniform vec4 u_colors[${MAX_COLORS}];
uniform float u_colorsCount;

uniform float u_angle;
uniform float u_noise;
uniform float u_innerGlow;
uniform float u_outerGlow;
uniform float u_contour;

#define TWO_PI 6.28318530718
#define PI 3.14159265358979323846

float getImgFrame(vec2 uv, float th) {
  float frame = 1.;
  frame *= smoothstep(0., th, uv.y);
  frame *= 1. - smoothstep(1. - th, 1., uv.y);
  frame *= smoothstep(0., th, uv.x);
  frame *= 1. - smoothstep(1. - th, 1., uv.x);
  return frame;
}

float circle(vec2 uv, vec2 c, vec2 r) {
  return 1. - smoothstep(r[0], r[1], length(uv - c));
}

float lst(float edge0, float edge1, float x) {
  return clamp((x - edge0) / (edge1 - edge0), 0.0, 1.0);
}

float sst(float edge0, float edge1, float x) {
  return smoothstep(edge0, edge1, x);
}

float shadowShape(vec2 uv, float t, float contour) {
  vec2 scaledUV = uv;

  // base shape tranjectory
  float posY = mix(-1., 2., t);

  // scaleX when it's moving down
  scaledUV.y -= .5;
  float mainCircleScale = sst(0., .8, posY) * lst(1.4, .9, posY);
  scaledUV *= vec2(1., 1. + 1.5 * mainCircleScale);
  scaledUV.y += .5;

  // base shape
  float innerR = .4;
  float outerR = 1. - .3 * (sst(.1, .2, t) * (1. - sst(.2, .5, t)));
  float s = circle(scaledUV, vec2(.5, posY - .2), vec2(innerR, outerR));
  float shapeSizing = sst(.2, .3, t) * sst(.6, .3, t);
  s = pow(s, 1.4);
  s *= 1.2;

  // flat gradient to take over the shadow shape
  float topFlattener = 0.;
  {
    float pos = posY - uv.y;
    float edge = 1.2;
    topFlattener = lst(-.4, 0., pos) * (1. - sst(.0, edge, pos));
    topFlattener = pow(topFlattener, 3.);
    float topFlattenerMixer = (1. - sst(.0, .3, pos));
    s = mix(topFlattener, s, topFlattenerMixer);
  }

  // apple right circle
  {
    float visibility = sst(.6, .7, t) * (1. - sst(.8, .9, t));
    float angle = -2. -t * TWO_PI;
    float rightCircle = circle(uv, vec2(.95 - .2 * cos(angle), .4 - .1 * sin(angle)), vec2(.15, .3));
    rightCircle *= visibility;
    s = mix(s, 0., rightCircle);
  }

  // apple top circle
  {
    float topCircle = circle(uv, vec2(.5, .19), vec2(.05, .25));
    topCircle += 2. * contour * circle(uv, vec2(.5, .19), vec2(.2, .5));
    float visibility = .55 * sst(.2, .3, t) * (1. - sst(.3, .45, t));
    topCircle *= visibility;
    s = mix(s, 0., topCircle);
  }

  float leafMask = circle(uv, vec2(.53, .13), vec2(.08, .19));
  leafMask = mix(leafMask, 0., 1. - sst(.4, .54, uv.x));
  leafMask = mix(0., leafMask, sst(.0, .2, uv.y));
  leafMask *= (sst(.5, 1.1, posY) * sst(1.5, 1.3, posY));
  s += leafMask;

  // apple bottom circle
  {
    float visibility = sst(.0, .4, t) * (1. - sst(.6, .8, t));
    s = mix(s, 0., visibility * circle(uv, vec2(.52, .92), vec2(.09, .25)));
  }

  // random balls that are invisible if apple logo is selected
  {
    float pos = sst(.0, .6, t) * (1. - sst(.6, 1., t));
    s = mix(s, .5, circle(uv, vec2(.0, 1.2 - .5 * pos), vec2(.1, .3)));
    s = mix(s, .0, circle(uv, vec2(1., .5 + .5 * pos), vec2(.1, .3)));

    s = mix(s, 1., circle(uv, vec2(.95, .2 + .2 * sst(.3, .4, t) * sst(.7, .5, t)), vec2(.07, .22)));
    s = mix(s, 1., circle(uv, vec2(.95, .2 + .2 * sst(.3, .4, t) * (1. - sst(.5, .7, t))), vec2(.07, .22)));
    s /= max(1e-4, sst(1., .85, uv.y));
  }

  s = clamp(0., 1., s);
  return s;
}

float blurEdge3x3(sampler2D tex, vec2 uv, vec2 dudx, vec2 dudy, float radius, float centerSample) {
  vec2 texel = 1.0 / vec2(textureSize(tex, 0));
  vec2 r = radius * texel;

  float w1 = 1.0, w2 = 2.0, w4 = 4.0;
  float norm = 16.0;
  float sum = w4 * centerSample;

  sum += w2 * textureGrad(tex, uv + vec2(0.0, -r.y), dudx, dudy).g;
  sum += w2 * textureGrad(tex, uv + vec2(0.0, r.y), dudx, dudy).g;
  sum += w2 * textureGrad(tex, uv + vec2(-r.x, 0.0), dudx, dudy).g;
  sum += w2 * textureGrad(tex, uv + vec2(r.x, 0.0), dudx, dudy).g;

  sum += w1 * textureGrad(tex, uv + vec2(-r.x, -r.y), dudx, dudy).g;
  sum += w1 * textureGrad(tex, uv + vec2(r.x, -r.y), dudx, dudy).g;
  sum += w1 * textureGrad(tex, uv + vec2(-r.x, r.y), dudx, dudy).g;
  sum += w1 * textureGrad(tex, uv + vec2(r.x, r.y), dudx, dudy).g;

  return sum / norm;
}

void main() {
  vec2 uv = v_objectUV + .5;
  uv.y = 1. - uv.y;

  vec2 imgUV = v_imageUV;
  imgUV -= .5;
  imgUV *= 0.5714285714285714;
  imgUV += .5;
  float imgSoftFrame = getImgFrame(imgUV, .03);

  vec4 img = texture(u_image, imgUV);
  vec2 dudx = dFdx(imgUV);
  vec2 dudy = dFdy(imgUV);

  if (img.a == 0.) {
    fragColor = u_colorBack;
    return;
  }

  float t = .1 * u_time;
  t -= .3;

  float tCopy = t + 1. / 3.;
  float tCopy2 = t + 2. / 3.;

  t = mod(t, 1.);
  tCopy = mod(tCopy, 1.);
  tCopy2 = mod(tCopy2, 1.);

  vec2 animationUV = imgUV - vec2(.5);
  float angle = -u_angle * PI / 180.;
  float cosA = cos(angle);
  float sinA = sin(angle);
  animationUV = vec2(
  animationUV.x * cosA - animationUV.y * sinA,
  animationUV.x * sinA + animationUV.y * cosA
  ) + vec2(.5);

  float shape = img[0];

  img[1] = blurEdge3x3(u_image, imgUV, dudx, dudy, 8., img[1]);

  float outerBlur = 1. - mix(1., img[1], shape);
  float innerBlur = mix(img[1], 0., shape);
  float contour = mix(img[2], 0., shape);

  outerBlur *= imgSoftFrame;

  float shadow = shadowShape(animationUV, t, innerBlur);
  float shadowCopy = shadowShape(animationUV, tCopy, innerBlur);
  float shadowCopy2 = shadowShape(animationUV, tCopy2, innerBlur);

  float inner = .8 + .8 * innerBlur;
  inner = mix(inner, 0., shadow);
  inner = mix(inner, 0., shadowCopy);
  inner = mix(inner, 0., shadowCopy2);

  inner *= mix(0., 2., u_innerGlow);

  inner += (u_contour * 2.) * contour;
  inner = min(1., inner);
  inner *= (1. - shape);

  float outer = 0.;
  {
    t *= 3.;
    t = mod(t - .1, 1.);

    outer = .9 * pow(outerBlur, .8);
    float y = mod(animationUV.y - t, 1.);
    float animatedMask = sst(.3, .65, y) * (1. - sst(.65, 1., y));
    animatedMask = .5 + animatedMask;
    outer *= animatedMask;
    outer *= mix(0., 5., pow(u_outerGlow, 2.));
    outer *= imgSoftFrame;
  }

  inner = pow(inner, 1.2);
  float heat = clamp(inner + outer, 0., 1.);

  heat += (.005 + .35 * u_noise) * (fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453123) - .5);

  float mixer = heat * u_colorsCount;
  vec4 gradient = u_colors[0];
  gradient.rgb *= gradient.a;
  float outerShape = 0.;
  for (int i = 1; i < ${MAX_COLORS + 1}; i++) {
    if (i > int(u_colorsCount)) break;
    float m = clamp(mixer - float(i - 1), 0., 1.);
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

  color += .02 * (fract(sin(dot(uv + 1., vec2(12.9898, 78.233))) * 43758.5453123) - .5);

  fragColor = vec4(color, opacity);
}`

const prepared = new Map()
let painter = null

/**
 * Per shader: the image as the shader reads it, prepared once per address
 * on the page; a failure is forgotten, so a later visual tries again.
 *
 * @param {string} src the image's address
 * @returns {Promise<ImageData>}
 */
function preparedImage(src) {
  let promise = prepared.get(src)
  if (!promise) {
    promise = toProcessedHeatmap(src)
    promise.catch(() => prepared.delete(src))
    prepared.set(src, promise)
  }
  return promise
}

/**
 * Per shader: Paper's preparation of a Heatmap image. The image, loaded
 * with CORS (an SVG drawn 1000 pixels across), is fitted into 1000 pixels
 * and drawn over white with a margin of 2.5 times the widest blur on each
 * side, turned grey, and blurred three ways: the contour (5 pixels, once)
 * into red, the wide glow (150 pixels, three passes) into green and the
 * inner glow (18 pixels, three passes) into blue, opaque.
 *
 * @param {string} src
 * @returns {Promise<ImageData>}
 */
function toProcessedHeatmap(src) {
  const canvas = document.createElement("canvas")
  const canvasSize = 1e3
  return new Promise((resolve, reject) => {
    const image = new Image()
    image.crossOrigin = "anonymous"
    image.addEventListener("load", () => {
      try {
        if (src.endsWith(".svg")) {
          image.width = canvasSize
          image.height = canvasSize
        }
        const ratio = image.naturalWidth / image.naturalHeight
        const maxBlur = Math.floor(canvasSize * 0.15)
        const padding = Math.ceil(maxBlur * 2.5)
        let imgWidth = canvasSize
        let imgHeight = canvasSize
        if (ratio > 1) {
          imgHeight = Math.floor(canvasSize / ratio)
        } else {
          imgWidth = Math.floor(canvasSize * ratio)
        }
        canvas.width = imgWidth + 2 * padding
        canvas.height = imgHeight + 2 * padding
        const ctx = canvas.getContext("2d", { willReadFrequently: true })
        if (!ctx) throw new Error("no 2d context")
        ctx.fillStyle = "white"
        ctx.fillRect(0, 0, canvas.width, canvas.height)
        ctx.drawImage(image, padding, padding, imgWidth, imgHeight)
        const { width, height } = canvas
        const drawn = ctx.getImageData(0, 0, width, height).data
        const totalPixels = width * height
        const gray = new Uint8ClampedArray(totalPixels)
        for (let i = 0; i < totalPixels; i++) {
          const px = i * 4
          gray[i] = 0.299 * drawn[px] + 0.587 * drawn[px + 1] + 0.114 * drawn[px + 2] | 0
        }
        const bigBlurGray = multiPassBlurGray(gray, width, height, maxBlur, 3)
        const innerBlurGray = multiPassBlurGray(gray, width, height, Math.max(1, Math.round(0.12 * maxBlur)), 3)
        const contourGray = multiPassBlurGray(gray, width, height, 5, 1)
        const processed = ctx.createImageData(width, height)
        const dst = processed.data
        for (let i = 0; i < totalPixels; i++) {
          const px = i * 4
          dst[px] = contourGray[i]
          dst[px + 1] = bigBlurGray[i]
          dst[px + 2] = innerBlurGray[i]
          dst[px + 3] = 255
        }
        resolve(processed)
      } catch (error) {
        reject(error)
      }
    }, { once: true })
    image.addEventListener("error", () => reject(new Error("the image did not load")), { once: true })
    image.src = src
  })
}

/**
 * Per shader: a box blur of a grey image through its summed-area table,
 * the box clipped at the edges (Paper's blurGray).
 *
 * @param {Uint8ClampedArray} gray
 * @param {number} width
 * @param {number} height
 * @param {number} radius
 * @returns {Uint8ClampedArray}
 */
function blurGray(gray, width, height, radius) {
  if (radius <= 0) return gray.slice()
  const out = new Uint8ClampedArray(width * height)
  const integral = new Uint32Array(width * height)
  for (let y = 0; y < height; y++) {
    let rowSum = 0
    for (let x = 0; x < width; x++) {
      const idx = y * width + x
      rowSum += gray[idx]
      integral[idx] = rowSum + (y > 0 ? integral[idx - width] : 0)
    }
  }
  for (let y = 0; y < height; y++) {
    const y1 = Math.max(0, y - radius)
    const y2 = Math.min(height - 1, y + radius)
    for (let x = 0; x < width; x++) {
      const x1 = Math.max(0, x - radius)
      const x2 = Math.min(width - 1, x + radius)
      const a = integral[y2 * width + x2]
      const b = x1 > 0 ? integral[y2 * width + (x1 - 1)] : 0
      const c = y1 > 0 ? integral[(y1 - 1) * width + x2] : 0
      const d = x1 > 0 && y1 > 0 ? integral[(y1 - 1) * width + (x1 - 1)] : 0
      const area = (x2 - x1 + 1) * (y2 - y1 + 1)
      out[y * width + x] = Math.round((a - b - c + d) / area)
    }
  }
  return out
}

/**
 * Per shader: blurGray run as many times as passes (Paper's multiPassBlurGray).
 *
 * @param {Uint8ClampedArray} gray
 * @param {number} width
 * @param {number} height
 * @param {number} radius
 * @param {number} passes
 * @returns {Uint8ClampedArray}
 */
function multiPassBlurGray(gray, width, height, radius, passes) {
  if (radius <= 0 || passes <= 1) return blurGray(gray, width, height, radius)
  let input = gray
  for (let pass = 0; pass < passes; pass++) input = blurGray(input, width, height, radius)
  return input
}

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
  if (!gl.isContextLost()) console.error(`hero-heatmap: the shader did not compile: ${gl.getShaderInfoLog(shader)}`)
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
  gl.uniform1f(uniforms.u_imageAspectRatio, 1)
  return { canvas, gl, uniforms, src: null, texture: null, textured: false, colors: "" }
}

export default class extends Controller {
  static targets = ["canvas"]

  static values = {
    // The image's address; it must answer CORS.
    image: String,
    // The heat palette, cold to hot: CSS colours, a theme's var() included.
    colors: Array,
    // The colour round the image.
    back: { type: String, default: "#000000" },
    // How fast the clock runs: 1 is Paper's, 0 holds it.
    speed: { type: Number, default: 1 },
    // Per shader: the parameters, by name (contour, angle, noise,
    // innerGlow, outerGlow, scale).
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

  imageValueChanged() {
    if (this.#booted && this.#drawing) this.#texture(this.#drawing)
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
   * Mounts the shader on the canvas target, shows the back colour and
   * starts preparing the image; without WebGL2 nothing is mounted and the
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
    this.#texture(drawing)
  }

  /**
   * Prepares the image value and uploads it to texture unit 0 with its
   * mipmaps, as Paper's mount does, then draws and starts the loop if it
   * may run. The drawing keeps its last picture meanwhile; a load that a
   * newer image overtook is dropped, and one that fails leaves the back
   * colour and the fallback.
   *
   * @param {Object} drawing the mount the texture is for
   * @returns {Promise<void>}
   */
  async #texture(drawing) {
    const src = this.imageValue
    drawing.src = src
    const current = () => this.#drawing === drawing && drawing.src === src
    let pixels
    try {
      pixels = await preparedImage(src)
    } catch (_error) {
      if (!current()) return
      drawing.textured = false
      this.#draw()
      this.#sync()
      return
    }
    if (!current()) return

    const { gl, uniforms } = drawing
    gl.activeTexture(gl.TEXTURE0)
    if (drawing.texture) gl.deleteTexture(drawing.texture)
    drawing.texture = gl.createTexture()
    gl.bindTexture(gl.TEXTURE_2D, drawing.texture)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, pixels)
    gl.generateMipmap(gl.TEXTURE_2D)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR_MIPMAP_LINEAR)
    gl.uniform1i(uniforms.u_image, 0)
    gl.uniform1f(uniforms.u_imageAspectRatio, pixels.width / pixels.height)
    drawing.textured = true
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
   * Sends the parameters to the shader, Paper's for any not given.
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
   * Draws one frame at the clock's time once the image is in, else the
   * back colour, and says on the visual whether the shader shows.
   *
   * @returns {void}
   */
  #draw() {
    const drawing = this.#drawing
    if (!drawing) return
    const { gl, uniforms } = drawing
    gl.uniform1f(uniforms.u_time, this.#time / 1000)
    gl.clear(gl.COLOR_BUFFER_BIT)
    if (drawing.textured) gl.drawArrays(gl.TRIANGLES, 0, 6)
    if (this.element.hasAttribute("data-drawn") !== drawing.textured) {
      this.element.toggleAttribute("data-drawn", drawing.textured)
    }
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
   * image is in, the speed is not 0, the visual is on screen, the tab is
   * visible and motion is not reduced.
   *
   * @returns {void}
   */
  #sync() {
    const run = Boolean(this.#drawing?.textured) && this.#speed !== 0 && this.#visible &&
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
