// Metal button: a ring of animated liquid metal round Poetry's button.
// The server renders the button with its fill and, inside it, the layers
// this draws on: the ring's canvas (the button's outer one or two
// pixels), the glow's canvas (a soft light on the ring and past it) and
// an edge over both, which needs no script.
//
// Every metal button on the page is drawn from one WebGL2 context: a
// sheet of Paper's Liquid Metal shader 96 CSS pixels square (at up to two
// device pixels each), drawn once for each preset and scheme in use,
// about fifteen times a second. Each button copies the middle of the
// sheet into its own 2D canvas, as if the sheet were a 140 by 40 pill
// seen at the variant's shader scale (1.6 for button, 1.3 for circle),
// at its strength times the preset's opacity, then cuts away all but its
// outer ring (1 CSS pixel for button, 2 for circle, times its scale). A
// page of sixteen buttons holds one context, not sixteen.
//
// The glow is a blurred stroke laid along the ring at one of sixteen
// points round it, tinted with the metal under it: half strength outside
// the button, full strength on the ring. It settles on the brightest
// point (read from the sheet's pixels every 1.5 s), brightens with it,
// drifts a little along the ring every 8 s, and when a brighter point
// beats it by enough it fades out there and in at the new one.
//
// The loop runs while a metal button is near the screen (64 px), not
// paused, the tab is visible and motion is not reduced. A paused button
// keeps its last frame and takes a click as ever. Reduced motion (the
// visitor's setting, or data-motion on <html>, "reduce" or "full", as
// Poetry's motion policy reads it) draws each button once, still, with
// its glow settled on the ring's brightest point. A new preset, scheme,
// strength or size draws again at once, at the time the button stopped.
// theme "auto" follows Poetry's dark class, on <html> or on a surface
// that stays dark.
//
// Page controls need no script of their own: a button carrying
// data-cult-ui-metal-button-for (a metal button's id, or one word of the
// data-cult-ui-metal-button-group its metal buttons carry) and
// data-cult-ui-metal-button-preset (chromatic, silver or gold) sets that
// preset on them; one carrying data-cult-ui-metal-button-pause ("toggle",
// "pause" or "play") pauses and plays them. Their aria-pressed is kept in
// step (a preset's while it is the one shown, a pause control's while
// the metal plays), a pause control wears data-paused while the metal
// stands still, and its aria-label and title read its
// data-cult-ui-metal-button-play-label then, its
// data-cult-ui-metal-button-pause-label otherwise. A metal button wears
// data-preset, data-paused while it stands still, and data-ready once its
// ring is drawn. A Turbo morph puts the server's attributes back: the
// canvases are sized and drawn again. Without WebGL2 nothing is drawn and
// the button keeps its fill and edge.
//
// Adapted from cult-ui's metal-button (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The shared
// renderer, the copy into each button, the presets and the glow are
// adapted from metal-fx 2.0.11 (MIT, Copyright (c) 2026 Jakub Antalik),
// https://github.com/Jakubantalik/metal-fx. The fragment shader and the
// coordinates the vertex shader writes are Paper's Liquid Metal, from
// Paper Shaders, @paper-design/shaders 0.0.81 (Apache-2.0, Copyright 2026
// Paper), https://github.com/paper-design/shaders - powered by Paper
// Shaders, https://shaders.paper.design (metal-fx inlines the same shader
// from 0.0.80). Changed here: each preset and scheme in use is drawn,
// where metal-fx draws the page's last-set one for every button; the
// shader's precision is high, as Paper's mount raises it where medium
// falls short; the glow's clip follows exact rounded rectangles rather
// than a traced outline; a still button settles its glow rather than
// showing none; and the proximity reflections and the cursor light are
// left out.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// The attributes a page control and a metal button's group carry.
const PREFIX = "data-cult-ui-metal-button"
const FOR = `${PREFIX}-for`
const GROUP = `${PREFIX}-group`
const PRESET = `${PREFIX}-preset`
const PAUSE = `${PREFIX}-pause`
const PAUSE_LABEL = `${PREFIX}-pause-label`
const PLAY_LABEL = `${PREFIX}-play-label`

// The shared sheet: 96 CSS pixels square, at no more than two device
// pixels per CSS pixel.
const SHEET = 96
const SHEET_MAX_RATIO = 2
// The pill the sheet is laid over before a button's shader scale.
const REFERENCE_WIDTH = 140
const REFERENCE_HEIGHT = 40
const REFERENCE_RADIUS = 20
// Each metal variant: the outline the glow follows, the ring's width (CSS
// pixels) and the shader scale, both before scale.
const VARIANTS = {
  button: { kind: "pill", ring: 1, shaderScale: 1.6 },
  circle: { kind: "circle", ring: 2, shaderScale: 1.3 }
}
// A shader frame at most this often (ms), and the sheet's pixels read
// back for the glow at most this often.
const FRAME_GAP = 66
const READBACK_GAP = 1500

// Paper's Liquid Metal parameters every preset starts from: its
// full-frame preset, the material filling the sheet.
const BASE = {
  colorBack: "#00000000",
  speed: 1,
  repetition: 1.5,
  softness: 0.05,
  shiftRed: 0.3,
  shiftBlue: 0.3,
  distortion: 0.1,
  contour: 0.4,
  angle: 90
}
// Each preset, tuned for a dark page and a light one. The tint burns the
// metal's colour (its alpha is how much); shaderOpacity is the copy's.
const PRESETS = {
  chromatic: {
    dark: { ...BASE, colorTint: "#88ccff2e", shiftRed: 0.75, shiftBlue: 0.75, repetition: 2, softness: 0.09, shaderOpacity: 1 },
    light: { ...BASE, colorTint: "#66b0ff99", shiftRed: 0.6, shiftBlue: 0.6, shaderOpacity: 1 }
  },
  silver: {
    dark: { ...BASE, colorTint: "#ffffff66", shaderOpacity: 0.88 },
    light: { ...BASE, colorTint: "#ffffff40", shaderOpacity: 1 }
  },
  gold: {
    dark: { ...BASE, colorTint: "#ffcc55cc", speed: 0.85, shaderOpacity: 0.92 },
    light: { ...BASE, colorTint: "#f7d488aa", shaderOpacity: 1 }
  }
}
const PARAMS = {
  repetition: "u_repetition",
  softness: "u_softness",
  shiftRed: "u_shiftRed",
  shiftBlue: "u_shiftBlue",
  distortion: "u_distortion",
  contour: "u_contour",
  angle: "u_angle"
}
const UNIFORMS = ["u_time", "u_resolution", "u_pixelRatio", "u_box", "u_image", "u_imageAspectRatio", "u_colorBack",
  "u_colorTint", "u_isImage", "u_shape", "u_scale", ...Object.values(PARAMS)]

// Paper's object, responsive and image coordinates with fit contain, for
// a pixel's place in the shader's box (the sheet itself here: u_box 0).
const VERTEX = `#version 300 es
precision highp float;

layout(location = 0) in vec4 a_position;

uniform vec2 u_resolution;
uniform float u_pixelRatio;
uniform vec2 u_box;
uniform float u_imageAspectRatio;
uniform float u_scale;

out vec2 v_objectUV;
out vec2 v_responsiveUV;
out vec2 v_responsiveBoxGivenSize;
out vec2 v_imageUV;

void main() {
  gl_Position = a_position;
  vec2 size = u_resolution / u_pixelRatio;
  vec2 box = u_box.x > 0. ? u_box : size;
  vec2 uv = a_position.xy * .5 * size / box;

  vec2 objectBoxSize = vec2(min(box.x, box.y));
  v_objectUV = uv * box / objectBoxSize / u_scale;

  v_responsiveBoxGivenSize = box * u_pixelRatio;
  v_responsiveUV = uv / u_scale;

  vec2 imageBoxSize;
  imageBoxSize.x = min(box.x / u_imageAspectRatio, box.y) * u_imageAspectRatio;
  imageBoxSize.y = imageBoxSize.x / u_imageAspectRatio;
  v_imageUV = uv * box / imageBoxSize / u_scale;
  v_imageUV += .5;
  v_imageUV.y = 1. - v_imageUV.y;
}`

