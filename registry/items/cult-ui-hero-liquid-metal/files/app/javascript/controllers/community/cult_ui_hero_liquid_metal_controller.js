// Hero liquid metal: Paper's Liquid Metal shader on one of the hero's two
// visuals, the desktop column or the phone's visual behind the hero's
// foot. The server renders each visual with this controller on it and a
// canvas over a fallback (the plain image on the back colour). Only the
// visual the page shows draws: the other has no box, so it holds no WebGL
// context, and it takes one when a resize shows it, while the one hidden
// then lets its own go.
//
// The image is prepared the way the shader reads it, once per address on
// the page: its shapes are found from its transparency, and how deep each
// point lies inside them is solved at 512 pixels on the short side
// (Poisson's equation, the shapes' edges held at 0), then drawn at the
// image's own size (an SVG at 4096 pixels on the long side) into the red
// channel, with the image's transparency in green. That goes up as the
// texture with its mipmaps; the frame then draws and the visual wears
// data-drawn, which hides the fallback. Until then the canvas shows the
// back colour, as the original's does before its image is in. An image
// that fails (no CORS, a missing file) leaves the fallback.
//
// The desktop column shows the middle of the shader's box (the box value,
// 1280 by 720: never wider than the column, centred on it); the phone's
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
// Adapted from cult-ui's hero-liquid-metal (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The fragment
// shader, the image's preparation, the image's, the object's and the
// responsive coordinates and the mount's sizing and timing are adapted
// from Paper Shaders, @paper-design/shaders 0.0.81 (Apache-2.0, Copyright
// 2026 Paper), https://github.com/paper-design/shaders - powered by Paper
// Shaders, https://shaders.paper.design. Changed here: the vertex shader
// keeps only the coordinates the fragment shader reads (fit contain, no
// rotation, offset or origin), placed in the shader's box rather than the
// canvas; the preparation's timing logs are left out and a failure while
// preparing rejects rather than leaving the promise waiting; and the
// precision is high from the start, as Paper's mount raises it where
// medium falls short.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

// Paper's mount renders at least two device pixels per CSS pixel, and no
// more than four 1080p screens' worth.
const MIN_PIXEL_RATIO = 2
const MAX_PIXEL_COUNT = 1920 * 1080 * 4
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// Per shader: Paper's Liquid Metal parameters, for any the element does
// not carry, and each one's uniform.
const DEFAULTS = {
  repetition: 2,
  softness: 0.1,
  shiftRed: 0.3,
  shiftBlue: 0.3,
  distortion: 0.07,
  contour: 0.4,
  angle: 70,
  scale: 0.6
}
const PARAMS = {
  repetition: "u_repetition",
  softness: "u_softness",
  shiftRed: "u_shiftRed",
  shiftBlue: "u_shiftBlue",
  distortion: "u_distortion",
  contour: "u_contour",
  angle: "u_angle",
  scale: "u_scale"
}
// Per shader: the shape Paper draws when no image is given. The original
// always gives one (u_isImage), so the shape never draws; its "undefined"
// resolves to Paper's default, the diamond.
const SHAPE_DIAMOND = 3
const UNIFORMS = ["u_time", "u_resolution", "u_pixelRatio", "u_box", "u_image", "u_imageAspectRatio", "u_colorBack",
  "u_colorTint", "u_isImage", "u_shape", ...Object.values(PARAMS)]

// Per shader (the coordinates it reads): Paper's object, responsive and
// image coordinates with fit contain, for a pixel's place in the shader's
// box. The box is u_box in CSS pixels, centred on the canvas, or the
// canvas itself when u_box is 0.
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

// Per shader: Paper's Liquid Metal fragment shader.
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

// Per shader: Paper's settings for the depth solve: the size it is
// solved at (the short side, in pixels) and how many over-relaxed
// red-black passes it takes.
const POISSON_WORKING_SIZE = 512
const POISSON_ITERATIONS = 40

const prepared = new Map()
let painter = null

/**
 * Per shader: the image as the shader reads it, prepared once per address
 * on the page; a failure is forgotten, so a later visual tries again.
 *
 * @param {string} src the image's address
 * @returns {Promise<Blob>} the prepared image as a PNG
 */
function preparedImage(src) {
  let promise = prepared.get(src)
  if (!promise) {
    promise = toProcessedLiquidMetal(src)
    promise.catch(() => prepared.delete(src))
    prepared.set(src, promise)
  }
  return promise
}

