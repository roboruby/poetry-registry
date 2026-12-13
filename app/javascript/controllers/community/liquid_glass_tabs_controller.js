// Liquid glass tabs: the selection of a segmented control slides as a lens of liquid glass. The
// server renders the control finished: a radiogroup whose selected option holds the resting pill
// (data-liquid-glass-highlight), with the lens's canvas (the lens target) as its first child.
// Poetry's radio group controller, on the same element, keeps the state: a click, an arrow key or
// the lens's drag checks an option and writes aria-checked on every option.
//
// This follows aria-checked whenever it changes (a click, a key, a drag, a morph): it moves the
// pill into the option now checked, as the original renders it there, and tells the lens, which
// leaves the old option, swells into clear glass that bends the labels it passes, and settles on
// the new one. The lens is the original's GlassLens, ported as glass_lens.js beside this
// controller over the liquid-glass-liquid-glass item's engine: it is imported only once a control
// connects in a browser with WebGL2, and without it the pill simply jumps. A pill rendered in a
// template (nothing selected on the server) is put in the first option checked.
//
// An option's button may command another element (commandfor, and a custom command such as
// --set with the button's value), which a click sends. An arrow key that moves the selection sends
// the newly selected option's custom command too, as a click on it would: the original tells the
// page of every change, by key as well. A Turbo morph puts the server's attributes back (the
// canvas loses the size the lens gave it): the pill is placed again and the lens mounted again.
//
// Ported from glass-tabs.tsx and glass-lens.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal
// Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass: GlassLens's orientation prop is
// this controller's value.
import { Controller } from "@hotwired/stimulus"

const LENS = "controllers/community/liquid_glass_tabs/glass_lens"
const OPTION = '[role="radio"], [role="tab"]'
const CHECKED = '[role="radio"][aria-checked="true"], [role="tab"][aria-selected="true"]'
const HIGHLIGHT = "[data-liquid-glass-highlight]"

export default class extends Controller {
  static targets = ["lens", "spare"]

  static values = {
    // The lens's drag axis: horizontal or vertical.
    orientation: { type: String, default: "horizontal" }
  }

  #lens = null
  #mounting = 0
  #watch = null
  #morphing = false
  #connected = false

  connect() {
    this.#watch = new MutationObserver(() => this.#follow())
    this.#watch.observe(this.element, { subtree: true, attributes: true, attributeFilter: ["aria-checked", "aria-selected"] })
    this.#place()
    this.#connected = true
    this.#mount()
  }

  disconnect() {
    this.#connected = false
    this.#watch?.disconnect()
    this.#watch = null
    this.#unmount()
  }

  orientationValueChanged() {
    if (this.#connected) this.#remount()
  }

  /**
   * The roving focus's entry (an arrow key moved to an option): once the radio group has checked
   * it, its custom command goes out as a click on it would send it.
   *
   * @param {CustomEvent} event - detail.item is the option entered
   */
  entered(event) {
    const item = event.detail?.item
    if (!(item instanceof Element)) return
    queueMicrotask(() => {
      if (item.matches(CHECKED)) this.#command(item)
    })
  }

  /** A morph's burst of events, once: the pill placed again and the lens mounted again. */
  morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.element.isConnected) return
      this.#place()
      this.#remount()
    })
  }

  /** The checked option changed: the pill goes there and the lens slides after it. */
  #follow() {
    if (this.#place()) this.#lens?.sync(true)
  }

  /**
   * Puts the resting pill in the checked option, if it is elsewhere. Answers whether it moved.
   *
   * @returns {boolean}
   */
  #place() {
    const checked = [...this.element.querySelectorAll(OPTION)].find((option) => option.matches(CHECKED))
    if (!checked) return false
    let pill = this.element.querySelector(HIGHLIGHT)
    if (pill?.parentElement === checked) return false
    if (!pill) {
      const spare = this.hasSpareTarget ? this.spareTarget.content.querySelector(HIGHLIGHT) : null
      if (!spare) return false
      pill = spare.cloneNode(true)
    }
    checked.prepend(pill)
    return true
  }

  /**
   * Sends an option's custom command (--name) to the element its commandfor names, as the browser
   * does when the option is clicked.
   *
   * @param {Element} item
   */
  #command(item) {
    const command = item.getAttribute("command") ?? ""
    const target = item.commandForElement ?? document.getElementById(item.getAttribute("commandfor") ?? "")
    if (!command.startsWith("--") || !target || typeof CommandEvent !== "function") return
    target.dispatchEvent(new CommandEvent("command", { command, source: item, cancelable: true }))
  }

  /** Loads the lens and mounts it on the canvas, which stays the control's first child. */
  #mount() {
    if (!this.hasLensTarget || typeof WebGL2RenderingContext === "undefined") return
    const canvas = this.lensTarget
    if (canvas.parentElement !== this.element) this.element.prepend(canvas)
    const ticket = ++this.#mounting
    import(LENS)
      .then(({ mountGlassLens }) => {
        if (ticket !== this.#mounting || !this.element.isConnected) return
        this.#lens = mountGlassLens(canvas, { orientation: this.orientationValue === "vertical" ? "vertical" : "horizontal" })
      })
      .catch((error) => console.warn("Liquid glass lens unavailable", error))
  }

  /** Lets the lens go: its listeners, its view in the engine and the marks it left. */
  #unmount() {
    this.#mounting++
    this.#lens?.dispose()
    this.#lens = null
  }

  /** The lens again, as the original's effect runs again when its orientation changes. */
  #remount() {
    this.#unmount()
    this.#mount()
  }
}