// Paper's Liquid Metal fragment shader. The sheet draws it with no image
// and shape "none": the material fills the frame.
const FRAGMENT = `#version 300 es
precision highp float;

uniform sampler2D u_image;

uniform vec2 u_resolution;
uniform float u_time;

uniform vec4 u_colorBack;
uniform vec4 u_colorTint;

uniform float u_softness;
uniform float u_repetition;
uniform float u_shiftRed;
uniform float u_shiftBlue;
uniform float u_distortion;
uniform float u_contour;
uniform float u_angle;

uniform float u_shape;
uniform bool u_isImage;

in vec2 v_objectUV;
in vec2 v_responsiveUV;
in vec2 v_responsiveBoxGivenSize;
in vec2 v_imageUV;

out vec4 fragColor;

#define TWO_PI 6.28318530718
#define PI 3.14159265358979323846

vec2 rotate(vec2 uv, float th) {
  return mat2(cos(th), sin(th), -sin(th), cos(th)) * uv;
}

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

float getColorChanges(float c1, float c2, float stripe_p, vec3 w, float blur, float bump, float tint) {

  float ch = mix(c2, c1, smoothstep(.0, 2. * blur, stripe_p));

  float border = w[0];
  ch = mix(ch, c2, smoothstep(border, border + 2. * blur, stripe_p));

  if (u_isImage == true) {
    bump = smoothstep(.2, .8, bump);
  }
  border = w[0] + .4 * (1. - bump) * w[1];
  ch = mix(ch, c1, smoothstep(border, border + 2. * blur, stripe_p));

  border = w[0] + .5 * (1. - bump) * w[1];
  ch = mix(ch, c2, smoothstep(border, border + 2. * blur, stripe_p));

  border = w[0] + w[1];
  ch = mix(ch, c1, smoothstep(border, border + 2. * blur, stripe_p));

  float gradient_t = (stripe_p - w[0] - w[1]) / w[2];
  float gradient = mix(c1, c2, smoothstep(0., 1., gradient_t));
  ch = mix(ch, gradient, smoothstep(border, border + .5 * blur, stripe_p));

  // Tint color is applied with color burn blending
  ch = mix(ch, 1. - min(1., (1. - ch) / max(tint, 0.0001)), u_colorTint.a);
  return ch;
}

float getImgFrame(vec2 uv, float th) {
  float frame = 1.;
  frame *= smoothstep(0., th, uv.y);
  frame *= 1.0 - smoothstep(1. - th, 1., uv.y);
  frame *= smoothstep(0., th, uv.x);
  frame *= 1.0 - smoothstep(1. - th, 1., uv.x);
  return frame;
}

float blurEdge3x3(sampler2D tex, vec2 uv, vec2 dudx, vec2 dudy, float radius, float centerSample) {
  vec2 texel = 1.0 / vec2(textureSize(tex, 0));
  vec2 r = radius * texel;

  float w1 = 1.0, w2 = 2.0, w4 = 4.0;
  float norm = 16.0;
  float sum = w4 * centerSample;

  sum += w2 * textureGrad(tex, uv + vec2(0.0, -r.y), dudx, dudy).r;
  sum += w2 * textureGrad(tex, uv + vec2(0.0, r.y), dudx, dudy).r;
  sum += w2 * textureGrad(tex, uv + vec2(-r.x, 0.0), dudx, dudy).r;
  sum += w2 * textureGrad(tex, uv + vec2(r.x, 0.0), dudx, dudy).r;

  sum += w1 * textureGrad(tex, uv + vec2(-r.x, -r.y), dudx, dudy).r;
  sum += w1 * textureGrad(tex, uv + vec2(r.x, -r.y), dudx, dudy).r;
  sum += w1 * textureGrad(tex, uv + vec2(-r.x, r.y), dudx, dudy).r;
  sum += w1 * textureGrad(tex, uv + vec2(r.x, r.y), dudx, dudy).r;

  return sum / norm;
}

float lst(float edge0, float edge1, float x) {
  return clamp((x - edge0) / (edge1 - edge0), 0.0, 1.0);
}

void main() {

  const float firstFrameOffset = 2.8;
  float t = .3 * (u_time + firstFrameOffset);

  vec2 uv = v_imageUV;
  vec2 dudx = dFdx(v_imageUV);
  vec2 dudy = dFdy(v_imageUV);
  vec4 img = textureGrad(u_image, uv, dudx, dudy);

  if (u_isImage == false) {
    uv = v_objectUV + .5;
    uv.y = 1. - uv.y;
  }

  float cycleWidth = u_repetition;
  float edge = 0.;
  float contOffset = 1.;

  vec2 rotatedUV = uv - vec2(.5);
  float angle = (-u_angle + 70.) * PI / 180.;
  float cosA = cos(angle);
  float sinA = sin(angle);
  rotatedUV = vec2(
  rotatedUV.x * cosA - rotatedUV.y * sinA,
  rotatedUV.x * sinA + rotatedUV.y * cosA
  ) + vec2(.5);

  // u_contour is applied in 2 separate ranges:
  // - 0 to .4 sets the edge hardness, saturated above .4 (both branches below)
  // - .5 to 1 warps the stripes direction along the edges, inactive below .5 (see u_contour range 2)
  if (u_isImage == true) {
    float edgeRaw = img.r;
    edge = blurEdge3x3(u_image, uv, dudx, dudy, 6., edgeRaw);
    edge = pow(edge, 1.6);
    edge *= mix(0.0, 1.0, smoothstep(0.0, 0.4, u_contour));
  } else {
    if (u_shape < 1.) {
      // full-fill on canvas
      vec2 borderUV = v_responsiveUV + .5;
      float ratio = v_responsiveBoxGivenSize.x / v_responsiveBoxGivenSize.y;
      vec2 mask = min(borderUV, 1. - borderUV);
      vec2 pixel_thickness = min(250. / v_responsiveBoxGivenSize, vec2(.5));
      float maskX = smoothstep(0.0, pixel_thickness.x, mask.x);
      float maskY = smoothstep(0.0, pixel_thickness.y, mask.y);
      maskX = pow(maskX, .25);
      maskY = pow(maskY, .25);
      edge = clamp(1. - maskX * maskY, 0., 1.);

      uv = v_responsiveUV;
      if (ratio > 1.) {
        uv.y /= ratio;
      } else {
        uv.x *= ratio;
      }
      uv += .5;
      uv.y = 1. - uv.y;

      cycleWidth *= 2.;
      contOffset = 1.5;

    } else if (u_shape < 2.) {
      // circle
      vec2 shapeUV = uv - .5;
      shapeUV *= .67;
      edge = pow(clamp(3. * length(shapeUV), 0., 1.), 18.);
    } else if (u_shape < 3.) {
      // daisy
      vec2 shapeUV = uv - .5;
      shapeUV *= 1.68;

      float r = length(shapeUV) * 2.;
      float a = atan(shapeUV.y, shapeUV.x) + .2;
      r *= (1. + .05 * sin(3. * a + 2. * t));
      float f = abs(cos(a * 3.));
      edge = smoothstep(f, f + .7, r);
      edge *= edge;

      uv *= .8;
      cycleWidth *= 1.6;

    } else if (u_shape < 4.) {
      // diamond
      vec2 shapeUV = uv - .5;
      shapeUV = rotate(shapeUV, .25 * PI);
      shapeUV *= 1.42;
      shapeUV += .5;
      vec2 mask = min(shapeUV, 1. - shapeUV);
      vec2 pixel_thickness = vec2(.15);
      float maskX = smoothstep(0.0, pixel_thickness.x, mask.x);
      float maskY = smoothstep(0.0, pixel_thickness.y, mask.y);
      maskX = pow(maskX, .25);
      maskY = pow(maskY, .25);
      edge = clamp(1. - maskX * maskY, 0., 1.);
    } else if (u_shape < 5.) {
      // metaballs
      vec2 shapeUV = uv - .5;
      shapeUV *= 1.3;
      edge = 0.;
      for (int i = 0; i < 5; i++) {
        float fi = float(i);
        float speed = 1.5 + 2./3. * sin(fi * 12.345);
        float angle = -fi * 1.5;
        vec2 dir1 = vec2(cos(angle), sin(angle));
        vec2 dir2 = vec2(cos(angle + 1.57), sin(angle + 1.));
        vec2 traj = .4 * (dir1 * sin(t * speed + fi * 1.23) + dir2 * cos(t * (speed * 0.7) + fi * 2.17));
        float d = length(shapeUV + traj);
        edge += pow(1.0 - clamp(d, 0.0, 1.0), 4.0);
      }
      edge = 1. - smoothstep(.65, .9, edge);
      edge = pow(edge, 4.);
    }

    edge = mix(smoothstep(.9 - 2. * fwidth(edge), .9, edge), edge, smoothstep(0.0, 0.4, u_contour));

  }

  float opacity = 0.;
  if (u_isImage == true) {
    opacity = img.g;
    float frame = getImgFrame(v_imageUV, 0.);
    opacity *= frame;
  } else {
    opacity = 1. - smoothstep(.9 - 2. * fwidth(edge), .9, edge);
    if (u_shape < 2.) {
      edge = 1.2 * edge;
    } else if (u_shape < 5.) {
      edge = 1.8 * pow(edge, 1.5);
    }
  }

  float diagBLtoTR = rotatedUV.x - rotatedUV.y;
  float diagTLtoBR = rotatedUV.x + rotatedUV.y;

  vec3 color = vec3(0.);
  vec3 color1 = vec3(.98, 0.98, 1.);
  vec3 color2 = vec3(.1, .1, .1 + .1 * smoothstep(.7, 1.3, diagTLtoBR));

  vec2 grad_uv = uv - .5;

  float dist = length(grad_uv + vec2(0., .2 * diagBLtoTR));
  grad_uv = rotate(grad_uv, (.25 - .2 * diagBLtoTR) * PI);
  float direction = grad_uv.x;

  float bump = pow(1.8 * dist, 1.2);
  bump = 1. - bump;
  bump *= pow(uv.y, .3);


  float thin_strip_1_ratio = .12 / cycleWidth * (1. - .4 * bump);
  float thin_strip_2_ratio = .07 / cycleWidth * (1. + .4 * bump);
  float wide_strip_ratio = (1. - thin_strip_1_ratio - thin_strip_2_ratio);

  float thin_strip_1_width = cycleWidth * thin_strip_1_ratio;
  float thin_strip_2_width = cycleWidth * thin_strip_2_ratio;

  float noise = snoise(uv - t);

  edge += (1. - edge) * u_distortion * noise;

  direction += diagBLtoTR;
  float contour = 0.;
  direction -= 2. * noise * diagBLtoTR * (smoothstep(0., 1., edge) * (1.0 - smoothstep(0., 1., edge)));
  // u_contour range 2
  direction *= mix(1., 1. - edge, smoothstep(.5, 1., u_contour));
  direction -= 1.7 * edge * smoothstep(.5, 1., u_contour);
  direction += .2 * pow(u_contour, 4.) * (1.0 - smoothstep(0., 1., edge));

  bump *= clamp(pow(uv.y, .1), .3, 1.);
  direction *= (.1 + (1.1 - edge) * bump);

  direction *= (.4 + .6 * (1.0 - smoothstep(.5, 1., edge)));
  direction += .18 * (smoothstep(.1, .2, uv.y) * (1.0 - smoothstep(.2, .4, uv.y)));
  direction += .03 * (smoothstep(.1, .2, 1. - uv.y) * (1.0 - smoothstep(.2, .4, 1. - uv.y)));

  direction *= (.5 + .5 * pow(uv.y, 2.));
  direction *= cycleWidth;
  direction -= t;


  float colorDispersion = (1. - bump);
  colorDispersion = clamp(colorDispersion, 0., 1.);
  float dispersionRed = colorDispersion;
  dispersionRed += .03 * bump * noise;
  dispersionRed += 5. * (smoothstep(-.1, .2, uv.y) * (1.0 - smoothstep(.1, .5, uv.y))) * (smoothstep(.4, .6, bump) * (1.0 - smoothstep(.4, 1., bump)));
  dispersionRed -= diagBLtoTR;

  float dispersionBlue = colorDispersion;
  dispersionBlue *= 1.3;
  dispersionBlue += (smoothstep(0., .4, uv.y) * (1.0 - smoothstep(.1, .8, uv.y))) * (smoothstep(.4, .6, bump) * (1.0 - smoothstep(.4, .8, bump)));
  dispersionBlue -= .2 * edge;

  dispersionRed *= (u_shiftRed / 20.);
  dispersionBlue *= (u_shiftBlue / 20.);

  float blur = 0.;
  float rExtraBlur = 0.;
  float gExtraBlur = 0.;
  if (u_isImage == true) {
    float softness = 0.05 * u_softness;
    blur = softness + .5 * smoothstep(1., 10., u_repetition) * smoothstep(.0, 1., edge);
    float smallCanvasT = 1.0 - smoothstep(100., 500., min(u_resolution.x, u_resolution.y));
    blur += smallCanvasT * smoothstep(.0, 1., edge);
    rExtraBlur = softness * (0.05 + .1 * (u_shiftRed / 20.) * bump);
    gExtraBlur = softness * 0.05 / max(0.001, abs(1. - diagBLtoTR));
  } else {
    blur = u_softness / 15. + .3 * contour;
  }

  vec3 w = vec3(thin_strip_1_width, thin_strip_2_width, wide_strip_ratio);
  w[1] -= .02 * smoothstep(.0, 1., edge + bump);
  float stripe_r = fract(direction + dispersionRed);
  float r = getColorChanges(color1.r, color2.r, stripe_r, w, blur + fwidth(stripe_r) + rExtraBlur, bump, u_colorTint.r);
  float stripe_g = fract(direction);
  float g = getColorChanges(color1.g, color2.g, stripe_g, w, blur + fwidth(stripe_g) + gExtraBlur, bump, u_colorTint.g);
  float stripe_b = fract(direction - dispersionBlue);
  float b = getColorChanges(color1.b, color2.b, stripe_b, w, blur + fwidth(stripe_b), bump, u_colorTint.b);

  color = vec3(r, g, b);
  color *= opacity;

  vec3 bgColor = u_colorBack.rgb * u_colorBack.a;
  color = color + bgColor * (1. - opacity);
  opacity = opacity + u_colorBack.a * (1. - opacity);

  color += 1. / 256. * (fract(sin(dot(.014 * gl_FragCoord.xy, vec2(12.9898, 78.233))) * 43758.5453123) - .5);

  fragColor = vec4(color, opacity);
}
`

