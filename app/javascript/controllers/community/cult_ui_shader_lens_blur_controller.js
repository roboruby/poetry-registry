// Shader lens blur: the original's fragment shader on the frame's canvas.
// The server renders the black frame and its line of text; this compiles
// the shader in WebGL2 (one program per shape, the shape a #define, as the
// original's material recompiles), sizes the canvas to the frame at the
// screen's pixel ratio up to 2, and draws one full-canvas quad over a
// transparent buffer, blended the way the original's transparent material
// is, so the shape shows over the frame's black. The four colours (any CSS
// colour, a theme token included, read through the canvas's computed
// style) reach the shader in linear light, as the original's colour
// management sends them, which is why the shape reads darker than its
// hex. The dark scheme is Poetry's `.dark` class on <html>.
//
// The lens follows the pointer (or a touch) over the frame while hover is
// on, or while the pointer is pressed; the inversion and the hover
// strength (0.3 while hover is on or the pointer is pressed) are uniforms.
// The frame loop runs the shader's clock in seconds from when the loop
// began, counted on from the moment the original's own page shows at
// rest. It runs only while the frame is on screen, the tab is visible
// and motion is not reduced, and it stops where it is and carries on
// from there. Reduced motion (the visitor's setting, or data-motion on <html>,
// "reduce" or "full", as Poetry's motion policy reads it) draws one still
// frame, and the lens still follows the pointer. A new value draws again
// at once, the line of text follows the hover and inversion settings in
// the words the server gave, and a new width or height resizes the frame.
//
// Controls on the page tune it: an element with data-cult-ui-shader-lens-
// blur-for (the frame's id) and -option (variation, color1 to color4,
// enable_hover, invert_mouse, width, height), a Poetry select, switch or
// slider, a cult-ui colour picker, or an input. A slider's number is
// pixels. A readout (-readout: width or height, beside -for) shows the
// frame's length as CSS writes it.
//
// A Turbo morph puts the canvas's attributes back (its size, and so its
// pixels) and the frame's text and size: they are applied and drawn
// again, or the shader is mounted again when the morph gave a new canvas.
// On disconnect the frame is cancelled, the observers stop, the WebGL
// context is released and a fresh canvas takes the old one's place for
// the next connect. Without WebGL2 the black frame and its line stay.
//
// Adapted from cult-ui's shader-lens-blur (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The fragment
// shader is the original's, written for GLSL ES 3.00 (its output a
// declared out, its unused texture coordinate dropped).
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// The original draws at the screen's pixel ratio, no more than 2.
const MAX_PIXEL_RATIO = 2
// Where the shader's clock starts, in milliseconds. The original's clock is
// the page's age, so its first frame is never at 0; this is the moment the
// original's own page shows at rest (its triangle a muted grey-green), and
// the still frame under reduced motion.
const START = 4437
// How far the colours turn towards their opposites under the lens.
const HOVER_STRENGTH = 0.3
const FOR = "data-cult-ui-shader-lens-blur-for"
const OPTION = "data-cult-ui-shader-lens-blur-option"
const READOUT = "data-cult-ui-shader-lens-blur-readout"
const PROPERTY = "--community-cult-ui-shader-lens-blur"
// The original's size, which the stylesheet holds without a property.
const SIZES = { width: "100%", height: "400px" }
const VARIATIONS = { square: 0, solid_circle: 1, hollow_circle: 2, triangle: 3 }
// The original's colours, for a colour the browser cannot read.
const DEFAULT_COLORS = ["#D5F981", "#A1BBE7", "#F2BAE2", "#68E8FA"]
const COLOR_OPTIONS = { color1: 0, color2: 1, color3: 2, color4: 3 }
// The events a control may report a new setting with.
const CONTROL_EVENTS = ["input", "change", "poetry:slider:change", "poetry:switch:change", "poetry:select:change",
  "community--cult-ui-color-picker:change"]
const UNIFORMS = ["u_mouse", "u_resolution", "u_pixelRatio", "u_time", "u_color1", "u_color2", "u_color3",
  "u_color4", "u_hoverStrength", "u_invertMouse", "u_isDarkMode"]

// One quad over the whole canvas, in clip space.
const VERTEX = `#version 300 es
layout(location = 0) in vec2 position;

void main() {
  gl_Position = vec4(position, 0.0, 1.0);
}
`

