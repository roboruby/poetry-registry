// The documentation catalog's browser work: a card's click shows its demo
// toast. The server writes one <template> for each card holding the toast's
// words; a click stamps that template into the page's toaster, and a second
// click on the same card replaces the first toast, as the original's
// uniqueID does. Nothing else changes in the browser: the banner's padding
// and its empty column follow the block's own width in the stylesheet.
//
// Adapted from Astryx's template-documentation (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String }

  /** A card's click: its toast, replacing the same card's earlier one. */
  open(event) {
    const key = event.currentTarget.dataset.astryxTemplateDocumentationKey
    if (!key) return

    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-documentation-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