// The glow's settings (metal-fx's defaults): how bright the halo and
// the catch-light are for the glow's opacity, the opacity at a dark and a
// lit point, its inset from the edge and the catch-light's step out, the
// drift along the ring, the fades, and the strokes each light is made of
// (CSS pixels at the 140 by 40 pill).
const GLOW = {
  haloOpMul: 2,
  extraIntensity: 3.51,
  peakOp: 0.85,
  baseOp: 0.34,
  inset: 1.5,
  extraOutward: 1,
  wanderRange: 15,
  wanderLerp: 0.0075,
  fadeRate: 0.00875,
  lumLo: 0.08,
  lumHi: 0.32,
  minDwellMs: 1500,
  relocFadeMs: 300,
  relocFadeOutMs: 450,
  haloHalfLen: 7.8,
  extraHalfLen: 9.13952 / 3,
  halo: [
    { stroke: 26.4, blur: 8.4, opacity: 0.385 },
    { stroke: 15.6, blur: 4.8, opacity: 0.595 },
    { stroke: 7.2, blur: 2.1, opacity: 0.7 },
    { stroke: 3, blur: 0.9, opacity: 0.7 }
  ],
  extra: [
    { stroke: 4 / 3, blur: 2 / 3, opacity: 0.85 },
    { stroke: 2 / 3, blur: 1.35 / 3, opacity: 1 }
  ],
  extraFade: 13 / 3
}
// How many points round the ring the glow may sit at; how much brighter a
// rival point must be; the loop's nominal frame (ms); how often the drift
// picks a new target; how long a dark tint holds and a tint change takes;
// the light scheme's catch-light boost; the most the glow's own clock
// moves in a frame; and the changes too small to paint again for.
const GLOW_POINTS = 16
const RIVAL_MARGIN = 0.05
const FRAME_MS = 1000 / 15
const WANDER_MS = 120 * FRAME_MS
const TINT_HOLD_MS = 2000
const TINT_MS = 400
const LIGHT_SATURATION = 2.625
const LIGHT_VALUE = 1.008
const LIGHT_VALUE_MIN = 0.31
const GLOW_STEP_MAX = 34
const MOVE_EPSILON = 0.25
const ANGLE_EPSILON = 0.01
const OPACITY_EPSILON = 0.004
// The sheet's pixels a glow point averages: two either side.
const SAMPLE_RADIUS = 2
const WHITE = [255, 255, 255]
const linear = (t) => t
const smooth = (t) => t * t * (3 - 2 * t)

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
 * A #rrggbb or #rrggbbaa colour as RGBA, 0 to 1.
 *
 * @param {string} hex
 * @returns {number[]}
 */
function hexRgba(hex) {
  const digits = hex.replace("#", "")
  const alpha = digits.length >= 8 ? parseInt(digits.slice(6, 8), 16) / 255 : 1
  return [parseInt(digits.slice(0, 2), 16) / 255, parseInt(digits.slice(2, 4), 16) / 255,
    parseInt(digits.slice(4, 6), 16) / 255, alpha]
}

/**
 * Clamps a number between 0 and 1.
 *
 * @param {number} value
 * @returns {number}
 */
function unit(value) {
  return Math.max(0, Math.min(1, value))
}

/**
 * Hermite smoothstep between two edges.
 *
 * @param {number} edge0
 * @param {number} edge1
 * @param {number} value
 * @returns {number}
 */
function smoothstep(edge0, edge1, value) {
  if (edge0 === edge1) return value < edge0 ? 0 : 1
  return smooth(unit((value - edge0) / (edge1 - edge0)))
}

/**
 * A tween from one number to another over a duration, not yet started.
 *
 * @param {number} from
 * @param {number} to
 * @param {number} duration in ms
 * @param {Function} ease
 * @returns {Object}
 */
function tween(from, to, duration, ease = linear) {
  return { from, to, duration, ease, start: -1, value: from, done: false }
}

/**
 * Starts a tween at a time.
 *
 * @param {Object} motion the tween
 * @param {number} now
 * @returns {void}
 */
function begin(motion, now) {
  motion.start = now
  motion.value = motion.from
  motion.done = false
}

/**
 * A tween's value at a time, which it keeps.
 *
 * @param {Object} motion the tween
 * @param {number} now
 * @returns {number}
 */
function advance(motion, now) {
  if (motion.done || motion.start < 0) return motion.value
  const progress = Math.min(1, (now - motion.start) / motion.duration)
  motion.value = motion.from + (motion.to - motion.from) * motion.ease(progress)
  if (progress >= 1) motion.done = true
  return motion.value
}

// ---------------------------------------------------------------- outline

/**
 * The length round a rounded rectangle.
 *
 * @param {number} width
 * @param {number} height
 * @param {number} radius
 * @returns {number}
 */
function pillPerimeter(width, height, radius) {
  const corner = Math.max(0, Math.min(radius, Math.min(width, height) / 2))
  return 2 * Math.max(0, width - 2 * corner) + 2 * Math.max(0, height - 2 * corner) + 2 * Math.PI * corner
}

/**
 * The length round a button's outline: a circle's, or a rounded
 * rectangle's.
 *
 * @param {number} width
 * @param {number} height
 * @param {number} radius
 * @param {string} kind "pill" or "circle"
 * @returns {number}
 */
function perimeter(width, height, radius, kind) {
  if (kind === "circle") return 2 * Math.PI * Math.max(0, Math.min(radius, Math.min(width, height) / 2))
  return pillPerimeter(width, height, radius)
}

const REFERENCE_PERIMETER = pillPerimeter(REFERENCE_WIDTH, REFERENCE_HEIGHT, REFERENCE_RADIUS)

/**
 * The point an arc length along the outline from its top-left straight
 * (or its top, for a circle), moved in by an inset and out by a step.
 *
 * @param {number} arc
 * @param {number} width
 * @param {number} height
 * @param {number} radius
 * @param {number} inset
 * @param {number} outward
 * @param {string} kind
 * @param {{x: number, y: number}} out
 * @returns {{x: number, y: number}}
 */
function pointAt(arc, width, height, radius, inset, outward, kind, out) {
  const corner = Math.max(0, Math.min(radius, Math.min(width, height) / 2))
  const reach = Math.max(0, corner - inset + outward)
  if (kind === "circle") {
    const length = 2 * Math.PI * corner
    if (length <= 1e-4) {
      out.x = width * 0.5
      out.y = height * 0.5
      return out
    }
    const angle = -Math.PI / 2 + ((((arc % length) + length) % length) / length) * Math.PI * 2
    out.x = width * 0.5 + reach * Math.cos(angle)
    out.y = height * 0.5 + reach * Math.sin(angle)
    return out
  }
  const across = Math.max(0, width - 2 * corner)
  const down = Math.max(0, height - 2 * corner)
  const bend = (Math.PI * corner) / 2
  const total = 2 * (across + down) + 4 * bend
  const turn = (left) => (bend > 0 ? left / bend : 0) * (Math.PI / 2)
  let left = ((arc % total) + total) % total
  if (left < across) return Object.assign(out, { x: corner + left, y: inset - outward })
  left -= across
  if (left < bend) {
    const angle = -Math.PI / 2 + turn(left)
    return Object.assign(out, { x: width - corner + reach * Math.cos(angle), y: corner + reach * Math.sin(angle) })
  }
  left -= bend
  if (left < down) return Object.assign(out, { x: width - inset + outward, y: corner + left })
  left -= down
  if (left < bend) {
    const angle = turn(left)
    return Object.assign(out, { x: width - corner + reach * Math.cos(angle), y: height - corner + reach * Math.sin(angle) })
  }
  left -= bend
  if (left < across) return Object.assign(out, { x: width - corner - left, y: height - inset + outward })
  left -= across
  if (left < bend) {
    const angle = Math.PI / 2 + turn(left)
    return Object.assign(out, { x: corner + reach * Math.cos(angle), y: height - corner + reach * Math.sin(angle) })
  }
  left -= bend
  if (left < down) return Object.assign(out, { x: inset - outward, y: height - corner - left })
  left -= down
  const angle = Math.PI + turn(left)
  return Object.assign(out, { x: corner + reach * Math.cos(angle), y: corner + reach * Math.sin(angle) })
}

const BEFORE = { x: 0, y: 0 }
const AFTER = { x: 0, y: 0 }
const POINT = { x: 0, y: 0 }

/**
 * The outline's direction (radians) at an arc length.
 *
 * @param {number} arc
 * @param {number} width
 * @param {number} height
 * @param {number} radius
 * @param {number} inset
 * @param {string} kind
 * @returns {number}
 */
function tangentAt(arc, width, height, radius, inset, kind) {
  pointAt(arc - 0.1, width, height, radius, inset, 0, kind, BEFORE)
  pointAt(arc + 0.1, width, height, radius, inset, 0, kind, AFTER)
  return Math.atan2(AFTER.y - BEFORE.y, AFTER.x - BEFORE.x)
}

