// SwapLabel's width: measures the active layer, sets the box's width to
// it (the CSS transition eases between the two) and follows the layer's
// resizes. A change of the active value (a Turbo morph, or a host
// setting the data attribute) swaps the layers' in/out classes and
// re-measures; a morph's reset width is put back first so the box still
// eases from the old label to the new one.
//
// Adapted from @assistant-ui/elements-surfaces (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["layer"]
  static values = { active: Number, inClass: String, outClass: String }

  connect() {
    this.ready = true
    this.#show()
  }

  disconnect() {
    this.ready = false
    this.observer?.disconnect()
  }

  activeValueChanged() {
    if (this.ready) this.#show()
  }

  /** Before a morph rewrites the root, keep the width it had. */
  remember(event) {
    if (event.target === this.element) this.heldWidth = this.element.style.width
  }

  /** After a morph: back to the held width, then on to the active layer's. */
  morphed(event) {
    if (event.target !== this.element) return
    if (this.heldWidth) {
      this.element.style.width = this.heldWidth
      void this.element.offsetWidth
    }
    this.#show()
  }

  #show() {
    const active = this.activeValue
    const shown = this.#tokens(this.inClassValue)
    const hidden = this.#tokens(this.outClassValue)
    this.layerTargets.forEach((layer, index) => {
      const on = index === active
      layer.classList.remove(...(on ? hidden : shown))
      layer.classList.add(...(on ? shown : hidden))
      layer.setAttribute("aria-hidden", String(!on))
    })

    this.observer?.disconnect()
    const layer = this.layerTargets[active]
    if (!layer) return

    const measure = () => {
      this.element.style.width = `${Math.ceil(layer.getBoundingClientRect().width)}px`
    }
    measure()
    this.observer = new ResizeObserver(measure)
    this.observer.observe(layer)
  }

  #tokens(list) {
    return list.split(/\s+/).filter(Boolean)
  }
}
