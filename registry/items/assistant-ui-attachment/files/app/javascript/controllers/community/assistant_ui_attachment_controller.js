// Adapted from assistant-ui's attachment (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
//
// The add-attachment button opens the host's own file input; picking and
// uploading the files stay the host's. Nothing is written to the page, so
// a Turbo morph has nothing to re-apply.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { input: String }

  pick(event) {
    const input = document.getElementById(this.inputValue)
    if (!input) return
    event.preventDefault()
    input.click()
  }
}
