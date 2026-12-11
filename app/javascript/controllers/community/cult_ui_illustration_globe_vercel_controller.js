// Illustration globe vercel: a deployment on a wireframe globe whose arcs
// and pulses run on SVG animation elements the server renders. This
// replays the globe's timeline from the badge's button (and dispatches
// replay), and holds it still under reduced motion: no stylesheet can
// stop SVG animation elements, so while motion is reduced (the visitor's
// setting, or data-motion on <html>, as Poetry's motion policy reads it)
// the timeline is paused at one moment that shows the arcs on their way,
// and it runs again once motion is allowed.
//
// With an id, controls anywhere on the page change the globe at once: a
// button (on its click) or a field (on its change) with
// data-cult-ui-illustration-globe-vercel-for: the globe's id and
// data-cult-ui-illustration-globe-vercel-option: status, accent_color or
// icons, its value the setting. A status shows its word from the words
// the server rendered and drops the arcs when the deploy has failed; an
// accent recolours the arcs and pulses; icons is a JSON list, one entry
// per node, each a built-in icon's name (its path from the server), a
// { d, view_box } path, or null for a dot. The buttons of one option that
// carry aria-pressed are pressed as one group.
//
// Adapted from cult-ui's illustration-globe-vercel (MIT, Copyright (c)
// 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
// original remounts the SVG to replay it; this sets its timeline back to
// the start, which runs every animation from its beginning again.
import { Controller } from "@hotwired/stimulus"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const SVG_NS = "http://www.w3.org/2000/svg"
const SLOT = "cult-ui-illustration-globe-vercel"
const FOR = "data-cult-ui-illustration-globe-vercel-for"
const OPTION = "data-cult-ui-illustration-globe-vercel-option"
// Each option a control may name (the helper's), with its value's name.
const OPTIONS = { status: "status", accent_color: "accentColor", icons: "icons" }
const STATUSES = ["deploying", "deployed", "error"]
// The moment the still globe shows, as a share of one run (2.6 s of the
// original's 4.5): each arc lit part way along its trajectory or at its
// node, the first pulses growing.
const STILL_SHARE = 2.6 / 4.5
const RUN = 4.5
// The box a built-in icon is drawn in, and the size every icon takes.
const ICON_VIEW_BOX = "0 0 16 16"
const ICON_SIZE = 16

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
 * The transform that fits a path drawn in viewBox into a 16 px box
 * centred on (x, y), worked out as the original does.
 *
 * @param {string} viewBox
 * @param {number} x
 * @param {number} y
 * @returns {string}
 */
function iconTransform(viewBox, x, y) {
  const [boxX, boxY, boxWidth, boxHeight] = viewBox.split(" ").map(Number)
  const scale = ICON_SIZE / Math.max(boxWidth || 16, boxHeight || 16)
  const offsetX = x - ((boxWidth || 16) * scale) / 2 - boxX * scale
  const offsetY = y - ((boxHeight || 16) * scale) / 2 - boxY * scale
  return `translate(${offsetX.toFixed(2)}, ${offsetY.toFixed(2)}) scale(${scale.toFixed(4)})`
}

export default class extends Controller {
  static targets = ["svg", "accent", "marker", "word"]
  static events = ["replay"]

  static values = {
    // The deploy's state: deploying, deployed or error.
    status: { type: String, default: "deployed" },
    // The arcs' and pulses' colour, any CSS colour.
    accentColor: { type: String, default: "#45DEC4" },
    // The badge's word for each status, from the server.
    labels: { type: Object, default: {} },
    // One entry per node: a built-in icon's name, { d, view_box }, or null.
    icons: { type: Array, default: [] },
    // The built-in icons' paths, by name, from the server.
    iconPaths: { type: Object, default: {} }
  }

  #booted = false
  #reduceQuery = null
  #motionObserver = null
  #onReduceChange = () => this.#hold()
  #onMorph = (event) => this.#morphed(event)
  #onControl = (event) => this.#tune(event)