// ---------------------------------------------------------------- sprites

/**
 * The widths of three box blurs that stand in for a Gaussian of a sigma.
 *
 * @param {number} sigma
 * @param {number} count
 * @returns {number[]}
 */
function gaussBoxes(sigma, count) {
  let lower = Math.floor(Math.sqrt((12 * sigma * sigma) / count + 1))
  if (lower % 2 === 0) lower--
  const upper = lower + 2
  const ideal = (12 * sigma * sigma - count * lower * lower - 4 * count * lower - 3 * count) / (-4 * lower - 4)
  const below = Math.round(ideal)
  return Array.from({ length: count }, (_, index) => (index < below ? lower : upper))
}

/**
 * One box blur pass along the rows, edges held.
 *
 * @param {Float32Array} source
 * @param {Float32Array} target
 * @param {number} width
 * @param {number} height
 * @param {number} reach pixels either side
 * @returns {void}
 */
function blurRows(source, target, width, height, reach) {
  const scale = 1 / (reach + reach + 1)
  for (let row = 0; row < height; row++) {
    const start = row * width
    let sum = 0
    for (let step = -reach; step <= reach; step++) sum += source[start + Math.min(width - 1, Math.max(0, step))]
    for (let column = 0; column < width; column++) {
      target[start + column] = sum * scale
      sum += source[start + Math.min(width - 1, column + reach + 1)] - source[start + Math.max(0, column - reach)]
    }
  }
}

/**
 * One box blur pass down the columns, edges held.
 *
 * @param {Float32Array} source
 * @param {Float32Array} target
 * @param {number} width
 * @param {number} height
 * @param {number} reach pixels either side
 * @returns {void}
 */
function blurColumns(source, target, width, height, reach) {
  const scale = 1 / (reach + reach + 1)
  for (let column = 0; column < width; column++) {
    let sum = 0
    for (let step = -reach; step <= reach; step++) sum += source[Math.min(height - 1, Math.max(0, step)) * width + column]
    for (let row = 0; row < height; row++) {
      target[row * width + column] = sum * scale
      sum += source[Math.min(height - 1, row + reach + 1) * width + column] - source[Math.max(0, row - reach) * width + column]
    }
  }
}

/**
 * An alpha field blurred to about a Gaussian of a sigma (three box blurs).
 *
 * @param {Float32Array} alpha
 * @param {number} width
 * @param {number} height
 * @param {number} sigma in pixels
 * @returns {Float32Array}
 */
function blurAlpha(alpha, width, height, sigma) {
  if (sigma <= 0.05) return alpha
  const scratch = new Float32Array(alpha.length)
  for (const size of gaussBoxes(sigma, 3)) {
    const reach = (size - 1) / 2
    blurRows(alpha, scratch, width, height, reach)
    blurColumns(scratch, alpha, width, height, reach)
  }
  return alpha
}

/**
 * The alpha of a round-capped horizontal stroke, centred on an anchor.
 *
 * @param {number} halfLength
 * @param {number} lineWidth
 * @param {number} width device pixels
 * @param {number} height device pixels
 * @param {number} ratio device pixels per CSS pixel
 * @param {number} anchor the stroke's centre (CSS pixels from the top-left)
 * @returns {Float32Array}
 */
function strokeAlpha(halfLength, lineWidth, width, height, ratio, anchor) {
  const canvas = document.createElement("canvas")
  canvas.width = width
  canvas.height = height
  const ctx = canvas.getContext("2d", { willReadFrequently: true })
  const alpha = new Float32Array(width * height)
  if (!ctx) return alpha
  ctx.scale(ratio, ratio)
  ctx.strokeStyle = "#fff"
  ctx.lineCap = "round"
  ctx.lineJoin = "round"
  ctx.lineWidth = lineWidth
  ctx.beginPath()
  ctx.moveTo(anchor - halfLength, anchor)
  ctx.lineTo(anchor + halfLength, anchor)
  ctx.stroke()
  const data = ctx.getImageData(0, 0, width, height).data
  for (let index = 0, channel = 3; index < alpha.length; index++, channel += 4) alpha[index] = data[channel] / 255
  return alpha
}

/**
 * A light as a white sprite: blurred strokes laid over one another, and
 * for the catch-light a radial fade from its anchor.
 *
 * @param {Object[]} layers each { stroke, blur, opacity }
 * @param {number} halfLength
 * @param {number} scale
 * @param {number} ratio device pixels per CSS pixel
 * @param {number} fade the fade's radius (0 for none)
 * @returns {Object} { canvas, alpha, w, h, ax, ay }
 */
function buildSprite(layers, halfLength, scale, ratio, fade) {
  let spread = 0
  for (const layer of layers) spread = Math.max(spread, (layer.stroke / 2 + 3 * layer.blur) * scale)
  const anchor = Math.ceil(spread) + 1
  const w = 2 * halfLength + 2 * anchor
  const h = 2 * anchor
  const width = Math.ceil(w * ratio)
  const height = Math.ceil(h * ratio)
  const total = new Float32Array(width * height)
  for (const layer of layers) {
    let alpha = strokeAlpha(halfLength, layer.stroke * scale, width, height, ratio, anchor)
    alpha = blurAlpha(alpha, width, height, layer.blur * scale * ratio)
    for (let index = 0; index < total.length; index++) {
      const add = alpha[index] * layer.opacity
      total[index] += add * (1 - total[index])
    }
  }
  if (fade > 0) {
    const centre = anchor * ratio
    const radius = fade * scale * ratio
    for (let row = 0; row < height; row++) {
      for (let column = 0; column < width; column++) {
        const distance = Math.hypot(column + 0.5 - centre, row + 0.5 - centre) / radius
        let keep = 0
        if (distance <= 0.3) keep = 1
        else if (distance <= 0.65) keep = 1 - ((distance - 0.3) / 0.35) * 0.75
        else if (distance < 1) keep = 0.25 * (1 - (distance - 0.65) / 0.35)
        total[row * width + column] *= keep
      }
    }
  }
  const alpha = new Uint8ClampedArray(width * height)
  for (let index = 0; index < total.length; index++) alpha[index] = Math.round(Math.min(1, total[index]) * 255)
  const canvas = document.createElement("canvas")
  canvas.width = width
  canvas.height = height
  const ctx = canvas.getContext("2d")
  if (ctx) {
    const image = ctx.createImageData(width, height)
    for (let index = 0, channel = 0; index < alpha.length; index++, channel += 4) {
      image.data[channel] = 255
      image.data[channel + 1] = 255
      image.data[channel + 2] = 255
      image.data[channel + 3] = alpha[index]
    }
    ctx.putImageData(image, 0, 0)
  }
  return { canvas, alpha, w, h, ax: anchor, ay: anchor }
}

const sprites = new Map()

/**
 * The halo's or the catch-light's sprite for a length, a scale and a
 * pixel ratio, built once on the page.
 *
 * @param {string} which "halo" or "extra"
 * @param {number} halfLength
 * @param {number} scale
 * @param {number} ratio
 * @returns {Object}
 */
function sprite(which, halfLength, scale, ratio) {
  const key = `${which}|${halfLength.toFixed(2)}|${scale}|${ratio}`
  let built = sprites.get(key)
  if (!built) {
    built = which === "halo"
      ? buildSprite(GLOW.halo, halfLength, scale, ratio, 0)
      : buildSprite(GLOW.extra, halfLength, scale, ratio, GLOW.extraFade)
    sprites.set(key, built)
  }
  return built
}

/**
 * A sprite in a colour (its alpha kept), cached in a holder until the
 * colour or the sprite changes.
 *
 * @param {Object} base the white sprite
 * @param {number[]} color [r, g, b], 0 to 255
 * @param {Object} holder { canvas, image, tint, source }
 * @returns {HTMLCanvasElement}
 */
function tinted(base, color, holder) {
  const tint = (color[0] << 16) | (color[1] << 8) | color[2]
  if (holder.canvas && holder.tint === tint && holder.source === base) return holder.canvas
  if (!holder.canvas || holder.source !== base) {
    holder.canvas = document.createElement("canvas")
    holder.canvas.width = base.canvas.width
    holder.canvas.height = base.canvas.height
    holder.image = holder.canvas.getContext("2d")?.createImageData(base.canvas.width, base.canvas.height) ?? null
  }
  const ctx = holder.canvas.getContext("2d")
  if (ctx && holder.image) {
    const data = holder.image.data
    for (let index = 0, channel = 0; index < base.alpha.length; index++, channel += 4) {
      data[channel] = color[0]
      data[channel + 1] = color[1]
      data[channel + 2] = color[2]
      data[channel + 3] = base.alpha[index]
    }
    ctx.putImageData(holder.image, 0, 0)
  }
  holder.tint = tint
  holder.source = base
  return holder.canvas
}

// ---------------------------------------------------------------- sampling

/**
 * Where a point of a button falls on the sheet's read-back pixels (rows
 * from the bottom), by the same crop its copy takes.
 *
 * @param {Object} ring
 * @param {Object} pixels the mode's read-back { data, width, height }
 * @param {number} x CSS pixels from the button's left
 * @param {number} y CSS pixels from its top
 * @returns {{x: number, y: number}}
 */
function sheetPoint(ring, pixels, x, y) {
  const { width, height } = pixels
  let cropWidth = (ring.width * ring.ratio * (width / (REFERENCE_WIDTH * ring.ratio))) / ring.shaderScale
  let cropHeight = (ring.height * ring.ratio * (height / (REFERENCE_HEIGHT * ring.ratio))) / ring.shaderScale
  cropWidth = Math.min(cropWidth, width)
  cropHeight = Math.min(cropHeight, height)
  const left = (width - cropWidth) / 2 + (x / ring.width) * cropWidth
  const top = (height - cropHeight) / 2 + (y / ring.height) * cropHeight
  POINT.x = Math.round(left)
  POINT.y = Math.round(height - 1 - top)
  return POINT
}

/**
 * The pixels round a point of a button: their average colour and
 * luminance, the most saturated of them, or the count.
 *
 * @param {Object} ring
 * @param {Object} pixels
 * @param {number} x
 * @param {number} y
 * @returns {{r: number, g: number, b: number, lum: number, count: number, vivid: number[]}}
 */
