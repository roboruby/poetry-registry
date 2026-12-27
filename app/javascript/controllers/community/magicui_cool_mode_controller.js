// Cool mode: while the pointer is held down on the element, particles
// (circles, text or images) are sprayed from it on a fixed, click-through
// overlay, fly up, spin and fall off the page. Does nothing under
// reduced motion.
//
// Adapted from Magic UI's cool-mode (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"

const SVG_NS = "http://www.w3.org/2000/svg"
const CONTAINER_ID = "_coolMode_effect"
const SIZES = [15, 20, 25, 35, 45]
const LIMIT = 45
const DELAY = 30

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static values = { particle: { type: String, default: "circle" }, size: Number, speedHorz: Number, speedUp: Number }

  connect() {
    this.particles = []
    this.adding = false
    this.frame = null
    this.lastAt = 0
    this.x = 0
    this.y = 0
    const touch = "ontouchstart" in window
    this.events = {
      [touch ? "touchmove" : "mousemove"]: (e) => this.#track(e),
      [touch ? "touchstart" : "mousedown"]: (e) => { this.#track(e); this.#start() },
      [touch ? "touchend" : "mouseup"]: () => { this.adding = false },
      mouseleave: () => { this.adding = false }
    }
    for (const [name, fn] of Object.entries(this.events)) this.element.addEventListener(name, fn, { passive: true })
  }

  disconnect() {
    this.adding = false
    for (const [name, fn] of Object.entries(this.events)) this.element.removeEventListener(name, fn)
    if (this.frame) cancelAnimationFrame(this.frame)
    this.frame = null
    for (const p of this.particles) p.element.remove()
    this.particles = []
    this.#releaseContainer()
  }

  #track(e) {
    const point = "touches" in e ? e.touches[0] : e
    if (!point) return
    this.x = point.clientX
    this.y = point.clientY
  }

  #start() {
    if (reducedMotion()) return
    this.adding = true
    if (!this.frame) this.frame = requestAnimationFrame(() => this.#loop())
  }

  #loop() {
    const now = performance.now()
    if (this.adding && this.particles.length < LIMIT && now - this.lastAt > DELAY) {
      this.#generate()
      this.lastAt = now
    }
    this.#refresh()
    if (this.adding || this.particles.length > 0) {
      this.frame = requestAnimationFrame(() => this.#loop())
    } else {
      this.frame = null
      this.#releaseContainer()
    }
  }

  #container() {
    let container = document.getElementById(CONTAINER_ID)
    if (!container) {
      container = document.createElement("div")
      container.id = CONTAINER_ID
      container.setAttribute("style", "overflow:hidden; position:fixed; height:100%; top:0; left:0; right:0; bottom:0; pointer-events:none; z-index:2147483647")
      container.setAttribute("aria-hidden", "true")
      document.body.appendChild(container)
    }
    return container
  }

  #releaseContainer() {
    const container = document.getElementById(CONTAINER_ID)
    if (container && container.childElementCount === 0) container.remove()
  }

  #generate() {
    const size = this.sizeValue || SIZES[Math.floor(Math.random() * SIZES.length)]
    const speedHorz = this.speedHorzValue || Math.random() * 10
    const speedUp = this.speedUpValue || Math.random() * 25
    const spinVal = Math.random() * 360
    const spinSpeed = Math.random() * 35 * (Math.random() <= 0.5 ? -1 : 1)
    const top = this.y - size / 2
    const left = this.x - size / 2
    const direction = Math.random() <= 0.5 ? -1 : 1
    const type = this.particleValue || "circle"

    const element = document.createElement("div")
    if (type === "circle") this.#circle(element, size)
    else if (/^https?:\/\//i.test(type) || (type.startsWith("/") && !type.startsWith("//"))) this.#image(element, type, size)
    else this.#text(element, type, size)

    element.style.position = "absolute"
    element.style.transform = `translate3d(${left}px, ${top}px, 0px) rotate(${spinVal}deg)`
    this.#container().appendChild(element)
    this.particles.push({ direction, element, left, size, speedHorz, speedUp, spinSpeed, spinVal, top })
  }

  #circle(element, size) {
    const svg = document.createElementNS(SVG_NS, "svg")
    const circle = document.createElementNS(SVG_NS, "circle")
    circle.setAttribute("cx", String(size / 2))
    circle.setAttribute("cy", String(size / 2))
    circle.setAttribute("r", String(size / 2))
    circle.setAttribute("fill", `hsl(${Math.random() * 360}, 70%, 50%)`)
    svg.appendChild(circle)
    svg.setAttribute("width", String(size))
    svg.setAttribute("height", String(size))
    element.appendChild(svg)
  }

  #image(element, src, size) {
    const image = document.createElement("img")
    image.src = src
    image.width = size
    image.height = size
    image.alt = ""
    image.style.borderRadius = "50%"
    element.appendChild(image)
  }

  #text(element, text, size) {
    const scale = 3
    const content = document.createElement("div")
    content.textContent = text
    Object.assign(content.style, {
      fontSize: `${size * scale}px`, lineHeight: "1", textAlign: "center", width: `${size}px`, height: `${size}px`,
      display: "flex", alignItems: "center", justifyContent: "center", transform: `scale(${scale})`, transformOrigin: "center"
    })
    element.appendChild(content)
  }

  #refresh() {
    const floor = Math.max(window.innerHeight, document.body.clientHeight)
    for (const p of [...this.particles]) {
      p.left = p.left - p.speedHorz * p.direction
      p.top = p.top - p.speedUp
      p.speedUp = Math.min(p.size, p.speedUp - 1)
      p.spinVal = p.spinVal + p.spinSpeed
      if (p.top >= floor + p.size) {
        this.particles = this.particles.filter((o) => o !== p)
        p.element.remove()
        continue
      }
      p.element.setAttribute("style", `position:absolute;will-change:transform;top:${p.top}px;left:${p.left}px;transform:rotate(${p.spinVal}deg)`)
    }
  }
}
