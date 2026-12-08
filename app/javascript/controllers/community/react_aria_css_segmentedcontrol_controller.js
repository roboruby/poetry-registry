// The selection pill's slide where CSS alone cannot carry it, for
// poetry_toggle_group under the react-aria-css-segmentedcontrol restyle. Put
// it on the element that carries react-aria-css-segmentedcontrol (or any
// element around the groups).
//
// The restyle anchors the pill (the group's ::after) to the pressed item,
// and a browser that transitions an anchored position slides it there by
// itself. A browser that does not (Firefox) moves it in one jump; this
// animates it from the item just left to the new one over 200ms instead.
// Nothing runs under reduced motion, or where the browser already moves it.
//
// Adapted from React Aria's css-segmentedcontrol (Apache-2.0, Copyright
// Adobe), https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const GROUP = '[data-slot="toggle-group"]'
const ITEM = '[data-slot="toggle-group-item"]'

export default class extends Controller {
  connect() {
    this.changes = new MutationObserver((records) => this.changed(records))
    this.changes.observe(this.element, {
      subtree: true, attributes: true, attributeOldValue: true, attributeFilter: ["data-pressed"]
    })
  }

  disconnect() {
    this.changes.disconnect()
  }

  changed(records) {
    const pressed = new Map()
    const released = new Map()
    for (const { target, oldValue } of records) {
      if (!target.matches(ITEM)) continue
      const now = target.hasAttribute("data-pressed")
      if (now === (oldValue !== null)) continue

      const group = target.closest(GROUP)
      if (now) pressed.set(group, target)
      else released.set(group, target)
    }
    if (this.reduced()) return

    for (const [group, to] of pressed) {
      const from = released.get(group)
      if (from) this.slide(group, from, to)
    }
  }

  // Animates the pill only when no transition of the browser's own carries it.
  slide(group, from, to) {
    if (!CSS.supports("anchor-name: --a") || getComputedStyle(group, "::after").content === "none") return
    const moving = group.getAnimations({ subtree: true }).some((animation) => animation.effect?.pseudoElement === "::after")
    if (moving) return

    const frame = (item) => ({
      left: `${item.offsetLeft}px`, top: `${item.offsetTop}px`,
      width: `${item.offsetWidth}px`, height: `${item.offsetHeight}px`
    })
    group.animate([ frame(from), frame(to) ], { duration: 200, easing: "ease", pseudoElement: "::after" })
  }

  reduced() {
    return document.documentElement.dataset.motion === "reduce" || matchMedia("(prefers-reduced-motion: reduce)").matches
  }
}
