// The Connected agents page: Copy prompt and Copy URL write their text to
// the clipboard (the Clipboard API, else a hidden textarea), and for two
// seconds the root wears data-copied="prompt" or "url" (CSS swaps the
// labels and the glyph off it) while the status region says "Copied to
// clipboard". A failed copy shows the alert. While a Revoke or Refresh
// form is in flight every list control is disabled, as the original's
// are. A Turbo morph puts the server's resting markup back, so the copied
// state is re-applied after one.
//
// Adapted from supabase/headless-app-tanstack (Apache-2.0),
// https://github.com/supabase/supabase.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static targets = ["status", "error", "control"]

  #copier
  #copied = null
  #frame = 0

  connect() {
    if (this.#copied || this.element.hasAttribute("data-copied")) this.#set(null)
    this.#copier = useClipboard(this, { resetAfter: 2000, onChange: (copied) => { if (!copied) this.#set(null) } })
    useListen(this, this.element, "turbo:morph-element", () => queueMicrotask(() => this.#reflect()))
    scopeOf(this).defer(() => cancelAnimationFrame(this.#frame))
  }

  disconnect() {
    teardown(this)
  }

  async copy({ params: { kind, text } }) {
    if (this.hasErrorTarget) this.errorTarget.hidden = true
    if (await this.#copier.copy(String(text))) {
      this.#set(kind)
    } else {
      this.#set(null)
      if (this.hasErrorTarget) this.errorTarget.hidden = false
    }
  }

  busy() {
    this.controlTargets.forEach((control) => { control.disabled = true })
  }

  idle() {
    this.controlTargets.forEach((control) => { control.disabled = false })
  }

  #set(kind) {
    this.#copied = kind
    this.#reflect()
    this.#announce(kind ? "Copied to clipboard" : "")
  }

  #reflect() {
    if (this.#copied) this.element.setAttribute("data-copied", this.#copied)
    else this.element.removeAttribute("data-copied")
  }

  // Cleared at once, written on the next frame, so a repeat is heard again.
  #announce(message) {
    cancelAnimationFrame(this.#frame)
    if (!this.hasStatusTarget) return

    this.statusTarget.textContent = ""
    if (message) this.#frame = requestAnimationFrame(() => { this.statusTarget.textContent = message })
  }
}
