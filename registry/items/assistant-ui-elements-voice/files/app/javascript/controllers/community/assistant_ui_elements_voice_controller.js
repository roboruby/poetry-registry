// The voice orb's WebGL2 canvas. The original's shaders draw a glossy
// sphere of simplex noise with a rim, two highlights and an outer glow;
// every frame the speed, amplitude, glow, brightness, pulse and saturation
// ease 4.5% of the way to the state's, and the volume adds to speed,
// amplitude and glow. The state is the server's (the state value; change
// it and the orb eases there without restarting its clock). The canvas is
// sized to its box at the device pixel ratio each frame; the loop pauses
// off screen and in hidden tabs (poetry-motion's useFrame), and under
// reduced motion the orb is one frame at the state's own parameters. The
// first frame sets data-live on the root, which hides the static CSS orb;
// where WebGL2 is missing the CSS orb stays. On disconnect the GL context
// is released (WEBGL_lose_context) and a fresh canvas takes its place.
//
// Adapted from assistant-ui's elements-voice (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useFrame } from "@poetry/motion/behaviors/frame"
import { prefersReducedMotion } from "@poetry/motion/policy"

const VARIANT_COLORS = {
  default: [
    [0.55, 0.55, 0.6],
    [0.7, 0.7, 0.75],
    [0.4, 0.4, 0.45]
  ],
  blue: [
    [0.2, 0.5, 1.0],
    [0.4, 0.7, 1.0],
    [0.1, 0.3, 0.8]
  ],
  violet: [
    [0.6, 0.3, 1.0],
    [0.8, 0.5, 1.0],
    [0.4, 0.15, 0.8]
  ],
  emerald: [
    [0.15, 0.75, 0.55],
    [0.3, 0.9, 0.7],
    [0.1, 0.55, 0.4]
  ]
}

const STATE_PARAMS = {
  idle: { speed: 0.15, amplitude: 0.04, glow: 0.15, brightness: 0.55, pulse: 0.0, saturation: 0.7 },
  connecting: { speed: 0.5, amplitude: 0.1, glow: 0.45, brightness: 0.75, pulse: 1.0, saturation: 0.9 },
  listening: { speed: 0.4, amplitude: 0.14, glow: 0.5, brightness: 0.85, pulse: 0.0, saturation: 1.0 },
  speaking: { speed: 1.4, amplitude: 0.35, glow: 0.9, brightness: 1.0, pulse: 0.0, saturation: 1.0 },
  muted: { speed: 0.06, amplitude: 0.015, glow: 0.08, brightness: 0.35, pulse: 0.0, saturation: 0.2 }
}

const PARAM_NAMES = ["speed", "amplitude", "glow", "brightness", "pulse", "saturation"]
const UNIFORMS = ["u_time", "u_speed", "u_amplitude", "u_glow", "u_brightness", "u_pulse", "u_saturation",
  "u_color0", "u_color1", "u_color2", "u_dpr"]
const EASE = 0.045

const VERT_SRC = `#version 300 es
in vec2 a_position;
out vec2 v_uv;
void main() {
  v_uv = a_position * 0.5 + 0.5;
  gl_Position = vec4(a_position, 0.0, 1.0);
}`;

