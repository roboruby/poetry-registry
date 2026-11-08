// The LinkedIn post card: the text is clamped on the server; when it
// overflows, the "...more" button appears and a click lifts the clamp.
//
// Adapted from manifest/linkedin-post (MIT, Copyright (c) 2026 MNFST, Inc),
// https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content", "more"]

  connect() {
    this.measure()
    this.remeasure = () => this.measure()
    this.element.addEventListener("turbo:morph-element", this.remeasure)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.remeasure)
  }

  measure() {
    if (!this.hasContentTarget || !this.hasMoreTarget) return
    const el = this.contentTarget
    const clamped = el.style.webkitLineClamp !== ""
    this.moreTarget.hidden = !(clamped && el.scrollHeight > el.clientHeight + 1)
  }

  expand() {
    this.contentTarget.removeAttribute("style")
    this.moreTarget.hidden = true
  }
}
