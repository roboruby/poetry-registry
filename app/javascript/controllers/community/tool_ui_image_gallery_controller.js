// The image gallery's lightbox: a thumbnail opens the native modal dialog
// on its image, and Escape, the close button or a click outside the image
// closes it. Where the browser has view transitions (and motion is not
// reduced) the thumbnail grows into the lightbox image and back. A
// thumbnail that fails to load shows its alt text. Each open and close is
// dispatched as community--tool-ui-image-gallery:open / :close with the
// image's index, for the host's onImageClick.
//
// Adapted from tool-ui's image-gallery (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const TRANSITION_NAME = "community-tool-ui-image-gallery-active"

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["thumb", "image", "fallback", "dialog", "slide", "slideImage"]
  static events = ["open", "close"]

  connect() {
    this.active = null
    this.broken = new Set()
    this.imageTargets.forEach((image, index) => {
      if (image.complete && image.currentSrc && image.naturalWidth === 0) this.broken.add(index)
    })
    this.morphed = () => queueMicrotask(() => this.#reflect())
    this.element.addEventListener("turbo:morph-element", this.morphed)
    this.#reflect()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.morphed)
  }

  open(event) {
    const index = this.thumbTargets.indexOf(event.currentTarget)
    if (index < 0) return

    this.#transition(this.#thumbImage(index), this.slideImageTargets[index], () => {
      this.active = index
      this.#reflect()
    })
    this.dispatch("open", { detail: { index } })
  }

  close() {
    const index = this.active
    if (index === null) return

    this.#transition(this.slideImageTargets[index], this.#thumbImage(index), () => {
      this.active = null
      this.#reflect()
    })
    this.dispatch("close", { detail: { index } })
  }

  // Escape: close through the transition instead of the browser's own.
  cancel(event) {
    event.preventDefault()
    this.close()
  }

  // The browser closed the dialog on its own (a second Escape in Chrome).
  closed() {
    if (this.active === null) return

    const index = this.active
    this.active = null
    this.#reflect()
    this.dispatch("close", { detail: { index } })
  }

  // A click anywhere but the image, its caption or a control closes.
  dismiss(event) {
    if (event.target.closest("img, [data-slot=tool-ui-image-gallery-caption], a, button")) return
    this.close()
  }

  failed(event) {
    const index = this.imageTargets.indexOf(event.currentTarget)
    if (index < 0) return

    this.broken.add(index)
    this.#reflect()
  }

  #thumbImage(index) {
    const image = this.imageTargets[index]
    return image && !image.hidden ? image : null
  }

  #transition(from, to, update) {
    const reduced = reducedMotion()
    if (!document.startViewTransition || reduced || !from || !to) {
      update()
      return
    }

    from.style.viewTransitionName = TRANSITION_NAME
    const transition = document.startViewTransition(() => {
      from.style.removeProperty("view-transition-name")
      to.style.viewTransitionName = TRANSITION_NAME
      update()
    })
    transition.finished.finally(() => to.style.removeProperty("view-transition-name"))
  }

  // Writes the open slide, the dialog's state and the broken thumbnails
  // from the controller's own state, so a Turbo morph cannot undo them.
  #reflect() {
    this.slideTargets.forEach((slide, index) => { slide.hidden = index !== this.active })
    this.broken.forEach((index) => {
      if (this.imageTargets[index]) this.imageTargets[index].hidden = true
      if (this.fallbackTargets[index]) this.fallbackTargets[index].hidden = false
    })

    const dialog = this.dialogTarget
    if (this.active !== null && !dialog.open) dialog.showModal()
    if (this.active === null && dialog.open) dialog.close()
  }
}