/**
 * Per shader: Paper's preparation of a Liquid Metal image, line for line.
 * The image, loaded with CORS (an SVG drawn 4096 pixels on its long side),
 * is drawn at 512 pixels on its short side; every pixel that is not fully
 * transparent is shape, and a shape pixel beside a clear one (or the
 * image's edge) is its boundary. Poisson's equation is solved over the
 * shape's inside with the boundary at 0, so the middle of a shape is
 * deepest. The depth, as grey (255 at the edge, 0 at the deepest point),
 * is drawn back at the image's own size into red; the image's own alpha
 * goes into green (a clear pixel is red 255, green 0); blue and alpha are
 * 255. Resolves the result as a PNG, as Paper's does.
 *
 * @param {string} file the image's address
 * @returns {Promise<Blob>}
 */
function toProcessedLiquidMetal(file) {
  const canvas = document.createElement("canvas")
  const ctx = canvas.getContext("2d")
  const isBlob = typeof file === "string" && file.startsWith("blob:")
  return new Promise((resolve, reject) => {
    if (!file || !ctx) {
      reject(new Error("Invalid file or canvas context"))
      return
    }
    const blobContentTypePromise = isBlob && fetch(file).then((res) => res.headers.get("Content-Type"))
    const img = new Image()
    img.crossOrigin = "anonymous"
    img.onload = async () => {
      try {
        let isSVG
        const blobContentType = await blobContentTypePromise
        if (blobContentType) {
          isSVG = blobContentType === "image/svg+xml"
        } else {
          isSVG = file.endsWith(".svg") || file.startsWith("data:image/svg+xml")
        }
        let originalWidth = img.width || img.naturalWidth
        let originalHeight = img.height || img.naturalHeight
        if (isSVG) {
          const svgMaxSize = 4096
          const aspectRatio = originalWidth / originalHeight
          if (originalWidth > originalHeight) {
            originalWidth = svgMaxSize
            originalHeight = svgMaxSize / aspectRatio
          } else {
            originalHeight = svgMaxSize
            originalWidth = svgMaxSize * aspectRatio
          }
          img.width = originalWidth
          img.height = originalHeight
        }
        const minDimension = Math.min(originalWidth, originalHeight)
        const targetSize = POISSON_WORKING_SIZE
        const scaleFactor = targetSize / minDimension
        const width = Math.round(originalWidth * scaleFactor)
        const height = Math.round(originalHeight * scaleFactor)
        canvas.width = originalWidth
        canvas.height = originalHeight
        const shapeCanvas = document.createElement("canvas")
        shapeCanvas.width = width
        shapeCanvas.height = height
        const shapeCtx = shapeCanvas.getContext("2d")
        shapeCtx.drawImage(img, 0, 0, width, height)
        const shapeImageData = shapeCtx.getImageData(0, 0, width, height)
        const data = shapeImageData.data
        const shapeMask = new Uint8Array(width * height)
        const boundaryMask = new Uint8Array(width * height)
        for (let i = 0, idx = 0; i < data.length; i += 4, idx++) {
          const a = data[i + 3]
          const isShape = a === 0 ? 0 : 1
          shapeMask[idx] = isShape
        }
        const boundaryIndices = []
        const interiorIndices = []
        for (let y = 0; y < height; y++) {
          for (let x = 0; x < width; x++) {
            const idx = y * width + x
            if (!shapeMask[idx]) continue
            let isBoundary = false
            if (x === 0 || x === width - 1 || y === 0 || y === height - 1) {
              isBoundary = true
            } else {
              isBoundary = !shapeMask[idx - 1] || // left
                !shapeMask[idx + 1] || // right
                !shapeMask[idx - width] || // top
                !shapeMask[idx + width] || // bottom
                !shapeMask[idx - width - 1] || // top-left
                !shapeMask[idx - width + 1] || // top-right
                !shapeMask[idx + width - 1] || // bottom-left
                !shapeMask[idx + width + 1] // bottom-right
            }
            if (isBoundary) {
              boundaryMask[idx] = 1
              boundaryIndices.push(idx)
            } else {
              interiorIndices.push(idx)
            }
          }
        }
        const sparseData = buildSparseData(
          shapeMask,
          boundaryMask,
          new Uint32Array(interiorIndices),
          new Uint32Array(boundaryIndices),
          width,
          height
        )
        const u = solvePoissonSparse(sparseData, shapeMask, boundaryMask, width, height)
        let maxVal = 0
        for (let i = 0; i < interiorIndices.length; i++) {
          const idx = interiorIndices[i]
          if (u[idx] > maxVal) maxVal = u[idx]
        }
        const tempCanvas = document.createElement("canvas")
        tempCanvas.width = width
        tempCanvas.height = height
        const tempCtx = tempCanvas.getContext("2d")
        const tempImg = tempCtx.createImageData(width, height)
        for (let y = 0; y < height; y++) {
          for (let x = 0; x < width; x++) {
            const idx = y * width + x
            const px = idx * 4
            if (!shapeMask[idx]) {
              tempImg.data[px] = 255
              tempImg.data[px + 1] = 255
              tempImg.data[px + 2] = 255
              tempImg.data[px + 3] = 0
            } else {
              const poissonRatio = u[idx] / maxVal
              const gray = 255 * (1 - poissonRatio)
              tempImg.data[px] = gray
              tempImg.data[px + 1] = gray
              tempImg.data[px + 2] = gray
              tempImg.data[px + 3] = 255
            }
          }
        }
        tempCtx.putImageData(tempImg, 0, 0)
        ctx.imageSmoothingEnabled = true
        ctx.imageSmoothingQuality = "high"
        ctx.drawImage(tempCanvas, 0, 0, width, height, 0, 0, originalWidth, originalHeight)
        const outImg = ctx.getImageData(0, 0, originalWidth, originalHeight)
        const originalCanvas = document.createElement("canvas")
        originalCanvas.width = originalWidth
        originalCanvas.height = originalHeight
        const originalCtx = originalCanvas.getContext("2d")
        originalCtx.drawImage(img, 0, 0, originalWidth, originalHeight)
        const originalData = originalCtx.getImageData(0, 0, originalWidth, originalHeight)
        for (let i = 0; i < outImg.data.length; i += 4) {
          const a = originalData.data[i + 3]
          const upscaledAlpha = outImg.data[i + 3]
          if (a === 0) {
            outImg.data[i] = 255
            outImg.data[i + 1] = 0
          } else {
            outImg.data[i] = upscaledAlpha === 0 ? 0 : outImg.data[i]
            outImg.data[i + 1] = a
          }
          outImg.data[i + 2] = 255
          outImg.data[i + 3] = 255
        }
        ctx.putImageData(outImg, 0, 0)
        canvas.toBlob((blob) => {
          if (!blob) {
            reject(new Error("Failed to create PNG blob"))
            return
          }
          resolve(blob)
        }, "image/png")
      } catch (error) {
        reject(error)
      }
    }
    img.onerror = () => reject(new Error("Failed to load image"))
    img.src = file
  })
}

