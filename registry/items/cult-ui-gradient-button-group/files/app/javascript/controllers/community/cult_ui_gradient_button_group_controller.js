// Gradient button group: the browser half. The server renders the selected
// button (aria-current="page"), and CSS draws its well, ring and settled
// face from that. A click on another button moves aria-current to it,
// slides its well and ring in from where the last one is drawn on a spring
// (stiffness 400, damping 30; from mid-slide when a click interrupts one),
// and dispatches change with the button's id. Under reduced motion (the
// visitor's setting, or data-motion="reduce" on <html> unless
// data-motion="full") the well lands at once. The toggle flips the .dark
// class on <html> through window.Poetry.colorScheme when
// poetry_color_scheme_script is in the layout, else into the same
// localStorage key; its sun, moon and name follow .dark in CSS. A morph
// puts the server's selection back, which is the server's word.
//
// Adapted from cult-ui's gradient-button-group (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

// The 400/30 spring as an easing over its 400 ms.
const SPRING = "linear(0, 0.047, 0.158, 0.298, 0.444, 0.581, 0.7, 0.798, 0.875, 0.933, 0.974, 1.001, 1.017, 1.025, 1.028, 1.028, 1.025, 1.021, 1.017, 1.013, 1.009, 1.006, 1.004, 1.002, 1)"
const SLIDE_MS = 400
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const STORAGE_KEY = "poetry-color-scheme"

export default class extends Controller {
  static targets = ["item", "indicator"]
  static events = ["change"]

  #slide = null

  disconnect() {
    this.#slide?.animation.cancel()
    this.#slide = null
  }

  // A button's click: select it, unless it is selected already.
  select(event) {
    const button = event.currentTarget
    const current = this.itemTargets.find((item) => item.getAttribute("aria-current") === "page")
    if (button === current) return

    const from = current ? this.#drawnAt(current) : null
    this.#slide?.animation.cancel()
    this.#slide = null
    current?.removeAttribute("aria-current")
    button.setAttribute("aria-current", "page")
    if (from && !this.#reduced()) this.#slideTo(button, from)
    this.dispatch("change", { detail: { id: button.value } })
  }

  // The toggle's click: the other scheme, stored where the layout reads it.
  toggleTheme() {
    const root = document.documentElement
    const theme = root.classList.contains("dark") ? "light" : "dark"
    const scheme = window.Poetry?.colorScheme
    if (scheme?.set) {
      scheme.set(theme)
    } else {
      root.classList.toggle("dark", theme === "dark")
      try { localStorage.setItem(STORAGE_KEY, theme) } catch {}
    }
  }

  /**
   * Where a button's indicator is drawn now, in the nav's own pixels (the
   * group's scale does not touch them): the button's place, plus what a
   * slide still running adds.
   */
  #drawnAt(button) {
    let x = button.offsetLeft
    let y = button.offsetTop
    const indicator = this.#indicatorOf(button)
    if (indicator && this.#slide?.indicator === indicator) {
      const [dx, dy] = getComputedStyle(indicator).translate.split(" ").map((part) => Number.parseFloat(part) || 0)
      x += dx || 0
      y += dy || 0
    }
    return { x, y }
  }

  /** Slides a button's indicator in from a place on the spring. */
  #slideTo(button, from) {
    const indicator = this.#indicatorOf(button)
    if (!indicator || typeof indicator.animate !== "function") return

    const dx = from.x - button.offsetLeft
    const dy = from.y - button.offsetTop
    if (!dx && !dy) return

    const animation = indicator.animate(
      [{ translate: `${dx}px ${dy}px` }, { translate: "0px 0px" }],
      { duration: SLIDE_MS, easing: SPRING }
    )
    const slide = { indicator, animation }
    this.#slide = slide
    animation.finished.then(() => { if (this.#slide === slide) this.#slide = null }).catch(() => {})
  }

  /** A button's own indicator. */
  #indicatorOf(button) {
    return this.indicatorTargets.find((indicator) => indicator.parentElement === button)
  }

  /** The page's motion setting: data-motion on <html> over the media query. */
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
  }
}
