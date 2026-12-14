// The colour picker's colour maths in the browser: the same functions the
// server renders with (Community::ReuiColorPicker::Color). A colour keeps
// its channels in the space it was given or edited in, so the hue of a
// grey and an OKLCH colour outside sRGB survive a round trip: rgb runs 0
// to 255; hsl and hsv take hue 0 to 360 and the rest 0 to 100; oklch
// takes lightness 0 to 100, chroma 0 to 0.4 and hue 0 to 360. Alpha is 0
// to 1.
//
// Adapted from ReUI's color-picker (MIT, Copyright (c) 2025 Keenthemes
// Inc), https://github.com/keenthemes/reui.

export const FORMATS = ["hex", "rgb", "hsl", "hsb", "oklch"]
export const FORMAT_LABELS = { hex: "HEX", rgb: "RGB", hsl: "HSL", hsb: "HSB", oklch: "OKLCH" }

const SPACE_CHANNELS = {
  rgb: ["red", "green", "blue"],
  hsl: ["hue", "saturation", "lightness"],
  hsv: ["hue", "saturation", "brightness"],
  oklch: ["lightness", "chroma", "hue"]
}

const DEFAULT_SPACE = {
  hue: "hsv", saturation: "hsv", brightness: "hsv", lightness: "hsl", chroma: "oklch",
  red: "rgb", green: "rgb", blue: "rgb", alpha: "rgb"
}

/** What the controls show while the value is empty: white, hue 0. */
export const EMPTY_COLOR = { space: "hsv", channels: [0, 0, 100], alpha: 1 }

export const clamp = (value, min, max) => Math.min(max, Math.max(min, value))

export const wrapHue = (hue) => ((hue % 360) + 360) % 360

/** Trailing zeros dropped, and never "-0". */
export const fixed = (value, digits) => String(Number(value.toFixed(digits)) + 0)

const rgbToHsv = ([red, green, blue], fallbackHue = 0) => {
  const r = red / 255
  const g = green / 255
  const b = blue / 255
  const max = Math.max(r, g, b)
  const delta = max - Math.min(r, g, b)
  let hue = fallbackHue
  if (delta > 1e-9) {
    hue = max === r ? ((g - b) / delta) % 6 : max === g ? (b - r) / delta + 2 : (r - g) / delta + 4
    hue = wrapHue(hue * 60)
  }
  return [hue, max === 0 ? 0 : (delta / max) * 100, max * 100]
}

const hsvToRgb = ([hue, saturation, brightness]) => {
  const s = saturation / 100
  const v = brightness / 100
  const channel = (n) => {
    const k = (n + hue / 60) % 6
    return (v - v * s * Math.max(0, Math.min(k, 4 - k, 1))) * 255
  }
  return [channel(5), channel(3), channel(1)]
}

// HSL and HSB share a hue, carried over as is, so a grey keeps it.
const hsvToHsl = ([hue, saturation, brightness]) => {
  const s = saturation / 100
  const v = brightness / 100
  const l = v * (1 - s / 2)
  const sl = l === 0 || l === 1 ? 0 : (v - l) / Math.min(l, 1 - l)
  return [hue, sl * 100, l * 100]
}

const hslToHsv = ([hue, saturation, lightness]) => {
  const s = saturation / 100
  const l = lightness / 100
  const v = l + s * Math.min(l, 1 - l)
  return [hue, v === 0 ? 0 : 2 * (1 - l / v) * 100, v * 100]
}

const toLinear = (channel) => {
  const c = channel / 255
  return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4
}

const fromLinear = (channel) => 255 * (channel <= 0.0031308 ? 12.92 * channel : 1.055 * channel ** (1 / 2.4) - 0.055)

// OKLab by Björn Ottosson, the matrices CSS Color 4 uses.
const linearToOklab = ([r, g, b]) => {
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
  return [
    0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s
  ]
}

const oklabToOklch = ([lightness, a, b], fallbackHue = 0) => {
  const chroma = Math.sqrt(a * a + b * b)
  const hue = chroma < 1e-4 ? fallbackHue : wrapHue((Math.atan2(b, a) * 180) / Math.PI)
  return [lightness * 100, chroma, hue]
}

const rgbToOklch = (rgb, fallbackHue = 0) => oklabToOklch(linearToOklab(rgb.map(toLinear)), fallbackHue)

