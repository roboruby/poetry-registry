// The settings page's one browser job: the demo toasts. The server
// renders everything else (the navigation twice, one copy hidden by the
// block's container query). A press on a navigation entry or a Save shows
// the toast its data-astryx-template-settings-toast names, one of each
// kind at a time: a second press replaces the first. The tab list is
// controlled, so a press leaves the current page selected on its own.
//
// Adapted from Astryx's template-settings (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const MARK = "data-astryx-template-settings"
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String }

  /** A press anywhere in the block: a toast entry shows its toast. */
  press(event) {
    const target = event.target instanceof Element ? event.target : null
    const entry = target?.closest(`[${MARK}-toast]`)
    if (entry) this.#toast(entry.getAttribute(`${MARK}-toast`))
  }

  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${MARK}-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