function around(ring, pixels, x, y) {
  const { data, width, height } = pixels
  const point = sheetPoint(ring, pixels, x, y)
  const fromX = Math.max(0, point.x - SAMPLE_RADIUS)
  const toX = Math.min(width, point.x + SAMPLE_RADIUS + 1)
  const fromY = Math.max(0, point.y - SAMPLE_RADIUS)
  const toY = Math.min(height, point.y + SAMPLE_RADIUS + 1)
  const found = { r: 0, g: 0, b: 0, lum: 0, count: 0, vivid: WHITE }
  let best = -1
  for (let row = fromY; row < toY; row++) {
    for (let column = fromX; column < toX; column++) {
      const at = (row * width + column) * 4
      const r = data[at]
      const g = data[at + 1]
      const b = data[at + 2]
      found.r += r
      found.g += g
      found.b += b
      found.lum += (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255
      found.count++
      const high = Math.max(r, g, b)
      const low = Math.min(r, g, b)
      const vividness = (high > 0 ? (high - low) / high : 0) * (0.35 + 0.65 * (high / 255))
      if (vividness > best) {
        best = vividness
        found.vivid = [r, g, b]
      }
    }
  }
  return found
}

/**
 * The average luminance round a point, 0 to 1.
 *
 * @param {Object} ring
 * @param {Object} pixels
 * @param {number} x
 * @param {number} y
 * @returns {number}
 */
function luminanceAt(ring, pixels, x, y) {
  const found = around(ring, pixels, x, y)
  return found.count > 0 ? found.lum / found.count : 0
}

/**
 * The glow's colour under a point: the most saturated pixel in the light
 * scheme, the average colour in the dark.
 *
 * @param {Object} ring
 * @param {Object} pixels
 * @param {number} x
 * @param {number} y
 * @returns {number[]}
 */
function colorAt(ring, pixels, x, y) {
  const found = around(ring, pixels, x, y)
  if (ring.theme === "light") return found.vivid
  if (found.count === 0) return WHITE
  return [found.r / found.count, found.g / found.count, found.b / found.count]
}

/**
 * The opacity the glow heads for at a point of the ring.
 *
 * @param {Object} ring
 * @param {Object} pixels
 * @param {{x: number, y: number}} point
 * @returns {number}
 */
function targetOpacity(ring, pixels, point) {
  return GLOW.baseOp + (GLOW.peakOp - GLOW.baseOp) * smoothstep(GLOW.lumLo, GLOW.lumHi, luminanceAt(ring, pixels, point.x, point.y))
}

/**
 * RGB (0 to 255) as hue, saturation and value (0 to 1).
 *
 * @param {number} r
 * @param {number} g
 * @param {number} b
 * @returns {number[]}
 */
function toHsv(r, g, b) {
  const red = r / 255
  const green = g / 255
  const blue = b / 255
  const high = Math.max(red, green, blue)
  const spread = high - Math.min(red, green, blue)
  let hue = 0
  if (spread !== 0) {
    if (high === red) hue = ((green - blue) / spread + 6) % 6
    else if (high === green) hue = (blue - red) / spread + 2
    else hue = (red - green) / spread + 4
    hue /= 6
  }
  return [hue, high === 0 ? 0 : spread / high, high]
}

/**
 * Hue, saturation and value (0 to 1) as RGB, 0 to 255.
 *
 * @param {number} hue
 * @param {number} saturation
 * @param {number} value
 * @returns {number[]}
 */
function toRgb(hue, saturation, value) {
  const sector = Math.floor(hue * 6)
  const part = hue * 6 - sector
  const low = value * (1 - saturation)
  const falling = value * (1 - part * saturation)
  const rising = value * (1 - (1 - part) * saturation)
  const rgb = [
    [value, rising, low], [falling, value, low], [low, value, rising],
    [low, falling, value], [rising, low, value], [value, low, falling]
  ][((sector % 6) + 6) % 6]
  return rgb.map((channel) => Math.round(channel * 255))
}

// ---------------------------------------------------------------- glow

/**
 * The glow's canvas laid out round a button: the two sprites for its
 * length, the sixteen points it may sit at, and the clip paths (outside
 * the button, and the ring's band). The state of an earlier glow is
 * carried over.
 *
 * @param {Object} ring
 * @param {HTMLCanvasElement} canvas
 * @param {Object|null} previous
 * @returns {Object}
 */
function layGlow(ring, canvas, previous) {
  const { width, height, radius, kind, scale } = ring
  const ratio = Math.min(3, ring.ratio)
  const length = perimeter(width, height, radius, kind)
  const share = length / REFERENCE_PERIMETER
  const halo = sprite("halo", Math.max(1, GLOW.haloHalfLen * share), scale, ratio)
  const extra = sprite("extra", Math.max(0.6, GLOW.extraHalfLen * share), scale, ratio)
  const margin = Math.ceil(Math.max(halo.ay, extra.ay) + GLOW.extraOutward * share * scale + 2)
  const boxWidth = width + 2 * margin
  const boxHeight = height + 2 * margin
  const pixelWidth = Math.ceil(boxWidth * ratio)
  const pixelHeight = Math.ceil(boxHeight * ratio)
  if (canvas.width !== pixelWidth) canvas.width = pixelWidth
  if (canvas.height !== pixelHeight) canvas.height = pixelHeight
  canvas.style.left = `${-margin}px`
  canvas.style.top = `${-margin}px`
  canvas.style.width = `${boxWidth}px`
  canvas.style.height = `${boxHeight}px`

  const corner = Math.min(radius, Math.min(width, height) / 2)
  const band = kind === "circle" ? 2 : 1
  const outer = () => {
    const path = new Path2D()
    path.roundRect(margin, margin, width, height, corner)
    return path
  }
  const surround = new Path2D()
  surround.rect(0, 0, boxWidth, boxHeight)
  surround.addPath(outer())
  const bandPath = outer()
  bandPath.roundRect(margin + band, margin + band, Math.max(0, width - 2 * band), Math.max(0, height - 2 * band),
    Math.max(0, corner - band))

  const inset = GLOW.inset * scale
  const perim = Array.from({ length: GLOW_POINTS }, (_, index) => {
    const arc = (index / GLOW_POINTS) * length
    const point = pointAt(arc, width, height, radius, inset, 0, kind, { x: 0, y: 0 })
    return { x: point.x, y: point.y, arc }
  })

  const glow = {
    canvas,
    ctx: canvas.getContext("2d"),
    ratio,
    margin,
    halo,
    extra,
    haloTint: { canvas: null, image: null, tint: -1, source: null },
    extraTint: { canvas: null, image: null, tint: -1, source: null },
    surround,
    band: bandPath,
    perim,
    share,
    currentIdx: 0,
    appearedAt: 0,
    opacity: 0,
    reloc: null,
    relocNextIdx: -1,
    relocMul: 0,
    clock: 0,
    lastTickMs: 0,
    wanderS: 0,
    wanderTargetS: 0,
    wanderMs: 0,
    tintFrom: WHITE,
    tintTarget: WHITE,
    tint: null,
    tintHoldUntil: 0,
    drawn: null,
    shownMul: -1,
    fast: false
  }
  if (previous) {
    for (const key of ["appearedAt", "opacity", "reloc", "relocNextIdx", "relocMul", "clock", "lastTickMs", "wanderS",
      "wanderTargetS", "wanderMs", "tintFrom", "tintTarget", "tint", "tintHoldUntil"]) glow[key] = previous[key]
    glow.currentIdx = Math.min(previous.currentIdx, perim.length - 1)
    glow.relocNextIdx = Math.min(previous.relocNextIdx, perim.length - 1)
  }
  return glow
}

/**
 * One step of the glow on a running button: find the ring's brightest
 * point, ease the glow's opacity, fade it out and in again where a
 * brighter rival has won, drift along the ring, then place and paint it.
 * Answers whether a fade is running (the loop then steps the glow on
 * every animation frame, not only on shader frames).
 *
 * @param {Object} ring
 * @param {number} now
 * @returns {boolean}
 */
function stepGlow(ring, now) {
  const glow = ring.glow
  const pixels = shared?.pixels.get(ring.key)
  if (!glow || !pixels) return false
  const { perim } = glow
  let best = -1
  let bestIndex = glow.currentIdx
  let here = 0
  perim.forEach((point, index) => {
    const lum = luminanceAt(ring, pixels, point.x, point.y)
    if (lum > best) {
      best = lum
      bestIndex = index
    }
    if (index === glow.currentIdx) here = lum
  })
  const dwelling = glow.appearedAt > 0 && now - glow.appearedAt < GLOW.minDwellMs
  const target = GLOW.baseOp + (GLOW.peakOp - GLOW.baseOp) * smoothstep(GLOW.lumLo, GLOW.lumHi, here)
  const rival = !dwelling && best - here > RIVAL_MARGIN
  const step = glow.lastTickMs > 0 ? Math.min(200, Math.max(0.5, now - glow.lastTickMs)) : FRAME_MS
  glow.lastTickMs = now
  glow.clock += Math.min(step, GLOW_STEP_MAX)
  const ease = (rate) => 1 - Math.pow(1 - rate, step / FRAME_MS)
  const appear = () => {
    glow.appearedAt = now
    glow.wanderS = 0
    glow.wanderTargetS = 0
    glow.wanderMs = 0
    glow.reloc = tween(0, 1, GLOW.relocFadeMs, smooth)
    begin(glow.reloc, glow.clock)
  }

  if (glow.reloc?.done && glow.reloc.to === 0) {
    glow.currentIdx = glow.relocNextIdx
    glow.opacity = targetOpacity(ring, pixels, perim[glow.currentIdx])
    appear()
  }
  if (!glow.reloc || glow.reloc.done) {
    if (glow.appearedAt === 0) {
      glow.currentIdx = bestIndex
      glow.opacity = target
      appear()
    } else if (rival) {
      glow.relocNextIdx = bestIndex
      glow.reloc = tween(1, 0, GLOW.relocFadeOutMs, smooth)
      begin(glow.reloc, glow.clock)
    }
  }
  glow.opacity = unit(glow.opacity + (target - glow.opacity) * ease(GLOW.fadeRate))
  glow.relocMul = glow.reloc ? advance(glow.reloc, glow.clock) : 1

  const range = GLOW.wanderRange * glow.share
  glow.wanderMs += step
  if (glow.wanderMs >= WANDER_MS) {
    glow.wanderTargetS = (Math.random() * 2 - 1) * range
    glow.wanderMs = 0
  }
  glow.wanderS += (glow.wanderTargetS - glow.wanderS) * ease(GLOW.wanderLerp)
  showGlow(ring, pixels, now, false)
  glow.fast = Boolean(glow.reloc && !glow.reloc.done)
  return glow.fast
}

/**
 * The glow on a still button: at the brightest point of the ring the
 * first time, faded fully in, at the opacity and in the colour of the
 * frame it stands on.
 *
 * @param {Object} ring
 * @returns {void}
 */
function settleGlow(ring) {
  const glow = ring.glow
  const pixels = shared?.pixels.get(ring.key)
  if (!glow || !pixels) return
  if (glow.appearedAt === 0) {
    let best = -1
    glow.perim.forEach((point, index) => {
      const lum = luminanceAt(ring, pixels, point.x, point.y)
      if (lum > best) {
        best = lum
        glow.currentIdx = index
      }
    })
    glow.appearedAt = performance.now()
  }
  glow.opacity = targetOpacity(ring, pixels, glow.perim[glow.currentIdx])
  glow.reloc = null
  glow.relocMul = 1
  glow.fast = false
  showGlow(ring, pixels, performance.now(), true)
}

/**
 * Places the glow on the ring, works out its colours and strengths, and
 * paints it when any of them moved enough to see.
 *
 * @param {Object} ring
 * @param {Object} pixels
 * @param {number} now
 * @param {boolean} settle take the colour under it at once
 * @returns {void}
 */
function showGlow(ring, pixels, now, settle) {
  const glow = ring.glow
  const { width, height, radius, kind, scale } = ring
  const arc = glow.perim[glow.currentIdx].arc + glow.wanderS
  const inset = GLOW.inset * scale
  pointAt(arc, width, height, radius, inset, 0, kind, POINT)
  const x = POINT.x
  const y = POINT.y
  const angle = tangentAt(arc, width, height, radius, inset, kind)
  pointAt(arc, width, height, radius, inset, GLOW.extraOutward * glow.share * scale, kind, POINT)
  const outX = POINT.x
  const outY = POINT.y

  const light = ring.theme === "light"
  const under = colorAt(ring, pixels, x, y)
  if (settle || !glow.tint) {
    glow.tintFrom = under
    glow.tintTarget = under
    glow.tint = tween(0, 1, TINT_MS)
    begin(glow.tint, now)
    if (settle) glow.tint.done = true
    glow.tint.value = settle ? 1 : 0
    glow.tintHoldUntil = light ? 0 : now + TINT_HOLD_MS
  } else if (glow.tint.done && (light || now >= glow.tintHoldUntil)) {
    const reached = glow.tint.value
    glow.tintFrom = light
      ? glow.tintFrom.map((channel, index) => channel + (glow.tintTarget[index] - channel) * reached)
      : glow.tintTarget
    glow.tintTarget = under
    glow.tint = tween(0, 1, TINT_MS)
    begin(glow.tint, now)
    if (!light) glow.tintHoldUntil = now + TINT_HOLD_MS
  }
  const mix = advance(glow.tint, now)
  let haloColor = glow.tintFrom.map((channel, index) => channel + (glow.tintTarget[index] - channel) * mix)
  let extraColor = WHITE
  if (light) {
    haloColor = haloColor.map(Math.round)
    const [hue, saturation, value] = toHsv(...haloColor)
    extraColor = toRgb(hue, Math.min(1, saturation * LIGHT_SATURATION), Math.max(LIGHT_VALUE_MIN, value * LIGHT_VALUE))
  } else {
    const high = Math.max(...haloColor) || 1
    haloColor = haloColor.map((channel) => Math.round(255 * (channel / high)))
  }

  const strength = unit(ring.strength)
  const haloAlpha = Math.min(1, glow.opacity * GLOW.haloOpMul * strength)
  const extraAlpha = Math.min(1, glow.opacity * GLOW.extraIntensity * strength)
  let dirty = false
  if (Math.abs(glow.relocMul - glow.shownMul) > 0.002) {
    dirty = glow.relocMul >= 0.998 && glow.shownMul < 0.998
    glow.shownMul = glow.relocMul
    glow.canvas.style.opacity = glow.relocMul.toFixed(3)
  }
  const last = glow.drawn
  const moved = !last || Math.abs(x - last.x) >= MOVE_EPSILON || Math.abs(y - last.y) >= MOVE_EPSILON ||
    Math.abs(angle - last.angle) >= ANGLE_EPSILON || Math.abs(outX - last.outX) >= MOVE_EPSILON ||
    Math.abs(outY - last.outY) >= MOVE_EPSILON
  const faded = !last || Math.abs(haloAlpha - last.haloAlpha) >= OPACITY_EPSILON ||
    Math.abs(extraAlpha - last.extraAlpha) >= OPACITY_EPSILON
  const recolored = !last || haloColor.join() !== last.haloColor || extraColor.join() !== last.extraColor
  if (!(settle || dirty || moved || faded || recolored)) return
  glow.drawn = { x, y, angle, outX, outY, haloAlpha, extraAlpha, haloColor: haloColor.join(), extraColor: extraColor.join() }
  paintGlow(glow, x, y, angle, outX, outY, haloAlpha, extraAlpha, haloColor, extraColor)
}

/**
 * Paints the halo and the catch-light at their places along the ring's
 * direction: at half strength outside the button, at full on the ring.
 *
 * @param {Object} glow
 * @param {number} x
 * @param {number} y
 * @param {number} angle
 * @param {number} outX
 * @param {number} outY
 * @param {number} haloAlpha
 * @param {number} extraAlpha
 * @param {number[]} haloColor
 * @param {number[]} extraColor
 * @returns {void}
 */
function paintGlow(glow, x, y, angle, outX, outY, haloAlpha, extraAlpha, haloColor, extraColor) {
  const { ctx, canvas, ratio, margin } = glow
  if (!ctx) return
  ctx.setTransform(1, 0, 0, 1, 0, 0)
  ctx.globalCompositeOperation = "source-over"
  ctx.globalAlpha = 1
  ctx.clearRect(0, 0, canvas.width, canvas.height)
  if (haloAlpha <= 0.002 && extraAlpha <= 0.002) return
  const halo = haloAlpha > 0.002 ? tinted(glow.halo, haloColor, glow.haloTint) : null
  const white = extraColor.every((channel) => channel === 255)
  const extra = extraAlpha > 0.002 ? (white ? glow.extra.canvas : tinted(glow.extra, extraColor, glow.extraTint)) : null
  const stamp = (gain) => {
    if (halo) {
      ctx.save()
      ctx.translate(x + margin, y + margin)
      ctx.rotate(angle)
      ctx.globalAlpha = haloAlpha * gain
      ctx.drawImage(halo, -glow.halo.ax, -glow.halo.ay, glow.halo.w, glow.halo.h)
      ctx.restore()
    }
    if (extra) {
      ctx.save()
      ctx.translate(outX + margin, outY + margin)
      ctx.rotate(angle)
      ctx.globalAlpha = extraAlpha * gain
      ctx.drawImage(extra, -glow.extra.ax, -glow.extra.ay, glow.extra.w, glow.extra.h)
      ctx.restore()
    }
  }
  ctx.save()
  ctx.scale(ratio, ratio)
  ctx.clip(glow.surround, "evenodd")
  stamp(0.5)
  ctx.restore()
  ctx.save()
  ctx.scale(ratio, ratio)
  ctx.clip(glow.band, "evenodd")
  stamp(1)
  ctx.restore()
}

// ---------------------------------------------------------------- the shared sheet

let shared = null
let support = null

/**
 * Whether the browser gives a WebGL2 context, asked once.
 *
 * @returns {boolean}
 */
function supported() {
  if (support !== null) return support
  try {
    const gl = document.createElement("canvas").getContext("webgl2")
    support = Boolean(gl)
    gl?.getExtension("WEBGL_lose_context")?.loseContext()
  } catch (_error) {
    support = false
  }
  return support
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
  if (!gl.isContextLost()) console.error(`metal-button: the shader did not compile: ${gl.getShaderInfoLog(shader)}`)
  gl.deleteShader(shader)
  return null
}

/**
 * Links the program in a context and sets what never changes: blending
 * for premultiplied colour, the two triangles, the sheet's size, no image
 * (a 1 by 1 black texture stands in), shape "none", scale 1.
 *
 * @param {WebGL2RenderingContext} gl
 * @param {number} size the sheet's side in device pixels
 * @param {number} ratio device pixels per CSS pixel
 * @returns {Object|null} the uniforms' locations
 */
function link(gl, size, ratio) {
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
  gl.enable(gl.BLEND)
  gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA)

  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer())
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, -1, 1, 1, -1, 1, 1]), gl.STATIC_DRAW)
  gl.enableVertexAttribArray(0)
  gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0)

  const uniforms = {}
  for (const name of UNIFORMS) uniforms[name] = gl.getUniformLocation(program, name)
  gl.activeTexture(gl.TEXTURE0)
  gl.bindTexture(gl.TEXTURE_2D, gl.createTexture())
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 1, 1, 0, gl.RGBA, gl.UNSIGNED_BYTE, new Uint8Array([0, 0, 0, 255]))
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR)
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE)
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE)
  gl.uniform1i(uniforms.u_image, 0)
  gl.uniform2f(uniforms.u_resolution, size, size)
  gl.uniform1f(uniforms.u_pixelRatio, ratio)
  gl.uniform2f(uniforms.u_box, 0, 0)
  gl.uniform1f(uniforms.u_imageAspectRatio, 1)
  gl.uniform1i(uniforms.u_isImage, 0)
  gl.uniform1f(uniforms.u_shape, 0)
  gl.uniform1f(uniforms.u_scale, 1)
  gl.uniform4fv(uniforms.u_colorBack, hexRgba(BASE.colorBack))
  return uniforms
}