const oklchToLinear = ([lightness, chroma, hue]) => {
  const angle = (hue * Math.PI) / 180
  const L = lightness / 100
  const a = chroma * Math.cos(angle)
  const b = chroma * Math.sin(angle)
  const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3
  const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3
  const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3
  return [
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s
  ]
}

const inSrgb = (linear) => linear.every((channel) => channel >= -1e-4 && channel <= 1 + 1e-4)

const clipLinear = (linear) => linear.map((channel) => clamp(channel, 0, 1))

// How far a clipped colour lands from the OKLCH it stands for, in OKLab.
const clipError = (clipped, [lightness, chroma, hue]) => {
  const [l, a, b] = linearToOklab(clipped)
  const angle = (hue * Math.PI) / 180
  return Math.hypot(l - lightness / 100, a - chroma * Math.cos(angle), b - chroma * Math.sin(angle))
}

// CSS Color 4 gamut mapping: lower chroma at the same lightness and hue
// until clipping the rest moves the colour less than a just-noticeable
// difference (0.02 in OKLab), then clip.
const oklchToRgb = ([lightness, chroma, hue]) => {
  const encode = (linear) => linear.map((channel) => fromLinear(channel))
  if (lightness >= 100) return [255, 255, 255]
  if (lightness <= 0) return [0, 0, 0]
  const target = [lightness, Math.max(0, chroma), hue]
  const origin = oklchToLinear(target)
  if (inSrgb(origin)) return encode(clipLinear(origin))
  let clipped = clipLinear(origin)
  if (clipError(clipped, target) < 0.02) return encode(clipped)
  let low = 0
  let high = target[1]
  let lowInGamut = true
  while (high - low > 1e-4) {
    const mid = (low + high) / 2
    const current = [lightness, mid, hue]
    const linear = oklchToLinear(current)
    if (lowInGamut && inSrgb(linear)) {
      low = mid
      continue
    }
    clipped = clipLinear(linear)
    const error = clipError(clipped, current)
    if (error < 0.02) {
      if (0.02 - error < 1e-4) break
      lowInGamut = false
      low = mid
    } else {
      high = mid
    }
  }
  return encode(clipped)
}

/**
 * A colour's RGB channels, 0 to 255, an OKLCH colour mapped into sRGB.
 *
 * @param {{ space: string, channels: number[], alpha: number }} color
 * @returns {number[]}
 */
export function toRgb(color) {
  const { space, channels } = color
  if (space === "rgb") return channels
  if (space === "hsv") return hsvToRgb(channels)
  if (space === "hsl") return hsvToRgb(hslToHsv(channels))
  return oklchToRgb(channels)
}

/**
 * A colour's channels in another space.
 *
 * @param {{ space: string, channels: number[], alpha: number }} color
 * @param {string} space - rgb, hsl, hsv or oklch
 * @returns {number[]}
 */
export function toSpace(color, space) {
  const { space: from, channels } = color
  if (from === space) return channels
  if (from === "hsv" && space === "hsl") return hsvToHsl(channels)
  if (from === "hsl" && space === "hsv") return hslToHsv(channels)
  const rgb = toRgb(color)
  const hue = from === "rgb" ? 0 : channels[from === "oklch" ? 2 : 0]
  if (space === "rgb") return rgb
  if (space === "hsv") return rgbToHsv(rgb, hue)
  if (space === "hsl") return hsvToHsl(rgbToHsv(rgb, hue))
  return rgbToOklch(rgb, hue)
}

/**
 * Whether a colour fits sRGB. Only an OKLCH colour can reach past it.
 *
 * @param {{ space: string, channels: number[] }} color
 * @returns {boolean}
 */
export function isColorInSrgb(color) {
  return color.space !== "oklch" || inSrgb(oklchToLinear(color.channels))
}

const HEX_PATTERN = /^#?([\da-f]{3,4}|[\da-f]{6}|[\da-f]{8})$/
const FUNCTION_PATTERN = /^([a-z][a-z\d-]*)\(([\s\S]*)\)$/
const NUMBER_PATTERN = /^([+-]?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?)(%|deg|rad|grad|turn)?$/

