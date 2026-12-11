// Floating panel: a trigger that opens a panel just under itself. Opening
// shows the modal <dialog> (the platform's top layer, inert page and focus
// return), places the panel at the trigger's left edge 8 px under its
// bottom, kept inside the window, and marks everything open: the item's
// stylesheet then blurs the page, raises the panel from 90% and 10 px
// down on the original's spring, and moves the title in from where the
// trigger's words are while those words drift down and fade, as the
// original's shared layoutId does. Escape, a press outside the panel, the
// close button and a submit close it: the marks come off, everything runs
// back, and the dialog closes once the panel and the blur have settled.
// Focus goes to the note field (or the panel) on open and back to the
// trigger on close; every close clears the note a task later, once a
// submit in flight has read it. A submit hands the note to the page as
// community--cult-ui-floating-panel:submit (the original's onSubmit) and,
// when the form has nowhere to post, holds the post back. Reduced motion
// opens and closes at once; the Turbo cache gets the closed panel and a
// morph gets back what this controller wrote.
//
// Adapted from cult-ui's floating-panel (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useEscape } from "@poetry/controllers/behaviors/escape"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"
import { setState } from "@poetry/controllers/helpers/state"

// The gap between the trigger's bottom and the panel, and the room kept
// between the panel and the window's sides (px).
const GAP = 8
const EDGE = 8

export default class extends Controller {
  static targets = ["trigger", "label", "dialog", "layer", "content", "title", "note"]
  static events = ["open", "close", "submit"]

  #isOpen = false
  #turn = 0
  #clearing = null
  // Where the panel sits and how far the title travels, kept for a morph.
  #place = null

