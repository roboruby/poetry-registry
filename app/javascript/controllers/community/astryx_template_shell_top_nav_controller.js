// The top nav's browser work: the end buttons stamp their demo toasts, one
// of each kind at a time.
//
// Adapted from Astryx's template-shell-top-nav (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const ATTR = "data-astryx-template-shell-top-nav"
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String }

  /** A click in the block: a button carrying a toast key stamps its toast. */
  command(event) {
    const control = event.target.closest?.(`[${ATTR}-toast]`)
    if (!control || !this.element.contains(control)) return

    this.#toast(control.getAttribute(`${ATTR}-toast`))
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
