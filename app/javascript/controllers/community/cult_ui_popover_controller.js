// Popover: the note's half of the popover; the morphing popover it builds
// on opens and closes the panel. A submit hands the note to the page as
// community--cult-ui-popover:submit (the original's onSubmit) and, when
// the form has nowhere to post, holds the post back; the morphing popover
// then closes the panel. Every close clears the note, as the original's
// does, a task later, once a submit in flight has read it.
//
// A close that took focus out of the panel (Escape, the close button, a
// submit; never a press outside) puts it back on the trigger once the
// panel has gone and the trigger shows again, unless it is there already
// or the person has moved it elsewhere.
//
// Adapted from cult-ui's popover (MIT, Copyright (c) 2023 Jordan-Gilliam),
// https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

const MORPH = "community--motion-primitives-morphing-popover"
// How long a close may take to hide the panel and show the trigger (ms).
const SETTLE = 2000

export default class extends Controller {
  static targets = ["note"]
  static events = ["submit"]

  #clearing = null
  #returning = 0
  #pressing = false

  connect() {
    useListen(this, document, "pointerdown", (event) => this.#pressed(event), true)
  }

  disconnect() {
    clearTimeout(this.#clearing)
    this.#clearing = null
    this.#returning += 1
    teardown(this)
  }

  /**
   * Hands the note to the page; a form with nowhere to post keeps its post.
   *
   * @param {SubmitEvent & { params: { post?: boolean } }} event
   */
  submit(event) {
    const form = event.currentTarget
    const note = this.noteTargets.find((field) => form.contains(field))
    this.dispatch("submit", { detail: { note: note ? note.value : "" } })
    if (event.params.post === false) event.preventDefault()
  }

  /**
   * Answers this popover's close: clears the note a task later, so a
   * submit that closed it has read the note by then, and puts focus back
   * on the trigger when the close took it out of the panel.
   *
   * @param {Event} event
   */
  clear(event) {
    if (event.target !== this.element) return

    clearTimeout(this.#clearing)
    this.#clearing = setTimeout(() => {
      this.#clearing = null
      for (const field of this.noteTargets) {
        if (field.value !== "") field.value = ""
      }
    })
    const panel = this.#part("content")
    if (!this.#pressing && panel?.contains(document.activeElement)) this.#returnFocus(panel)
  }

  /**
   * Marks a press outside the panel for the rest of its task: a close it
   * causes keeps focus where the press puts it.
   *
   * @param {PointerEvent} event
   */
  #pressed(event) {
    if (this.#part("content")?.contains(event.target)) return

    this.#pressing = true
    setTimeout(() => { this.#pressing = false })
  }

  /**
   * Focuses the trigger on the first frame the panel is hidden and the
   * trigger shows, while focus is still lost (in the panel or on the page)
   * and the popover has not opened again.
   *
   * @param {HTMLElement} panel
   */
  #returnFocus(panel) {
    const trigger = this.#part("control")
    if (!trigger) return

    const turn = ++this.#returning
    const until = performance.now() + SETTLE
    const step = () => {
      if (turn !== this.#returning || performance.now() > until || this.element.hasAttribute("data-open")) return
      const active = document.activeElement
      if (active === trigger || (active && active !== document.body && !panel.contains(active))) return
      if (panel.hidden && trigger.checkVisibility({ visibilityProperty: true })) {
        trigger.focus({ preventScroll: true })
        return
      }
      requestAnimationFrame(step)
    }
    requestAnimationFrame(step)
  }

  /**
   * The morphing popover's element for one of its targets.
   *
   * @param {string} name
   * @returns {HTMLElement | null}
   */
  #part(name) {
    return this.element.querySelector(`[data-${MORPH}-target~="${name}"]`)
  }
}
