// The token field's typing surface: the text is the state, and the
// tokens are the runs the pattern matches. After each edit the surface
// is rebuilt only when the token runs changed, with the caret kept at
// the same text offset; Backspace and Delete take a token whole, a click
// selects one, and every token a selection covers wears data-selected.
// Enter adds a line when multiline, otherwise dispatches :submit. The
// plain text rides a hidden input and a :change event.
//
// Adapted from React Aria's CSS TokenField (Apache-2.0, Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const TOKEN = "react-aria-css-tokenfield-token"

export default class extends Controller {
  static targets = ["input", "hidden"]
  static values = { pattern: String, multiline: Boolean, disabled: Boolean }
  static events = ["change", "submit"]

  connect() {
    this.onSelection = () => this.#markSelected()
    document.addEventListener("selectionchange", this.onSelection)
  }

  disconnect() {
    document.removeEventListener("selectionchange", this.onSelection)
  }

  input(event) {
    if (this.disabledValue || event.isComposing) return
    this.#sync()
  }

  composed() {
    if (!this.disabledValue) this.#sync()
  }

  keydown(event) {
    if (this.disabledValue || event.isComposing || event.keyCode === 229) return

    if (event.key === "Enter") {
      event.preventDefault()
      if (this.multilineValue) this.#insert("\n")
      else this.dispatch("submit", { detail: { value: this.#text() } })
      return
    }

    if (event.key !== "Backspace" && event.key !== "Delete") return
    const { start, end } = this.#range()
    if (start !== end) return

    const text = this.#text()
    const token = this.#segments(text).find((run) =>
      run.type === "token" && (event.key === "Backspace" ? run.end === start : run.start === start))
    if (!token) return

    event.preventDefault()
    this.#render(text.slice(0, token.start) + text.slice(token.end), token.start)
  }

  paste(event) {
    event.preventDefault()
    if (this.disabledValue) return
    let text = event.clipboardData?.getData("text/plain") || ""
    if (!this.multilineValue) text = text.replace(/\r?\n/g, " ")
    this.#insert(text.replace(/\r\n?/g, "\n"))
  }

  drop(event) {
    event.preventDefault()
  }

  pick(event) {
    const token = event.target.closest?.(`[data-slot="${TOKEN}"]`)
    if (!token || this.disabledValue) return
    const range = document.createRange()
    range.selectNode(token)
    const selection = window.getSelection()
    selection.removeAllRanges()
    selection.addRange(range)
  }

  #insert(chunk) {
    const text = this.#text()
    const { start, end } = this.#range()
    this.#render(text.slice(0, start) + chunk + text.slice(end), start + chunk.length)
  }

  // Re-tokenize after a native edit; the DOM is left alone (native undo
  // keeps working) unless the token runs changed.
  #sync() {
    const text = this.#text()
    const next = this.#segments(text)
    const current = this.#domSegments()
    const same = next.length === current.length &&
      next.every((run, i) => run.type === current[i].type && run.text === current[i].text)
    if (same && text.length > 0) {
      this.#emit(text)
    } else {
      this.#render(text, this.#range().end)
    }
  }

  #render(text, caret) {
    const input = this.inputTarget
    const fragment = document.createDocumentFragment()
    for (const run of this.#segments(text)) {
      if (run.type === "text") {
        fragment.append(document.createTextNode(run.text))
      } else {
        const token = document.createElement("span")
        token.setAttribute("contenteditable", "false")
        token.dataset.slot = TOKEN
        token.className = "cursor-default whitespace-nowrap"
        token.textContent = run.text
        fragment.append(token)
      }
    }
    input.replaceChildren(fragment)
    this.#placeCaret(caret)
    this.#emit(text)
  }

  #emit(text) {
    if (this.hasHiddenTarget) this.hiddenTarget.value = text
    this.#markSelected()
    this.dispatch("change", { detail: { value: text } })
  }

  #placeCaret(caret) {
    const input = this.inputTarget
    const range = document.createRange()
    let at = 0
    let placed = false
    for (const node of input.childNodes) {
      const length = node.textContent.length
      if (node.nodeType === Node.TEXT_NODE) {
        if (caret <= at + length) {
          range.setStart(node, caret - at)
          placed = true
          break
        }
      } else if (caret <= at) {
        range.setStartBefore(node)
        placed = true
        break
      } else if (caret <= at + length) {
        range.setStartAfter(node)
        placed = true
        break
      }
      at += length
    }
    if (!placed) range.selectNodeContents(input)
    range.collapse(placed)
    const selection = window.getSelection()
    selection.removeAllRanges()
    selection.addRange(range)
  }

  #text() {
    return this.inputTarget.textContent
  }

  #segments(text) {
    const runs = []
    if (!this.patternValue) return text ? [{ type: "text", text, start: 0, end: text.length }] : runs
    let at = 0
    for (const match of text.matchAll(new RegExp(this.patternValue, "gu"))) {
      const from = match.index
      const to = from + match[0].length
      if (to === from) continue
      if (from > at) runs.push({ type: "text", text: text.slice(at, from), start: at, end: from })
      runs.push({ type: "token", text: match[0], start: from, end: to })
      at = to
    }
    if (at < text.length) runs.push({ type: "text", text: text.slice(at), start: at, end: text.length })
    return runs
  }

  // The surface as it stands: token spans, and every other run of text merged.
  #domSegments() {
    const runs = []
    for (const node of this.inputTarget.childNodes) {
      const isToken = node.nodeType === Node.ELEMENT_NODE && node.dataset.slot === TOKEN
      const text = node.textContent
      if (isToken) {
        runs.push({ type: "token", text })
      } else if (node.nodeType === Node.TEXT_NODE && text) {
        const last = runs[runs.length - 1]
        if (last?.type === "text") last.text += text
        else runs.push({ type: "text", text })
      } else if (node.nodeType === Node.ELEMENT_NODE) {
        runs.push({ type: "foreign", text })
      }
    }
    return runs
  }

  // The selection as text offsets inside the surface; the end of the text
  // when the selection is elsewhere.
  #range() {
    const input = this.inputTarget
    const selection = window.getSelection()
    const length = this.#text().length
    if (!selection.rangeCount) return { start: length, end: length }
    const range = selection.getRangeAt(0)
    if (!input.contains(range.startContainer) || !input.contains(range.endContainer)) return { start: length, end: length }
    return { start: this.#offset(range.startContainer, range.startOffset), end: this.#offset(range.endContainer, range.endOffset) }
  }

  #offset(node, offset) {
    const range = document.createRange()
    range.setStart(this.inputTarget, 0)
    range.setEnd(node, offset)
    return range.toString().length
  }

  #markSelected() {
    const selection = window.getSelection()
    const range = selection.rangeCount && !selection.isCollapsed ? selection.getRangeAt(0) : null
    for (const token of this.inputTarget.querySelectorAll(`[data-slot="${TOKEN}"]`)) {
      if (range && range.intersectsNode(token)) token.setAttribute("data-selected", "")
      else token.removeAttribute("data-selected")
    }
  }
}
