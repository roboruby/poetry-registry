// Stripe bg guides: vertical guide lines with a glow that travels along
// each. The server renders the columns, the lines and the glows; the glow
// runs on CSS keyframes. This puts the options on the root as custom
// properties (the duration, the delay, the glow's colour, size and
// opacity, the easing), keeps the number of columns (the option's, or
// as many as fit the minimum width when responsive), marks each column's
// line (its edge, solid or dashed) and glow (its direction), and, when
// randomize is on, deals which columns glow.
//
// Dealing is deterministic: every interval the next max_active_columns
// columns in listed order take the glow, wrapping round, so every load
// plays the same. A column that turns off lets its glow slide back out to
// where it starts; one that turns on begins again from its first frame.
// The timer runs only while the box is on screen and the tab is visible,
// and not at all under reduced motion (the visitor's setting, or
// data-motion on <html>, as Poetry's motion policy reads it), where
// every column stays active and the glows rest.
//
// Adapted from cult-ui's stripe-bg-guides (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Changed here:
// the choice of columns is dealt in order rather than by coin flip, a
// random direction alternates by column, and a responsive grid counts the
// columns its own width fits.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const PROPERTY = "--community-cult-ui-stripe-bg-guides"
const SLOT = "cult-ui-stripe-bg-guides"
const EASINGS = {
  linear: "linear",
  ease_in: "cubic-bezier(0.42, 0, 1, 1)",
  ease_out: "cubic-bezier(0, 0, 0.58, 1)",
  ease_in_out: "cubic-bezier(0.42, 0, 0.58, 1)",
  spring: "cubic-bezier(0.175, 0.885, 0.32, 1.275)"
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
 * The glow's side of its line a column's direction starts on.
 *
 * @param {string} direction
 * @param {number} index
 * @returns {string} "down", "up" or "both"
 */
function glowDirection(direction, index) {
  if (direction === "top_to_bottom") return "down"
  if (direction === "bottom_to_top") return "up"
  if (direction === "random") return index % 2 === 0 ? "down" : "up"
  return "both"
}

export default class extends Controller {
  static targets = ["grid"]

  static values = {
    columnCount: { type: Number, default: 4 },
    solidLines: { type: Array, default: [] },
    animated: { type: Boolean, default: true },
    animationDuration: { type: Number, default: 62 },
    animationDelay: { type: Number, default: 0.8 },
    glowColor: { type: String, default: "var(--accent)" },
    glowSize: { type: String, default: "10vh" },
    glowOpacity: { type: Number, default: 0.4 },
    randomize: { type: Boolean, default: true },
    randomInterval: { type: Number, default: 9000 },
    direction: { type: String, default: "both" },
    easing: { type: String, default: "spring" },
    responsive: { type: Boolean, default: false },
    minColumnWidth: { type: String, default: "4rem" },
    maxActiveColumns: { type: Number, default: 3 },
    darkMode: { type: Boolean, default: false },
    contained: { type: Boolean, default: false }
  }

  #booted = false
  #visible = false
  #frame = null
  #timer = null
  #timerInterval = 0
  #deal = 0
  #restoreQueued = false

  connect() {
    this.#visible = false
    const scope = scopeOf(this)
    scope.listen(document, "visibilitychange", () => this.#sync())
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#motionChanged())
    const page = new MutationObserver(() => this.#motionChanged())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
    scope.defer(() => page.disconnect())
    scope.defer(() => {
      if (this.#frame !== null) cancelAnimationFrame(this.#frame)
      this.#frame = null
    })
    if (typeof ResizeObserver !== "undefined") {
      const resizer = new ResizeObserver(() => this.#changed())
      resizer.observe(this.element)
      scope.defer(() => resizer.disconnect())
    }
    useInView(this, this.element, (inView) => {
      this.#visible = inView
      this.#sync()
    })
    this.#booted = true
    this.#refresh()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
    this.#stopTimer()
  }

  columnCountValueChanged() { this.#changed() }
  solidLinesValueChanged() { this.#changed() }
  animatedValueChanged() { this.#changed() }
  animationDurationValueChanged() { this.#changed() }
  animationDelayValueChanged() { this.#changed() }
  glowColorValueChanged() { this.#changed() }
  glowSizeValueChanged() { this.#changed() }
  glowOpacityValueChanged() { this.#changed() }
  randomizeValueChanged() { this.#changed() }
  randomIntervalValueChanged() { this.#changed() }
  directionValueChanged() { this.#changed() }
  easingValueChanged() { this.#changed() }
  responsiveValueChanged() { this.#changed() }
  minColumnWidthValueChanged() { this.#changed() }
  maxActiveColumnsValueChanged() { this.#changed() }
  darkModeValueChanged() { this.#changed() }
  containedValueChanged() { this.#changed() }

  // A change redraws once, on the next frame, however many values moved.
  #changed() {
    if (!this.#booted || this.#frame !== null) return
    this.#frame = requestAnimationFrame(() => {
      this.#frame = null
      if (this.#booted) this.#refresh()
    })
  }

  #refresh() {
    this.#applyProperties()
    this.#layout()
    this.#sync()
  }

  #motionChanged() {
    if (!this.#booted) return
    if (reducedMotion()) this.#deal = 0
    this.#refresh()
  }

  // What CSS draws reads the options as custom properties on the root.
  #applyProperties() {
    this.#set("duration", `${this.animationDurationValue}s`)
    this.#set("delay", `${this.animationDelayValue}s`)
    this.#set("glow", this.glowColorValue)
    this.#set("size", this.glowSizeValue)
    this.#set("opacity", String(this.glowOpacityValue))
    this.#set("ease", EASINGS[this.easingValue] || EASINGS.spring)
    this.#set("min-width", this.minColumnWidthValue)
    const layer = this.element.querySelector(`[data-slot="${SLOT}-layer"]`)
    if (layer) {
      this.#attr(layer, "data-contained", String(this.containedValue))
      this.#attr(layer, "data-dark", String(this.darkModeValue))
    }
    if (this.hasGridTarget) this.#attr(this.gridTarget, "data-responsive", String(this.responsiveValue))
  }

  #set(name, value) {
    if (this.element.style.getPropertyValue(`${PROPERTY}-${name}`) !== value) {
      this.element.style.setProperty(`${PROPERTY}-${name}`, value)
    }
  }

  #attr(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  // The number of columns: the option's, or what the grid's width fits.
  #count() {
    if (!this.responsiveValue || !this.hasGridTarget) return Math.max(this.columnCountValue, 1)
    const grid = this.gridTarget
    const style = getComputedStyle(grid)
    const inner = grid.clientWidth - parseFloat(style.paddingLeft) - parseFloat(style.paddingRight)
    const gap = parseFloat(style.columnGap) || 0
    const probe = document.createElement("div")
    probe.style.cssText = `position:absolute;visibility:hidden;width:${this.minColumnWidthValue}`
    this.element.append(probe)
    const least = probe.offsetWidth || 1
    probe.remove()
    return Math.max(Math.floor((inner + gap) / (least + gap)), 1)
  }

  #columns() {
    return this.hasGridTarget ? [...this.gridTarget.children] : []
  }

  // Brings the columns to the count and marks each one.
  #layout() {
    if (!this.hasGridTarget) return
    const want = this.#count()
    let columns = this.#columns()
    while (columns.length > want) columns.pop().remove()
    while (columns.length < want && columns.length > 0) {
      this.gridTarget.append(columns[columns.length - 1].cloneNode(true))
      columns = this.#columns()
    }
    const solid = this.solidLinesValue.map(Number)
    columns.forEach((column, index) => {
      const line = column.querySelector(`[data-slot="${SLOT}-line"]`)
      const glow = column.querySelector(`[data-slot="${SLOT}-glow"]`)
      const edge = index === 0 ? "start" : index === columns.length - 1 ? "end" : "middle"
      if (line) {
        this.#attr(line, "data-edge", edge)
        this.#attr(line, "data-solid", String(solid.includes(index + 1)))
      }
      if (glow) {
        this.#attr(glow, "data-direction", glowDirection(this.directionValue, index))
        glow.hidden = !this.animatedValue
      }
      if (column.style.getPropertyValue(`${PROPERTY}-index`) !== String(index)) {
        column.style.setProperty(`${PROPERTY}-index`, String(index))
      }
      this.#activate(column, this.#active(index, columns.length))
    })
  }

  // Whether the column at `index` glows at this dealing: all of them
  // until the first dealing, then a run of max_active_columns from the
  // dealing's place, wrapping round.
  #active(index, count) {
    if (!this.#dealing() || this.#deal === 0) return true
    const run = Math.max(this.maxActiveColumnsValue, 0)
    const offset = (this.#deal * run) % count
    return ((index - offset) % count + count) % count < run
  }

  #dealing() {
    return this.randomizeValue && this.animatedValue && !reducedMotion()
  }

  #activate(column, on) {
    const now = column.dataset.active === "true"
    if (now === on) return
    if (on) {
      column.dataset.active = "true"
      return
    }
    // Slide the glow out from where it is to where it starts.
    const glow = column.querySelector(`[data-slot="${SLOT}-glow"]`)
    if (!glow || glow.hidden || reducedMotion()) {
      column.dataset.active = "false"
      return
    }
    glow.style.setProperty("top", getComputedStyle(glow).top)
    column.dataset.active = "false"
    glow.getBoundingClientRect()
    glow.style.removeProperty("top")
  }

  // The timer runs only while it has something to do and can be seen.
  #sync() {
    if (!this.#booted) return
    const run = this.#dealing() && this.#visible && !document.hidden && this.randomIntervalValue > 0
    if (!run) {
      this.#stopTimer()
      if (!this.#dealing() && this.#deal !== 0) {
        this.#deal = 0
        this.#layout()
      }
      return
    }
    if (this.#timer !== null && this.#timerInterval === this.randomIntervalValue) return
    this.#stopTimer()
    this.#timerInterval = this.randomIntervalValue
    this.#timer = setInterval(() => this.#tick(), this.randomIntervalValue)
  }

  #stopTimer() {
    if (this.#timer !== null) clearInterval(this.#timer)
    this.#timer = null
  }

  #tick() {
    if (!this.#booted) return
    this.#deal += 1
    this.#layout()
  }

  // A morph put the server's markup back: mark it all again.
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      this.#refresh()
    })
  }
}