/**
 * Per shader: each inside pixel's four neighbours that are shape, as
 * indices, -1 for none (Paper's buildSparseData).
 *
 * @param {Uint8Array} shapeMask
 * @param {Uint8Array} boundaryMask
 * @param {Uint32Array} interiorPixels
 * @param {Uint32Array} boundaryPixels
 * @param {number} width
 * @param {number} height
 * @returns {Object}
 */
function buildSparseData(shapeMask, boundaryMask, interiorPixels, boundaryPixels, width, height) {
  const pixelCount = interiorPixels.length
  const neighborIndices = new Int32Array(pixelCount * 4)
  for (let i = 0; i < pixelCount; i++) {
    const idx = interiorPixels[i]
    const x = idx % width
    const y = Math.floor(idx / width)
    neighborIndices[i * 4 + 0] = x < width - 1 && shapeMask[idx + 1] ? idx + 1 : -1
    neighborIndices[i * 4 + 1] = x > 0 && shapeMask[idx - 1] ? idx - 1 : -1
    neighborIndices[i * 4 + 2] = y > 0 && shapeMask[idx - width] ? idx - width : -1
    neighborIndices[i * 4 + 3] = y < height - 1 && shapeMask[idx + width] ? idx + width : -1
  }
  return {
    interiorPixels,
    boundaryPixels,
    pixelCount,
    neighborIndices
  }
}

/**
 * Per shader: Poisson's equation over the inside pixels, the boundary
 * held at 0, by successive over-relaxation (omega 1.9) in red-black
 * order (Paper's solvePoissonSparse).
 *
 * @param {Object} sparseData
 * @param {Uint8Array} shapeMask
 * @param {Uint8Array} boundaryMask
 * @param {number} width
 * @param {number} height
 * @returns {Float32Array}
 */
