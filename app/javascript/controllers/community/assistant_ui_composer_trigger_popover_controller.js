// The trigger popover's browser behaviour. It binds to the composer
// textarea named by its for value: typing the trigger (at the start or after
// whitespace) opens the panel on the categories, text typed after the
// trigger filters items (across every category until one is chosen, then
// within it), ArrowUp/ArrowDown move the highlight (data-highlighted on the
// option, aria-activedescendant on the textarea), Enter or Tab choose,
// Escape closes until the trigger is typed again, and Back or Backspace on
// an empty query returns to the categories. Focus stays in the textarea.
//
// A chosen item is written over the trigger text as `:type[label]{name=id} `
// (`{name=id}` only when id and label differ). In action mode the item's id
// and type post through the server-rendered form instead, and the directive
// stays behind unless remove-on-execute strips the trigger text. Dispatches
// community--assistant-ui-composer-trigger-popover:inserted and :execute
// with { id, type, label }. State is re-applied after a Turbo morph.
//
// Adapted from assistant-ui's composer-trigger-popover (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["view", "category", "item", "back", "empty", "searchEmpty", "form", "itemId", "itemType"]
  static values = { trigger: { type: String, default: "/" }, for: String, mode: { type: String, default: "directive" }, removeOnExecute: Boolean }

  connect() {
    const shown = this.viewTargets.find((view) => !view.hidden && view.dataset.categoryId)
    this.isOpen = !this.element.hidden
    this.activeCategory = shown ? shown.dataset.categoryId : null
    this.query = ""
    this.triggerStart = null
    this.dismissedAt = null
    this.highlightIndex = 0
    this.writing = false

    this.onInput = () => this.detect()
    this.onCaret = (event) => { if (!event.key || /^(Arrow(Left|Right)|Home|End)$/.test(event.key)) this.detect() }
    this.onKeydown = (event) => this.keydown(event)
    this.onBlur = () => this.close()
    this.onPress = (event) => event.preventDefault()
    this.onPointerMove = (event) => this.hover(event)
    this.onClick = (event) => this.click(event)
    this.onMorph = () => queueMicrotask(() => this.render())

    this.element.addEventListener("mousedown", this.onPress)
    this.element.addEventListener("pointermove", this.onPointerMove)
    this.element.addEventListener("click", this.onClick)
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.bind()
    this.render()
  }

  disconnect() {
    this.element.removeEventListener("mousedown", this.onPress)
    this.element.removeEventListener("pointermove", this.onPointerMove)
    this.element.removeEventListener("click", this.onClick)
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.unbind()
  }

  bind() {
    this.textarea = document.getElementById(this.forValue)
    if (!this.textarea) return
    this.textarea.addEventListener("input", this.onInput)
    this.textarea.addEventListener("keydown", this.onKeydown)
    this.textarea.addEventListener("keyup", this.onCaret)
    this.textarea.addEventListener("click", this.onCaret)
    this.textarea.addEventListener("blur", this.onBlur)
    this.textarea.setAttribute("aria-autocomplete", "list")
    this.textarea.setAttribute("aria-haspopup", "listbox")
  }

  unbind() {
    const textarea = this.textarea
    if (!textarea) return
    textarea.removeEventListener("input", this.onInput)
    textarea.removeEventListener("keydown", this.onKeydown)
    textarea.removeEventListener("keyup", this.onCaret)
    textarea.removeEventListener("click", this.onCaret)
    textarea.removeEventListener("blur", this.onBlur)
    for (const name of ["aria-autocomplete", "aria-haspopup", "aria-expanded", "aria-controls", "aria-activedescendant"]) {
      textarea.removeAttribute(name)
    }
    this.textarea = null
  }

  // Reads the text before the caret for an open trigger and its query.
  detect() {
    const textarea = this.textarea
    if (this.writing || !textarea) return
    const trigger = this.triggerValue
    const caret = textarea.selectionStart
    const before = textarea.value.slice(0, caret)
    const start = before.lastIndexOf(trigger)
    const query = start < 0 ? "" : before.slice(start + trigger.length)
    const valid = start >= 0 && textarea.selectionEnd === caret && !/\s/.test(query) && (start === 0 || /\s/.test(before[start - 1]))
    if (!valid) {
      this.dismissedAt = null
      this.close()
      return
    }
    if (this.dismissedAt === start) return
    if (!this.isOpen || this.triggerStart !== start) this.activeCategory = null
    if (!this.isOpen || this.query !== query || this.triggerStart !== start) this.highlightIndex = 0
    this.isOpen = true
    this.triggerStart = start
    this.query = query
    this.render()
  }

  keydown(event) {
    if (!this.isOpen || event.isComposing) return
    const options = this.options()
    switch (event.key) {
      case "ArrowDown":
      case "ArrowUp":
        event.preventDefault()
        if (!options.length) return
        this.highlightIndex = (this.highlightIndex + (event.key === "ArrowDown" ? 1 : -1) + options.length) % options.length
        this.render()
        options[this.highlightIndex]?.scrollIntoView?.({ block: "nearest" })
        break
      case "Enter":
      case "Tab":
        if (event.shiftKey || !options.length) return
        event.preventDefault()
        this.choose(options[this.highlightIndex])
        break
      case "Escape":
        event.preventDefault()
        this.dismissedAt = this.triggerStart
        this.close()
        break
      case "Backspace":
        if (this.activeCategory !== null && this.query === "") {
          event.preventDefault()
          this.back()
        }
        break
    }
  }

  hover(event) {
    const option = event.target.closest?.("[role=option]")
    const index = this.options().indexOf(option)
    if (index < 0 || index === this.highlightIndex) return
    this.highlightIndex = index
    this.render()
  }

  click(event) {
    if (this.backTargets.some((back) => back.contains(event.target))) {
      this.back()
      return
    }
    const option = event.target.closest?.("[role=option]")
    if (option && this.element.contains(option)) this.choose(option)
  }

  choose(option) {
    if (!option) return
    if (this.categoryTargets.includes(option)) {
      this.activeCategory = option.dataset.categoryId
      this.highlightIndex = 0
      this.render()
      return
    }
    const item = { id: option.dataset.itemId, type: option.dataset.itemType, label: option.dataset.label }
    const directive = `:${item.type}[${item.label}]${item.id !== item.label ? `{name=${item.id}}` : ""} `
    if (this.modeValue === "action") {
      this.dispatch("execute", { detail: item })
      this.write(this.removeOnExecuteValue ? "" : directive)
      if (this.hasFormTarget) {
        this.itemIdTarget.value = item.id
        this.itemTypeTarget.value = item.type
        this.formTarget.requestSubmit()
      }
    } else {
      this.write(directive)
      this.dispatch("inserted", { detail: item })
    }
    this.close()
  }

  // Replaces the trigger and its query (or inserts at the caret) with text.
  write(text) {
    const textarea = this.textarea
    if (!textarea) return
    const caret = textarea.selectionStart
    const start = this.triggerStart ?? caret
    textarea.value = textarea.value.slice(0, start) + text + textarea.value.slice(caret)
    textarea.setSelectionRange(start + text.length, start + text.length)
    this.writing = true
    textarea.dispatchEvent(new Event("input", { bubbles: true }))
    this.writing = false
  }

  back() {
    this.activeCategory = null
    this.highlightIndex = 0
    this.render()
  }

  close() {
    if (!this.isOpen && this.element.hidden) return
    this.isOpen = false
    this.activeCategory = null
    this.triggerStart = null
    this.render()
  }

  // The current view: categories, one category's items, or a search across all.
  view() {
    if (!this.isOpen) return null
    if (this.activeCategory !== null) return "items"
    return this.query ? "search" : "categories"
  }

  matches(item) {
    const query = this.query.toLowerCase()
    return !query || item.dataset.label.toLowerCase().includes(query) || item.dataset.itemId.toLowerCase().includes(query)
  }

  // The visible options, in order.
  options() {
    const view = this.view()
    if (!view) return []
    if (view === "categories") return this.categoryTargets
    return this.itemTargets.filter((item) => !item.hidden && !item.closest("[hidden]"))
  }

  render() {
    const view = this.view()
    this.element.hidden = !view
    if (view) this.element.dataset.view = view
    let found = 0
    for (const panel of this.viewTargets) {
      const id = panel.dataset.categoryId
      if (id === undefined) {
        panel.hidden = view !== "categories"
        continue
      }
      const items = this.itemTargets.filter((item) => panel.contains(item))
      let shown = 0
      for (const item of items) {
        item.hidden = view !== "categories" && !this.matches(item)
        if (!item.hidden) shown++
      }
      panel.hidden = !(view === "items" && id === this.activeCategory) && !(view === "search" && shown > 0)
      if (!panel.hidden) found += shown
      for (const back of this.backTargets) if (panel.contains(back)) back.hidden = view === "search"
      for (const empty of this.emptyTargets) if (panel.contains(empty)) empty.hidden = shown > 0 || view === "search"
    }
    if (this.hasSearchEmptyTarget) this.searchEmptyTarget.hidden = !(view === "search" && found === 0)

    const options = this.options()
    this.highlightIndex = Math.min(Math.max(this.highlightIndex, 0), Math.max(options.length - 1, 0))
    for (const option of [...this.categoryTargets, ...this.itemTargets]) {
      const on = options[this.highlightIndex] === option
      option.setAttribute("aria-selected", String(on))
      if (on) option.dataset.highlighted = "true"
      else delete option.dataset.highlighted
    }
    this.reflect(options[this.highlightIndex])
  }

  // Mirrors the open state and the highlight onto the textarea.
  reflect(highlighted) {
    const textarea = this.textarea
    if (!textarea) return
    textarea.setAttribute("aria-expanded", String(!this.element.hidden))
    const listbox = highlighted?.closest("[role=listbox]") ?? this.viewTargets.find((panel) => !panel.hidden)?.querySelector("[role=listbox]")
    if (!this.element.hidden && listbox?.id) textarea.setAttribute("aria-controls", listbox.id)
    else textarea.removeAttribute("aria-controls")
    if (!this.element.hidden && highlighted) textarea.setAttribute("aria-activedescendant", highlighted.id)
    else textarea.removeAttribute("aria-activedescendant")
  }
}
