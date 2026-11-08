// The issue report form's one piece of local state: the Subcategory
// select follows the Category. Each category has its own server-rendered
// subcategory select; this shows the one for the picked category, enables
// it (a disabled select posts nothing), points the field's label at it,
// and clears it when the category changes. The other selects stay hidden
// and disabled; with no category the "Pick category" stand-in shows.
//
// Adapted from Manifest UI's issue-report-form (MIT, Copyright (c) 2026
// MNFST, Inc), https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"

const PANE = "[data-slot=manifest-issue-report-form-subcategory]"
const CATEGORY = "[data-issue-report-category]"

export default class extends Controller {
  #shown = null

  connect() {
    this.#sync(false)
  }

  // A select committed (category or any other), or a morph put the
  // server's markup back: re-derive which subcategory select shows.
  change(event) {
    if (event?.type === "poetry:select:change" && !event.target.closest?.(CATEGORY)) return
    this.#sync(event?.type === "poetry:select:change")
  }

  #sync(reset) {
    const category = this.element.querySelector(`${CATEGORY} [data-slot=select-native]`)?.value ?? ""
    let active = null
    for (const pane of this.element.querySelectorAll(PANE)) {
      const on = pane.dataset.category === category
      if (on) active = pane
      pane.hidden = !on
      const real = pane.dataset.category !== ""
      for (const control of pane.querySelectorAll("[data-slot=select-trigger], [data-slot=select-native]")) {
        control.disabled = !(on && real)
      }
    }
    if (!active) return this.#showStandIn()
    const trigger = active.querySelector("[data-slot=select-trigger]")
    const label = active.closest("[data-slot=field]")?.querySelector("[data-slot=field-label]")
    if (label && trigger?.id) label.htmlFor = trigger.id
    if (reset && this.#shown !== category) this.#select(active)?.setValue("")
    this.#shown = category
  }

  // A category with no pane (renamed on the server): show the stand-in.
  #showStandIn() {
    const standIn = this.element.querySelector(`${PANE}[data-category=""]`)
    if (standIn) standIn.hidden = false
  }

  #select(pane) {
    const root = pane.querySelector("[data-slot=select]")
    return root ? this.application.getControllerForElementAndIdentifier(root, "poetry--core--select") : null
  }
}
