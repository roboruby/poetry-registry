// SVG shapes animated: a shape that draws its outline when it scrolls
// into view. The server renders the SVG drawn, so without JavaScript it is
// simply there. On connect, when motion is allowed, this arms it
// (data-draw="armed": every outline undrawn, the centre dot of the Sri
// Yantra hidden) and gives each element its place in the order and its
// duration as custom properties; when a quarter of the SVG is on screen it
// sets data-draw="drawn" once and the item's stylesheet draws each element
// over its duration, 9 ms after the one before it. One IntersectionObserver
// watches the whole SVG (the original watches each element).
//
// Replay: a click on anything marked data-cult-ui-svg-shapes-animated-replay,
// anywhere on the page, arms every shape again. A shape out of view draws
// when it next comes into view, as a remounted one does in the original.
// Each shape dispatches community--cult-ui-svg-shapes-animated:replay on
// itself when it re-arms.
//
// Reduced motion (the visitor's setting, or data-motion on <html>, as
// Poetry's motion policy reads it) leaves the shape drawn
// (data-draw="still"); the setting is followed while the page is open.
//
// Adapted from cult-ui's svg-shapes-animated (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const REPLAY = "data-cult-ui-svg-shapes-animated-replay"
const REPLAY_EVENT = "community--cult-ui-svg-shapes-animated:replay"
const PROPERTY = "--community-cult-ui-svg-shapes-animated"
// Each element starts this long after the one before it (the original's 0.009 s).
const STEP_MS = 9
// The original draws once a quarter of the shape is on screen.
const THRESHOLD = 0.25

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

export default class extends Controller {
  #stopWatching = null

  connect() {
    const scope = scopeOf(this)
    scope.listen(document, "click", (event) => {
      if (event.target instanceof Element && event.target.closest(`[${REPLAY}]`)) this.replay()
    })
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#follow())
    const page = new MutationObserver(() => this.#follow())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
    scope.defer(() => page.disconnect())
    scope.defer(() => this.#unwatch())
    this.#follow()
  }

  disconnect() {
    teardown(this)
  }

  /** Arms the shape again, so it draws when it is next on screen. */
  replay() {
    if (reducedMotion()) return
    this.#arm()
    this.element.dispatchEvent(new CustomEvent(REPLAY_EVENT, { bubbles: true }))
  }

  // Motion allowed arms a shape that is not yet armed or drawn; reduced
  // motion draws it at once.
  #follow() {
    if (reducedMotion()) {
      this.#unwatch()
      this.element.dataset.draw = "still"
    } else if (!this.element.dataset.draw || this.element.dataset.draw === "still") {
      this.#arm()
    }
  }

  #arm() {
    this.#unwatch()
    for (const element of this.element.querySelectorAll("[data-draw-el]")) {
      element.style.setProperty(`${PROPERTY}-delay`, `${Number(element.dataset.index) * STEP_MS}ms`)
      if (element.dataset.duration) element.style.setProperty(`${PROPERTY}-duration`, `${element.dataset.duration}s`)
    }
    this.element.dataset.draw = "armed"
    getComputedStyle(this.element).strokeDasharray
    this.#stopWatching = useInView(this, this.element, (inView) => {
      if (!inView) return
      this.element.dataset.draw = "drawn"
    }, { threshold: THRESHOLD, once: true })
  }

  #unwatch() {
    this.#stopWatching?.()
    this.#stopWatching = null
  }
}
