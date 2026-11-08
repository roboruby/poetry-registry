// Colour field: the input takes hex characters only (a keystroke that
// would make anything else is undone). Blur or Enter commits: #rgb or
// #rrggbb (the # optional) is written back as #RRGGBB, text that is not a
// colour reverts to the last value, and an empty field clears it. Arrow
// Up / Page Up add one to the colour's hex number, Arrow Down / Page Down
// take one away, Home goes to #000000 and End to #FFFFFF. Every committed
// change dispatches change with detail.value. A Turbo morph that brings
// a new server value adopts it, otherwise the committed value is written
// back.
//
// Adapted from React Aria's css-colorfield (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const PARTIAL = /^#?[0-9a-f]{0,6}$/i
const FULL = /^#?([0-9a-f]{3}|[0-9a-f]{6})$/i
const MAX = 0xffffff

export default class extends Controller {
  static targets = ["input"]
  static events = ["change"]

  static values = {
    // The value the server rendered, as #RRGGBB or "".
    value: { type: String, default: "" }
  }

  #committed = ""
  #server = ""
  #text = ""

  connect() {
    this.#adopt()
    scopeOf(this).listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#morphed()))
  }

  disconnect() {
    teardown(this)
  }

  type() {
    const input = this.inputTarget
    if (PARTIAL.test(input.value)) {
      this.#text = input.value
      return
    }
    const caret = Math.max(0, (input.selectionStart ?? this.#text.length) - (input.value.length - this.#text.length))
    input.value = this.#text
    input.setSelectionRange(caret, caret)
  }

  key(event) {
    if (this.inputTarget.disabled || this.inputTarget.readOnly) return
    switch (event.key) {
      case "Enter":
        this.commit()
        return
      case "ArrowUp":
      case "PageUp":
        this.#step(1)
        break
      case "ArrowDown":
      case "PageDown":
        this.#step(-1)
        break
      case "Home":
        this.#set(0)
        break
      case "End":
        this.#set(MAX)
        break
      default:
        return
    }
    event.preventDefault()
  }

  commit() {
    const text = this.inputTarget.value.trim()
    if (text === "") {
      this.#apply("")
    } else {
      const parsed = this.#parse(text)
      this.#apply(parsed === null ? this.#committed : this.#format(parsed))
    }
  }

  #step(delta) {
    const current = this.#parse(this.inputTarget.value.trim()) ?? this.#parse(this.#committed) ?? 0
    this.#set(Math.min(MAX, Math.max(0, current + delta)))
  }

  #set(number) {
    this.#apply(this.#format(number))
  }

  #apply(hex) {
    this.inputTarget.value = hex
    this.#text = hex
    if (hex === this.#committed) return
    this.#committed = hex
    this.dispatch("change", { detail: { value: hex } })
  }

  #parse(text) {
    const match = FULL.exec(text)
    if (!match) return null
    const digits = match[1].length === 3 ? [...match[1]].map((c) => c + c).join("") : match[1]
    return parseInt(digits, 16)
  }

  #format(number) {
    return `#${number.toString(16).padStart(6, "0").toUpperCase()}`
  }

  #morphed() {
    if (this.valueValue !== this.#server) {
      this.#adopt()
    } else {
      this.inputTarget.value = this.#committed
      this.#text = this.#committed
    }
  }

  #adopt() {
    this.#server = this.valueValue
    this.#committed = this.valueValue
    this.#text = this.inputTarget.value
  }
}
