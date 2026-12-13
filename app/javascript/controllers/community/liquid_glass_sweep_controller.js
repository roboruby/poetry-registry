// Liquid glass sweep: a page that turns behind a wave of colour. A press on a control wired to
// #play has the page lean in towards where the wave comes from, then a wave crosses the screen,
// bending and blurring the page as it passes and leaving its colour on the edges, and the next
// page is there behind it. `from` is where the wave comes from (top, bottom, left, right, or
// center: a ring out from under the control) and `colors` four colours, from the back of the
// wave to its front (deep, vivid, light, pale); empty is the kit's own palette.
//
// What turns: a link's own visit (a Turbo visit, else the browser's), or the next page of the
// element. Page targets name their page in data-liquid-glass-sweep-page (1, 2 ...): those of the
// page it is on show and the rest are hidden; a press goes to the next page, after the last back
// to the first. A label target shows the text of the page it is on, one per page in
// data-liquid-glass-sweep-labels (JSON); a glass button's label takes it in its text part, so the
// button changes it letter by letter. Before anything turns the controller dispatches
// community--liquid-glass-sweep:change (detail: page, control); a listener that turns the page
// itself cancels it. It runs inside the view transition: the new page must be there when it
// returns.
//
// The turn is the core's sweepPage (glass_sweep.js), loaded at connect where it can play (WebGL2
// and view transitions). With neither, under reduced motion, or with a turn already playing,
// it plays nothing and the page just turns. What was pressed takes no second press until the
// turn is over. choose (with a from, colors or index param, or an <input type="color">) changes
// the side and the colours, and choice targets, color inputs and a call target show them.
//
// Ported from glass-sweep.ts of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: its docs' "Choose a side and four colours, then
// play it" calls sweepPage({ ...sweepFrom(button, from), colors, work, change }) as this does.
import { Controller } from "@hotwired/stimulus"

const SWEEP = "controllers/community/liquid_glass_liquid_glass/glass_sweep"
const SIDES = ["top", "bottom", "left", "right", "center"]
/** What the colour inputs show while the kit's palette is on: its own colours, near enough. */
const KIT = ["#35d6f2", "#2f7dff", "#5a4bff", "#9a4dff"]

export default class extends Controller {
  static targets = ["page", "label", "choice", "color", "call"]

  static values = {
    // Where the wave comes from: top, bottom, left, right, or center (a ring out from under the control).
    from: { type: String, default: "top" },
    // Four colours (hex), from the back of the wave to its front; empty is the kit's palette.
    colors: { type: Array, default: [] },
    // The page shown, from 1.
    page: { type: Number, default: 1 }
  }

  /** The core's sweep module, a promise of it or of null where nothing can play. */
  #sweep = null
  /** A press is turning the page: a second one does nothing until the page has turned. */
  #turning = false
  /** The text each label was given last. */
  #written = new WeakMap()

  connect() {
    const can = typeof document.startViewTransition === "function" && typeof WebGL2RenderingContext !== "undefined"
    this.#sweep = can ? import(SWEEP).catch(() => null) : Promise.resolve(null)
    this.#reflect()
  }

  disconnect() {
    this.#turning = false
  }

  /** A host (or a morph) that sets the page, the side or the colours is shown at once. */
  pageValueChanged() {
    this.#reflect()
  }

  fromValueChanged() {
    this.#reflect()
  }

  colorsValueChanged() {
    this.#reflect()
  }

