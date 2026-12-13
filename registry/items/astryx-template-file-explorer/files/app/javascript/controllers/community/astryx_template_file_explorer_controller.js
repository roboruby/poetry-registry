// The file explorer's browser work, nothing the server owns. The server
// draws every folder's column and every file's details, each hidden until
// the path shows it, in the state of the path chosen at load.
//
// - A row sets the path to its own: the path to its column, then itself.
//   The columns of the folders on the path show and the others hide, the
//   rows on the path are marked, each shown column keeps its end rule
//   unless it is the last with no file chosen, and a chosen file's
//   details show after the columns.
// - Go back drops the path's last entry, and is disabled at the top.
// - The toolbar names the current folder: the chosen folder, the chosen
//   file's folder, or the top.
// - A view other than the column view stamps its demo toast and the
//   switch stays on the column view, as do the toolbar's actions their
//   toasts, one of each kind at a time.
// - A Turbo morph puts the server's markup back, so the path is drawn
//   again after one.
//
// Adapted from Astryx's template-file-explorer (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-file-explorer"
const COLUMN = `${DATA}-column`
const DETAIL = `${DATA}-detail`
const PATH = `${DATA}-path`
const RULED = `${DATA}-ruled`
const VIEWS = `${DATA}-views`
const TOAST_KEY = `${DATA}-toast-key`
const ACTION = '[data-slot="astryx-component-item-action"]'
const SEGMENT = '[data-slot="toggle-group-item"]'
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static targets = ["back", "folder"]
  static values = {
    id: String,
    path: Array,
    home: { type: String, default: "Home" },
    entries: Object
  }

  #path = []
  #morphQueued = false

  /** Reads the path chosen at load and draws it. */
  connect() {
    this.#path = this.pathValue.map(String)
    this.#render()
  }

  /**
   * A row: the path becomes the row's own.
   *
   * @param {Event} event
   */
  open(event) {
    const row = event.currentTarget.closest(`[${PATH}]`)
    const path = row ? parsePath(row.getAttribute(PATH)) : null
    if (!path) return

    this.#path = path
    this.#render()
  }

  /** Go back: the path loses its last entry. */
  back() {
    if (this.#path.length === 0) return

    this.#path = this.#path.slice(0, -1)
    this.#render()
  }

  /**
   * A press on a view of the switch, heard before the switch hears it: a
   * view other than the chosen one shows its demo toast and the switch
   * keeps its choice. Arrow keys reach here too, through the press the
   * switch gives the segment they move to.
   *
   * @param {MouseEvent} event
   */
  view(event) {
    const segment = event.target instanceof Element ? event.target.closest(SEGMENT) : null
    if (!segment || !segment.closest(`[${VIEWS}]`)) return
    if (segment.hasAttribute("data-pressed") || segment.hasAttribute("data-disabled")) return

    event.stopPropagation()
    event.preventDefault()
    this.#toast(`view-${segment.dataset.value}`)
  }

  /**
   * A toolbar action: its demo toast.
   *
   * @param {Event} event
   */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplateFileExplorerToast
    if (key) this.#toast(key)
  }

  /** A morph put the server's markup back: the path is drawn again once it has finished. */
  morphed() {
    if (this.#morphQueued) return

    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      this.#render()
    })
  }

  // --- internals ----------------------------------------------------------

  /** Shows what the path shows, writing only what changes. */
  #render() {
    const path = this.#path
    const onPath = (ids) => ids.length <= path.length && ids.every((id, index) => path[index] === id)
    const last = this.entriesValue[path[path.length - 1]]
    const file = last != null && last.folder === false

    const columns = Array.from(this.element.querySelectorAll(`[${COLUMN}]`))
    const shown = columns.filter((column) => onPath(parsePath(column.getAttribute(COLUMN)) ?? [null]))
    for (const column of columns) {
      const visible = shown.includes(column)
      toggle(column, "hidden", !visible, "")
      toggle(column, RULED, visible && (file || column !== shown[shown.length - 1]), "")
    }

    for (const row of this.element.querySelectorAll(`[${PATH}]`)) {
      const selected = onPath(parsePath(row.getAttribute(PATH)) ?? [null])
      toggle(row, "data-selected", selected, "true")
      const action = row.querySelector(ACTION)
      if (action) toggle(action, "aria-current", selected, "true")
    }

    for (const detail of this.element.querySelectorAll(`[${DETAIL}]`)) {
      const ids = parsePath(detail.getAttribute(DETAIL)) ?? [null]
      toggle(detail, "hidden", !(file && ids.length === path.length && onPath(ids)), "")
    }

    this.backTargets.forEach((button) => toggle(button, "aria-disabled", path.length === 0, "true"))
    const name = this.#folderName()
    this.folderTargets.forEach((element) => {
      if (element.textContent !== name) element.textContent = name
    })
  }

  /**
   * The folder the toolbar names: the top with nothing chosen, the chosen
   * folder, or the folder of the chosen file.
   *
   * @returns {string}
   */
  #folderName() {
    const path = this.#path
    if (path.length === 0) return this.homeValue

    const last = this.entriesValue[path[path.length - 1]]
    if (last?.folder) return last.name
    if (path.length >= 2) return this.entriesValue[path[path.length - 2]]?.name ?? this.homeValue
    return this.homeValue
  }

  /**
   * One toast of each kind at a time: a second press replaces the first,
   * as the original's uniqueID does.
   *
   * @param {string} key
   */
  #toast(key) {
    const template = document.getElementById(`${this.idValue}-toast-${key}`)
    if (!template) return

    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${TOAST_KEY}="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }
}

/**
 * A path written as a JSON list of ids, or null when it is not one.
 *
 * @param {string | null} text
 * @returns {string[] | null}
 */
function parsePath(text) {
  try {
    const value = JSON.parse(text ?? "")
    return Array.isArray(value) ? value.map(String) : null
  } catch {
    return null
  }
}

/**
 * Sets an attribute to a value or removes it, only when that changes it.
 * An empty value is a flag: any value it already has is kept.
 *
 * @param {Element} element
 * @param {string} name
 * @param {boolean} on
 * @param {string} value
 */
function toggle(element, name, on, value) {
  if (on) {
    const held = value === "" ? element.hasAttribute(name) : element.getAttribute(name) === value
    if (!held) element.setAttribute(name, value)
  } else if (element.hasAttribute(name)) {
    element.removeAttribute(name)
  }
}
