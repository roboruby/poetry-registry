// The settings page's one browser job: the demo toasts. The server
// renders everything else (the navigation twice, one copy hidden by the
// block's container query). A press on a navigation entry or a Save shows
// the toast its data-astryx-template-settings-toast names, one of each
// kind at a time: a second press replaces the first. The tab list moves
// its selection on a press, as a tab bar does; here the page is still the
// current one, so the controller puts the selection back on it.
//
// Adapted from Astryx's template-settings (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const MARK = "data-astryx-template-settings"
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String, current: String }

  /** A press anywhere in the block: a toast entry shows its toast. */
  press(event) {
    const target = event.target instanceof Element ? event.target : null
    const entry = target?.closest(`[${MARK}-toast]`)
    if (entry) this.#toast(entry.getAttribute(`${MARK}-toast`))
  }

  /** The tab list chose a tab: this page stays the current one, so its tab is marked again. */
  held(event) {
    if (event.detail?.value === this.currentValue) return

    this.element.querySelectorAll('.astryx-template-settings-tabs [data-slot="astryx-component-tab-list-tab"]').forEach((tab) => {
      const current = tab.dataset.value === this.currentValue
      if (current) {
        tab.setAttribute("data-selected", "true")
        tab.setAttribute("aria-current", "true")
        tab.setAttribute("tabindex", "0")
      } else {
        tab.removeAttribute("data-selected")
        tab.removeAttribute("aria-current")
        tab.setAttribute("tabindex", "-1")
      }
    })
  }

  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${MARK}-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