// One CSS number: 100% is worth percentOf; angles only where allowed.
const readNumber = (token, percentOf, angle = false) => {
  if (token === "none") return 0
  const match = NUMBER_PATTERN.exec(token ?? "")
  if (!match) return null
  const value = Number(match[1])
  if (!Number.isFinite(value)) return null
  const unit = match[2]
  if (!unit) return value
  if (unit === "%") return angle ? null : (value * percentOf) / 100
  if (!angle) return null
  if (unit === "rad") return (value * 180) / Math.PI
  if (unit === "grad") return value * 0.9
  if (unit === "turn") return value * 360
  return value
}

const multiply = (matrix, [x, y, z]) => matrix.map((row) => row[0] * x + row[1] * y + row[2] * z)

const compose = (outer, inner) =>
  outer.map((row) => [0, 1, 2].map((column) => row[0] * inner[0][column] + row[1] * inner[1][column] + row[2] * inner[2][column]))

// CSS Color 4's matrices: XYZ D65 to linear sRGB, each RGB space to XYZ,
// and Bradford from D50, the white of lab(), lch() and ProPhoto.
const XYZ_TO_SRGB = [
  [12831 / 3959, -329 / 214, -1974 / 3959],
  [-851781 / 878810, 1648619 / 878810, 36519 / 878810],
  [705 / 12673, -2585 / 12673, 705 / 667]
]
const D50_TO_SRGB = compose(XYZ_TO_SRGB, [
  [0.955473421488075, -0.02309845494876471, 0.06325924320057072],
  [-0.0283697093338637, 1.0099953980813041, 0.021041441191917323],
  [0.012314014864481998, -0.020507649298898964, 1.330365926242124]
])

// sRGB's curve, carried past 0 and 1 by symmetry, as color() allows.
const decodeSrgb = (value) => {
  const size = Math.abs(value)
  return Math.sign(value) * (size <= 0.04045 ? size / 12.92 : ((size + 0.055) / 1.055) ** 2.4)
}

const RGB_SPACES = {
  srgb: { decode: decodeSrgb, toSrgb: null },
  "srgb-linear": { decode: (value) => value, toSrgb: null },
  "display-p3": {
    decode: decodeSrgb,
    toSrgb: compose(XYZ_TO_SRGB, [
      [0.4865709486482162, 0.26566769316909306, 0.1982172852343625],
      [0.2289745640697488, 0.6917385218365064, 0.079286914093745],
      [0, 0.04511338185890264, 1.043944368900976]
    ])
  },
  "a98-rgb": {
    decode: (value) => Math.sign(value) * Math.abs(value) ** (563 / 256),
    toSrgb: compose(XYZ_TO_SRGB, [
      [573536 / 994567, 263643 / 1420810, 187206 / 994567],
      [591459 / 1989134, 6239551 / 9945670, 374412 / 4972835],
      [53769 / 1989134, 351524 / 4972835, 4929758 / 4972835]
    ])
  },
  "prophoto-rgb": {
    decode: (value) => (Math.abs(value) <= 16 / 512 ? value / 16 : Math.sign(value) * Math.abs(value) ** 1.8),
    toSrgb: compose(D50_TO_SRGB, [
      [0.7977666449006423, 0.13518129740053308, 0.0313477341283922],
      [0.2880748288194013, 0.711835234241873, 0.00008993693872564],
      [0, 0, 0.8251046025104602]
    ])
  },
  rec2020: {
    decode: (value) => {
      const size = Math.abs(value)
      return size < 0.018053968510807 * 4.5
        ? value / 4.5
        : Math.sign(value) * ((size + 0.09929682680944) / 1.09929682680944) ** (1 / 0.45)
    },
    toSrgb: compose(XYZ_TO_SRGB, [
      [0.6369580483012914, 0.14461690358620832, 0.1688809751641721],
      [0.2627002120112671, 0.6779980715188708, 0.05930171646986196],
      [0, 0.028072693049087428, 1.060985057710791]
    ])
  },
  xyz: { decode: (value) => value, toSrgb: XYZ_TO_SRGB },
  "xyz-d65": { decode: (value) => value, toSrgb: XYZ_TO_SRGB },
  "xyz-d50": { decode: (value) => value, toSrgb: D50_TO_SRGB }
}

