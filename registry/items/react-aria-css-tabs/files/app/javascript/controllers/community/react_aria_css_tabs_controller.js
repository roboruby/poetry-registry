// The original's two tab-change motions that CSS alone cannot finish, for
// poetry_tabs under the react-aria-css-tabs restyle. Put it on the element
// that carries react-aria-css-tabs (or any element around the tabs).
//
// - The panel cell's height eases from the old panel's height to the new
//   one's over 400ms, as the original's TabPanels does through its
//   --tab-panel-height. The restyle's own crossfade runs either way.
// - The selection bar slides by itself where the browser transitions an
//   anchored position. Where it does not, the bar jumps; this animates it
//   from the trigger just left to the new one over 200ms instead.
//
// Nothing runs under reduced motion. Poetry's tabs controller does the
// switching; this one only watches data-active and data-hidden change.
//
// Adapted from React Aria's css-tabs (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const TABS = '[data-slot="tabs"]'
const LIST = '[data-slot="tabs-list"]'
const TRIGGER = '[data-slot="tabs-trigger"]'
const PANEL = '[data-slot="tabs-content"]'

export default class extends Controller {
  connect() {
    this.heights = new WeakMap()
    this.sizes = new ResizeObserver((entries) => {
      for (const entry of entries) {
        const height = entry.borderBoxSize?.[0]?.blockSize ?? entry.target.getBoundingClientRect().height
        if (height > 0 && !entry.target.hasAttribute("data-hidden")) this.heights.set(entry.target, height)
      }
    })
    for (const panel of this.element.querySelectorAll(PANEL)) this.sizes.observe(panel)

    this.changes = new MutationObserver((records) => this.changed(records))
    this.changes.observe(this.element, {
      subtree: true, attributes: true, attributeOldValue: true, attributeFilter: ["data-active", "data-hidden"]
    })
  }

  disconnect() {
    this.changes.disconnect()
    this.sizes.disconnect()
  }

  changed(records) {
    const shown = new Map()
    const left = new Map()
    const panels = new Map()
    for (const { target, attributeName, oldValue } of records) {
      const now = target.hasAttribute(attributeName)
      const was = oldValue !== null
      if (now === was) continue

      if (attributeName === "data-active" && target.matches(TRIGGER)) {
        const list = target.closest(LIST)
        if (now) shown.set(list, target)
        else left.set(list, target)
      } else if (attributeName === "data-hidden" && target.matches(PANEL)) {
        this.sizes.observe(target)
        const tabs = target.closest(TABS)
        const pair = panels.get(tabs) ?? {}
        if (now) pair.from = target
        else pair.to = target
        panels.set(tabs, pair)
      }
    }
    if (this.reduced()) return

    for (const [list, to] of shown) {
      const from = left.get(list)
      if (from) this.slide(list, from, to)
    }
    for (const [tabs, { from, to }] of panels) {
      if (from && to) this.resize(tabs, from, to)
    }
  }

  // Animates the bar only when no transition of the browser's own carries it.
  slide(list, from, to) {
    if (!CSS.supports("anchor-name: --a") || getComputedStyle(list, "::after").content === "none") return
    const moving = list.getAnimations({ subtree: true }).some((animation) => animation.effect?.pseudoElement === "::after")
    if (moving) return

    const vertical = list.closest(TABS)?.dataset.orientation === "vertical"
    const frame = (trigger) => vertical
      ? { top: `${trigger.offsetTop}px`, height: `${trigger.offsetHeight}px` }
      : { left: `${trigger.offsetLeft}px`, width: `${trigger.offsetWidth}px` }
    list.animate([ frame(from), frame(to) ], { duration: 200, easing: "ease", pseudoElement: "::after" })
  }

  // Eases the panel cell from the old panel's height to the new one's; the
  // restyle clips the cell, so the taller panel never spills.
  resize(tabs, from, to) {
    const before = this.heights.get(from)
    const after = to.getBoundingClientRect().height
    if (!before || !after || Math.abs(before - after) < 1) return

    const vertical = tabs.dataset.orientation === "vertical"
    const rows = (height) => {
      if (!vertical) return `auto ${height}px`
      const list = tabs.querySelector(LIST)
      return `${Math.max(height, list ? list.getBoundingClientRect().height : 0)}px`
    }
    tabs.getAnimations().forEach((animation) => animation.cancel())
    tabs.animate([ { gridTemplateRows: rows(before) }, { gridTemplateRows: rows(after) } ], { duration: 400, easing: "ease" })
  }

  reduced() {
    return document.documentElement.dataset.motion === "reduce" || matchMedia("(prefers-reduced-motion: reduce)").matches
  }
}