// The original's fragment shader; VAR, the shape, is defined above it.
const FRAGMENT = `
precision highp float;
precision highp int;

out vec4 fragColor;

uniform vec2 u_mouse;
uniform vec2 u_resolution;
uniform float u_pixelRatio;
uniform float u_time;
uniform vec3 u_color1;
uniform vec3 u_color2;
uniform vec3 u_color3;
uniform vec3 u_color4;
uniform float u_hoverStrength;
uniform bool u_invertMouse;
uniform bool u_isDarkMode;

#define PI 3.1415926535897932384626433832795
#define TWO_PI 6.2831853071795864769252867665590

vec2 coord(in vec2 p) {
    p = p / u_resolution.xy;
    if (u_resolution.x > u_resolution.y) {
        p.x *= u_resolution.x / u_resolution.y;
        p.x += (u_resolution.y - u_resolution.x) / u_resolution.y / 2.0;
    } else {
        p.y *= u_resolution.y / u_resolution.x;
        p.y += (u_resolution.x - u_resolution.y) / u_resolution.x / 2.0;
    }
    p -= 0.5;
    p *= vec2(-1.0, 1.0);
    return p;
}

#define st0 coord(gl_FragCoord.xy)
#define mx coord(u_mouse * u_pixelRatio)

float sdRoundRect(vec2 p, vec2 b, float r) {
    vec2 d = abs(p - 0.5) * 4.2 - b + vec2(r);
    return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)) - r;
}

float sdCircle(in vec2 st, in vec2 center) {
    return length(st - center) * 2.0;
}

float sdPoly(in vec2 p, in float w, in int sides) {
    float a = atan(p.x, p.y) + PI;
    float r = TWO_PI / float(sides);
    float d = cos(floor(0.5 + a / r) * r - a) * length(max(abs(p) * 1.0, 0.0));
    return d * 2.0 - w;
}

float aastep(float threshold, float value) {
    float afwidth = length(vec2(dFdx(value), dFdy(value))) * 0.70710678118654757;
    return smoothstep(threshold - afwidth, threshold + afwidth, value);
}

float fill(float x, float size, float edge) {
    return 1.0 - smoothstep(size - edge, size + edge, x);
}

float stroke(float x, float size, float w, float edge) {
    float d = smoothstep(size - edge, size + edge, x + w * 0.5) - smoothstep(size - edge, size + edge, x - w * 0.5);
    return clamp(d, 0.0, 1.0);
}

void main() {
    vec2 st = st0 + 0.5;
    vec2 posMouse = mx + 0.5;

    float size = 1.2 + sin(u_time) * 0.1;
    float roundness = 0.4 + sin(u_time * 0.5) * 0.1;
    float borderSize = 0.05 + sin(u_time * 0.7) * 0.02;
    float circleSize = 0.3 + sin(u_time * 0.8) * 0.05;
    float circleEdge = 0.5 + sin(u_time * 0.6) * 0.1;

    float sdfCircle = fill(
        sdCircle(st, posMouse),
        circleSize,
        circleEdge
    );

    float sdf;
    if (VAR == 0) {
        sdf = sdRoundRect(st, vec2(size), roundness);
        sdf = stroke(sdf, 0.0, borderSize, sdfCircle) * 4.0;
    } else if (VAR == 1) {
        sdf = sdCircle(st, vec2(0.5));
        sdf = fill(sdf, 0.6, sdfCircle) * 1.2;
    } else if (VAR == 2) {
        sdf = sdCircle(st, vec2(0.5));
        sdf = stroke(sdf, 0.58, 0.02, sdfCircle) * 4.0;
    } else if (VAR == 3) {
        sdf = sdPoly(st - vec2(0.5, 0.45), 0.3, 3);
        sdf = fill(sdf, 0.05, sdfCircle) * 1.4;
    }

    vec3 gradient = mix(
        mix(u_color1, u_color2, 0.5 + 0.5 * cos(u_time + st.x + 0.0)),
        mix(u_color3, u_color4, 0.5 + 0.5 * cos(u_time + st.y + 2.0)),
        0.5 + 0.5 * cos(u_time + st.x + st.y + 4.0)
    );

    vec3 shapeColor = sdf * gradient;

    float mouseEffect = u_invertMouse ? 1.0 - sdfCircle : sdfCircle;
    shapeColor = mix(shapeColor, vec3(1.0) - shapeColor, u_hoverStrength * mouseEffect);

    if (u_isDarkMode) {
        shapeColor = mix(shapeColor, vec3(1.0), 0.2);
    } else {
        shapeColor = mix(shapeColor, vec3(0.0), 0.1);
    }

    fragColor = vec4(shapeColor, sdf);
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
 * Whether the page shows its dark scheme: Poetry's `.dark` on <html>.
 *
 * @returns {boolean}
 */
function darkScheme() {
  return document.documentElement.classList.contains("dark")
}

/**
 * One sRGB channel, 0 to 1, in linear light.
 *
 * @param {number} channel
 * @returns {number}
 */
function linear(channel) {
  return channel < 0.04045 ? channel * 0.0773993808 : Math.pow(channel * 0.9478672986 + 0.0521327014, 2.4)
}

/**
 * A CSS colour as the shader's linear red, green and blue: a token is
 * resolved where the canvas sits (its theme, its scheme), then painted on
 * a one-pixel 2D canvas to read its channels. Null when the browser
 * cannot read it.
 *
 * @param {HTMLCanvasElement} canvas the canvas whose style resolves a var()
 * @param {string} color
 * @returns {number[]|null}
 */
function channels(canvas, color) {
  canvas.style.color = String(color)
  const computed = canvas.style.color ? getComputedStyle(canvas).color : ""
  canvas.style.removeProperty("color")
  if (!canvas.style.length) canvas.removeAttribute("style")
  if (!computed) return null

  painter ||= document.createElement("canvas").getContext("2d", { willReadFrequently: true })
  if (!painter) return null
  painter.clearRect(0, 0, 1, 1)
  painter.fillStyle = computed
  painter.fillRect(0, 0, 1, 1)
  const [red, green, blue] = painter.getImageData(0, 0, 1, 1).data
  return [red, green, blue].map((channel) => linear(channel / 255))
}

/**
 * The shape a setting names: a name (triangle) or the original's number.
 * Null when it names none.
 *
 * @param {*} setting
 * @returns {number|null}
 */
function variationOf(setting) {
  if (typeof setting === "string" && setting.trim() in VARIATIONS) return VARIATIONS[setting.trim()]
  const number = Number(setting)
  return setting !== "" && Number.isInteger(number) && number >= 0 && number <= 3 ? number : null
}

/**
 * A length as CSS takes it: a number is pixels.
 *
 * @param {*} setting
 * @returns {string}
 */
function lengthOf(setting) {
  const text = String(setting ?? "").trim()
  return /^\d+(\.\d+)?$/.test(text) ? `${text}px` : text
}

/**
 * What a control's event says its setting is now: a colour picker's hex,
 * a slider's first thumb, a switch's state, a select's value, else the
 * field's own. A field inside a control that is not its value (a colour
 * picker's text field as it is typed) says nothing.
 *
 * @param {Event} event
 * @param {Element} control the element naming the frame and the option
 * @returns {*}
 */
function reading(event, control) {
  const detail = event.detail
  if (typeof detail?.hex === "string") return detail.hex
  if (Array.isArray(detail?.value)) return detail.value[0]
  if (typeof detail?.checked === "boolean") return detail.checked
  if (typeof detail?.value === "string") return detail.value
  const field = event.target
  if (field !== control && field.tagName !== "SELECT" && field.type !== "hidden") return undefined
  if (field.type === "checkbox" || field.type === "radio") return field.checked
  return typeof field.value === "string" ? field.value : undefined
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
  if (!gl.isContextLost()) console.error(`shader-lens-blur: the shader did not compile: ${gl.getShaderInfoLog(shader)}`)
  gl.deleteShader(shader)
  return null
}

/**
 * The program that draws one shape, with its uniforms' locations; null
 * when it fails.
 *
 * @param {WebGL2RenderingContext} gl
 * @param {number} variation the shape, 0 to 3
 * @returns {{ program: WebGLProgram, uniforms: Object }|null}
 */
function link(gl, variation) {
  const vertex = compile(gl, gl.VERTEX_SHADER, VERTEX)
  const fragment = compile(gl, gl.FRAGMENT_SHADER, `#version 300 es\n#define VAR ${variation}\n${FRAGMENT}`)
  if (!vertex || !fragment) return null
  const program = gl.createProgram()
  gl.attachShader(program, vertex)
  gl.attachShader(program, fragment)
  gl.linkProgram(program)
  gl.deleteShader(vertex)
  gl.deleteShader(fragment)
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) return null

  const uniforms = {}
  for (const name of UNIFORMS) uniforms[name] = gl.getUniformLocation(program, name)
  return { program, uniforms }
}

