// Adapted from assistant-ui's quote (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
//
// Two pieces share this controller, told apart by the piece value.
//
// toolbar: watches selectionchange and shows the floating toolbar, fixed
// above the selection (below it when there is no room, kept inside the
// viewport), only while a non-empty selection lies inside ONE message of
// its thread: an element with data-role whose id is message_<id>, inside
// the scope value's element (by default the toolbar's parent). It hides
// when the selection collapses or leaves, when the selection scrolls out
// of view, and on Escape (until the selection changes). Pressing the
// toolbar keeps the selection; Quote dispatches assistant-ui-quote:set with
// { text, message_id } on window, then clears the selection.
//
// composer: listens for assistant-ui-quote:set, fills the preview's text and
// its hidden fields and shows it at once; Dismiss clears and hides it and
// returns focus to the composer's textarea. A Turbo morph puts the server's
// markup back, so the local quote is re-applied unless the server sent a
// different one.
import { Controller } from "@hotwired/stimulus"

const EVENT = "assistant-ui-quote:set"
const GAP = 8

export default class extends Controller {
  static targets = ["text", "textField", "messageField"]
  static values = { piece: String, scope: String, text: String, messageId: String }

  connect() {
    this.onMorph = () => queueMicrotask(() => this.reapply())
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    if (this.pieceValue === "toolbar") this.connectToolbar()
    else this.connectComposer()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    document.removeEventListener("selectionchange", this.onSelection)
    document.removeEventListener("keydown", this.onKeydown)
    window.removeEventListener("scroll", this.onScroll, true)
    window.removeEventListener("resize", this.onScroll)
    window.removeEventListener(EVENT, this.onSet)
  }

  // -- toolbar ---------------------------------------------------------------

  connectToolbar() {
    this.selected = null
    this.dismissedText = null
    this.onSelection = () => { this.dismissedText = null; this.track() }
    this.onScroll = () => this.track()
    this.onKeydown = (event) => { if (event.key === "Escape" && this.selected) this.escape() }
    document.addEventListener("selectionchange", this.onSelection)
    document.addEventListener("keydown", this.onKeydown)
    window.addEventListener("scroll", this.onScroll, true)
    window.addEventListener("resize", this.onScroll)
    this.track()
  }

  thread() {
    if (this.scopeValue) return this.element.closest(this.scopeValue) || document.querySelector(this.scopeValue)
    return this.element.parentElement
  }

  messageOf(node) {
    const element = node && (node.nodeType === Node.ELEMENT_NODE ? node : node.parentElement)
    const message = element && element.closest("[data-role][id^='message_']")
    const thread = this.thread()
    return message && thread && thread.contains(message) ? message : null
  }

  // The current selection when it is non-empty and inside one message.
  selection() {
    const selection = window.getSelection()
    if (!selection || selection.isCollapsed || selection.rangeCount === 0) return null
    const text = selection.toString().trim()
    if (!text) return null
    const message = this.messageOf(selection.anchorNode)
    if (!message || message !== this.messageOf(selection.focusNode)) return null
    return { text, message, range: selection.getRangeAt(0) }
  }

  track() {
    const found = this.selection()
    if (!found || found.text === this.dismissedText) return this.hide()
    const rect = found.range.getBoundingClientRect()
    if (rect.bottom < 0 || rect.top > window.innerHeight || (rect.width === 0 && rect.height === 0)) return this.hide()
    this.selected = { text: found.text, messageId: found.message.id.replace(/^message_/, "") }
    this.place(rect)
  }

  place(rect) {
    const toolbar = this.element
    toolbar.hidden = false
    const width = toolbar.offsetWidth
    const height = toolbar.offsetHeight
    let top = rect.top - height - GAP
    if (top < GAP) top = rect.bottom + GAP
    top = Math.min(Math.max(top, GAP), window.innerHeight - height - GAP)
    const left = Math.min(Math.max(rect.left + rect.width / 2 - width / 2, GAP), window.innerWidth - width - GAP)
    toolbar.style.top = `${Math.round(top)}px`
    toolbar.style.left = `${Math.round(left)}px`
  }

  hide() {
    this.selected = null
    this.element.hidden = true
  }

  // Pressing the toolbar must not collapse the selection it quotes.
  hold(event) {
    event.preventDefault()
  }

  escape() {
    this.dismissedText = this.selected && this.selected.text
    this.hide()
  }

  quote(event) {
    event.preventDefault()
    const selected = this.selected
    if (!selected) return
    window.dispatchEvent(new CustomEvent(EVENT, { bubbles: true, detail: { text: selected.text, message_id: selected.messageId } }))
    window.getSelection()?.removeAllRanges()
    this.hide()
  }

  // -- composer --------------------------------------------------------------

  connectComposer() {
    this.serverQuote = this.renderedQuote()
    this.localQuote = this.serverQuote
    this.onSet = (event) => this.set(event.detail)
    window.addEventListener(EVENT, this.onSet)
  }

  renderedQuote() {
    return this.textValue ? { text: this.textValue, message_id: this.messageIdValue } : null
  }

  set(detail) {
    if (!detail || !detail.text) return
    this.localQuote = { text: String(detail.text), message_id: String(detail.message_id ?? "") }
    this.show(this.localQuote)
  }

  show(quote) {
    const text = quote ? quote.text : ""
    const id = quote ? quote.message_id : ""
    if (this.hasTextTarget) this.textTarget.textContent = text
    for (const [target, value] of [[this.hasTextFieldTarget && this.textFieldTarget, text], [this.hasMessageFieldTarget && this.messageFieldTarget, id]]) {
      if (!target) continue
      target.value = value
      target.disabled = !quote
    }
    this.element.hidden = !quote
  }

  dismiss(event) {
    event.preventDefault()
    this.localQuote = null
    this.show(null)
    const textarea = this.element.closest("form")?.querySelector("textarea")
    if (textarea) textarea.focus()
  }

  // -- both ------------------------------------------------------------------

  reapply() {
    if (this.pieceValue === "toolbar") return this.track()
    const rendered = this.renderedQuote()
    if (JSON.stringify(rendered) !== JSON.stringify(this.serverQuote)) {
      this.serverQuote = rendered
      this.localQuote = rendered
    }
    this.show(this.localQuote)
  }
}
