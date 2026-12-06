// The token field's typing surface. A token is a run the pattern matched
// when it was typed or pasted, and it stays a token until it is removed:
// an edit matches only the text it put in (from the start of its run up
// to the caret, read in the context of the whole text), never the rest,
// as the original does. The surface is rebuilt only when the runs
// changed, with the caret kept at the same text offset; Backspace and
// Delete take a token whole, a click selects one, and every token a
// selection covers wears data-selected. Enter adds a line when
// multiline, otherwise dispatches :submit. The plain text rides a hidden
// input and a :change event.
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
    this.#sync(String(event.inputType || "").startsWith("insert"))
  }

  composed() {
    if (!this.disabledValue) this.#sync(true)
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

    const runs = this.#runs()
    const token = runs.find((run) =>
      run.type === "token" && (event.key === "Backspace" ? run.end === start : run.start === start))
    if (!token) return

    event.preventDefault()
    this.#render(this.#merge(runs.filter((run) => run !== token)), token.start)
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

  // Puts the chunk in place of the selection. A token the selection
  // reaches into goes whole; the chunk is matched with the text before it
  // in its run, and the runs around it stay as they are.
  #insert(chunk) {
    const { start, end } = this.#range()
    const before = []
    const after = []
    for (const run of this.#runs()) {
      if (run.type === "token") {
        if (run.end <= start || (start === end && run.start < start)) before.push(run)
        else if (run.start >= end) after.push(run)
      } else {
        if (run.start < start) before.push({ type: "text", text: run.text.slice(0, Math.min(start, run.end) - run.start) })
        if (run.end > end) after.push({ type: "text", text: run.text.slice(Math.max(end, run.start) - run.start) })
      }
    }
    const caret = before.reduce((length, run) => length + run.text.length, 0) + chunk.length
    const runs = this.#merge([...before, { type: "text", text: chunk }, ...after])
    this.#render(this.#tokenizeBefore(runs, caret), caret)
  }

  // After a native edit, the text just typed becomes tokens where it
  // matches; a deletion matches nothing, so the tokens beside it stay
  // tokens. The DOM is left alone (native undo keeps working) unless the
  // runs changed.
  #sync(inserted) {
    const caret = this.#range().end
    let runs = this.#runs()
    if (inserted) runs = this.#tokenizeBefore(runs, caret)
    const current = this.#domSegments()
    const same = runs.length === current.length &&
      runs.every((run, i) => run.type === current[i].type && run.text === current[i].text)
    const text = runs.map((run) => run.text).join("")
    if (same && text.length > 0) {
      this.#emit(text)
    } else {
      this.#render(runs, caret)
    }
  }

  // Matches the pattern in the text run that holds the caret, from the
  // run's start up to the caret. The whole text is matched so the
  // pattern sees what lies around the run; only matches inside that
  // stretch become tokens.
  #tokenizeBefore(runs, caret) {
    const index = runs.findIndex((run) => run.type === "text" && run.start < caret && caret <= run.end)
    if (index < 0) return runs
    const run = runs[index]
    const text = runs.map((each) => each.text).join("")
    const found = this.#segments(text).filter((piece) =>
      piece.type === "token" && piece.start >= run.start && piece.end <= caret)
    if (!found.length) return runs
    const pieces = []
    let at = run.start
    for (const token of found) {
      if (token.start > at) pieces.push({ type: "text", text: text.slice(at, token.start) })
      pieces.push({ type: "token", text: token.text })
      at = token.end
    }
    if (at < run.end) pieces.push({ type: "text", text: text.slice(at, run.end) })
    return this.#merge([...runs.slice(0, index), ...pieces, ...runs.slice(index + 1)])
  }

  // The surface as runs with text offsets: token spans are tokens; text,
  // and anything else the browser put in, is text.
  #runs() {
    const runs = []
    for (const node of this.inputTarget.childNodes) {
      if (node.nodeType !== Node.TEXT_NODE && node.nodeType !== Node.ELEMENT_NODE) continue
      const isToken = node.nodeType === Node.ELEMENT_NODE && node.dataset.slot === TOKEN
      runs.push({ type: isToken ? "token" : "text", text: node.textContent })
    }
    return this.#merge(runs)
  }

  // Joins neighbouring text runs, drops empty ones and numbers the offsets.
  #merge(runs) {
    const merged = []
    let at = 0
    for (const run of runs) {
      if (!run.text) continue
      const last = merged[merged.length - 1]
      if (run.type === "text" && last?.type === "text") {
        last.text += run.text
        last.end += run.text.length
      } else {
        merged.push({ type: run.type, text: run.text, start: at, end: at + run.text.length })
      }
      at += run.text.length
    }
    return merged
  }

  #render(runs, caret) {
    const input = this.inputTarget
    const fragment = document.createDocumentFragment()
    for (const run of runs) {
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
    this.#emit(runs.map((run) => run.text).join(""))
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
