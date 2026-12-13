// The shell side nav's browser work, nothing the server owns. A
// conversation's options menu toasts its demo words (Pin, Rename,
// Archive), one toast of each kind for each conversation at a time.
// Delete asks first: once its menu has closed and handed focus back to the
// options button, the block's one confirmation opens with the
// conversation's name in its title, and its Delete toasts. Closing the
// confirmation, by either button or Escape, puts focus back on that
// options button.
//
// Adapted from Astryx's template-shell-side-nav (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const ATTR = "data-astryx-template-shell-side-nav"
const DIALOG = "poetry--core--dialog"
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String }

  #asking = null
  #timer = null

  disconnect() {
    clearTimeout(this.#timer)
    this.#asking = null
  }

  /**
   * A row of a conversation's options menu (Poetry's select, bridged home
   * from the open panel): its toast, or for Delete the confirmation once
   * the menu has closed.
   *
   * @param {CustomEvent} event - poetry:menu:select
   */
  choose(event) {
    const row = event.detail?.item
    const verb = row?.getAttribute(`${ATTR}-verb`)
    const label = row?.getAttribute(`${ATTR}-chat`)
    if (!verb || label == null) return

    if (row.hasAttribute(`${ATTR}-confirm`)) this.#asking = { label, trigger: this.#triggerOf(row) }
    else this.#toast(verb, label)
  }

  /**
   * A menu has closed: when Delete was chosen in it, the confirmation
   * opens after focus is back on the options button, so the dialog hands
   * focus back there when it closes.
   */
  settle() {
    const asking = this.#asking
    if (!asking) return

    this.#asking = null
    clearTimeout(this.#timer)
    this.#timer = setTimeout(() => this.#ask(asking), 0)
  }

  /**
   * A click in the block: the confirmation's Delete toasts.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const dialog = this.#dialogRoot()
    if (!dialog || !event.target.closest?.(`[${ATTR}-delete]`) || !dialog.contains(event.target)) return

    this.#toast("deleted", dialog.querySelector(`[${ATTR}-confirm-label]`)?.textContent ?? "")
  }

  // --- internals ------------------------------------------------------------

  #ask({ label, trigger }) {
    const root = this.#dialogRoot()
    const dialog = root && this.application.getControllerForElementAndIdentifier(root, DIALOG)
    if (!dialog) return

    root.querySelectorAll(`[${ATTR}-confirm-label]`).forEach((slot) => {
      if (slot.textContent !== label) slot.textContent = label
    })
    if (trigger?.isConnected && document.activeElement !== trigger) trigger.focus({ preventScroll: true })
    dialog.open()
  }

  // The options button whose menu holds the row: the trigger that names
  // the row's panel, wherever Poetry moved the panel.
  #triggerOf(row) {
    const panel = row.closest('[data-slot="dropdown-menu-content"]')
    return panel?.id ? document.querySelector(`[aria-controls="${CSS.escape(panel.id)}"]`) : null
  }

  #dialogRoot() {
    return this.element.querySelector(`[${ATTR}-dialog]`)
  }

  // One toast of each kind for each conversation at a time: a repeat
  // replaces the one before, as the original's uniqueID does. The
  // template's words get the conversation's name before it is stamped.
  #toast(verb, label) {
    const template = document.getElementById(`${this.idValue}-toast-${verb}`)
    const toast = template?.content.querySelector(`[${ATTR}-toast-key]`)
    if (!toast) return

    const key = `${this.idValue}-${verb}-${label}`
    document.querySelectorAll(`[${ATTR}-toast-key="${CSS.escape(key)}"]`).forEach((shown) => {
      this.application.getControllerForElementAndIdentifier(shown, TOAST)?.dismiss("replaced")
    })
    toast.setAttribute(`${ATTR}-toast-key`, key)
    toast.querySelectorAll(`[${ATTR}-toast-label]`).forEach((slot) => { slot.textContent = label })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }
}