  connect() {
    this.#reduceQuery = window.matchMedia?.(REDUCE_QUERY) ?? null
    this.#reduceQuery?.addEventListener?.("change", this.#onReduceChange)
    this.#motionObserver = new MutationObserver(this.#onReduceChange)
    this.#motionObserver.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    document.addEventListener("click", this.#onControl)
    document.addEventListener("change", this.#onControl)
    this.#booted = true
    this.#hold()
  }

  disconnect() {
    this.#booted = false
    this.#reduceQuery?.removeEventListener?.("change", this.#onReduceChange)
    this.#motionObserver?.disconnect()
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    document.removeEventListener("click", this.#onControl)
    document.removeEventListener("change", this.#onControl)
  }

  statusValueChanged() {
    if (this.#booted) this.#showStatus()
  }

  accentColorValueChanged() {
    if (this.#booted) this.#showAccent()
  }

  iconsValueChanged() {
    if (this.#booted) this.#showIcons()
  }

  // The badge's button: the timeline from its start, or, while motion is
  // reduced, the still moment again.
  replay() {
    if (this.hasSvgTarget) {
      const globe = this.svgTarget
      globe.setCurrentTime?.(globe.animationsPaused?.() ? this.#stillAt() : 0)
    }
    this.dispatch("replay")
  }

  /**
   * The still moment in seconds of this globe's timeline, read from the
   * length of its runs.
   *
   * @returns {number}
   */
  #stillAt() {
    const run = this.svgTarget.querySelector("animate")?.getSimpleDuration?.()
    return (Number.isFinite(run) && run > 0 ? run : RUN) * STILL_SHARE
  }

  /**
   * Pauses or runs the globe's timeline as the motion setting asks,
   * touching it only when that changes.
   *
   * @returns {void}
   */
  #hold() {
    if (!this.hasSvgTarget || typeof this.svgTarget.pauseAnimations !== "function") return
    const globe = this.svgTarget
    const reduced = reducedMotion()
    if (reduced === globe.animationsPaused()) return
    if (reduced) {
      globe.pauseAnimations()
      globe.setCurrentTime(this.#stillAt())
    } else {
      globe.unpauseAnimations()
    }
  }

  /**
   * A morph put the server's markup back: hold the timeline again once
   * the root itself has been morphed.
   *
   * @param {Event} event
   * @returns {void}
   */
  #morphed(event) {
    if (event.target === this.element) this.#hold()
  }

  /**
   * The status's word in the badge and the state the stylesheet reads.
   *
   * @returns {void}
   */
  #showStatus() {
    const status = STATUSES.includes(this.statusValue) ? this.statusValue : "deployed"
    if (this.element.dataset.status !== status) this.element.dataset.status = status
    if (!this.hasWordTarget) return
    const word = this.labelsValue[status] ?? status
    if (this.wordTarget.textContent !== word) this.wordTarget.textContent = word
  }

  /**
   * The accent, as the colour the arcs and pulses draw in.
   *
   * @returns {void}
   */
  #showAccent() {
    if (!this.hasAccentTarget || !this.accentColorValue) return
    if (this.accentTarget.getAttribute("color") !== this.accentColorValue) {
      this.accentTarget.setAttribute("color", this.accentColorValue)
    }
  }

  /**
   * Each node's icon, redrawn where it changed.
   *
   * @returns {void}
   */
  #showIcons() {
    this.markerTargets.forEach((marker, index) => this.#drawIcon(marker, this.iconsValue[index]))
  }

  /**
   * One node's icon: a path fitted into 16 px on the node, or a dot.
   *
   * @param {Element} marker
   * @param {*} icon a built-in icon's name, { d, view_box }, or nothing
   * @returns {void}
   */
  #drawIcon(marker, icon) {
    const holder = marker.querySelector(`[data-slot="${SLOT}-icon"]`)
    const face = marker.querySelector(`[data-slot="${SLOT}-face"]`)
    if (!holder || !face) return
    const x = Number(face.getAttribute("cx"))
    const y = Number(face.getAttribute("cy"))
    const shape = this.#shape(icon)
    const drawn = holder.firstElementChild
    let mark
    if (shape) {
      const transform = iconTransform(shape.viewBox, x, y)
      if (drawn?.localName === "path" && drawn.getAttribute("d") === shape.d && drawn.getAttribute("transform") === transform) return
      mark = document.createElementNS(SVG_NS, "path")
      mark.setAttribute("clip-rule", "evenodd")
      mark.setAttribute("d", shape.d)
      mark.setAttribute("fill", "var(--muted-foreground)")
      mark.setAttribute("fill-rule", "evenodd")
      mark.setAttribute("transform", transform)
    } else {
      if (drawn?.localName === "circle") return
      mark = document.createElementNS(SVG_NS, "circle")
      mark.setAttribute("cx", face.getAttribute("cx"))
      mark.setAttribute("cy", face.getAttribute("cy"))
      mark.setAttribute("fill", "var(--muted-foreground)")
      mark.setAttribute("r", "8")
    }
    holder.replaceChildren(mark)
  }

  /**
   * The path and box an icon setting names, or null for a dot: a name
   * takes the server's path for it, a hash its own; a name the server
   * has no path for is a dot, as in the original.
   *
   * @param {*} icon
   * @returns {{ d: string, viewBox: string } | null}
   */
  #shape(icon) {
    if (!icon) return null
    if (typeof icon === "string") {
      const d = this.iconPathsValue[icon]
      return d ? { d, viewBox: ICON_VIEW_BOX } : null
    }
    if (typeof icon === "object" && icon.d) {
      return { d: String(icon.d), viewBox: String(icon.view_box || icon.viewBox || ICON_VIEW_BOX) }
    }
    return null
  }

  /**
   * A control naming this globe and one of its options was used: take
   * its value as the option's setting, show it at once, and press it
   * among its group.
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const id = this.element.id
    const control = id && event.target?.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const option = control.getAttribute(OPTION)
    const name = OPTIONS[option]
    if (!name || (event.type === "click") !== (control.localName === "button")) return

    const setting = this.#reading(name, control.value)
    if (setting === undefined) return
    this[`${name}Value`] = setting
    if (name === "status") this.#showStatus()
    else if (name === "accentColor") this.#showAccent()
    else this.#showIcons()
    if (control.localName === "button") this.#press(option, control)
  }

  /**
   * A control's value as a setting of the option, or undefined when it
   * is not one.
   *
   * @param {string} name the option's value name
   * @param {string} raw
   * @returns {*}
   */
  #reading(name, raw) {
    const text = String(raw ?? "").trim()
    if (name === "status") return STATUSES.includes(text) ? text : undefined
    if (name === "accentColor") return text || undefined
    if (!text) return []
    try {
      const list = JSON.parse(text)
      return Array.isArray(list) ? list : undefined
    } catch {
      return undefined
    }
  }

  /**
   * Presses the chosen button among this globe's buttons for the same
   * option, those that carry aria-pressed.
   *
   * @param {string} option
   * @param {Element} chosen
   * @returns {void}
   */
  #press(option, chosen) {
    const id = CSS.escape(this.element.id)
    document.querySelectorAll(`button[${FOR}="${id}"][${OPTION}="${option}"][aria-pressed]`).forEach((button) => {
      const pressed = String(button === chosen)
      if (button.getAttribute("aria-pressed") !== pressed) button.setAttribute("aria-pressed", pressed)
    })
  }
}
