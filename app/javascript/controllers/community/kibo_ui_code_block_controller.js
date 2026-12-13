// Code block: the header's Select picks a file by its language. On
// Poetry's select change this controller shows that file's name and code,
// hides the others, keeps its value current and dispatches
// community--kibo-ui-code-block:change with { value }. A write to the
// value from outside shows that file and moves the Select with it, with
// no change event. Copy writes the shown file's code (the text of its
// code element: no line numbers, no notation) to the clipboard, holds
// data-copied on the root for the timeout (Copy shows a check), announces
// the copied words and dispatches community--kibo-ui-code-block:copy with
// { value, code }; a refused write dispatches
// community--kibo-ui-code-block:error with { value, error }.
//
// Adapted from Kibo UI's code-block (MIT, Copyright (c) 2023 Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { announce } from "@poetry/controllers/helpers/announce"

// Poetry's select follows a write to its value attribute.
const SELECT_VALUE = "data-poetry--core--select-value-value"

export default class extends Controller {
  static targets = ["filename", "item"]

  static values = {
    // The shown file's language.
    value: String,
    // How long Copy shows its check, in milliseconds.
    timeout: { type: Number, default: 2000 },
    // The words announced after a copy.
    copied: String
  }

  #booted = false
  #timer = null

  connect() {
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    clearTimeout(this.#timer)
  }

  /**
   * Poetry's Select committed a language: its file shows.
   *
   * @param {CustomEvent} event - poetry:select:change, with { value }
   */
  change(event) {
    const value = String(event.detail?.value ?? "")
    if (value === "" || value === this.valueValue || !this.#has(value)) return

    this.#show(value)
    this.valueValue = value
    this.dispatch("change", { detail: { value } })
  }

  /**
   * The value was written from outside (or put back by a morph): show its
   * file and move the Select to it.
   *
   * @param {string} value
   */
  valueValueChanged(value) {
    if (!this.#booted || !this.#has(value)) return

    this.#show(value)
    const select = this.element.querySelector('[data-slot="select"]')
    if (select && select.getAttribute(SELECT_VALUE) !== value) {
      select.setAttribute(SELECT_VALUE, value)
    }
  }

  /**
   * Copy: writes the shown file's code, then shows the check for the
   * timeout.
   *
   * @returns {Promise<void>}
   */
  async copy() {
    const value = this.valueValue
    const code = this.#shownCode()
    if (code === "") return

    try {
      await navigator.clipboard.writeText(code)
    } catch (error) {
      this.dispatch("error", { detail: { value, error } })
      return
    }

    this.element.setAttribute("data-copied", "")
    clearTimeout(this.#timer)
    this.#timer = setTimeout(() => this.element.removeAttribute("data-copied"), this.timeoutValue)
    if (this.copiedValue !== "") announce(this.copiedValue)
    this.dispatch("copy", { detail: { value, code } })
  }

  /**
   * Shows the file of a language and hides the rest, writing only what
   * changes.
   *
   * @param {string} value
   */
  #show(value) {
    for (const element of [...this.filenameTargets, ...this.itemTargets]) {
      const hidden = element.dataset.value !== value
      if (element.hidden !== hidden) element.hidden = hidden
    }
  }

  /**
   * @param {string} value
   * @returns {boolean} whether a file has this language
   */
  #has(value) {
    return this.itemTargets.some((item) => item.dataset.value === value)
  }

  /** @returns {string} the shown file's code as it reads */
  #shownCode() {
    const item = this.itemTargets.find((element) => !element.hidden)
    return item?.querySelector('[data-slot="code-block-code"]')?.textContent ?? ""
  }
}
