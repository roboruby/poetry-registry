// The shell nav's browser work, nothing the server owns. A click in the
// search field opens the command palette, and so do Cmd+K and Ctrl+K on
// every platform, inside a field too: the controller sends the palette's
// own --open command to its root ("<id>-palette"), with the field (or what
// had focus) as the command's source, so focus comes back there when it
// closes; the palette closes itself on a choice. The search field holds no
// text of its own, as the original's empty, unchanging field does: a key
// typed there is taken back out. Run and Share stamp their demo toasts,
// one of each kind at a time.
//
// Adapted from Astryx's template-shell-nav (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ATTR = "data-astryx-template-shell-nav"
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String }

  connect() {
    scopeOf(this).listen(window, "keydown", (event) => this.#hotkey(event))
  }

  disconnect() {
    teardown(this)
  }

  /** A click in the block: the search field opens the palette, Run and Share toast. */
  press(event) {
    const control = event.target.closest?.(`[${ATTR}-search], [${ATTR}-toast]`)
    if (!control || !this.element.contains(control)) return

    if (control.hasAttribute(`${ATTR}-search`)) this.#openPalette(this.#searchField())
    else this.#toast(control.getAttribute(`${ATTR}-toast`))
  }

  /** A key typed in the search field: the field stays empty. */
  hold(event) {
    const field = this.#searchField()
    if (event.target === field && field.value !== "") field.value = ""
  }

  // Cmd+K or Ctrl+K, with no other modifier, wherever focus is.
  #hotkey(event) {
    if (event.defaultPrevented || event.isComposing) return
    if ((event.key ?? "").toLowerCase() !== "k" || !(event.metaKey || event.ctrlKey) || event.altKey || event.shiftKey) return

    event.preventDefault()
    const focused = document.activeElement
    this.#openPalette(focused instanceof HTMLElement && focused !== document.body ? focused : null)
  }

  // The palette's --open command, as a button with commandfor sends it.
  #openPalette(source) {
    const palette = document.getElementById(`${this.idValue}-palette`)
    if (!palette) return

    const init = { command: "--open", source, cancelable: true }
    const event = typeof CommandEvent === "function"
      ? new CommandEvent("command", init)
      : Object.assign(new Event("command", { cancelable: true }), { command: init.command, source })
    palette.dispatchEvent(event)
  }

  #searchField() {
    return document.getElementById(`${this.idValue}-search`)
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    if (!key) return
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${ATTR}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