const FRAG_SRC = `#version 300 es
precision highp float;

in vec2 v_uv;
out vec4 fragColor;

uniform float u_time;
uniform float u_speed;
uniform float u_amplitude;
uniform float u_glow;
uniform float u_brightness;
uniform float u_pulse;
uniform float u_saturation;
uniform vec3 u_color0;
uniform vec3 u_color1;
uniform vec3 u_color2;
uniform float u_dpr;

// Simplex-like noise (3D)
vec3 mod289(vec3 x) { return x - floor(x / 289.0) * 289.0; }
vec4 mod289(vec4 x) { return x - floor(x / 289.0) * 289.0; }
vec4 permute(vec4 x) { return mod289((x * 34.0 + 1.0) * x); }
vec4 taylorInvSqrt(vec4 r) { return 1.79284291400159 - 0.85373472095314 * r; }

float snoise(vec3 v) {
  const vec2 C = vec2(1.0 / 6.0, 1.0 / 3.0);
  vec3 i = floor(v + dot(v, vec3(C.y)));
  vec3 x0 = v - i + dot(i, vec3(C.x));
  vec3 g = step(x0.yzx, x0.xyz);
  vec3 l = 1.0 - g;
  vec3 i1 = min(g, l.zxy);
  vec3 i2 = max(g, l.zxy);
  vec3 x1 = x0 - i1 + C.x;
  vec3 x2 = x0 - i2 + C.y;
  vec3 x3 = x0 - 0.5;
  i = mod289(i);
  vec4 p = permute(permute(permute(
    i.z + vec4(0.0, i1.z, i2.z, 1.0))
    + i.y + vec4(0.0, i1.y, i2.y, 1.0))
    + i.x + vec4(0.0, i1.x, i2.x, 1.0));
  vec4 j = p - 49.0 * floor(p / 49.0);
  vec4 x_ = floor(j / 7.0);
  vec4 y_ = floor(j - 7.0 * x_);
  vec4 x = (x_ * 2.0 + 0.5) / 7.0 - 1.0;
  vec4 y = (y_ * 2.0 + 0.5) / 7.0 - 1.0;
  vec4 h = 1.0 - abs(x) - abs(y);
  vec4 b0 = vec4(x.xy, y.xy);
  vec4 b1 = vec4(x.zw, y.zw);
  vec4 s0 = floor(b0) * 2.0 + 1.0;
  vec4 s1 = floor(b1) * 2.0 + 1.0;
  vec4 sh = -step(h, vec4(0.0));
  vec4 a0 = b0.xzyw + s0.xzyw * sh.xxyy;
  vec4 a1 = b1.xzyw + s1.xzyw * sh.zzww;
  vec3 g0 = vec3(a0.xy, h.x);
  vec3 g1 = vec3(a0.zw, h.y);
  vec3 g2 = vec3(a1.xy, h.z);
  vec3 g3 = vec3(a1.zw, h.w);
  vec4 norm = taylorInvSqrt(vec4(dot(g0,g0), dot(g1,g1), dot(g2,g2), dot(g3,g3)));
  g0 *= norm.x; g1 *= norm.y; g2 *= norm.z; g3 *= norm.w;
  vec4 m = max(0.6 - vec4(dot(x0,x0), dot(x1,x1), dot(x2,x2), dot(x3,x3)), 0.0);
  m = m * m;
  return 42.0 * dot(m * m, vec4(dot(g0,x0), dot(g1,x1), dot(g2,x2), dot(g3,x3)));
}

void main() {
  vec2 uv = v_uv * 2.0 - 1.0;
  float dist = length(uv);
  float t = u_time * u_speed;

  // Perfect circle — hard boundary, soft anti-aliased edge
  float radius = 0.44;
  float circle = 1.0 - smoothstep(radius - 0.008, radius + 0.008, dist);

  if (circle < 0.001) {
    // Outer glow only
    float glowDist = dist - radius;
    float glow = exp(-glowDist * 12.0) * u_glow * 0.4;
    vec3 glowColor = mix(u_color0, u_color1, 0.5);
    fragColor = vec4(glowColor * glow, glow);
    return;
  }

  float n1 = snoise(vec3(uv * 2.0, t * 0.6)) * 0.5 + 0.5;
  float n2 = snoise(vec3(uv * 3.5 + 7.0, t * 0.9)) * 0.5 + 0.5;
  float n3 = snoise(vec3(uv * 1.5 - 3.0, t * 0.4 + 10.0)) * 0.5 + 0.5;

  vec2 distort = vec2(
    snoise(vec3(uv * 2.0 + 5.0, t * 0.7)),
    snoise(vec3(uv * 2.0 + 15.0, t * 0.7))
  ) * u_amplitude * 2.0;
  float n4 = snoise(vec3((uv + distort) * 3.0, t * 0.5)) * 0.5 + 0.5;

  vec3 col = mix(u_color0, u_color1, n1);
  col = mix(col, u_color2, n2 * 0.5);
  col = mix(col, u_color1 * 1.3, n4 * 0.4);

  float vein = pow(n3, 3.0) * u_amplitude * 6.0;
  col += vein * mix(u_color1, vec3(1.0), 0.3);

  float centerDist = dist / radius;
  float depthShade = 1.0 - centerDist * centerDist * 0.4;
  col *= depthShade;

  float rim = pow(centerDist, 4.0) * 0.6;
  col += rim * mix(u_color0, vec3(1.0), 0.5);

  vec2 lightPos = vec2(-0.15, -0.18);
  float specDist = length(uv - lightPos);
  float spec = exp(-specDist * specDist * 30.0) * 0.7;
  col += spec * vec3(1.0);

  vec2 lightPos2 = vec2(0.2, 0.25);
  float spec2 = exp(-length(uv - lightPos2) * 8.0) * 0.15;
  col += spec2 * u_color1;

  float pulseFactor = 1.0 + u_pulse * sin(u_time * 3.5) * 0.35;

  float lum = dot(col, vec3(0.299, 0.587, 0.114));
  col = mix(vec3(lum), col, u_saturation);

  col *= u_brightness * pulseFactor;

  fragColor = vec4(col, circle);
}`;

function createShader(gl, type, source) {
  const shader = gl.createShader(type)
  if (!shader) return null
  gl.shaderSource(shader, source)
  gl.compileShader(shader)
  if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) {
    gl.deleteShader(shader)
    return null
  }
  return shader
}

function initWebGL(canvas) {
  const gl = canvas.getContext?.("webgl2", { alpha: true, premultipliedAlpha: false, antialias: true })
  if (!gl) return null

  const vs = createShader(gl, gl.VERTEX_SHADER, VERT_SRC)
  const fs = createShader(gl, gl.FRAGMENT_SHADER, FRAG_SRC)
  if (!vs || !fs) return null

  const program = gl.createProgram()
  gl.attachShader(program, vs)
  gl.attachShader(program, fs)
  gl.linkProgram(program)
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) return null
  gl.useProgram(program)

  const buffer = gl.createBuffer()
  gl.bindBuffer(gl.ARRAY_BUFFER, buffer)
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW)
  const loc = gl.getAttribLocation(program, "a_position")
  gl.enableVertexAttribArray(loc)
  gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0)

  gl.enable(gl.BLEND)
  gl.blendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA)

  const uniforms = {}
  for (const name of UNIFORMS) uniforms[name] = gl.getUniformLocation(program, name)
  return { gl, uniforms }
}

