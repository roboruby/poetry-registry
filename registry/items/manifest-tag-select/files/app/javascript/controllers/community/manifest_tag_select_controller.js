// The tag select's selection: a tag click toggles it (one at a time in
// single mode, any number in multiple). Clear empties the selection;
// Validate is enabled while something is chosen, shows the count and
// dispatches community--manifest-tag-select:submit with { selected }, the
// chosen tag ids.
//
// Adapted from manifest-ui's tag-select (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tag", "clear", "validate"]
  static values = { multiple: Boolean, label: String }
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
    const tag = event.currentTarget
    const was = tag.dataset.selected === "true"
    if (!this.multipleValue) this.#chosen().forEach((t) => this.#set(t, false))
    this.#set(tag, !was)
    this.#reflect()
  }

  clear() {
    this.#chosen().forEach((t) => this.#set(t, false))
    this.#reflect()
  }

  submit(event) {
    event.preventDefault()
    const selected = this.#chosen().map((t) => t.dataset.id)
    if (selected.length === 0) return
    this.dispatch("submit", { detail: { selected } })
  }

  #chosen() {
    return this.tagTargets.filter((t) => t.dataset.selected === "true")
  }

  #set(tag, on) {
    tag.dataset.selected = String(on)
    tag.setAttribute("aria-pressed", String(on))
  }

  #reflect() {
    const count = this.#chosen().length
    if (this.hasClearTarget) {
      this.clearTarget.hidden = count === 0
      const n = this.clearTarget.querySelector("[data-count]")
      if (n) n.textContent = String(count)
    }
    if (this.hasValidateTarget) {
      this.validateTarget.disabled = count === 0
      const text = count > 0 ? `${this.labelValue} (${count})` : this.labelValue
      const node = this.validateTarget.querySelector("span") || this.validateTarget
      if (node.children.length === 0) node.textContent = text
    }
  }
}
