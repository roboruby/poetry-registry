// The course detail block's browser work, nothing the server owns. As the
// weekly-pace slider moves, the line under it says the pace, the weeks it
// takes and the finish date, read from the lines the server wrote for every
// pace. The demo buttons stamp their toasts from the block's templates, one
// of each kind at a time, so a second press replaces the first. A Turbo
// morph puts the server's line back, so it is written again after one from
// the slider's own value. The start mode needs no script: the stylesheet
// shows the pace or the cohorts by the segmented control's choice.
//
// Adapted from Astryx's template-course-detail (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOAST = "poetry--core--toast"

export default class extends Controller {
  static targets = ["paceLine"]
  static values = { id: String, paceLines: Object }

  connect() {
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        const thumb = this.element.querySelector(".astryx-template-course-detail-pace [role='slider']")
        if (thumb) this.#writePace(thumb.getAttribute("aria-valuenow"))
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  /** The slider moved: the line under it follows. */
  pace(event) {
    const value = event.detail?.value?.[0]
    if (value !== undefined) this.#writePace(value)
  }

  /** A demo button: its toast. */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplateCourseDetailToast
    if (!key) return

    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-course-detail-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }

  #writePace(value) {
    const line = this.paceLinesValue[String(Number(value))]
    if (!line || !this.hasPaceLineTarget) return
    if (this.paceLineTarget.textContent !== line) this.paceLineTarget.textContent = line
  }
}
