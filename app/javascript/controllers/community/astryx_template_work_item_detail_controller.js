// The work item page's browser work, nothing the server owns. The header's
// Status, Priority, Assignee and Labels controls show their value in the
// details panel (the server wrote a copy of each value and the controller
// shows the chosen one). A subtask's box changes the count of done subtasks
// and the progress bar (one bar is drawn for every count, and the controller
// shows the right one). The details button hides and shows the panel, and
// its words follow. Comment is held until the box has text, posts the demo
// toast and empties the box; Add comment takes focus to the box. An
// attachment's Edit shows its demo toast, and its Delete asks first, in one
// alert dialog whose title names the attachment, then shows its demo toast.
// The demo buttons stamp their toasts from the block's templates, one of
// each kind at a time, so a second press replaces the first. A Turbo morph
// puts the server's markup back, so the panel's state is written again
// after one. Where the details sit (beside the content or under it) needs
// no script: the stylesheet reads the block's own width.
//
// Adapted from Astryx's template-work-item-detail (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-work-item-detail"
const DIALOG = "poetry--core--dialog"
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static targets = ["toggle", "post"]
  static values = {
    id: String,
    detailsLabels: Object,
    toasts: Object,
    deleteWords: Object,
    countWords: String,
    total: Number
  }

  // The attachment a closing menu asks about once it has closed, and the
  // one the open question is about.
  #asking = null
  #pending = null

  connect() {
    this.details = this.element.dataset.details === "closed" ? "closed" : "open"
    this.#showDetails(this.details === "open")
    this.#syncSubtasks()
    this.#syncComment()
  }

  /** Writes the details' state again after a Turbo morph put the server's back. */
  morphed(event) {
    if (event.target !== this.element) return

    this.#showDetails(this.details === "open")
    this.#syncSubtasks()
    this.#syncComment()
  }

  // -- the details panel -------------------------------------------------------

  /** The header's button: the panel goes, or comes back. */
  toggleDetails() {
    this.#showDetails(this.details !== "open")
  }

  #showDetails(open) {
    this.details = open ? "open" : "closed"
    if (this.element.dataset.details !== this.details) this.element.dataset.details = this.details
    const words = this.detailsLabelsValue[this.details]
    if (!words) return

    for (const label of this.element.querySelectorAll(`[${DATA}-toggle-label]`)) {
      if (label.textContent !== words) label.textContent = words
    }
  }

  // -- the header's fields -------------------------------------------------------

  /**
   * A header control changed (a selector's or the tokenizer's own event):
   * the details panel shows the new value.
   *
   * @param {CustomEvent} event
   */
  fieldChanged(event) {
    const field = event.target.closest?.(`[${DATA}-field]`)?.getAttribute(`${DATA}-field`)
    if (!field) return

    const value = event.detail?.value
    if (field === "labels") {
      const chosen = new Set(Array.isArray(value) ? value : [])
      for (const label of this.element.querySelectorAll(`[${DATA}-label]`)) {
        this.#hide(label, !chosen.has(label.getAttribute(`${DATA}-label`)))
      }
      return
    }

    // A value the selector holds that no copy has (cleared) shows the first, as the original's list does.
    const copies = [ ...this.element.querySelectorAll(`[${DATA}-when-${field}]`) ]
    const match = copies.find((copy) => copy.getAttribute(`${DATA}-when-${field}`) === value) ?? copies[0]
    for (const copy of copies) this.#hide(copy, copy !== match)
  }

  // -- the subtasks --------------------------------------------------------------

  /**
   * A box changed (Poetry's poetry:checkbox:change): a subtask's box moves
   * the count and the bar.
   *
   * @param {CustomEvent} event
   */
  checked(event) {
    if (!event.target.closest?.(`[${DATA}-subtask]`)) return

    this.#syncSubtasks()
  }

  #syncSubtasks() {
    const rows = [ ...this.element.querySelectorAll(`[${DATA}-subtask]`) ]
    const done = rows.filter((row) => row.querySelector('[role="checkbox"]')?.getAttribute("aria-checked") === "true").length
    const words = this.countWordsValue.replace("%{done}", done).replace("%{total}", this.totalValue)
    for (const count of this.element.querySelectorAll(`[${DATA}-count]`)) {
      if (count.textContent !== words) count.textContent = words
    }
    for (const bar of this.element.querySelectorAll(`[${DATA}-bar]`)) {
      this.#hide(bar, Number(bar.getAttribute(`${DATA}-bar`)) !== done)
    }
  }

  // -- the comment ---------------------------------------------------------------

  /** Typing in the comment box: Comment is held until there is text. */
  typed(event) {
    if (event.target === this.#comment()) this.#syncComment()
  }

  /** Add comment: scrolls the box to the middle, at once where motion is reduced, and takes focus there. */
  focusComment() {
    const field = this.#comment()
    if (!field) return

    field.scrollIntoView({ behavior: this.#reduced() ? "auto" : "smooth", block: "center" })
    field.focus({ preventScroll: true })
  }

  /** The page's motion setting: data-motion on <html> over the visitor's. */
  #reduced() {
    const setting = document.documentElement.dataset.motion
    return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
  }

  /** Cancel: the box is emptied. */
  cancelComment() {
    this.#clearComment()
  }

  /** Comment: the demo toast, and the box is emptied. */
  postComment() {
    const field = this.#comment()
    if (!field || field.value.trim().length === 0) return

    this.#toast("comment")
    this.#clearComment()
  }

  #comment() {
    return this.element.querySelector("textarea")
  }

  #clearComment() {
    const field = this.#comment()
    if (!field) return

    field.value = ""
    // The text area's own controller counts and reports from this event.
    field.dispatchEvent(new Event("input", { bubbles: true }))
    this.#syncComment()
  }

  #syncComment() {
    if (!this.hasPostTarget) return

    const empty = (this.#comment()?.value ?? "").trim().length === 0
    const button = this.postTarget
    if (button.disabled !== empty) button.disabled = empty
    if (empty && button.getAttribute("aria-disabled") !== "true") button.setAttribute("aria-disabled", "true")
    if (!empty && button.hasAttribute("aria-disabled")) button.removeAttribute("aria-disabled")
  }

  // -- the attachments' menus ----------------------------------------------------

  /**
   * An attachment's menu row was chosen (Poetry's poetry:menu:select): Edit
   * shows its toast now; Delete is asked once the menu has closed.
   *
   * @param {CustomEvent} event
   */
  choose(event) {
    const item = event.detail?.item
    if (!(item instanceof Element)) return

    const act = item.getAttribute(`${DATA}-act`)
    const attachment = item.getAttribute(`${DATA}-attachment`)
    if (!act || !attachment) return

    if (act === "edit") this.#toast(`edit-${attachment}`)
    if (act === "delete") this.#asking = { attachment, title: item.getAttribute(`${DATA}-title`) }
  }

  /** A menu closed: a Delete chosen from it is asked now, with focus back on its button. */
  closed() {
    const asking = this.#asking
    this.#asking = null
    // A frame later, once the menu has handed focus back to its button, so the question returns it there.
    if (asking) requestAnimationFrame(() => this.#ask(asking))
  }

  #ask(asking) {
    const dialog = this.element.querySelector(`[${DATA}-dialog]`)
    const controller = dialog && this.application.getControllerForElementAndIdentifier(dialog, DIALOG)
    if (!controller) return

    const heading = dialog.querySelector('[data-slot="alert-dialog-title"]')
    const title = this.deleteWordsValue.title.replace("%{title}", asking.title)
    if (heading && heading.textContent !== title) heading.textContent = title
    this.#pending = asking
    controller.open()
  }

  /**
   * The question's Delete (the dialog closes itself): the demo toast.
   *
   * @param {Event} event
   */
  confirm(event) {
    if (!event.target.closest?.(`[${DATA}-confirm]`)) return

    const asked = this.#pending
    this.#pending = null
    if (asked) this.#toast(`delete-${asked.attachment}`)
  }

  // -- toasts --------------------------------------------------------------------

  /** A demo button's toast. */
  toast(event) {
    const key = event.currentTarget.getAttribute(`${DATA}-toast`)
    if (key) this.#toast(key)
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    if (!(key in this.toastsValue)) return

    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${DATA}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }

  #hide(element, hidden) {
    if (element.hidden !== hidden) element.hidden = hidden
  }
}
