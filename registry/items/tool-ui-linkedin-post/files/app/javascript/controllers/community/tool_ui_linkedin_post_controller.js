// The LinkedIn post card: "see more" swaps the folded text for the full
// text, Like toggles at once (aria-pressed), and Like and Share dispatch
// community--tool-ui-linkedin-post:like and :share for the host to act on.
//
// Adapted from tool-ui's linkedin-post (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["short", "more", "full"]
  static events = ["like", "share"]

  expand() {
    this.shortTargets.forEach((el) => el.remove())
    this.moreTargets.forEach((el) => el.remove())
    this.fullTargets.forEach((el) => { el.hidden = false })
  }

  like(event) {
    const button = event.currentTarget
    const liked = button.getAttribute("aria-pressed") !== "true"
    button.setAttribute("aria-pressed", String(liked))
    this.dispatch("like", { detail: { liked } })
  }

  share() {
    this.dispatch("share")
  }
}
