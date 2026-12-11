// Inverse pixel paragraph: the server renders the runs of the text and
// the pixel face; this controller only follows a page's controls. A
// control anywhere on the page tunes the paragraph when it names it
// (data-cult-ui-pixel-paragraph-words-inverse-for: its id) and an option
// (data-cult-ui-pixel-paragraph-words-inverse-option: text, plain_words
// as comma-separated words, pixel_font, plain_font or tag). A button with
// commandfor: the id and command "--pixel-font" (a face) or "--plain-font"
// (sans or mono) sets it, and wears aria-pressed for the one in use. The
// text is split as the server splits it: case sensitive, longest phrase
// first, every character literal, every match. Runs are made of text
// nodes only, never markup.
//
// Adapted from cult-ui's pixel-paragraph-words-inverse (MIT, Copyright (c)
// 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FACES = ["square", "grid", "circle", "triangle", "line"]
const TAGS = ["p", "span", "div"]
const PLAIN_FONTS = { sans: "font-sans", mono: "font-mono" }
const FOR = "data-cult-ui-pixel-paragraph-words-inverse-for"
const OPTION = "data-cult-ui-pixel-paragraph-words-inverse-option"
const WORD_SLOT = "cult-ui-pixel-paragraph-words-inverse-word"
const OPTIONS = {
  text: "text",
  plain_words: "plainWords",
  pixel_font: "pixelFont",
  plain_font: "plainFont",
  tag: "tag"
}
const CONTROL_EVENTS = ["input", "change", "poetry:select:change"]

/**
 * What a control's event says its setting is now: a select's value, else
 * the field's own.
 *
 * @param {Event} event
 * @returns {string}
 */
function reading(event) {
  const detail = event.detail
  if (detail && typeof detail.value === "string") return detail.value
  return event.target.value
}

/**
 * Splits text into [pixel?, run] pairs: the longest word first, case
 * sensitive, each character literal, every match.
 *
 * @param {string} text
 * @param {string[]} words
 * @returns {Array<[boolean, string]>}
 */
function split(text, words) {
  const list = words.filter((word) => word !== "")
  if (list.length === 0) return text === "" ? [] : [[false, text]]
  const ordered = [...list].sort((a, b) => b.length - a.length)
  const pattern = new RegExp(`(${ordered.map((word) => word.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")).join("|")})`, "g")
  const runs = []
  let last = 0
  for (const match of text.matchAll(pattern)) {
    if (match.index > last) runs.push([false, text.slice(last, match.index)])
    runs.push([true, match[0]])
    last = match.index + match[0].length
  }
  if (last < text.length) runs.push([false, text.slice(last)])
  return runs
}

export default class extends Controller {
  static values = {
    text: { type: String, default: "" },
    plainWords: { type: Array, default: [] },
    pixelFont: { type: String, default: "square" },
    plainFont: { type: String, default: "sans" },
    tag: { type: String, default: "p" },
    plainWordClass: { type: String, default: "" }
  }

  #booted = false

  connect() {
    const scope = scopeOf(this)
    for (const type of CONTROL_EVENTS) scope.listen(document, type, (event) => this.#tune(event))
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#draw()))
    this.#booted = true
    this.#reflectControls()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  // A button's command (commandfor this element): --pixel-font with a face,
  // --plain-font with sans or mono.
  command(event) {
    const value = event.source?.value
    if (event.command === "--pixel-font" && FACES.includes(value)) this.pixelFontValue = value
    if (event.command === "--plain-font" && Object.hasOwn(PLAIN_FONTS, value)) this.plainFontValue = value
  }

  textValueChanged() { this.#draw() }
  plainWordsValueChanged() { this.#draw() }
  plainWordClassValueChanged() { this.#draw() }

  pixelFontValueChanged() {
    if (!this.#booted || !FACES.includes(this.pixelFontValue)) return
    if (this.element.dataset.face !== this.pixelFontValue) this.element.dataset.face = this.pixelFontValue
    this.#reflectControls()
  }

  plainFontValueChanged() {
    if (!this.#booted || !(Object.hasOwn(PLAIN_FONTS, this.plainFontValue))) return
    this.#draw()
    this.#reflectControls()
  }

  tagValueChanged() {
    if (!this.#booted || !TAGS.includes(this.tagValue)) return
    this.#retag(this.tagValue)
  }

  /**
   * Draws the runs again, only where they differ from what is there.
   *
   * @returns {void}
   */
  #draw() {
    const paragraph = this.#paragraph()
    if (!this.#booted || !paragraph) return
    const runs = split(this.textValue, this.plainWordsValue.map(String))
    const same = runs.length === paragraph.children.length && runs.every(([plain, run], index) => {
      const span = paragraph.children[index]
      return span.textContent === run && (span.dataset.slot === WORD_SLOT) === plain &&
        (!plain || span.className === this.#plainClass())
    })
    if (same) return
    paragraph.replaceChildren(...runs.map(([plain, run]) => {
      const span = document.createElement("span")
      span.textContent = run
      if (plain) {
        span.dataset.slot = WORD_SLOT
        span.className = this.#plainClass()
      }
      return span
    }))
  }

  /**
   * Gives the paragraph another element (p, span or div) with the same
   * attributes and runs. The new element carries the controller and its
   * values, so Stimulus connects a fresh instance on it.
   *
   * @param {string} name
   * @returns {void}
   */
  #retag(name) {
    const root = this.element
    if (root.localName === name) return
    const next = document.createElement(name)
    for (const { name: attribute, value } of root.attributes) next.setAttribute(attribute, value)
    next.replaceChildren(...root.childNodes)
    root.replaceWith(next)
  }

  #plainClass() {
    return [PLAIN_FONTS[this.plainFontValue], this.plainWordClassValue].filter(Boolean).join(" ")
  }

  #paragraph() {
    return this.element
  }

  /**
   * A control naming this paragraph and one of its options moved: take
   * its setting.
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const id = this.element.id
    const control = id && event.target?.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const option = control.getAttribute(OPTION)
    const name = OPTIONS[option]
    if (!name) return

    const setting = String(reading(event) ?? "")
    if (option === "plain_words") {
      const words = setting.split(",").map((word) => word.trim()).filter(Boolean)
      if (JSON.stringify(words) !== JSON.stringify(this.plainWordsValue)) this.plainWordsValue = words
    } else if (option === "tag" && !TAGS.includes(setting)) {
      return
    } else if (option === "pixel_font" && !FACES.includes(setting)) {
      return
    } else if (option === "plain_font" && !(Object.hasOwn(PLAIN_FONTS, setting))) {
      return
    } else if (setting !== this[`${name}Value`]) {
      this[`${name}Value`] = setting
    }
  }

  /**
   * Shows the face and the plain font in use on the --pixel-font and
   * --plain-font buttons.
   *
   * @returns {void}
   */
  #reflectControls() {
    const id = this.element.id
    if (!id) return
    const escaped = CSS.escape(id)
    const pairs = [["--pixel-font", this.pixelFontValue], ["--plain-font", this.plainFontValue]]
    for (const [command, current] of pairs) {
      for (const button of document.querySelectorAll(`[commandfor="${escaped}"][command="${command}"]`)) {
        const pressed = String(button.value === current)
        if (button.getAttribute("aria-pressed") !== pressed) button.setAttribute("aria-pressed", pressed)
      }
    }
  }
}
