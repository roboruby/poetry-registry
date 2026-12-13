// Comparison: moves the split between two layers by writing
// --kibo-ui-comparison-position on the frame. In the drag mode, pressing on
// the frame and moving drags it (pressing alone does not jump, and leaving
// the frame ends the drag, as in the original); in the hover mode it
// follows the mouse. The arrow keys (Shift for tens), Page Up/Down, Home
// and End move it too. A person's move dispatches change with { value }, a
// drag drag-start and drag-end. A Turbo morph puts back the server's
// position, so the last one is written again.
//
// Adapted from Kibo UI's comparison (MIT, Copyright (c) 2023 — Present shadcnblocks),
// https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"

const PROPERTY = "--kibo-ui-comparison-position"
const STEPS = { ArrowLeft: -1, ArrowDown: -1, ArrowRight: 1, ArrowUp: 1, PageDown: -10, PageUp: 10 }

export default class extends Controller {
  static values = { position: Number, mode: { type: String, default: "drag" } }

  connect() {
    this.current = this.positionValue
    this.dragging = false
    this.onMorph = () => queueMicrotask(() => this.#write(this.current))
    document.addEventListener("turbo:morph", this.onMorph)
    document.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    document.removeEventListener("turbo:morph", this.onMorph)
    document.removeEventListener("turbo:morph-element", this.onMorph)
  }

  start(event) {
    if (this.modeValue !== "drag" || event.button > 0 || this.dragging) return
    this.dragging = true
    this.element.setAttribute("data-dragging", "")
    this.dispatch("drag-start")
  }

  stop() {
    if (!this.dragging) return
    this.dragging = false
    this.element.removeAttribute("data-dragging")
    this.dispatch("drag-end")
  }

  move(event) {
    if (this.modeValue === "drag" && !this.dragging) return
    const rect = this.element.getBoundingClientRect()
    if (!rect.width) return
    this.#set(((event.clientX - rect.left) / rect.width) * 100)
  }

  key(event) {
    let next
    if (event.key === "Home") next = 0
    else if (event.key === "End") next = 100
    else if (event.key in STEPS) next = this.current + STEPS[event.key] * (event.shiftKey ? 10 : 1)
    else return
    event.preventDefault()
    this.#set(next)
  }

  #set(value) {
    const next = Math.min(Math.max(value, 0), 100)
    if (next === this.current) return
    this.current = next
    this.#write(next)
    this.dispatch("change", { detail: { value: next } })
  }

  #write(value) {
    if (!this.element.isConnected) return
    this.element.setAttribute("aria-valuenow", Math.round(value))
    this.element.style.setProperty(PROPERTY, `${value}%`)
  }
}
