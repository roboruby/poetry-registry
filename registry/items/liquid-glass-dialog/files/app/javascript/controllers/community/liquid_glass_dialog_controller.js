// Liquid glass dialog: what the pane adds to Poetry's dialog. Poetry's dialog controller, on the
// element inside this one, owns the behaviour: it opens the pane (the native modal <dialog>) from
// the trigger, closes it on Escape, on a press outside and on an answer, holds it through its
// exit animation and locks the page's scroll. This one adds the rest of the original's:
//
// - the pane is left out of the page every glass on it pictures (data-liquid-glass-skip), so
//   the pane's own glass, and any other on the page, bends the page and not the pane's words;
// - as the pane opens, a field that took the focus has its text selected, and the pane's
//   returnValue is cleared, so it says what closed it this time;
// - an answer's value becomes the returnValue as it is pressed;
// - Command-Period cancels, as Escape does;
// - a <form method="dialog"> in the pane closes it through Poetry's controller once it is
//   submitted (and so valid), with the submit button's value as the returnValue, so the exit
//   animation runs and the scroll lock is let go. A form that posts is Poetry's: a successful
//   Turbo submit closes the dialog.
//
// Poetry's controller closes the pane on a cancel event, the one Escape fires: Command-Period and
// a dialog form send it one. A Turbo morph puts the server's attributes back on the pane, so the
// skip mark is written again after one.
//
// Ported from glass-dialog.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const TEXT = "input:not([type]), input[type=text], input[type=search], input[type=url], input[type=tel], input[type=email], input[type=password], textarea"

export default class extends Controller {
  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#mark()))
    scope.listen(this.element, "poetry:state-change", (event) => this.#changed(event))
    scope.listen(this.element, "keydown", (event) => this.#keydown(event))
    scope.listen(this.element, "click", (event) => this.#answered(event), { capture: true })
    scope.listen(this.element, "submit", (event) => this.#submitted(event))
    this.#mark()
  }

  disconnect() {
    teardown(this)
  }

  /** The pane: Poetry's <dialog>, inside its own root, inside this one. */
  #pane() {
    return this.element.querySelector(":scope > * > dialog")
  }

  /** What every glass on the page pictures leaves the pane out. */
  #mark() {
    const pane = this.#pane()
    if (pane && !pane.hasAttribute("data-liquid-glass-skip")) pane.setAttribute("data-liquid-glass-skip", "")
  }

  /** The pane opened: a field that took the focus is selected, and the last answer forgotten. */
  #changed(event) {
    const pane = this.#pane()
    if (!pane || event.target !== pane || event.detail?.state !== "open") return
    pane.returnValue = ""
    const focused = document.activeElement
    if (focused && pane.contains(focused) && focused.matches(TEXT)) focused.select()
  }

  /** Command-Period cancels, as Escape does. */
  #keydown(event) {
    const pane = this.#pane()
    if (!pane?.open || !event.metaKey || event.key !== "." || !pane.contains(event.target)) return
    event.preventDefault()
    this.#cancel(pane)
  }

  /** An answer with a value says so as it is pressed, before Poetry's controller closes the pane. */
  #answered(event) {
    const pane = this.#pane()
    const answer = event.target.closest?.("[data-liquid-glass-pick][value]")
    if (!pane || !answer || !pane.contains(answer) || answer.type === "submit") return
    pane.returnValue = answer.value
  }

  /** A dialog form closes the pane through Poetry's controller, saying which button submitted it. */
  #submitted(event) {
    const pane = this.#pane()
    const form = event.target
    if (event.defaultPrevented || !pane?.open || !(form instanceof HTMLFormElement) || form.method !== "dialog" || !pane.contains(form)) return
    event.preventDefault()
    pane.returnValue = event.submitter?.value ?? ""
    this.#cancel(pane)
  }

  #cancel(pane) {
    pane.dispatchEvent(new Event("cancel", { cancelable: true }))
  }
}
