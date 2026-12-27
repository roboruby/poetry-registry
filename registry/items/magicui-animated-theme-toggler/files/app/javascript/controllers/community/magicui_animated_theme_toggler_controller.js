// The theme toggler: a click flips the .dark class on <html> inside a View
// Transition and grows the new theme over the old through a clip-path
// (circle, square, triangle, diamond, hexagon, rectangle or star) centred
// on the button, or on the viewport with fromCenter. The choice goes
// through window.Poetry.colorScheme when poetry_color_scheme_script is in
// the layout, else into the same localStorage key. Without View
// Transitions, or under reduced motion, the theme switches at once. Each
// switch dispatches community--magicui-animated-theme-toggler:change with
// { theme }. The glyphs follow .dark in CSS, so nothing here needs
// re-applying after a Turbo morph.
//
// Adapted from magicui's animated-theme-toggler (MIT, Copyright (c) Magic
// UI), https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"

const FLAG = "communityMagicuiAnimatedThemeToggler"
const DURATION_VAR = "--community-magicui-animated-theme-toggler-duration"
const CLIP_VAR = "--community-magicui-animated-theme-toggler-clip-from"
const STORAGE_KEY = "poetry-color-scheme"

/** A polygon with every vertex at one point: the collapsed start. */
function collapsed(point, count) {
  return `polygon(${Array.from({ length: count }, () => point).join(", ")})`
}

/**
 * The start and end clip-paths for a shape, in percentages of the snapshot
 * box (absolute px land wrong on fractional display scales).
 */
function clipPaths(shape, cx, cy, maxRadius, width, height) {
  const point = (x, y) => `${(x / width) * 100}% ${(y / height) * 100}%`
  const radius = (r) => `${(r / (Math.hypot(width, height) / Math.SQRT2)) * 100}%`
  const polygon = (verts) => `polygon(${verts.join(", ")})`
  const centre = point(cx, cy)
  const halfW = Math.max(cx, width - cx)
  const halfH = Math.max(cy, height - cy)
  const box = (hw, hh) => polygon([point(cx - hw, cy - hh), point(cx + hw, cy - hh), point(cx + hw, cy + hh), point(cx - hw, cy + hh)])
  const ring = (count, r, start = -Math.PI / 2) =>
    Array.from({ length: count }, (_, i) => {
      const a = start + (i * 2 * Math.PI) / count
      return point(cx + r * Math.cos(a), cy + r * Math.sin(a))
    })

  switch (shape) {
    case "square": {
      const side = Math.max(halfW, halfH) * 1.05
      return [collapsed(centre, 4), box(side, side)]
    }
    case "triangle":
      return [collapsed(centre, 3), polygon(ring(3, maxRadius * 2.2))]
    case "diamond":
      return [collapsed(centre, 4), polygon(ring(4, maxRadius * Math.SQRT2))]
    case "hexagon":
      return [collapsed(centre, 6), polygon(ring(6, maxRadius * Math.SQRT2))]
    case "rectangle":
      return [collapsed(centre, 4), box(halfW, halfH)]
    case "star": {
      const star = (r) => {
        const outer = ring(5, r)
        const inner = ring(5, r * 0.42, -Math.PI / 2 + Math.PI / 5)
        return polygon(outer.flatMap((p, i) => [p, inner[i]]))
      }
      const end = maxRadius * Math.SQRT2 * 1.03
      return [star(Math.max(2, end * 0.025)), star(end)]
    }
    default:
      return [`circle(0% at ${centre})`, `circle(${radius(maxRadius)} at ${centre})`]
  }
}

export default class extends Controller {
  static values = { shape: { type: String, default: "circle" }, duration: { type: Number, default: 400 }, fromCenter: Boolean }

  #animation = null
  #busy = false

  disconnect() {
    this.#animation?.cancel()
    if (this.#busy) this.#cleanup()
  }

  toggle() {
    const root = document.documentElement
    if (this.#busy || root.dataset[FLAG] === "active") return

    if (typeof document.startViewTransition !== "function" || this.#reduced()) {
      this.#apply()
      return
    }

    const width = window.innerWidth
    const height = window.innerHeight
    let x = width / 2
    let y = height / 2
    if (!this.fromCenterValue) {
      const { top, left, width: w, height: h } = this.element.getBoundingClientRect()
      x = left + w / 2
      y = top + h / 2
    }
    const maxRadius = Math.hypot(Math.max(x, width - x), Math.max(y, height - y))
    const shape = this.shapeValue
    const clipPath = clipPaths(shape, x, y, maxRadius, width, height)
    const duration = this.durationValue

    root.dataset[FLAG] = "active"
    root.style.setProperty(DURATION_VAR, `${duration}ms`)
    // Pin the collapsed clip in CSS so the new theme never paints unclipped
    // between the snapshot and the animation below.
    root.style.setProperty(CLIP_VAR, clipPath[0])
    this.#busy = true

    const transition = document.startViewTransition(() => this.#apply())
    transition.finished.finally(() => this.#cleanup()).catch(() => {})
    transition.ready
      .then(() => {
        this.#animation = root.animate(
          { clipPath },
          { duration, easing: shape === "star" ? "linear" : "ease-in-out", fill: "forwards", pseudoElement: "::view-transition-new(root)" }
        )
      })
      .catch(() => {})
  }

  /** The page's motion setting: data-motion on <html> over the visitor's. */
  #reduced() {
    const setting = document.documentElement.dataset.motion
    return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
  }

  #apply() {
    const root = document.documentElement
    const theme = root.classList.contains("dark") ? "light" : "dark"
    const scheme = window.Poetry?.colorScheme
    if (scheme?.set) {
      scheme.set(theme)
    } else {
      root.classList.toggle("dark", theme === "dark")
      try { localStorage.setItem(STORAGE_KEY, theme) } catch {}
    }
    this.dispatch("change", { detail: { theme } })
  }

  #cleanup() {
    const root = document.documentElement
    this.#busy = false
    delete root.dataset[FLAG]
    root.style.removeProperty(DURATION_VAR)
    root.style.removeProperty(CLIP_VAR)
    this.#animation?.cancel()
    this.#animation = null
  }
}