// CIE Lab, D50 white, to XYZ D50, as CSS Color 4 writes it.
const labToXyz = ([lightness, a, b]) => {
  const kappa = 24389 / 27
  const epsilon = 216 / 24389
  const fy = (lightness + 16) / 116
  const fx = a / 500 + fy
  const fz = fy - b / 200
  const x = fx ** 3 > epsilon ? fx ** 3 : (116 * fx - 16) / kappa
  const y = lightness > kappa * epsilon ? fy ** 3 : lightness / kappa
  const z = fz ** 3 > epsilon ? fz ** 3 : (116 * fz - 16) / kappa
  return [x * (0.3457 / 0.3585), y, z * ((1 - 0.3457 - 0.3585) / 0.3585)]
}

const fromLinearSrgb = (linear) => oklabToOklch(linearToOklab(linear))

const readHueFunction = (name, parts) => {
  const hue = readNumber(parts[0], 1, true)
  const first = readNumber(parts[1], 100)
  const second = readNumber(parts[2], 100)
  if (hue === null || first === null || second === null) return null
  const x = clamp(first, 0, 100)
  const y = clamp(second, 0, 100)
  if (name === "hsl") return { space: "hsl", channels: [hue, x, y] }
  if (name !== "hwb") return { space: "hsv", channels: [hue, x, y] }
  // hwb(): whiteness and blackness are HSB's saturation and brightness
  // read from the other end.
  const total = x + y
  if (total >= 100) return { space: "hsv", channels: [hue, 0, (x / total) * 100] }
  const brightness = 100 - y
  return { space: "hsv", channels: [hue, (1 - x / brightness) * 100, brightness] }
}

const readChannels = (name, parts) => {
  if (name === "rgb") {
    const rgb = parts.map((part) => readNumber(part, 255))
    if (rgb.some((value) => value === null)) return null
    return { space: "rgb", channels: rgb.map((value) => clamp(value, 0, 255)) }
  }
  if (["hsl", "hsv", "hsb", "hwb"].includes(name)) return readHueFunction(name, parts)
  if (name === "oklch" || name === "oklab") {
    const lightness = readNumber(parts[0], 1)
    const second = readNumber(parts[1], 0.4)
    const third = name === "oklch" ? readNumber(parts[2], 1, true) : readNumber(parts[2], 0.4)
    if (lightness === null || second === null || third === null) return null
    const l = clamp(lightness, 0, 1)
    if (name === "oklch") return { space: "oklch", channels: [l * 100, Math.max(0, second), third] }
    return { space: "oklch", channels: oklabToOklch([l, second, third]) }
  }
  if (name === "lab" || name === "lch") {
    const lightness = readNumber(parts[0], 100)
    const second = readNumber(parts[1], name === "lab" ? 125 : 150)
    const third = name === "lch" ? readNumber(parts[2], 1, true) : readNumber(parts[2], 125)
    if (lightness === null || second === null || third === null) return null
    const angle = (third * Math.PI) / 180
    const [a, b] = name === "lab"
      ? [second, third]
      : [Math.max(0, second) * Math.cos(angle), Math.max(0, second) * Math.sin(angle)]
    return { space: "oklch", channels: fromLinearSrgb(multiply(D50_TO_SRGB, labToXyz([clamp(lightness, 0, 100), a, b]))) }
  }
  if (name === "color") {
    const target = RGB_SPACES[parts[0]]
    if (!target || parts.length !== 4) return null
    const values = parts.slice(1).map((part) => readNumber(part, 1))
    if (values.some((value) => value === null)) return null
    if (parts[0] === "srgb" && values.every((value) => value >= -1e-6 && value <= 1 + 1e-6)) {
      return { space: "rgb", channels: values.map((value) => clamp(value, 0, 1) * 255) }
    }
    const linear = values.map(target.decode)
    return { space: "oklch", channels: fromLinearSrgb(target.toSrgb ? multiply(target.toSrgb, linear) : linear) }
  }
  return null
}