  connect() {
    useEscape(this, (event) => {
      if (!this.#isOpen) return
      event.preventDefault()
      this.close()
    })
    useListen(this, this.dialogTarget, "cancel", (event) => {
      event.preventDefault()
      this.close()
    })
    useListen(this, this.dialogTarget, "close", () => this.#closed())
    useListen(this, this.dialogTarget, "pointerdown", (event) => this.#pressed(event))
    useListen(this, this.element, "turbo:morph-element", () => queueMicrotask(() => this.#remorph()))
    useBeforeCache(this, () => this.#rest())
    this.#reflect()
  }

  disconnect() {
    this.#rest()
    clearTimeout(this.#clearing)
    this.#clearing = null
    teardown(this)
  }

  /** Opens the panel under the trigger. */
  open() {
    if (this.#isOpen) return

    const dialog = this.dialogTarget
    this.#isOpen = true
    this.#turn += 1
    // Opened again before a close had settled: everything runs forward
    // again from where it is.
    if (!dialog.open) {
      const from = this.labelTarget.getBoundingClientRect()
      dialog.setAttribute("data-placing", "")
      dialog.showModal()
      this.#placeAt(from)
      // The panel and the title take their starting places with no
      // transition; the marks below then run them to their own.
      this.titleTarget.getBoundingClientRect()
      dialog.removeAttribute("data-placing")
    }
    this.#reflect()
    this.#focusInside()
    this.dispatch("open")
  }

  /**
   * Closes the panel: it sinks back, the blur clears and the title travels
   * back to the trigger; the dialog closes once the panel has settled.
   * Wire any control inside the panel to it.
   */
  close() {
    if (!this.#isOpen) return

    this.#isOpen = false
    const turn = ++this.#turn
    this.#reflect()
    this.dispatch("close")
    this.#clearSoon()
    const running = [...this.contentTarget.getAnimations(), ...this.layerTarget.getAnimations()]
    Promise.allSettled(running.map((animation) => animation.finished)).then(() => {
      if (turn === this.#turn && !this.#isOpen) this.#hide()
    })
  }

  /**
   * Hands the note to the page, holds back the post of a form with
   * nowhere to post, and closes the panel.
   *
   * @param {SubmitEvent & { params: { post?: boolean } }} event
   */
  submit(event) {
    const form = event.currentTarget
    const note = this.noteTargets.find((field) => form.contains(field))
    this.dispatch("submit", { detail: { note: note ? note.value : "" } })
    if (event.params.post === false) event.preventDefault()
    this.close()
  }

  // A press outside the panel (on the blur) closes it.
  #pressed(event) {
    if (!this.#isOpen || event.button > 0 || this.contentTarget.contains(event.target)) return
    this.close()
  }

  // Places the panel under the trigger, inside the window, and works out
  // how far the title is from the trigger's words, `from`.
  #placeAt(from) {
    const trigger = this.triggerTarget
    const panel = this.contentTarget
    const title = this.titleTarget
    // The trigger's own box, without the scale a hover or a press gives it.
    const box = trigger.getBoundingClientRect()
    const left = box.left + (box.width - trigger.offsetWidth) / 2
    const bottom = box.top + (box.height + trigger.offsetHeight) / 2
    const room = document.documentElement.clientWidth
    const x = Math.max(EDGE, Math.min(left, room - panel.offsetWidth - EDGE))
    const y = bottom + GAP
    // The title's place once the panel rests, from its offset in the panel.
    const restLeft = x + panel.clientLeft + title.offsetLeft
    const restTop = y + panel.clientTop + title.offsetTop
    this.#place = { x, y, dx: from.left - restLeft, dy: from.top - restTop }
    this.#applyPlace()
  }

  #applyPlace() {
    const place = this.#place
    if (!place) return

    const panel = this.contentTarget
    const left = `${place.x}px`
    const top = `${place.y}px`
    if (panel.style.left !== left) panel.style.left = left
    if (panel.style.top !== top) panel.style.top = top
    this.element.style.setProperty("--cult-ui-floating-panel-dx", `${place.dx}px`)
    this.element.style.setProperty("--cult-ui-floating-panel-dy", `${place.dy}px`)
  }

  // The panel has settled closed: the dialog closes and focus goes back
  // to the trigger unless it is already somewhere else.
  #hide() {
    const dialog = this.dialogTarget
    if (dialog.open) dialog.close()
    this.#reflect()
    const active = document.activeElement
    if (!active || active === document.body || dialog.contains(active)) this.triggerTarget.focus({ preventScroll: true })
  }

  // The dialog's close event: after #hide nothing is left to do; when the
  // platform closed it on its own (a second Escape), the panel rests closed.
  #closed() {
    if (!this.#isOpen) {
      this.#reflect()
      return
    }

    this.#isOpen = false
    this.#turn += 1
    this.#reflect()
    this.dispatch("close")
    this.#clearSoon()
  }

  // Clears the note a task later, once a submit in flight has read it.
  #clearSoon() {
    clearTimeout(this.#clearing)
    this.#clearing = setTimeout(() => {
      this.#clearing = null
      for (const field of this.noteTargets) {
        if (field.value !== "") field.value = ""
      }
    })
  }

  #focusInside() {
    const panel = this.contentTarget
    const field = this.noteTargets.find((note) => panel.contains(note) && !note.disabled)
    ;(field || panel).focus({ preventScroll: true })
  }

  // Closes at once: what the Turbo cache keeps.
  #rest() {
    this.#isOpen = false
    this.#turn += 1
    if (this.dialogTarget.open) this.dialogTarget.close()
    this.#reflect()
  }

  // A morph put the server's attributes back: write the state again, or
  // rest closed when it took the dialog's open away.
  #remorph() {
    if (this.#isOpen && !this.dialogTarget.open) {
      this.#rest()
      return
    }
    if (this.#isOpen) this.#applyPlace()
    this.#reflect()
  }

  // Writes the state where it changed; a closing panel's dialog stays open
  // until #hide.
  #reflect() {
    const state = this.#isOpen ? "open" : "closed"
    for (const element of [this.element, this.dialogTarget, this.layerTarget]) {
      if (!element.hasAttribute(`data-${state}`)) setState(element, state)
    }
    const expanded = String(this.#isOpen)
    if (this.triggerTarget.getAttribute("aria-expanded") !== expanded) this.triggerTarget.setAttribute("aria-expanded", expanded)
  }
}