/**
 * The canvas's WebGL2 context, cleared to transparent and blending as the
 * original's transparent material does, with the full-canvas quad bound;
 * null where WebGL2 is missing.
 *
 * @param {HTMLCanvasElement} canvas
 * @returns {Object|null}
 */
function mount(canvas) {
  const gl = canvas.getContext?.("webgl2", { alpha: true, premultipliedAlpha: true, antialias: true })
  if (!gl) return null

  gl.clearColor(0, 0, 0, 0)
  gl.enable(gl.BLEND)
  gl.blendEquation(gl.FUNC_ADD)
  gl.blendFuncSeparate(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA, gl.ONE, gl.ONE_MINUS_SRC_ALPHA)
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer())
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, -1, 1, 1, -1, 1, 1]), gl.STATIC_DRAW)
  gl.enableVertexAttribArray(0)
  gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0)
  return { canvas, gl, programs: new Map(), shape: null, resizer: null, ratio: 1 }
}

export default class extends Controller {
  static targets = ["canvas", "label"]

  static values = {
    // The shape: 0 a square outline, 1 a solid circle, 2 a hollow circle,
    // 3 a triangle.
    variation: { type: Number, default: 3 },
    // The gradient's four colours: CSS colours, a theme's var() included.
    colors: Array,
    // The lens follows the pointer; off, only while it is pressed.
    enableHover: { type: Boolean, default: true },
    // The colours turn outside the lens rather than inside it.
    invertMouse: { type: Boolean, default: true },
    // The frame's width and height, as CSS lengths.
    width: { type: String, default: SIZES.width },
    height: { type: String, default: SIZES.height },
    // The line's words: inverted, normal and idle.
    words: Object
  }

