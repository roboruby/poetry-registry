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
// The field ports draw a status on the server only, so the block renders
// each required field a second time, with its error, in a <template>
// beside it. A check lays that copy's status over the live field, or the
// field's own first render back: the attributes that carry a status, and
// the parts only one of the two has (the message, the glyph, the chevron
// the glyph stands in for). The input, its text and the chosen row stay
// as they are, so typing never loses focus.
//
// Adapted from Astryx's template-contact-form (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const STATUS_ATTRIBUTES = ["data-invalid", "data-status", "aria-invalid", "aria-describedby"]
const TOKEN = '[data-slot="astryx-component-token"]'

export default class extends Controller {
  static targets = ["check", "goal", "goalsError"]
  static values = { demo: Boolean }

  #submitted = false
  #queued = false
  #plain = new WeakMap()

  /**
   * Keeps the field's first render, the look it goes back to when filled.
   *
   * @param {HTMLElement} check
   */
  checkTargetConnected(check) {
    const field = check.firstElementChild
    if (field && !this.#plain.has(check)) this.#plain.set(check, field.cloneNode(true))
  }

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

  #mark(check, invalid) {
    const field = check.firstElementChild
    const look = invalid ? check.querySelector("template")?.content.firstElementChild : this.#plain.get(check)
    if (field && look) graft(field, look)
  }
}

// Brings the live field in line with the other render of it: the status
// attributes on each part, and the parts (named by data-slot) that only
// one of the two has. Nothing is written that already holds.
function graft(live, look) {
  for (const name of STATUS_ATTRIBUTES) {
    const value = look.getAttribute(name)
    if (live.getAttribute(name) === value) continue
    if (value === null) live.removeAttribute(name)
    else live.setAttribute(name, value)
  }

  const rest = [...live.children]
  let previous = null
  for (const part of look.children) {
    const index = rest.findIndex((child) => same(child, part))
    if (index !== -1) {
      const child = rest.splice(index, 1)[0]
      graft(child, part)
      previous = child
    } else if (part.hasAttribute("data-slot")) {
      const copy = part.cloneNode(true)
      if (previous) previous.after(copy)
      else live.prepend(copy)
      previous = copy
    }
  }
  for (const child of rest) {
    if (child.hasAttribute("data-slot")) child.remove()
  }
}

function same(one, other) {
  return one.tagName === other.tagName && one.getAttribute("data-slot") === other.getAttribute("data-slot")
}
