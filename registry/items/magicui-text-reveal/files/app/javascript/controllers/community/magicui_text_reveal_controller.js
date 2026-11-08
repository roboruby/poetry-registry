// The text reveal: follows the reader's scroll through the section and
// writes the progress (0 to 1) to --magicui-text-reveal-progress; the
// item's stylesheet turns it into each word's opacity. The server renders
// the sentence revealed; reduced motion, teardown and the Turbo cache
// leave it there, and a morph gets the last progress back.
//
// Adapted from Magic UI's text-reveal (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { useScrollValue } from "@poetry/motion/behaviors/scroll_value"

const PROPERTY = "--magicui-text-reveal-progress"

export default class extends Controller {
  connect() {
    const clear = () => this.element.style.removeProperty(PROPERTY)
    let progress = null
    let queued = false
    const apply = () => {
      if (progress !== null) this.element.style.setProperty(PROPERTY, String(progress))
    }
    useScrollValue(this, (value) => {
      progress = value
      apply()
    }, { target: this.element, offset: ["start start", "end end"] })
    useListen(this, this.element, "turbo:morph-element", () => {
      if (queued) return
      queued = true
      queueMicrotask(() => {
        queued = false
        apply()
      })
    })
    useBeforeCache(this, clear)
    scopeOf(this).defer(clear)
  }

  disconnect() {
    teardown(this)
  }
}
