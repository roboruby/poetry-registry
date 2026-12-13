// The two-column form block's browser work: the reason chips and the check.
//
// - A reason chip chooses its reason (blue, aria-pressed, posted through
//   one hidden field); a second press on it clears the choice, and
//   choosing another moves it.
// - Let's connect marks the form submitted and checks it: every required
//   field left empty shows its error. From then on every change checks
//   again, so an error clears as its field is filled and returns if it is
//   emptied. A form with errors does not post, and while the block has no
//   address (demo), Let's connect only checks and never posts, as the
//   original's does.
//
// Each required field takes the field's status seam (live_status: true):
// a check writes the field's status and message values on its root, and
// the field draws the error itself (its edge, glyph, message,
// aria-invalid and aria-describedby) or takes it away. The input, its
// text and focus stay as they are, so typing never loses focus.
//
// Adapted from Astryx's template-form-two-column (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOKEN = '[data-slot="astryx-component-token"]'
const FIELD = '[data-slot="field"]'
const STATUS_VALUE = "data-community--astryx-component-field-status-value"
const MESSAGE_VALUE = "data-community--astryx-component-field-message-value"

export default class extends Controller {
  static targets = ["check", "reason"]
  static values = { demo: Boolean, required: { type: String, default: "Required" } }

  #submitted = false
  #queued = false

  /**
   * Let's connect: checks the form, and holds the post back when it has
   * errors or no address.
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    this.#submitted = true
    if (!this.#check() || this.demoValue) event.preventDefault()
  }

  /** After the first submit, any change checks the form again, once the event is done. */
  refresh() {
    if (!this.#submitted || this.#queued) return

    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      this.#check()
    })
  }

  /**
   * A reason chip: chosen unless it already was, in which case the choice
   * is cleared. Only one reason is chosen at a time.
   *
   * @param {MouseEvent} event
   */
  toggleReason(event) {
    const chosen = event.currentTarget.closest(TOKEN)?.dataset.astryxTemplateFormTwoColumnReason
    if (chosen === undefined) return

    const next = this.reasonTarget.disabled || this.reasonTarget.value !== chosen ? chosen : ""
    this.reasonTarget.value = next
    this.reasonTarget.disabled = next === ""
    for (const token of this.element.querySelectorAll(TOKEN)) {
      const on = token.dataset.astryxTemplateFormTwoColumnReason === next
      token.dataset.color = on ? "blue" : "default"
      token.querySelector("button")?.setAttribute("aria-pressed", String(on))
    }
  }

  // Every required field: marks each, and answers whether all are filled.
  #check() {
    let valid = true
    for (const check of this.checkTargets) {
      const empty = (check.querySelector("[name]")?.value ?? "").trim() === ""
      this.#mark(check, empty)
      if (empty) valid = false
    }
    return valid
  }

  // The field's status and message values: its error while empty, none
  // once filled. Nothing is written that already holds.
  #mark(check, invalid) {
    const field = check.querySelector(FIELD)
    if (!field) return

    write(field, MESSAGE_VALUE, invalid ? this.requiredValue : "")
    write(field, STATUS_VALUE, invalid ? "error" : "")
  }
}

function write(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}
