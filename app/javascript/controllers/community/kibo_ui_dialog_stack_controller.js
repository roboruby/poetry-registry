// Dialog stack: a native <dialog> holding panels in a stack. The server
// renders every panel, the active one marked data-position="active", the
// ones before it "before" and the ones after it "after". This controller
// opens the dialog as a modal, gives each panel its distance from the
// active one (custom properties the item's stylesheet turns into a step
// up, a narrower card and a stacking order), moves between panels, and
// keeps the dialog named by the active panel's title.
//
// A person's action (the trigger, Escape, the dimmed window, Next,
// Previous, a click on a panel behind with clickable) changes open or
// index and dispatches change with { open, index }. A value written by a
// script or a morph repaints and dispatches nothing.
//
// Adapted from Kibo UI's dialog-stack (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { useScrollLock } from "@poetry/controllers/behaviors/scroll_lock"
import { claimAttributes } from "@poetry/controllers/helpers/morph_guard"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const PREFIX = "--community-kibo-ui-dialog-stack"

export default class extends Controller {
  static targets = ["trigger", "dialog", "panel"]
  static events = ["change"]

  static values = {
    // Whether the stack is open.
    open: Boolean,
    // The panel that shows in full, from 0.
    index: Number,
    // A click on a panel behind goes back to it.
    clickable: Boolean,
    // How far each step behind sits above the one in front, in pixels.
    offset: { type: Number, default: 10 }
  }

  #booted = false
  #lock = null
  #quiet = false

  connect() {
    this.#lock = useScrollLock(this)
    scopeOf(this).listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#layout()
    this.#booted = true
    if (this.openValue) this.#show()
  }

  disconnect() {
    this.#booted = false
    if (this.hasDialogTarget && this.dialogTarget.open) this.dialogTarget.close()
    teardown(this)
  }

  // A script or a morph moved the stack: show it, with no event.
  openValueChanged() {
    if (!this.#booted) return
    if (this.openValue) this.#show()
    else this.#hide()
  }

  indexValueChanged() {
    if (this.#booted) this.#layout()
  }

  offsetValueChanged() {
    if (this.#booted) this.#layout()
  }

  // The trigger: open the stack.
  show() {
    this.#choose({ open: true })
  }

  // Escape: close through the same path as any other close.
  cancel(event) {
    event.preventDefault()
    this.#choose({ open: false })
  }

  // The dialog closed by some other route (a form, the browser).
  closed() {
    if (!this.#quiet && this.openValue) this.#choose({ open: false })
  }

  // A click on the dimmed window: the dialog element itself, outside every
  // panel.
  backdrop(event) {
    if (event.target === this.dialogTarget) this.#choose({ open: false })
  }

  next() {
    this.#choose({ index: this.indexValue + 1 })
  }

  previous() {
    this.#choose({ index: this.indexValue - 1 })
  }

  // A click on a panel: with clickable, one behind the active goes back to it.
  pick(event) {
    if (!this.clickableValue) return
    // A press on a control inside the panel (Next moved the index already) is that control's own.
    if (event.target.closest("button, a, input, select, textarea")) return
    const position = this.panelTargets.indexOf(event.currentTarget)
    if (position >= 0 && position < this.indexValue) this.#choose({ index: position })
  }

  // A person's change: write it, repaint, and say so when something moved.
  #choose({ open = this.openValue, index = this.indexValue }) {
    const next = Math.min(Math.max(index, 0), this.panelTargets.length - 1)
    if (open === this.openValue && next === this.indexValue) return
    const moved = next !== this.indexValue
    this.#booted = false
    this.openValue = open
    this.indexValue = next
    this.#booted = true
    this.#layout()
    if (open) {
      this.#show()
      if (moved) this.#focusTitle()
    } else {
      this.#hide()
    }
    this.dispatch("change", { detail: { open: this.openValue, index: this.indexValue } })
  }

  // Opens the dialog as a modal and puts focus on the active title.
  #show() {
    if (!this.hasDialogTarget) return
    if (!this.dialogTarget.open) {
      this.#layout()
      this.dialogTarget.showModal()
      claimAttributes(this.dialogTarget, ["open"])
      this.#lock?.lock()
      this.#focusTitle()
    }
  }

  #hide() {
    if (!this.hasDialogTarget || !this.dialogTarget.open) return
    this.#quiet = true
    this.dialogTarget.close()
    this.#quiet = false
    this.#lock?.unlock()
  }

  // Each panel's place against the active one, written only when it
  // changes: the position, the inert body, the distance and depth the
  // stylesheet reads, and the dialog's name.
  #layout() {
    const active = Math.min(Math.max(this.indexValue, 0), Math.max(this.panelTargets.length - 1, 0))
    this.panelTargets.forEach((panel, position) => {
      const distance = position - active
      const place = distance === 0 ? "active" : distance < 0 ? "before" : "after"
      this.#write(panel, "data-position", place)
      this.#property(panel, "distance", String(distance))
      this.#property(panel, "depth", String(Math.abs(distance)))
      this.#property(panel, "offset", `${this.offsetValue}px`)
      const body = panel.firstElementChild
      if (body && body.hasAttribute("inert") !== (distance !== 0)) body.toggleAttribute("inert", distance !== 0)
    })
    const title = this.panelTargets[active]?.querySelector("h2")
    if (title && this.hasDialogTarget) this.#write(this.dialogTarget, "aria-labelledby", title.id)
  }

  #focusTitle() {
    this.panelTargets[this.indexValue]?.querySelector("h2")?.focus({ preventScroll: true })
  }

  // A morph puts the server's attributes back: paint the stack again.
  #morphed(event) {
    if (event.target === this.element) this.#layout()
  }

  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  #property(element, name, value) {
    const key = `${PREFIX}-${name}`
    if (element.style.getPropertyValue(key) !== value) element.style.setProperty(key, value)
  }
}
