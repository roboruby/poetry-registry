// Pointer: hides the system cursor over the element's parent and moves
// this element, a fixed layer, to follow the mouse there; data-active
// grows it in on enter and shrinks it away on leave (CSS transitions,
// off under reduced motion). Touch is ignored: there is no cursor to
// replace. A Turbo morph of the parent clears its inline cursor, so it
// is written again.
//
// Adapted from Magic UI's pointer (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.area = this.element.parentElement
    if (!this.area) return
    this.onMove = (event) => this.#follow(event)
    this.onLeave = () => this.element.removeAttribute("data-active")
    this.onMorph = (event) => {
      if (event.target === this.area || event.target.contains?.(this.area)) queueMicrotask(() => this.#hideCursor())
    }
    this.area.addEventListener("pointerenter", this.onMove)
    this.area.addEventListener("pointermove", this.onMove)
    this.area.addEventListener("pointerleave", this.onLeave)
    document.addEventListener("turbo:morph-element", this.onMorph)
    this.#hideCursor()
  }

  disconnect() {
    if (!this.area) return
    this.area.removeEventListener("pointerenter", this.onMove)
    this.area.removeEventListener("pointermove", this.onMove)
    this.area.removeEventListener("pointerleave", this.onLeave)
    document.removeEventListener("turbo:morph-element", this.onMorph)
    this.area.style.cursor = ""
    this.element.removeAttribute("data-active")
    this.area = null
  }

  #hideCursor() {
    if (this.area) this.area.style.cursor = "none"
  }

  #follow(event) {
    if (event.pointerType === "touch") return
    this.element.style.left = `${event.clientX}px`
    this.element.style.top = `${event.clientY}px`
    this.element.setAttribute("data-active", "")
  }
}