  #booted = false
  #drawing = null
  #colors = DEFAULT_COLORS.map(() => [1, 1, 1])
  #mouse = [0, 0]
  #interacting = false
  #visible = false
  #time = START
  #last = null
  #frame = null
  #restoreQueued = false

  connect() {
    this.#visible = false
    this.#interacting = false
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    scope.listen(this.element, "pointermove", (event) => this.#follow(event.clientX, event.clientY))
    scope.listen(this.element, "touchmove", (event) => {
      if (event.touches.length > 0) this.#follow(event.touches[0].clientX, event.touches[0].clientY)
    })
    for (const type of ["pointerdown", "touchstart"]) scope.listen(this.element, type, () => this.#press(true))
    for (const type of ["pointerup", "touchend"]) scope.listen(this.element, type, () => this.#press(false))
    scope.listen(document, "visibilitychange", () => this.#sync())
    for (const type of CONTROL_EVENTS) scope.listen(document, type, (event) => this.#tune(event))
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#sync())
    // data-motion turns motion on and off, the class switches the scheme,
    // and a class or a theme attribute may change what a token resolves to.
    const page = new MutationObserver(() => this.#pageChanged())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion", "class", "data-theme", "style"] })
    scope.defer(() => page.disconnect())
    useInView(this, this.element, (inView) => {
      this.#visible = inView
      this.#sync()
    })
    this.#booted = true
    this.#applySize()
    this.#writeLabel()
    this.#mountCanvas()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
    this.#stop()
    this.#unmount()
  }

  variationValueChanged() {
    if (this.#booted && this.#useShape()) this.#draw()
  }

  colorsValueChanged() {
    if (!this.#booted) return
    this.#applyColors()
    this.#draw()
  }

  enableHoverValueChanged() {
    if (!this.#booted) return
    this.#writeLabel()
    this.#draw()
  }

  invertMouseValueChanged() {
    if (!this.#booted) return
    this.#writeLabel()
    this.#draw()
  }

  widthValueChanged() {
    if (this.#booted) this.#applySize()
  }

  heightValueChanged() {
    if (this.#booted) this.#applySize()
  }

  wordsValueChanged() {
    if (this.#booted) this.#writeLabel()
  }

  /**
   * Mounts the shader on the canvas target and draws the first frame;
   * without WebGL2 nothing is mounted and the black frame stays.
   *
   * @returns {void}
   */
  #mountCanvas() {
    if (!this.hasCanvasTarget) return
    const drawing = mount(this.canvasTarget)
    if (!drawing) return

    this.#drawing = drawing
    if (!this.#useShape()) {
      this.#unmount()
      return
    }
    drawing.resizer = new ResizeObserver(() => {
      if (this.#resize()) this.#draw()
    })
    drawing.resizer.observe(this.element)
    this.#applyColors()
    this.#resize()
    this.#draw()
    this.#sync()
  }

  /**
   * Puts the program for the variation value in use, linking it the first
   * time. Answers whether a program is in use.
   *
   * @returns {boolean}
   */
  #useShape() {
    const drawing = this.#drawing
    if (!drawing) return false
    const variation = variationOf(this.variationValue) ?? VARIATIONS.triangle
    let shape = drawing.programs.get(variation)
    if (!shape) {
      shape = link(drawing.gl, variation)
      if (!shape) return false
      drawing.programs.set(variation, shape)
    }
    drawing.shape = shape
    drawing.gl.useProgram(shape.program)
    return true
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
   * Sizes the drawing buffer to the frame at the screen's pixel ratio, no
   * more than 2, as the original does. Answers whether the frame has a
   * size.
   *
   * @returns {boolean}
   */
  #resize() {
    const drawing = this.#drawing
    if (!drawing) return false
    const width = this.element.clientWidth
    const height = this.element.clientHeight
    if (!width || !height) return false

    const ratio = Math.min(window.devicePixelRatio || 1, MAX_PIXEL_RATIO)
    const pixelWidth = Math.floor(width * ratio)
    const pixelHeight = Math.floor(height * ratio)
    const { canvas, gl } = drawing
    if (canvas.width !== pixelWidth) canvas.width = pixelWidth
    if (canvas.height !== pixelHeight) canvas.height = pixelHeight
    drawing.ratio = ratio
    gl.viewport(0, 0, gl.drawingBufferWidth, gl.drawingBufferHeight)
    return true
  }

  /**
   * Reads the four colours, the original's for any the browser cannot
   * read, in linear light.
   *
   * @returns {void}
   */
  #applyColors() {
    const drawing = this.#drawing
    if (!drawing) return
    this.#colors = DEFAULT_COLORS.map((fallback, index) =>
      channels(drawing.canvas, this.colorsValue[index] ?? fallback) ?? channels(drawing.canvas, fallback))
  }

  /**
   * Draws one frame at the clock's time with every setting as it is now.
   *
   * @returns {void}
   */
  #draw() {
    const drawing = this.#drawing
    if (!drawing?.shape) return
    const { gl, ratio, shape: { uniforms } } = drawing
    gl.uniform2f(uniforms.u_mouse, this.#mouse[0], this.#mouse[1])
    gl.uniform2f(uniforms.u_resolution, gl.drawingBufferWidth, gl.drawingBufferHeight)
    gl.uniform1f(uniforms.u_pixelRatio, ratio)
    gl.uniform1f(uniforms.u_time, this.#time / 1000)
    this.#colors.forEach((color, index) => gl.uniform3fv(uniforms[`u_color${index + 1}`], color))
    gl.uniform1f(uniforms.u_hoverStrength, this.#interacting || this.enableHoverValue ? HOVER_STRENGTH : 0)
    gl.uniform1i(uniforms.u_invertMouse, this.invertMouseValue ? 1 : 0)
    gl.uniform1i(uniforms.u_isDarkMode, darkScheme() ? 1 : 0)
    gl.clear(gl.COLOR_BUFFER_BIT)
    gl.drawArrays(gl.TRIANGLES, 0, 6)
  }

  // One frame of the loop: the clock moves by the time since the last
  // frame (milliseconds), the canvas follows a new pixel ratio, and the
  // frame is drawn.
  #tick = (now) => {
    this.#time += this.#last === null ? 0 : now - this.#last
    this.#last = now
    if (this.#drawing && Math.min(window.devicePixelRatio || 1, MAX_PIXEL_RATIO) !== this.#drawing.ratio) this.#resize()
    this.#draw()
    this.#frame = requestAnimationFrame(this.#tick)
  }

  /**
   * Starts the loop when it may run and stops it when it may not: the
   * shader is mounted, the frame is on screen, the tab is visible and
   * motion is not reduced.
   *
   * @returns {void}
   */
  #sync() {
    const run = Boolean(this.#drawing?.shape) && this.#visible && !document.hidden && !reducedMotion()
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
   * Draws now when the loop is not running, so a still frame follows a
   * change.
   *
   * @returns {void}
   */
  #drawIfStill() {
    if (this.#frame === null) this.#draw()
  }

  /**
   * The pointer moved over the frame: the lens goes there, in CSS pixels
   * from the frame's left and bottom, while hover is on or it is pressed.
   *
   * @param {number} x the pointer's client x
   * @param {number} y the pointer's client y
   * @returns {void}
   */
  #follow(x, y) {
    if (!this.#interacting && !this.enableHoverValue) return
    const rect = this.element.getBoundingClientRect()
    this.#mouse = [x - rect.left, rect.height - (y - rect.top)]
    this.#drawIfStill()
  }

  /**
   * The pointer went down or up over the frame.
   *
   * @param {boolean} pressed
   * @returns {void}
   */
  #press(pressed) {
    if (this.#interacting === pressed) return
    this.#interacting = pressed
    this.#drawIfStill()
  }

  /**
   * Writes the line for the hover and inversion settings, in the words
   * the server gave.
   *
   * @returns {void}
   */
  #writeLabel() {
    if (!this.hasLabelTarget) return
    const words = this.wordsValue
    const key = this.enableHoverValue ? (this.invertMouseValue ? "inverted" : "normal") : "idle"
    const text = typeof words[key] === "string" ? words[key] : null
    if (text !== null && this.labelTarget.textContent !== text) this.labelTarget.textContent = text
  }

  /**
   * Sets the frame's width and height as the stylesheet reads them (no
   * property for the original's), and writes each readout naming them.
   *
   * @returns {void}
   */
  #applySize() {
    const style = this.element.style
    for (const name of ["width", "height"]) {
      const length = this[`${name}Value`] || SIZES[name]
      const property = `${PROPERTY}-${name}`
      if (length === SIZES[name]) {
        if (style.getPropertyValue(property)) style.removeProperty(property)
      } else if (style.getPropertyValue(property) !== length) {
        style.setProperty(property, length)
      }
      this.#writeReadouts(name, length)
    }
    if (!style.length) this.element.removeAttribute("style")
  }

  /**
   * Writes a length into the readouts on the page that name it for this
   * frame.
   *
   * @param {string} name width or height
   * @param {string} length
   * @returns {void}
   */
  #writeReadouts(name, length) {
    const id = this.element.id
    if (!id) return
    for (const readout of document.querySelectorAll(`[${READOUT}="${name}"]`)) {
      if (readout.getAttribute(FOR) === id && readout.textContent !== length) readout.textContent = length
    }
  }

  /**
   * A control naming this frame and one of its options moved: take its
   * setting, as a shape, a colour, a switch or a length as the option is.
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const id = this.element.id
    const control = id && event.target?.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const option = control.getAttribute(OPTION)
    const setting = reading(event, control)
    if (setting === undefined || setting === null) return

    if (option === "variation") {
      const variation = variationOf(setting)
      if (variation !== null && variation !== this.variationValue) this.variationValue = variation
    } else if (option in COLOR_OPTIONS) {
      const color = String(setting).trim()
      const colors = DEFAULT_COLORS.map((fallback, index) => this.colorsValue[index] ?? fallback)
      if (!color || colors[COLOR_OPTIONS[option]] === color) return
      colors[COLOR_OPTIONS[option]] = color
      this.colorsValue = colors
    } else if (option === "enable_hover" || option === "invert_mouse") {
      const on = setting === true || setting === "true" || setting === "1"
      const name = option === "enable_hover" ? "enableHoverValue" : "invertMouseValue"
      if (this[name] !== on) this[name] = on
    } else if (option === "width" || option === "height") {
      const length = lengthOf(setting)
      if (length && this[`${option}Value`] !== length) this[`${option}Value`] = length
    }
  }

  /**
   * The page's root changed: motion may have turned on or off, the scheme
   * may have switched, and a token colour may resolve to another colour.
   *
   * @returns {void}
   */
  #pageChanged() {
    if (!this.#booted) return
    this.#applyColors()
    this.#draw()
    this.#sync()
  }

  /**
   * A morph touched the frame: once its burst settles, mount again on a
   * canvas the morph replaced, or size and draw the one it reset, and put
   * back the line and the size the values hold.
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      this.#applySize()
      this.#writeLabel()
      if (this.hasCanvasTarget && this.#drawing?.canvas !== this.canvasTarget) {
        this.#stop()
        this.#unmount()
        this.#mountCanvas()
      } else if (this.#resize()) {
        this.#draw()
      }
    })
  }
}