function solvePoissonSparse(sparseData, shapeMask, boundaryMask, width, height) {
  const ITERATIONS = POISSON_ITERATIONS
  const C = 0.01
  const u = new Float32Array(width * height)
  const { interiorPixels, neighborIndices, pixelCount } = sparseData
  const omega = 1.9
  const redPixels = []
  const blackPixels = []
  for (let i = 0; i < pixelCount; i++) {
    const idx = interiorPixels[i]
    const x = idx % width
    const y = Math.floor(idx / width)
    if ((x + y) % 2 === 0) {
      redPixels.push(i)
    } else {
      blackPixels.push(i)
    }
  }
  for (let iter = 0; iter < ITERATIONS; iter++) {
    for (const i of redPixels) {
      const idx = interiorPixels[i]
      const eastIdx = neighborIndices[i * 4 + 0]
      const westIdx = neighborIndices[i * 4 + 1]
      const northIdx = neighborIndices[i * 4 + 2]
      const southIdx = neighborIndices[i * 4 + 3]
      let sumN = 0
      if (eastIdx >= 0) sumN += u[eastIdx]
      if (westIdx >= 0) sumN += u[westIdx]
      if (northIdx >= 0) sumN += u[northIdx]
      if (southIdx >= 0) sumN += u[southIdx]
      const newValue = (C + sumN) / 4
      u[idx] = omega * newValue + (1 - omega) * u[idx]
    }
    for (const i of blackPixels) {
      const idx = interiorPixels[i]
      const eastIdx = neighborIndices[i * 4 + 0]
      const westIdx = neighborIndices[i * 4 + 1]
      const northIdx = neighborIndices[i * 4 + 2]
      const southIdx = neighborIndices[i * 4 + 3]
      let sumN = 0
      if (eastIdx >= 0) sumN += u[eastIdx]
      if (westIdx >= 0) sumN += u[westIdx]
      if (northIdx >= 0) sumN += u[northIdx]
      if (southIdx >= 0) sumN += u[southIdx]
      const newValue = (C + sumN) / 4
      u[idx] = omega * newValue + (1 - omega) * u[idx]
    }
  }
  return u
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
  if (!gl.isContextLost()) console.error(`hero-liquid-metal: the shader did not compile: ${gl.getShaderInfoLog(shader)}`)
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
  // Per shader: an image is always given, so the shape never draws.
  gl.uniform1i(uniforms.u_isImage, 1)
  gl.uniform1f(uniforms.u_shape, SHAPE_DIAMOND)
  return { canvas, gl, uniforms, src: null, texture: null, textured: false, colors: "" }
}

export default class extends Controller {
  static targets = ["canvas"]

  static values = {
    // The image's address; it must answer CORS.
    image: String,
    // Per shader: the colour the chrome is burnt with, a CSS colour (a
    // theme's var() included).
    tint: { type: String, default: "#ffffff" },
    // The colour round the image's shapes.
    back: { type: String, default: "#ffffff00" },
    // How fast the clock runs: 1 is Paper's, 0 holds it.
    speed: { type: Number, default: 1 },
    // Per shader: the parameters, by name (repetition, softness, shiftRed,
    // shiftBlue, distortion, contour, angle, scale).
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

  tintValueChanged() {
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
   * Per shader: prepares the image value, decodes the prepared PNG and
   * uploads it to texture unit 0 with its mipmaps, as Paper's mount does,
   * then draws and starts the loop if it may run. The drawing keeps its
   * last picture meanwhile; a load that a newer image overtook is
   * dropped, and one that fails leaves the back colour and the fallback.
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
      const png = await preparedImage(src)
      if (!current()) return
      pixels = await createImageBitmap(png, { premultiplyAlpha: "none", colorSpaceConversion: "none" })
    } catch (_error) {
      if (!current()) return
      drawing.textured = false
      this.#draw()
      this.#sync()
      return
    }
    if (!current()) {
      pixels.close()
      return
    }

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
    pixels.close()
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
   * Per shader: sends the tint and the back colour to the shader (the
   * back colour is also what the canvas clears to). Answers whether they
   * changed.
   *
   * @returns {boolean}
   */
  #applyColors() {
    const drawing = this.#drawing
    if (!drawing) return false
    const { canvas, gl, uniforms } = drawing
    const tint = rgba(canvas, this.tintValue)
    const back = rgba(canvas, this.backValue)
    const key = `${tint.join(",")}:${back.join(",")}`
    if (key === drawing.colors) return false

    drawing.colors = key
    gl.uniform4fv(uniforms.u_colorTint, tint)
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
