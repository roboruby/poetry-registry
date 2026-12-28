// The weather card's edge glow: as the pointer nears the forecast strip
// (within 150px), a soft light follows it along the strip's edge and
// inside the glass, and fades when the pointer leaves the card. Nothing
// moves for visitors who ask for reduced motion.
//
// The glass refracts the sky behind it as the original's does: a
// displacement map drawn for the strip's size (flat in the middle,
// bending toward the rounded edges) feeds an SVG filter in the strip's
// backdrop-filter, displacing red, green and blue by different amounts
// so the edges split into colour. It is redrawn when the strip changes
// size. A browser that will not take the filter keeps the stylesheet's
// plain blur.
//
// Adapted from tool-ui's weather-widget (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const REACH = 150
// The original's glass: edge depth, corner radius, displacement strength
// and the extra pull on red and green, then the blur, brightness and
// saturation around the filter.
const GLASS = { depth: 3, radius: 12, strength: 75, aberration: 6, blur: 1.5, brightness: 0.8, saturation: 1.3 }

// The displacement map: mid grey (no shift) with red and green ramps
// toward the edges, softened, and a flat rounded middle inset by the depth.
function displacementMap(width, height) {
  const { radius, depth } = GLASS
  const y = Math.ceil((radius / height) * 15)
  const x = Math.ceil((radius / width) * 15)
  const svg = `<svg height="${height}" width="${width}" viewBox="0 0 ${width} ${height}" xmlns="http://www.w3.org/2000/svg">
    <style>.mix { mix-blend-mode: screen; }</style>
    <defs>
      <linearGradient id="Y" x1="0" x2="0" y1="${y}%" y2="${100 - y}%"><stop offset="0%" stop-color="#0F0" /><stop offset="100%" stop-color="#000" /></linearGradient>
      <linearGradient id="X" x1="${x}%" x2="${100 - x}%" y1="0" y2="0"><stop offset="0%" stop-color="#F00" /><stop offset="100%" stop-color="#000" /></linearGradient>
    </defs>
    <rect x="0" y="0" height="${height}" width="${width}" fill="#808080" />
    <g filter="blur(2px)">
      <rect x="0" y="0" height="${height}" width="${width}" fill="#000080" />
      <rect x="0" y="0" height="${height}" width="${width}" fill="url(#Y)" class="mix" />
      <rect x="0" y="0" height="${height}" width="${width}" fill="url(#X)" class="mix" />
      <rect x="${depth}" y="${depth}" height="${Math.max(0, height - 2 * depth)}" width="${Math.max(0, width - 2 * depth)}" fill="#808080" rx="${radius}" ry="${radius}" filter="blur(${depth}px)" />
    </g>
  </svg>`
  return `data:image/svg+xml;utf8,${encodeURIComponent(svg)}`
}

// The filter: the map displaces the backdrop three times, red furthest,
// and the three channels are screened back together.
function refraction(width, height) {
  const { strength, aberration } = GLASS
  const map = `<feImage x="0" y="0" height="${height}" width="${width}" href="${displacementMap(width, height)}" result="displacementMap" />`
  const channel = (scale, matrix, name) =>
    `<feDisplacementMap in="SourceGraphic" in2="displacementMap" scale="${scale}" xChannelSelector="R" yChannelSelector="G" />` +
    `<feColorMatrix type="matrix" values="${matrix}" result="${name}" />`
  const filter = map +
    channel(strength + aberration * 2, "1 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 1 0", "displacedR") +
    channel(strength + aberration, "0 0 0 0 0  0 1 0 0 0  0 0 0 0 0  0 0 0 1 0", "displacedG") +
    channel(strength, "0 0 0 0 0  0 0 0 0 0  0 0 1 0 0  0 0 0 1 0", "displacedB") +
    `<feBlend in="displacedR" in2="displacedG" mode="screen"/><feBlend in2="displacedB" mode="screen"/>`
  const svg = `<svg height="${height}" width="${width}" viewBox="0 0 ${width} ${height}" xmlns="http://www.w3.org/2000/svg"><defs><filter id="displace" color-interpolation-filters="sRGB">${filter}</filter></defs></svg>`
  return `data:image/svg+xml;utf8,${encodeURIComponent(svg)}#displace`
}

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["strip", "glass"]

  connect() {
    this.glow = { x: 0, y: 0, intensity: 0 }
    this.reapply = () => {
      this.#paint()
      this.refracted = null
      this.#refract()
    }
    this.element.addEventListener("turbo:morph-element", this.reapply)
    if (this.hasGlassTarget && typeof ResizeObserver === "function") {
      this.resizer = new ResizeObserver(() => this.#refract())
      this.resizer.observe(this.glassTarget)
    }
    this.#refract()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.reapply)
    this.resizer?.disconnect()
    this.resizer = null
    if (this.frame) cancelAnimationFrame(this.frame)
    this.frame = null
  }

  track(event) {
    if (!this.hasStripTarget || event.pointerType === "touch") return
    if (reducedMotion()) return this.clear()

    const rect = this.stripTarget.getBoundingClientRect()
    if (rect.width === 0) return

    const x = Math.max(rect.left, Math.min(event.clientX, rect.right))
    const y = Math.max(rect.top, Math.min(event.clientY, rect.bottom))
    const distance = Math.hypot(event.clientX - x, event.clientY - y)
    this.glow = { x: x - rect.left, y: y - rect.top, intensity: Math.max(0, 1 - distance / REACH) }
    if (!this.frame) {
      this.frame = requestAnimationFrame(() => {
        this.frame = null
        this.#paint()
      })
    }
  }

  clear() {
    if (this.frame) cancelAnimationFrame(this.frame)
    this.frame = null
    this.glow = { ...this.glow, intensity: 0 }
    this.#paint()
  }

  #refract() {
    if (!this.hasGlassTarget) return
    const box = this.glassTarget.getBoundingClientRect()
    const width = Math.round(box.width)
    const height = Math.round(box.height)
    if (width <= 0 || height <= 0 || (this.refracted?.width === width && this.refracted?.height === height)) return
    this.refracted = { width, height }
    const { blur, brightness, saturation } = GLASS
    const value = `blur(${blur / 2}px) url("${refraction(width, height)}") blur(${blur}px) brightness(${brightness}) saturate(${saturation})`
    const style = this.glassTarget.style
    if (CSS.supports("backdrop-filter", value)) style.setProperty("backdrop-filter", value)
    if (CSS.supports("-webkit-backdrop-filter", value)) style.setProperty("-webkit-backdrop-filter", value)
  }

  #paint() {
    if (!this.hasStripTarget) return
    const style = this.stripTarget.style
    style.setProperty("--community-tool-ui-weather-widget-glow-x", `${this.glow.x}px`)
    style.setProperty("--community-tool-ui-weather-widget-glow-y", `${this.glow.y}px`)
    style.setProperty("--community-tool-ui-weather-widget-glow", String(this.glow.intensity))
  }
}
