// The contact form block's browser work: the goal chips and the check.
//
// - A goal chip toggles between the neutral and the blue look, says so
//   with aria-pressed, and enables the hidden field that posts it.
// - Submit marks the form submitted and checks it: every required field
//   left empty shows its error, and the goals show their banner while
//   none is chosen. From then on every change checks again, so an error
//   clears as its field is filled and returns if it is emptied. A form
//   with errors does not post, and while the block has no address
//   (demo), Submit only checks, as the original's does.
//
// Each required field takes the field's status seam (live_status: true):
// a check writes the field's status and message values on its root, and
// the field draws the error itself (its edge, glyph, message,
// aria-invalid and aria-describedby) or takes it away. The input, its
// text and the chosen row stay as they are, so typing never loses focus.
//
// Adapted from Astryx's template-contact-form (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOKEN = '[data-slot="astryx-component-token"]'
const FIELD = '[data-slot="field"]'
const STATUS_VALUE = "data-community--astryx-component-field-status-value"
const MESSAGE_VALUE = "data-community--astryx-component-field-message-value"

export default class extends Controller {
  static targets = ["check", "goal", "goalsError"]
  static values = { demo: Boolean, required: { type: String, default: "Required" } }

  #submitted = false
  #queued = false

  /**
   * Submit: checks the form, and holds the post back when it has errors or
   * no address.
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
   * A goal chip: chosen or not, its look, its pressed state and its field.
   *
   * @param {MouseEvent} event
   */
  toggleGoal(event) {
    const button = event.currentTarget
    const token = button.closest(TOKEN)
    const goal = token?.dataset.astryxTemplateContactFormGoal
    const field = this.goalTargets.find((input) => input.value === goal)
    if (!field) return

    const chosen = field.disabled
    field.disabled = !chosen
    token.dataset.color = chosen ? "blue" : "default"
    button.setAttribute("aria-pressed", String(chosen))
    this.refresh()
  }

  // Every required field and the goals: marks each, and answers whether
  // all are filled.
  #check() {
    let valid = true
    for (const check of this.checkTargets) {
      const empty = (check.querySelector("[name]")?.value ?? "").trim() === ""
      this.#mark(check, empty)
      if (empty) valid = false
    }
    const none = !this.goalTargets.some((input) => !input.disabled)
    if (this.hasGoalsErrorTarget && this.goalsErrorTarget.hidden === none) this.goalsErrorTarget.hidden = !none
    return valid && !none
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