// Reads hex, transparent and the colour functions without the browser.
const readColor = (text) => {
  if (text === "transparent") return { space: "rgb", channels: [0, 0, 0], alpha: 0 }
  const hex = HEX_PATTERN.exec(text)
  if (hex) {
    let digits = hex[1]
    if (digits.length <= 4) digits = [...digits].map((digit) => digit + digit).join("")
    const byte = (index) => parseInt(digits.slice(index, index + 2), 16)
    return { space: "rgb", channels: [byte(0), byte(2), byte(4)], alpha: digits.length === 8 ? byte(6) / 255 : 1 }
  }
  const call = FUNCTION_PATTERN.exec(text)
  if (!call) return null
  const name = call[1].replace(/a$/, "")
  const [main, slash, ...rest] = call[2].split("/")
  if (rest.length > 0) return null
  const parts = main.split(/[\s,]+/).filter(Boolean)
  const count = name === "color" ? 4 : 3
  const alphaToken = slash?.trim() ?? (name === "color" ? undefined : parts[3])
  if (parts.length !== count && !(name !== "color" && parts.length === 4 && slash === undefined)) return null
  const alpha = alphaToken === undefined ? 1 : readNumber(alphaToken, 1)
  const read = readChannels(name, parts.slice(0, count))
  if (alpha === null || !read) return null
  const channels = read.channels
  if (channels.some((channel) => !Number.isFinite(channel))) return null
  if (read.space !== "rgb") {
    const hueIndex = read.space === "oklch" ? 2 : 0
    channels[hueIndex] = wrapHue(channels[hueIndex])
  }
  return { space: read.space, channels, alpha: clamp(alpha, 0, 1) }
}

const CSS_WIDE = /^(inherit|initial|unset|revert|revert-layer|currentcolor)$/

// Whatever else the browser paints (a named colour, color-mix(), a
// relative colour, light-dark(), var()), resolved by its computed style.
// Two parents of different colours expose anything that inherits, which
// is then refused rather than read as black.
const readWithBrowser = (text) => {
  if (typeof document === "undefined" || CSS_WIDE.test(text) || !CSS.supports?.("color", text)) return null
  const parent = document.createElement("div")
  const probe = document.createElement("div")
  parent.style.display = "none"
  probe.style.color = text
  parent.append(probe)
  document.body.append(parent)
  parent.style.color = "rgb(1, 2, 3)"
  const first = getComputedStyle(probe).color
  parent.style.color = "rgb(4, 5, 6)"
  const second = getComputedStyle(probe).color
  parent.remove()
  return first === second ? readColor(first.toLowerCase()) : null
}

/**
 * Reads a CSS colour: hex with 3, 4, 6 or 8 digits, # optional;
 * transparent; rgb(), hsl(), hwb(), lab(), lch(), oklab(), oklch() and
 * color() in CSS Color 4's RGB and XYZ spaces, plus hsb() or hsv(); and
 * anything else the page's browser paints (named colours, var(), and
 * color-mix()), through its computed style. A colour that can fall outside
 * sRGB is kept as OKLCH.
 *
 * @param {string | null | undefined} input
 * @returns {{ space: string, channels: number[], alpha: number } | null}
 */
export function parseColor(input) {
  if (typeof input !== "string") return null
  const text = input.trim().toLowerCase()
  if (!text) return null
  return readColor(text) ?? readWithBrowser(input.trim())
}

/**
 * Writes a colour in a format: hex gains a fourth byte and the others a
 * "/ alpha" only when the colour is translucent; oklch keeps channels
 * outside sRGB, every other format maps the colour into sRGB.
 *
 * @param {{ space: string, channels: number[], alpha: number }} color
 * @param {string} format - hex, rgb, hsl, hsb or oklch
 * @returns {string}
 */
export function formatColor(color, format) {
  const alpha = clamp(color.alpha, 0, 1)
  const tail = fixed(alpha, 2) !== "1" ? ` / ${fixed(alpha, 2)}` : ""
  if (format === "hex" || format === "rgb") {
    const rgb = toRgb(color).map((channel) => Math.round(clamp(channel, 0, 255)))
    if (format === "rgb") return `rgb(${rgb.join(" ")}${tail})`
    const opacity = Math.round(alpha * 255)
    const bytes = opacity < 255 ? [...rgb, opacity] : rgb
    return `#${bytes.map((byte) => byte.toString(16).padStart(2, "0")).join("")}`
  }
  if (format === "oklch") {
    const [l, c, h] = toSpace(color, "oklch")
    const hue = fixed(wrapHue(Number(h.toFixed(3))), 3)
    return `oklch(${fixed(l, 2)}% ${fixed(Math.max(0, c), 5)} ${hue}${tail})`
  }
  const [h, s, third] = toSpace(color, format === "hsl" ? "hsl" : "hsv")
  return `${format}(${fixed(h, 1)} ${fixed(s, 1)}% ${fixed(third, 1)}%${tail})`
}

