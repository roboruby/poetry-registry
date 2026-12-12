// The dashboard block's browser work, nothing the server owns: Reload and
// each View more stamp their demo toast from the block's templates, one
// of each kind at a time, so a second press replaces the first, as the
// original's uniqueID does. The charts, tiles and tables are drawn by the
// server.
//
// Adapted from Astryx's template-dashboard (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String }

  /** A demo button: its toast. */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplateDashboardToast
    if (!key) return

    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-dashboard-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