/**
 * The page's sheet, made with the first metal button: a canvas off the
 * page and its WebGL2 context. Null without WebGL2.
 *
 * @returns {Object|null}
 */
function acquire() {
  if (shared) return shared
  if (!supported()) return null
  const ratio = Math.min(SHEET_MAX_RATIO, window.devicePixelRatio || 1)
  const size = Math.round(SHEET * ratio)
  const canvas = document.createElement("canvas")
  canvas.width = size
  canvas.height = size
  const gl = canvas.getContext("webgl2", { alpha: true, premultipliedAlpha: true, antialias: false })
  if (!gl) return null
  const uniforms = link(gl, size, ratio)
  if (!uniforms) {
    gl.getExtension("WEBGL_lose_context")?.loseContext()
    return null
  }
  const sheet = {
    canvas,
    gl,
    uniforms,
    size,
    ratio,
    rings: new Set(),
    pixels: new Map(),
    loaded: null,
    clock: 0,
    last: null,
    lastFrame: -Infinity,
    frame: null,
    lost: false
  }
  canvas.addEventListener("webglcontextlost", (event) => {
    event.preventDefault()
    sheet.lost = true
    stopLoop()
  })
  canvas.addEventListener("webglcontextrestored", () => {
    const relinked = link(gl, size, ratio)
    if (!relinked) return
    sheet.uniforms = relinked
    sheet.loaded = null
    sheet.lost = false
    for (const ring of sheet.rings) redraw(ring)
    sync()
  })
  shared = sheet
  return sheet
}