/**
 * What CSS paints: OKLCH as itself, anything else as rgb().
 *
 * @returns {string}
 */
export const toCss = (color) => formatColor(color, color.space === "oklch" ? "oklch" : "rgb")

const luminance = (rgb) => {
  const [r, g, b] = rgb.map(toLinear)
  return 0.2126 * r + 0.7152 * g + 0.0722 * b
}

// A translucent colour composited onto an opaque one.
const over = (top, bottom) => toRgb(top).map((channel, index) => channel * top.alpha + bottom[index] * (1 - top.alpha))

/**
 * The WCAG 2 contrast ratio, 1 to 21; null when either colour does not
 * parse.
 *
 * @returns {number | null}
 */
export function getContrastRatio(foreground, background) {
  const front = typeof foreground === "string" ? parseColor(foreground) : foreground
  const back = typeof background === "string" ? parseColor(background) : background
  if (!front || !back) return null
  const base = over(back, [255, 255, 255])
  const a = luminance(over(front, base))
  const b = luminance(base)
  return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05)
}

/**
 * The text colour that reads better on a background: light on a dark
 * one, dark on a light one; light text must also reach 3:1.
 *
 * @returns {string | null}
 */
export function getForegroundColor(background, { light = "#ffffff", dark = "#0a0a0a" } = {}) {
  const color = typeof background === "string" ? parseColor(background) : background
  if (!color) return null
  return luminance(over(color, [255, 255, 255])) < 0.36 && (getContrastRatio(light, color) ?? 0) >= 3 ? light : dark
}

const HUE_NAMES = [
  [15, "pink"], [45, "red"], [80, "orange"], [120, "yellow"], [135, "lime"], [165, "green"], [205, "cyan"],
  [250, "sky blue"], [280, "blue"], [300, "violet"], [320, "purple"], [345, "magenta"], [360, "pink"]
]

/**
 * A rough English name for a screen reader: "dark vibrant blue".
 *
 * @returns {string}
 */
export function nameColor(color) {
  const [lightness, chroma, hue] = toSpace(color, "oklch")
  const l = lightness / 100
  if (chroma < 0.025) {
    if (l < 0.2) return "black"
    if (l < 0.45) return "dark gray"
    if (l < 0.75) return "gray"
    return l < 0.95 ? "light gray" : "white"
  }
  let name = HUE_NAMES.find(([end]) => hue < end)?.[1] ?? "pink"
  if (l < 0.6 && hue >= 40 && hue < 100) name = "brown"
  else if (l < 0.6 && hue >= 100 && hue < 135) name = "olive"
  const tone = chroma < 0.07 ? "grayish " : chroma > 0.2 ? "vibrant " : ""
  const shade = l < 0.45 ? "dark " : l > 0.82 ? "light " : ""
  return `${shade}${tone}${name}`
}

/**
 * The space a channel is read in: the one named when it has the channel,
 * else the channel's own.
 *
 * @returns {string}
 */
export const resolveSpace = (channel, space) =>
  channel !== "alpha" && space && SPACE_CHANNELS[space]?.includes(channel) ? space : DEFAULT_SPACE[channel]

/**
 * A channel's top and keyboard step.
 *
 * @returns {{ max: number, step: number }}
 */
export function channelRange(space, channel) {
  if (channel === "alpha") return { max: 1, step: 0.01 }
  if (channel === "hue") return { max: 360, step: 1 }
  if (channel === "chroma") return { max: 0.4, step: 0.004 }
  return { max: space === "rgb" ? 255 : 100, step: 1 }
}

/**
 * One channel's value.
 *
 * @returns {number}
 */
export function readChannel(color, space, channel) {
  if (channel === "alpha") return color.alpha
  return toSpace(color, space)[SPACE_CHANNELS[space].indexOf(channel)]
}

/**
 * The colour with one channel set, in the given space.
 *
 * @returns {{ space: string, channels: number[], alpha: number }}
 */
