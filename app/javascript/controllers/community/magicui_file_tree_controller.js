// The file tree's selection, keys and collapse button. A click on a row
// (a file, or a folder, whose Collapsible opens or closes it on the same
// click) moves the tint and aria-current to that row and dispatches
// community--magicui-file-tree:select with the row's id as detail.value.
// A Turbo morph puts the server's selection back, so the controller
// re-applies its own after one.
//
// ArrowDown and ArrowUp move focus between the folder rows of one level,
// round from the last to the first, Home and End to its first and last,
// skipping a folder that cannot be selected, as the original's accordion
// does; a file row takes no arrow. The collapse button closes every open
// folder, or opens every folder marked expandable when none is open.
//
// Adapted from magicui/file-tree (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"

const FOLDER = '[data-slot="magicui-file-tree-folder"]'
const FOLDER_ROW = ':scope > [data-slot="collapsible-trigger"]'
const STATE = "poetry--core--state"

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

  // The original's accordion keys: the folder rows of the focused one's
  // level, the disabled ones left out.
  travel(event) {
    if (!["ArrowDown", "ArrowUp", "Home", "End"].includes(event.key)) return
    const folder = event.target.closest(FOLDER)
    if (!folder || !this.element.contains(folder) || event.target !== folder.querySelector(FOLDER_ROW)) return

    const rows = Array.from(folder.parentElement.children)
      .filter((sibling) => sibling.matches(FOLDER))
      .map((sibling) => sibling.querySelector(FOLDER_ROW))
      .filter((row) => row && !row.disabled)
    const at = rows.indexOf(event.target)
    if (at === -1) return

    event.preventDefault()
    const last = rows.length - 1
    const next = { ArrowDown: at === last ? 0 : at + 1, ArrowUp: at === 0 ? last : at - 1, Home: 0, End: last }[event.key]
    rows[next].focus()
  }

  // Closes every open folder; when none is open, opens the expandable ones.
  toggleAll() {
    const folders = Array.from(this.element.querySelectorAll(FOLDER))
    const open = folders.filter((folder) => folder.hasAttribute("data-open"))
    if (open.length) {
      open.forEach((folder) => this.#folder(folder)?.close())
    } else {
      folders.filter((folder) => folder.hasAttribute("data-expandable")).forEach((folder) => this.#folder(folder)?.open())
    }
  }

  #folder(element) {
    return this.application.getControllerForElementAndIdentifier(element, STATE)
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