  /** Turns the page behind the wave, from the control that was pressed. */
  async play(event) {
    const control = event.currentTarget
    const link = control.closest("a[href]")
    // A press meant for another tab or window is the browser's.
    if (link && (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button > 0)) return
    event.preventDefault()
    if (this.#turning) return
    this.#turning = true
    const work = Promise.resolve()
    const change = () => this.#turn(control, link)
    const sweep = await this.#sweep
    const from = SIDES.includes(this.fromValue) ? this.fromValue : "top"
    const colors = this.colorsValue.length ? this.colorsValue : null
    if (!sweep?.sweepPage({ ...sweep.sweepFrom(control, from), colors, work, change })) work.then(change)
  }

  /** The side and the colours: from a from or colors param, or one colour of an input's (its index param). */
  choose(event) {
    const { from, colors, index } = event.params
    const next = { from: this.fromValue, colors: this.colorsValue }
    if (typeof from === "string" && SIDES.includes(from)) next.from = from
    if (colors !== undefined) next.colors = Array.isArray(colors) ? colors : []
    if (typeof index === "number" && event.target instanceof HTMLInputElement) {
      const shown = this.colorsValue.length ? [...this.colorsValue] : [...KIT]
      shown[index] = event.target.value
      next.colors = shown
    }
    this.fromValue = next.from
    this.colorsValue = next.colors
    this.#reflect()
  }

  /** The page turns: inside the view transition when the wave plays, at once when it does not. */
  #turn(control, link) {
    this.#turning = false
    const page = this.#next()
    const asked = this.dispatch("change", { detail: { page, control } })
    if (asked.defaultPrevented) return
    if (link) return this.#visit(link)
    this.pageValue = page
    this.#reflect()
  }

  /** The page after this one, after the last the first. */
  #next() {
    const pages = Math.max(1, ...this.pageTargets.map((page) => Number(page.getAttribute("data-liquid-glass-sweep-page")) || 1),
      ...this.labelTargets.map((label) => this.#labels(label).length))
    return (this.pageValue % pages) + 1
  }

  /** A link's own visit: resolves once Turbo has rendered the new page, so the wave runs over it. */
  #visit(link) {
    const turbo = window.Turbo
    if (typeof turbo?.visit !== "function") {
      window.location.assign(link.href)
      return
    }
    return new Promise((done) => {
      document.addEventListener("turbo:render", () => done(), { once: true })
      turbo.visit(link.href, { action: link.getAttribute("data-turbo-action") || "advance" })
    })
  }

  #labels(label) {
    try {
      const labels = JSON.parse(label.getAttribute("data-liquid-glass-sweep-labels") || "[]")
      return Array.isArray(labels) ? labels.map(String) : []
    } catch {
      return []
    }
  }

  /** Shows the page, the labels, the chosen side and set, the colours and the call; writes only what changed. */
  #reflect() {
    const page = this.pageValue
    for (const target of this.pageTargets) {
      const hidden = (Number(target.getAttribute("data-liquid-glass-sweep-page")) || 1) !== page
      if (target.hidden !== hidden) target.hidden = hidden
    }
    for (const label of this.labelTargets) {
      const labels = this.#labels(label)
      if (!labels.length) continue
      const text = labels[(page - 1) % labels.length]
      const into = label.querySelector('[data-slot$="-text"]') ?? label
      // (Read from what was written last: a glass button's text part holds its letters and a
      // copy for screen readers once it has changed, never the plain text.)
      if ((this.#written.get(into) ?? into.textContent) !== text) into.textContent = text
      this.#written.set(into, text)
    }
    const colors = this.colorsValue
    const chosen = JSON.stringify(colors)
    const name = (key) => `data-${this.identifier}-${key}-param`
    for (const choice of this.choiceTargets) {
      let on = null
      if (choice.hasAttribute(name("from"))) on = choice.getAttribute(name("from")) === this.fromValue
      if (choice.hasAttribute(name("colors"))) on = this.#same(choice.getAttribute(name("colors")), chosen)
      if (on !== null && choice.getAttribute("aria-pressed") !== String(on)) choice.setAttribute("aria-pressed", String(on))
    }
    const shown = colors.length ? colors : KIT
    this.colorTargets.forEach((input, i) => {
      const color = shown[i % shown.length]
      if (input.value !== color) input.value = color
    })
    if (this.hasCallTarget) {
      const list = colors.length ? `['${colors.join("', '")}']` : "null"
      const call = `sweepPage({ ...sweepFrom(button, '${this.fromValue}'), colors: ${list}, work, change })`
      if (this.callTarget.textContent !== call) this.callTarget.textContent = call
    }
  }

  /** Whether a choice's colours (JSON, null for the kit's) are the ones chosen. */
  #same(json, chosen) {
    try {
      const colors = JSON.parse(json)
      return JSON.stringify(Array.isArray(colors) ? colors : []) === chosen
    } catch {
      return false
    }
  }
}
