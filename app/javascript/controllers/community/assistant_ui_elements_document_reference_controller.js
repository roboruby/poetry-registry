// The document reference's click: before the jump form submits, make the
// clicked anchor the current one (aria-current and data-current, which the
// highlight follows), mark its page's anchors (data-on-page), write its
// index into the form's anchor field so the host can hand it back, then
// dispatch community--assistant-ui-elements-document-reference:jump with
// {page, anchor}. The markup is the only state, so a server render and a
// morph agree with it. Writes happen only when a value changes.
//
// Adapted from @assistant-ui/elements-document-reference (MIT, Copyright
// (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const ANCHOR = '[data-slot="assistant-ui-elements-document-reference-anchor"]'

export default class extends Controller {
  static events = ["jump"]

  jump(event) {
    const clicked = event.target.closest?.(ANCHOR)
    if (!clicked || !this.element.contains(clicked)) return

    const page = clicked.dataset.page
    this.element.querySelectorAll(ANCHOR).forEach((anchor) => {
      const onPage = String(anchor.dataset.page === page)
      if (anchor.dataset.onPage !== onPage) anchor.dataset.onPage = onPage
      const current = String(anchor === clicked)
      if (anchor.dataset.current !== current) anchor.dataset.current = current
      if (anchor === clicked) {
        if (anchor.getAttribute("aria-current") !== "true") anchor.setAttribute("aria-current", "true")
      } else if (anchor.hasAttribute("aria-current")) {
        anchor.removeAttribute("aria-current")
      }
    })
    const index = clicked.dataset.index ?? ""
    const field = this.element.querySelector('input[name="anchor"]')
    if (field && field.value !== index) field.value = index
    this.dispatch("jump", { detail: { page: Number(page), anchor: Number(index) } })
  }
}