const lerp = (a, b, t) => a + (b - a) * t
const paramsFor = (state) => ({ ...(STATE_PARAMS[state] || STATE_PARAMS.idle) })
const clamp01 = (n) => Math.min(1, Math.max(0, Number.isFinite(n) ? n : 0))

export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    state: { type: String, default: "idle" },
    volume: { type: Number, default: 0 },
    variant: { type: String, default: "default" }
  }

  connect() {
    this.goal = paramsFor(this.stateValue)
    this.still = prefersReducedMotion()
    // The original starts from idle and eases to the state; a still orb
    // shows the state itself.
    this.current = this.still ? { ...this.goal } : paramsFor("idle")
    this.level = clamp01(this.volumeValue)
    this.startedAt = performance.now()
    this.booted = true
    if (!this.hasCanvasTarget) return

    this.drawing = initWebGL(this.canvasTarget)
    if (!this.drawing) return

    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueReapply())
    scope.listen(document, "turbo:before-cache", () => this.element.removeAttribute("data-live"))

    if (this.still) {
      requestAnimationFrame(() => this.#draw())
    } else {
      useFrame(this, this.element, () => this.#frame())
    }
  }

  disconnect() {
    teardown(this)
    const drawing = this.drawing
    this.drawing = null
    this.booted = false
    this.element.removeAttribute("data-live")
    if (!drawing) return

    drawing.gl.getExtension("WEBGL_lose_context")?.loseContext()
    // A lost context never comes back to the same canvas, so a fresh one
    // (as the server rendered it) waits for the next connect.
    const canvas = this.hasCanvasTarget ? this.canvasTarget : null
    if (canvas?.parentNode) {
      const fresh = canvas.cloneNode(false)
      fresh.removeAttribute("width")
      fresh.removeAttribute("height")
      canvas.replaceWith(fresh)
    }
  }

  stateValueChanged(state) {
    if (!this.booted) return

    this.goal = paramsFor(state)
    if (STATE_PARAMS[state]) {
      this.element.dataset.state = state
      this.element.setAttribute("aria-label", `Voice assistant, ${state}`)
    }
    if (this.still) {
      this.current = { ...this.goal }
      this.#draw()
    }
  }

  volumeValueChanged(volume) {
    if (!this.booted) return

    this.level = clamp01(volume)
    if (this.still) this.#draw()
  }

  variantValueChanged() {
    if (this.booted && this.still) this.#draw()
  }

  // One step of the loop: ease toward the state, then draw.
  #frame() {
    const p = this.current
    for (const name of PARAM_NAMES) p[name] = lerp(p[name], this.goal[name], EASE)
    this.#draw()
  }

  #draw() {
    if (!this.drawing || !this.hasCanvasTarget) return

    const { gl, uniforms } = this.drawing
    const canvas = this.canvasTarget
    const p = this.current
    const colors = VARIANT_COLORS[this.variantValue] || VARIANT_COLORS.default
    const elapsed = (performance.now() - this.startedAt) / 1000

    const dpr = window.devicePixelRatio || 1
    const rect = canvas.getBoundingClientRect()
    const w = Math.round(rect.width * dpr)
    const h = Math.round(rect.height * dpr)
    if (w === 0 || h === 0) return
    if (canvas.width !== w || canvas.height !== h) {
      canvas.width = w
      canvas.height = h
    }
    gl.viewport(0, 0, w, h)

    gl.clearColor(0, 0, 0, 0)
    gl.clear(gl.COLOR_BUFFER_BIT)

    const vol = this.level

    gl.uniform1f(uniforms.u_time, elapsed)
    gl.uniform1f(uniforms.u_speed, p.speed + vol * 0.4)
    gl.uniform1f(uniforms.u_amplitude, p.amplitude + vol * 0.12)
    gl.uniform1f(uniforms.u_glow, p.glow + vol * 0.2)
    gl.uniform1f(uniforms.u_brightness, p.brightness)
    gl.uniform1f(uniforms.u_pulse, p.pulse)
    gl.uniform1f(uniforms.u_saturation, p.saturation)
    gl.uniform3fv(uniforms.u_color0, colors[0])
    gl.uniform3fv(uniforms.u_color1, colors[1])
    gl.uniform3fv(uniforms.u_color2, colors[2])
    gl.uniform1f(uniforms.u_dpr, dpr)

    gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4)

    if (this.element.dataset.live !== "true") this.element.dataset.live = "true"
  }

  // A morph puts back the server's attributes (data-live goes, the canvas
  // loses its size and pixels): draw again once the burst settles.
  #queueReapply() {
    if (this.reapplyQueued) return

    this.reapplyQueued = true
    queueMicrotask(() => {
      this.reapplyQueued = false
      this.#draw()
    })
  }
}
