// The option list's selection: a pill click toggles it (one at a time in
// single mode, any number in multiple), Confirm is enabled while something
// is chosen and dispatches community--manifest-option-list:submit with
// { selected }, the chosen options' indexes and labels.
//
// Adapted from manifest-ui's option-list (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["pill", "confirm"]
  static values = { multiple: Boolean }
  static events = ["submit"]

  #reapply = () => this.#reflect()

  connect() {
    this.#reflect()
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
  }

  toggle(event) {
    const pill = event.currentTarget
    if (pill.disabled) return
    const was = pill.dataset.selected === "true"
    if (!this.multipleValue) this.#chosen().forEach((p) => this.#set(p, false))
    this.#set(pill, !was)
    this.#reflect()
  }

  submit(event) {
    event.preventDefault()
    const selected = this.#chosen().map((p) => ({ index: Number(p.dataset.index), label: p.querySelector("span")?.textContent ?? "" }))
    if (selected.length === 0) return
    this.dispatch("submit", { detail: { selected } })
  }

  #chosen() {
    return this.pillTargets.filter((p) => p.dataset.selected === "true")
  }

  #set(pill, on) {
    pill.dataset.selected = String(on)
    pill.setAttribute("aria-pressed", String(on))
  }

  #reflect() {
    if (this.hasConfirmTarget) this.confirmTarget.disabled = this.#chosen().length === 0
  }
}