export function withChannel(color, space, channel, value) {
  if (channel === "alpha") return { ...color, alpha: clamp(value, 0, 1) }
  const channels = [...toSpace(color, space)]
  channels[SPACE_CHANNELS[space].indexOf(channel)] = value
  return { space, channels, alpha: color.alpha }
}

/**
 * Screen reader text for one channel: "210°, blue", "50%", "128".
 *
 * @returns {string}
 */
export function channelValueText(color, space, channel) {
  const value = readChannel(color, space, channel)
  if (channel === "alpha") return `${Math.round(value * 100)}%`
  if (channel === "chroma") return fixed(value, 3)
  if (channel === "hue") return `${Math.round(value)}°, ${nameColor(color)}`
  return space === "rgb" ? String(Math.round(value)) : `${Math.round(value)}%`
}

/**
 * A field's text for one channel, or "hex" for its six digits.
 *
 * @returns {string}
 */
export function channelText(color, space, channel) {
  if (channel === "hex") return formatColor({ ...color, alpha: 1 }, "hex").slice(1).toUpperCase()
  if (channel === "alpha") return `${Math.round(color.alpha * 100)}%`
  const value = readChannel(color, space, channel)
  if (channel === "chroma") return fixed(value, 3)
  return space === "oklch" ? fixed(value, 1) : String(Math.round(value))
}

/**
 * The colours a slider's track runs through, as the server renders them:
 * the spectrum for hue, sampled stops elsewhere, and for alpha the colour
 * from clear to whole.
 *
 * @returns {string[]}
 */
export function trackStops(color, space, channel) {
  const opaque = { ...color, alpha: 1 }
  if (channel === "alpha") return [toCss(opaque), toCss(opaque)]
  let base = opaque
  if (channel === "hue") {
    base = space === "oklch"
      ? withChannel(opaque, "oklch", "chroma", Math.max(readChannel(opaque, "oklch", "chroma"), 0.12))
      : { space: "hsv", channels: [0, 100, 100], alpha: 1 }
  }
  const count = channel === "hue" || space === "oklch" ? 13 : space === "hsl" && channel === "lightness" ? 3 : 2
  const { max } = channelRange(space, channel)
  const target = channel === "hue" && space !== "oklch" ? "hsv" : space
  return Array.from({ length: count }, (_, index) =>
    formatColor(withChannel(base, target, channel, (max * index) / (count - 1)), "rgb"))
}

const FIELD_NUMBER = /^([+-]?(?:\d+(?:[.,]\d*)?|[.,]\d+))\s*(%|°|deg|grad|rad|turn)?$/

/**
 * A typed channel: hex keeps the current opacity unless it carries its
 * own; a number takes a comma decimal, % is a share of the channel's
 * range, and a hue takes an angle unit and wraps. null for anything else.
 *
 * @returns {{ space: string, channels: number[], alpha: number } | null}
 */
export function readChannelText(text, color, space, channel) {
  if (channel === "hex") {
    const digits = text.trim().replace(/^#/, "")
    const parsed = /^[\da-f]+$/i.test(digits) ? readColor(digits.toLowerCase()) : null
    if (!parsed) return null
    return digits.length === 4 || digits.length === 8 ? parsed : { ...parsed, alpha: color.alpha }
  }
  const match = FIELD_NUMBER.exec(text.trim().toLowerCase())
  if (!match) return null
  const value = Number(match[1].replace(",", "."))
  const unit = match[2]
  if (!Number.isFinite(value)) return null
  if (channel === "hue") {
    if (unit === "%") return null
    const degrees = unit === "rad" ? (value * 180) / Math.PI : unit === "grad" ? value * 0.9 : unit === "turn" ? value * 360 : value
    return withChannel(color, space, channel, wrapHue(degrees))
  }
  if (unit && unit !== "%") return null
  if (channel === "alpha") return { ...color, alpha: clamp(value / 100, 0, 1) }
  const { max } = channelRange(space, channel)
  const scaled = unit === "%" ? (value * max) / 100 : value
  return withChannel(color, space, channel, clamp(scaled, 0, max))
}

/**
 * A value rounded to its step, to four decimals.
 *
 * @returns {number}
 */
export const snap = (value, step) => Number((Math.round(value / step) * step).toFixed(4))
