// The order detail block's browser work, nothing the server owns. The
// header's panel button hides and shows the side panel, and its name says
// what the next press does ("Hide panel" while it shows, "Show panel"
// while it is hidden), read from the words the server wrote. The demo
// buttons stamp their toasts from the block's templates, one of each kind
// at a time, so a second press replaces the first; Refund's confirmation
// shows its toast when its action is chosen. A Turbo morph puts the
// server's markup back, so the panel's state is written again after one.
// Where the order details sit (beside the content or under it) needs no
// script: the stylesheet reads the block's own width.
//
// Adapted from Astryx's template-detail-page (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOAST = "poetry--core--toast"

export default class extends Controller {
  static targets = ["toggle"]
  static values = { id: String, panelLabels: Object }

  connect() {
    this.panel = this.element.dataset.panel === "closed" ? "closed" : "open"
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#showPanel(this.panel === "open")
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  /** The header's panel button: the panel goes, or comes back. */
  togglePanel() {
    this.#showPanel(this.panel !== "open")
  }

  /** A demo button: its toast. */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplateDetailPageToast
    if (key) this.#toast(key)
  }

  /** A confirmation's action, chosen: its toast, as the dialog closes. */
  confirmed(event) {
    const action = event.target.closest?.("[data-slot='alert-dialog-action']")
    if (!action || !event.currentTarget.contains(action)) return

    const key = action.dataset.astryxTemplateDetailPageToast
    if (key) this.#toast(key)
  }

  #showPanel(open) {
    this.panel = open ? "open" : "closed"
    if (this.element.dataset.panel !== this.panel) this.element.dataset.panel = this.panel
    const label = this.panelLabelsValue[this.panel]
    if (!label || !this.hasToggleTarget) return
    if (this.toggleTarget.getAttribute("aria-label") !== label) this.toggleTarget.setAttribute("aria-label", label)
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-detail-page-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
