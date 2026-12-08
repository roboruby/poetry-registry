// The ring takes the button's own background, as the original's does. The
// controller reads the button's computed background into
// --magicui-pulsating-button-bg, which the ring's keyframes read: once on
// connect, then a frame after the page's class changes (a scheme), after
// the button's own attributes change (a class, a morph), and on focus,
// blur, pointer enter and pointer leave (a hover face). Before it connects
// the ring takes the theme's primary. It runs only when no pulse_color:
// was given, as the original reads the background only then.
//
// Adapted from Magic UI's pulsating-button (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { useMutation } from "@poetry/controllers/behaviors/mutation"

const BACKGROUND = "--magicui-pulsating-button-bg"

export default class extends Controller {
  connect() {
    const scope = scopeOf(this)
    let frame = 0
    const schedule = () => {
      if (frame) return
      frame = requestAnimationFrame(() => {
        frame = 0
        this.#read()
      })
    }
    scope.defer(() => cancelAnimationFrame(frame))

    this.#read()
    useMutation(this, document.documentElement, schedule, { attributes: true, attributeFilter: ["class"] })
    useMutation(this, this.element, schedule, { attributes: true })
    for (const type of ["focus", "blur", "pointerenter", "pointerleave"]) scope.listen(this.element, type, schedule)
  }

  disconnect() {
    teardown(this)
  }

  // Writes only a background that differs from the one written, so the
  // write's own attribute change settles at once.
  #read() {
    const background = getComputedStyle(this.element).backgroundColor
    if (this.element.style.getPropertyValue(BACKGROUND) === background) return
    this.element.style.setProperty(BACKGROUND, background)
  }
}
