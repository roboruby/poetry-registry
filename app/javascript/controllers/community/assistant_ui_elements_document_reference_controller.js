// The document reference's click: before the jump form submits, move the
// highlight (data-on-page) and aria-current to the clicked anchor's page, so
// the card answers at once, then dispatch
// community--assistant-ui-elements-document-reference:jump with {page}. The
// markup's data-on-page is the only state, so a server render and a morph
// agree with it. Writes happen only when a value changes.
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
    let first = true
    this.element.querySelectorAll(ANCHOR).forEach((anchor) => {
      const onPage = anchor.dataset.page === page
      if (anchor.dataset.onPage !== String(onPage)) anchor.dataset.onPage = String(onPage)
      if (onPage && first) {
        if (anchor.getAttribute("aria-current") !== "true") anchor.setAttribute("aria-current", "true")
      } else if (anchor.hasAttribute("aria-current")) {
        anchor.removeAttribute("aria-current")
      }
      if (onPage) first = false
    })
    this.dispatch("jump", { detail: { page: Number(page) } })
  }
}
