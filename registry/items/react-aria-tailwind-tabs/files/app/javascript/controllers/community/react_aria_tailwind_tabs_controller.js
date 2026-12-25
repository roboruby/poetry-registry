// The original's tab-change motion that CSS alone cannot finish, for
// poetry_tabs under the react-aria-tailwind-tabs restyle. Put it on the
// element that carries react-aria-tailwind-tabs (or any element around the
// tabs).
//
// - The tabs ease from the height they stand at to the height the new panel
//   gives them over 150ms, as the original's TabPanels does through its
//   --tab-panel-height. A change made mid-ease goes on from where the last
//   one had come to. The restyle's own cross-fade runs either way.
// - The pill slides by itself where the browser transitions an anchored
//   position. Where it does not, the pill jumps; this animates it from the
//   tab just left to the new one over 150ms instead.
//
// Nothing runs under reduced motion. Poetry's tabs controller does the
// switching; this one only watches data-active and data-hidden change, and
// writes nothing to the page.
//
// Adapted from React Aria's tailwind-tabs (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const TABS = '[data-slot="tabs"]'
const LIST = '[data-slot="tabs-list"]'
const TRIGGER = '[data-slot="tabs-trigger"]'
const PANEL = '[data-slot="tabs-content"]'
// Tailwind's default transition, which the original's pill and panels run on.
const TIMING = { duration: 150, easing: "cubic-bezier(0.4, 0, 0.2, 1)" }

// The height a tabs is laid out at, in the measure its height property takes.
const heightOf = (tabs) => parseFloat(getComputedStyle(tabs).height)

export default class extends Controller {
  #heights = new WeakMap()
  #eases = new WeakMap()
  #sizes
  #changes

  connect() {
    // Each tabs' height as it was last laid out, mid-ease included: where a
    // change starts from.
    this.#sizes = new ResizeObserver((entries) => {
      for (const { target } of entries) this.#heights.set(target, heightOf(target))
    })
    for (const tabs of this.element.querySelectorAll(TABS)) this.#sizes.observe(tabs)

    this.#changes = new MutationObserver((records) => this.#changed(records))
    this.#changes.observe(this.element, {
      subtree: true, attributes: true, attributeOldValue: true, attributeFilter: ["data-active", "data-hidden"]
    })
  }

  disconnect() {
    this.#changes.disconnect()
    this.#sizes.disconnect()
  }

  #changed(records) {
    const shown = new Map()
    const left = new Map()
    const swapped = new Set()
    for (const { target, attributeName, oldValue } of records) {
      const now = target.hasAttribute(attributeName)
      if (now === (oldValue !== null)) continue

      if (attributeName === "data-active" && target.matches(TRIGGER)) {
        (now ? shown : left).set(target.closest(LIST), target)
      } else if (attributeName === "data-hidden" && target.matches(PANEL)) {
        const tabs = target.closest(TABS)
        if (tabs) swapped.add(tabs)
      }
    }
    if (this.#reduced()) return

    for (const [list, to] of shown) {
      const from = left.get(list)
      if (list && from) this.#slide(list, from, to)
    }
    for (const tabs of swapped) this.#resize(tabs)
  }

  // Animates the pill only when no transition of the browser's own carries it.
  #slide(list, from, to) {
    if (!CSS.supports("anchor-name: --a") || getComputedStyle(list, "::after").content === "none") return
    const moving = list.getAnimations({ subtree: true }).some((animation) => animation.effect?.pseudoElement === "::after")
    if (moving) return

    const frame = (trigger) => ({
      left: `${trigger.offsetLeft}px`, top: `${trigger.offsetTop}px`,
      width: `${trigger.offsetWidth}px`, height: `${trigger.offsetHeight}px`
    })
    list.animate([ frame(from), frame(to) ], { ...TIMING, pseudoElement: "::after" })
  }

  // Eases the tabs from the height they stood at to the one the new panel
  // gives them; the restyle clips them, so the taller panel never spills.
  #resize(tabs) {
    const before = this.#heights.get(tabs)
    // A tabs that arrived after connect is watched from its first change on.
    if (before === undefined) this.#sizes.observe(tabs)
    this.#eases.get(tabs)?.cancel()
    const after = heightOf(tabs)
    if (!before || !after || Math.abs(before - after) < 1) return

    this.#eases.set(tabs, tabs.animate([ { height: `${before}px` }, { height: `${after}px` } ], TIMING))
  }

  #reduced() {
    return document.documentElement.dataset.motion === "reduce" || matchMedia("(prefers-reduced-motion: reduce)").matches
  }
}
