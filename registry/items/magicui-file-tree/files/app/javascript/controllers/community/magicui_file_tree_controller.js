// The file tree's selection: a click on a row (a file, or a folder,
// whose Collapsible opens or closes it on the same click) moves the
// tint and aria-current to that row and dispatches
// community--magicui-file-tree:select with the row's id as detail.value.
// A Turbo morph puts the server's selection back, so the controller
// re-applies its own after one.
//
// Adapted from magicui/file-tree (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.morphed = () => {
      if (this.pending) return
      this.pending = true
      queueMicrotask(() => {
        this.pending = false
        if (this.selected !== undefined) this.#reflect()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.morphed)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.morphed)
  }

  select(event) {
    const row = event.target.closest("[data-magicui-file-tree-row]")
    if (!row || !this.element.contains(row) || row.disabled) return

    this.selected = row.dataset.value
    this.#reflect()
    this.dispatch("select", { detail: { value: this.selected } })
  }

  #reflect() {
    for (const row of this.element.querySelectorAll("[data-magicui-file-tree-row]")) {
      const on = row.dataset.value === this.selected
      row.toggleAttribute("data-selected", on)
      if (on) row.setAttribute("aria-current", "true")
      else row.removeAttribute("aria-current")
    }
  }
}