/**
 * Adds a button to the sheet; false without WebGL2.
 *
 * @param {Object} ring
 * @returns {boolean}
 */
function join(ring) {
  const sheet = acquire()
  if (!sheet) return false
  sheet.rings.add(ring)
  return true
}

/**
 * Takes a button off the sheet; the last one to leave lets the context go.
 *
 * @param {Object} ring
 * @returns {void}
 */
function leave(ring) {
  const sheet = shared
  if (!sheet) return
  sheet.rings.delete(ring)
  if (sheet.rings.size > 0) return
  stopLoop()
  sheet.gl.getExtension("WEBGL_lose_context")?.loseContext()
  shared = null
}

/**
 * Draws a preset in a scheme on the sheet at a time (ms).
 *
 * @param {string} key the preset and scheme
 * @param {Object} mode their parameters
 * @param {number} time
 * @returns {void}
 */
function render(key, mode, time) {
  const { gl, uniforms, size } = shared
  if (shared.loaded !== key) {
    gl.uniform4fv(uniforms.u_colorTint, hexRgba(mode.colorTint))
    for (const [name, uniform] of Object.entries(PARAMS)) gl.uniform1f(uniforms[uniform], mode[name])
    shared.loaded = key
  }
  gl.viewport(0, 0, size, size)
  gl.clearColor(0, 0, 0, 0)
  gl.clear(gl.COLOR_BUFFER_BIT)
  gl.uniform1f(uniforms.u_time, (time / 1000) * mode.speed)
  gl.drawArrays(gl.TRIANGLES, 0, 6)
}

/**
 * Reads the sheet's pixels back for the glow, at most every 1.5 s unless
 * forced.
 *
 * @param {string} key
 * @param {boolean} force
 * @returns {void}
 */
function readBack(key, force) {
  const { gl, size } = shared
  const now = performance.now()
  let pixels = shared.pixels.get(key)
  if (!pixels) {
    pixels = { data: new Uint8Array(size * size * 4), width: size, height: size, at: -Infinity }
    shared.pixels.set(key, pixels)
  }
  if (!force && now - pixels.at < READBACK_GAP) return
  gl.readPixels(0, 0, size, size, gl.RGBA, gl.UNSIGNED_BYTE, pixels.data)
  pixels.at = now
}

/**
 * Copies the sheet into a button's canvas: its middle, as the 140 by 40
 * pill at the button's shader scale, stretched over the button at its
 * strength times the preset's opacity; then everything inside the ring
 * is cut away.
 *
 * @param {Object} ring
 * @param {number} time the sheet's time
 * @returns {void}
 */
function copy(ring, time) {
  const { canvas: sheet, size } = shared
  const { ctx, canvas, ratio } = ring
  const width = canvas.width
  const height = canvas.height
  if (width < 1 || height < 1) return
  const cropWidth = Math.min(size, (width * (size / (REFERENCE_WIDTH * ratio))) / ring.shaderScale)
  const cropHeight = Math.min(size, (height * (size / (REFERENCE_HEIGHT * ratio))) / ring.shaderScale)
  const alpha = ring.strength * ring.mode.shaderOpacity
  ctx.clearRect(0, 0, width, height)
  ctx.globalAlpha = alpha
  ctx.drawImage(sheet, (size - cropWidth) / 2, (size - cropHeight) / 2, cropWidth, cropHeight, 0, 0, width, height)
  ctx.globalAlpha = 1
  const band = ring.ringWidth * ratio
  ctx.save()
  ctx.globalCompositeOperation = "destination-out"
  ctx.fillStyle = "#000"
  ctx.beginPath()
  ctx.roundRect(band, band, Math.max(0, width - 2 * band), Math.max(0, height - 2 * band),
    Math.max(0, (ring.radius - ring.ringWidth) * ratio))
  ctx.fill()
  ctx.restore()
  ring.time = time
  ring.drawn = true
  if (!ring.root.hasAttribute("data-ready")) ring.root.setAttribute("data-ready", "")
}

/**
 * Draws one button again at once: at the time it stopped, or the sheet's
 * time while it runs; a still button's glow settles on the new frame.
 *
 * @param {Object} ring
 * @returns {void}
 */
function redraw(ring) {
  if (!shared || shared.lost || !ring.width) return
  const time = ring.still ? ring.time : shared.clock
  render(ring.key, ring.mode, time)
  readBack(ring.key, true)
  copy(ring, time)
  if (ring.glow && ring.still) settleGlow(ring)
}

/**
 * Whether a button follows the sheet's clock.
 *
 * @param {Object} ring
 * @returns {boolean}
 */
function running(ring) {
  return ring.width > 0 && ring.visible && !ring.still
}

/**
 * Starts the loop when a button runs and stops it when none does.
 *
 * @returns {void}
 */
function sync() {
  const sheet = shared
  if (!sheet) return
  const run = !document.hidden && !sheet.lost && [...sheet.rings].some(running)
  if (run && sheet.frame === null) {
    sheet.last = null
    sheet.frame = requestAnimationFrame(tick)
  } else if (!run) {
    stopLoop()
  }
}

/**
 * Cancels the next frame.
 *
 * @returns {void}
 */
function stopLoop() {
  if (!shared) return
  if (shared.frame !== null) cancelAnimationFrame(shared.frame)
  shared.frame = null
}

/**
 * One animation frame: the clock moves on; at most every 66 ms each preset
 * and scheme in use is drawn and copied into its running buttons, and
 * their glows step; in between, a glow that is fading steps alone.
 *
 * @param {number} now
 * @returns {void}
 */
function tick(now) {
  const sheet = shared
  if (!sheet) return
  sheet.frame = null
  const live = document.hidden || sheet.lost ? [] : [...sheet.rings].filter(running)
  if (live.length === 0) return
  sheet.frame = requestAnimationFrame(tick)
  sheet.clock += sheet.last === null ? 0 : now - sheet.last
  sheet.last = now
  if (now - sheet.lastFrame < FRAME_GAP) {
    for (const ring of live) if (ring.glow?.fast) stepGlow(ring, now)
    return
  }
  sheet.lastFrame = now
  const modes = new Map()
  for (const ring of live) {
    if (!modes.has(ring.key)) modes.set(ring.key, [])
    modes.get(ring.key).push(ring)
  }
  for (const [key, rings] of modes) {
    render(key, rings[0].mode, sheet.clock)
    readBack(key, false)
    for (const ring of rings) {
      copy(ring, sheet.clock)
      if (ring.glow) stepGlow(ring, now)
    }
  }
}

// ---------------------------------------------------------------- page controls

const enlisted = new Set()
const pending = new Set()

/**
 * Sets an attribute only when it differs; null removes it.
 *
 * @param {Element} element
 * @param {string} name
 * @param {string|null} value
 * @returns {void}
 */
function write(element, name, value) {
  if (value === null) {
    if (element.hasAttribute(name)) element.removeAttribute(name)
  } else if (element.getAttribute(name) !== value) {
    element.setAttribute(name, value)
  }
}

/**
 * The metal buttons a control's name reaches.
 *
 * @param {string} name
 * @returns {Object[]} their controllers
 */
function reached(name) {
  return [...enlisted].filter((controller) => controller.answersTo(name))
}

/**
 * A click on a page control: sets the preset, or pauses or plays, on
 * every metal button it names, then brings the controls in step.
 *
 * @param {MouseEvent} event
 * @returns {void}
 */
function command(event) {
  const control = event.target instanceof Element ? event.target.closest(`[${FOR}]`) : null
  if (!control || control.matches(":disabled, [aria-disabled='true']")) return
  const name = control.getAttribute(FOR)
  const targets = reached(name)
  if (targets.length === 0) return
  const preset = control.getAttribute(PRESET)
  if (preset && PRESETS[preset]) for (const target of targets) target.choosePreset(preset)
  const pause = control.getAttribute(PAUSE)
  if (pause !== null) {
    const paused = pause === "pause" ? true : pause === "play" ? false : !targets[0].isPaused()
    for (const target of targets) target.choosePaused(paused)
  }
  reflect(name)
}

/**
 * Brings every control for a name in step with the first metal button it
 * reaches.
 *
 * @param {string} name
 * @returns {void}
 */
function reflect(name) {
  const first = reached(name)[0]
  if (!first) return
  for (const control of document.querySelectorAll(`[${FOR}="${CSS.escape(name)}"]`)) {
    if (control.hasAttribute(PRESET) && control.hasAttribute("aria-pressed")) {
      write(control, "aria-pressed", String(control.getAttribute(PRESET) === first.presetName()))
    }
    if (!control.hasAttribute(PAUSE)) continue
    const still = first.isStill()
    if (control.hasAttribute("aria-pressed")) write(control, "aria-pressed", String(!first.isPaused()))
    write(control, "data-paused", still ? "true" : null)
    const words = control.getAttribute(still ? PLAY_LABEL : PAUSE_LABEL)
    if (!words) continue
    write(control, "aria-label", words)
    if (control.hasAttribute("title")) write(control, "title", words)
  }
}

/**
 * Brings the controls for some names in step once the current task's
 * changes are in.
 *
 * @param {string[]} names
 * @returns {void}
 */
function queueReflect(names) {
  const first = pending.size === 0
  for (const name of names) pending.add(name)
  if (!first) return
  queueMicrotask(() => {
    const names = [...pending]
    pending.clear()
    for (const name of names) reflect(name)
  })
}

export default class extends Controller {
  static targets = ["ring", "glow"]

  static values = {
    // chromatic, silver or gold.
    preset: { type: String, default: "chromatic" },
    // auto (Poetry's dark class), dark or light: which tuning of the
    // preset, and the edge's and the glow's look.
    theme: { type: String, default: "auto" },
    // The ring's and the glow's strength, 0 to 1.
    strength: { type: Number, default: 0.9 },
    // Holds the ring on its frame.
    paused: Boolean,
    // button (a 1 px ring) or circle (2 px, fully rounded).
    metalVariant: { type: String, default: "button" },
    // false leaves the glow out.
    glow: { type: Boolean, default: true },
    // The ring's corner radius in CSS pixels; 0 reads the button's.
    radius: Number,
    // Scales the ring's width, the shader's scale and the glow's strokes.
    scale: { type: Number, default: 1 },
    // The shader's scale; 0 is the variant's (1.6 or 1.3) times scale.
    shaderScale: Number,
    // The ring's width in CSS pixels; 0 is the variant's (1 or 2) times scale.
    ringWidth: Number
  }

