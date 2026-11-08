// The contact form's attachment: "Attach a file" opens the native file
// picker, a chosen file swaps the button for a chip with its name, and the
// chip's remove button clears the input and brings the button back. The
// native input is the form value, so the file posts with the form.
//
// Adapted from manifest's contact-form (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["file", "attach", "chip", "name"]

  #reapply = () => this.#reflect()

  connect() {
    this.#reflect()
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
  }

  pick() {
    if (this.hasFileTarget) this.fileTarget.click()
  }

  changed() {
    this.#reflect()
    if (this.#file() && this.hasChipTarget) this.chipTarget.querySelector("button")?.focus()
  }

  remove() {
    if (this.hasFileTarget) this.fileTarget.value = ""
    this.#reflect()
    if (this.hasAttachTarget) this.attachTarget.focus()
  }

  #file() {
    return this.hasFileTarget ? this.fileTarget.files?.[0] ?? null : null
  }

  #reflect() {
    const file = this.#file()
    if (this.hasNameTarget) {
      this.nameTarget.textContent = file ? file.name : ""
      this.nameTarget.title = file ? file.name : ""
    }
    if (this.hasChipTarget) this.chipTarget.hidden = !file
    if (this.hasAttachTarget) this.attachTarget.hidden = Boolean(file)
  }
}