  #booted = false
  #ring = null
  #still = false
  #measure = null
  #restoreQueued = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    scope.listen(document, "visibilitychange", () => sync())
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#pageChanged())
    // data-motion turns motion on and off; the dark class may change the
    // scheme theme auto follows.
    const page = new MutationObserver(() => this.#pageChanged())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion", "class", "data-theme"] })
    scope.defer(() => page.disconnect())
    if (enlisted.size === 0) document.addEventListener("click", command)
    enlisted.add(this)
    scope.defer(() => {
      enlisted.delete(this)
      if (enlisted.size === 0) document.removeEventListener("click", command)
    })
    this.#mount()
    this.#booted = true
    this.#applyStill()
    this.#configure()
    queueReflect(this.#names())
  }

  disconnect() {
    this.#booted = false
    teardown(this)
    sync()
  }

  presetValueChanged() {
    if (!this.#booted) return
    this.#configure()
    queueReflect(this.#names())
  }

  pausedValueChanged() {
    if (!this.#booted) return
    this.#applyStill()
    queueReflect(this.#names())
  }

  themeValueChanged() {
    if (this.#booted) this.#configure()
  }

  strengthValueChanged() {
    if (this.#booted) this.#configure()
  }

  metalVariantValueChanged() {
    if (this.#booted) this.#configure()
  }

  glowValueChanged() {
    if (this.#booted) this.#configure()
  }

  radiusValueChanged() {
    if (this.#booted) this.#configure()
  }

  scaleValueChanged() {
    if (this.#booted) this.#configure()
  }

  shaderScaleValueChanged() {
    if (this.#booted) this.#configure()
  }

  ringWidthValueChanged() {
    if (this.#booted) this.#configure()
  }

  /**
   * Whether a control's name is this button's id or a word of its group.
   *
   * @param {string} name
   * @returns {boolean}
   */
  answersTo(name) {
    if (!name) return false
    if (this.element.id === name) return true
    return (this.element.getAttribute(GROUP) || "").split(/\s+/).includes(name)
  }

  /**
   * Shows a preset at once (a page control's click).
   *
   * @param {string} name
   * @returns {void}
   */
  choosePreset(name) {
    if (!PRESETS[name] || name === this.presetValue) return
    this.presetValue = name
    this.#configure()
  }

  /**
   * Pauses or plays at once (a page control's click).
   *
   * @param {boolean} paused
   * @returns {void}
   */
  choosePaused(paused) {
    if (paused === this.pausedValue) return
    this.pausedValue = paused
    this.#applyStill()
  }

  /**
   * Whether the button is paused by its value (not by reduced motion).
   *
   * @returns {boolean}
   */
  isPaused() {
    return this.pausedValue
  }

  /**
   * Whether the ring stands still: paused, or motion reduced.
   *
   * @returns {boolean}
   */
  isStill() {
    return this.#still
  }

  /**
   * The preset the button shows.
   *
   * @returns {string}
   */
  presetName() {
    return PRESETS[this.presetValue] ? this.presetValue : "chromatic"
  }

  /**
   * Joins the page's sheet with the ring's canvas, and watches the
   * button's size and whether it is near the screen. Without WebGL2
   * nothing joins and nothing is drawn.
   *
   * @returns {void}
   */
  #mount() {
    if (!this.hasRingTarget) return
    const ctx = this.ringTarget.getContext("2d")
    if (!ctx) return
    const ring = { root: this.element, canvas: this.ringTarget, ctx, width: 0, height: 0, visible: false, still: false,
      time: 0, drawn: false, glow: null, sig: null, glowSig: null }
    if (!join(ring)) return
    this.#ring = ring
    const scope = scopeOf(this)
    scope.defer(() => {
      leave(ring)
      this.#ring = null
    })
    const resizer = new ResizeObserver(() => this.#queueMeasure())
    resizer.observe(this.element)
    scope.defer(() => resizer.disconnect())
    scope.defer(() => {
      if (this.#measure !== null) cancelAnimationFrame(this.#measure)
      this.#measure = null
    })
    useInView(this, this.element, (inView) => {
      ring.visible = inView
      sync()
    }, { rootMargin: "64px" })
  }

  /**
   * Reads the values and the button's box into the ring, sizes its canvas
   * and the glow's, and draws again when anything it shows changed.
   *
   * @returns {void}
   */
  #configure() {
    const preset = this.presetName()
    write(this.element, "data-preset", preset)
    const ring = this.#ring
    if (!ring) return
    if (this.hasRingTarget && ring.canvas !== this.ringTarget) {
      ring.canvas = this.ringTarget
      ring.ctx = this.ringTarget.getContext("2d")
      ring.sig = null
    }
    const variant = VARIANTS[this.metalVariantValue] ?? VARIANTS.button
    const scale = this.scaleValue > 0 ? this.scaleValue : 1
    const theme = this.#theme()
    Object.assign(ring, {
      preset,
      theme,
      key: `${preset}:${theme}`,
      mode: PRESETS[preset][theme],
      kind: variant.kind,
      scale,
      shaderScale: this.shaderScaleValue > 0 ? this.shaderScaleValue : variant.shaderScale * scale,
      ringWidth: this.ringWidthValue > 0 ? this.ringWidthValue : variant.ring * scale,
      strength: unit(this.strengthValue)
    })

    const button = this.#button()
    if (button && this.radiusValue > 0) {
      const radius = `${this.radiusValue}px`
      if (button.style.borderRadius !== radius) button.style.borderRadius = radius
    }
    const { canvas } = ring
    const width = Math.round(canvas.clientWidth)
    const height = Math.round(canvas.clientHeight)
    if (!width || !height) return
    const ratio = window.devicePixelRatio || 1
    const pixelWidth = Math.max(1, Math.round(width * ratio))
    const pixelHeight = Math.max(1, Math.round(height * ratio))
    let cleared = false
    if (canvas.width !== pixelWidth) {
      canvas.width = pixelWidth
      cleared = true
    }
    if (canvas.height !== pixelHeight) {
      canvas.height = pixelHeight
      cleared = true
    }
    Object.assign(ring, { width, height, ratio, radius: this.#cornerRadius(width, height, variant.kind, button) })

    const glowCanvas = this.glowValue && this.hasGlowTarget ? this.glowTarget : null
    const glowSig = [width, height, ring.radius, ring.kind, scale, ratio, Boolean(glowCanvas)].join()
    const laid = ring.glow
    if (glowSig !== ring.glowSig || (glowCanvas && (laid?.canvas !== glowCanvas || glowCanvas.width !== Math.ceil((width + 2 * laid.margin) * laid.ratio)))) {
      ring.glowSig = glowSig
      ring.glow = glowCanvas ? layGlow(ring, glowCanvas, laid) : null
      if (laid && !ring.glow) laid.ctx?.clearRect(0, 0, laid.canvas.width, laid.canvas.height)
      if (ring.glow) ring.glow.drawn = null
    }

    const sig = [ring.key, ring.strength, ring.shaderScale, ring.ringWidth, width, height, ring.radius, ratio].join()
    if (cleared || sig !== ring.sig || !ring.drawn || !this.element.hasAttribute("data-ready")) {
      ring.sig = sig
      redraw(ring)
    }
    sync()
  }

  /**
   * The ring's corner radius: half the short side for circle, else the
   * radius value or the button's own corner, never more than half the
   * short side.
   *
   * @param {number} width
   * @param {number} height
   * @param {string} kind
   * @param {Element|null} button
   * @returns {number}
   */
  #cornerRadius(width, height, kind, button) {
    const half = Math.min(width, height) / 2
    if (kind === "circle") return half
    let radius = this.radiusValue > 0 ? this.radiusValue : NaN
    if (!Number.isFinite(radius) && button) radius = parseFloat(getComputedStyle(button).borderTopLeftRadius)
    if (!Number.isFinite(radius) || radius < 0) radius = 0
    return Math.min(radius, half)
  }

  /**
   * Whether the ring stands still (paused, or motion reduced): a ring that
   * stops keeps the time of its last frame, and data-paused says so.
   *
   * @returns {void}
   */
  #applyStill() {
    const still = this.pausedValue || reducedMotion()
    this.#still = still
    write(this.element, "data-paused", still ? "true" : null)
    const ring = this.#ring
    if (!ring || ring.still === still) return
    ring.still = still
    if (!still && ring.glow) ring.glow.lastTickMs = 0
    if (still && ring.width && !ring.drawn) redraw(ring)
    sync()
  }

  /**
   * The scheme the preset is tuned for: the theme value, or for auto,
   * dark inside Poetry's dark class.
   *
   * @returns {string}
   */
  #theme() {
    const theme = this.themeValue
    if (theme === "dark" || theme === "light") return theme
    return this.element.closest(".dark") ? "dark" : "light"
  }

  /**
   * Poetry's button inside the wrapper.
   *
   * @returns {Element|null}
   */
  #button() {
    return this.element.querySelector(':scope > [data-slot="button"]')
  }

  /**
   * The names a control may reach this button by: its id and its group's
   * words.
   *
   * @returns {string[]}
   */
  #names() {
    const words = (this.element.getAttribute(GROUP) || "").split(/\s+/)
    return [this.element.id, ...words].filter(Boolean)
  }

  /**
   * Measures again on the next frame, once for a burst of resizes.
   *
   * @returns {void}
   */
  #queueMeasure() {
    if (this.#measure !== null) return
    this.#measure = requestAnimationFrame(() => {
      this.#measure = null
      if (this.#booted) this.#configure()
    })
  }

  /**
   * The page's root changed: motion may have turned on or off, and the
   * dark class may have come or gone.
   *
   * @returns {void}
   */
  #pageChanged() {
    if (!this.#booted) return
    this.#applyStill()
    this.#configure()
    queueReflect(this.#names())
  }

  /**
   * A morph put the server's attributes back: once its burst settles, size
   * and draw the canvases again and bring the attributes this keeps, and
   * the controls, back in step.
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      if (this.#ring) {
        this.#ring.sig = null
        this.#ring.glowSig = null
      }
      this.#applyStill()
      this.#configure()
      queueReflect(this.#names())
    })
  }
}
