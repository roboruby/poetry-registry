import { Controller } from "@hotwired/stimulus"

// The thread search's browser work. Typing filters the server-rendered
// rows at once (title and preview, case-insensitive substring), hides a
// group with its last row, orders the groups by their first match (pinned
// first) and shows the no-match status; ArrowUp and ArrowDown move the
// active row with wrap-around (from the edge the key implies when the
// active row is filtered out) and scroll it into view. With the hidden
// form (select_url:), a click on a row or Enter on the active match posts
// its id; mousedown on a row keeps focus in the input. It dispatches
// query-change {query} and active-change {id}. The active row is read
// from the markup's aria-selected, so a server render or a morph is the
// truth.
//
// Adapted from @assistant-ui/elements-thread-search (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
const SLOT = "assistant-ui-elements-thread-search"
const OPTION = `[data-slot="${SLOT}-option"]`
const GROUP = `[data-slot="${SLOT}-group"]`
const TITLE = `[data-slot="${SLOT}-title"]`
const PREVIEW = `[data-slot="${SLOT}-preview"]`
const LIST = `[data-slot="${SLOT}-list"]`
const EMPTY = `[data-slot="${SLOT}-empty"]`
const QUERY = `[data-slot="${SLOT}-query"]`

export default class extends Controller {
  static targets = ["input", "form"]

  #resyncQueued = false

  connect() {
    if (this.hasInputTarget) this.#apply(this.inputTarget.value)
  }

  filter(event) {
    if (!this.hasInputTarget || event.target !== this.inputTarget) return

    const query = this.inputTarget.value
    this.#apply(query)
    this.dispatch("query-change", { detail: { query } })
  }

  key(event) {
    if (!this.hasInputTarget || event.target !== this.inputTarget) return
    if (event.isComposing || event.keyCode === 229) return

    if (event.key === "ArrowDown") {
      if (this.#move(1)) event.preventDefault()
    } else if (event.key === "ArrowUp") {
      if (this.#move(-1)) event.preventDefault()
    } else if (event.key === "Enter") {
      const id = this.#activeId()
      const active = this.#ordered().find((option) => option.dataset.threadId === id)
      if (active && this.hasFormTarget) {
        event.preventDefault()
        this.#select(id)
      }
    }
  }

  // Keep focus in the input when a row is pressed (selectable rows only).
  hold(event) {
    if (this.hasFormTarget && this.#optionFrom(event)) event.preventDefault()
  }

  pick(event) {
    if (!this.hasFormTarget) return

    const option = this.#optionFrom(event)
    if (!option) return

    this.#activate(option.dataset.threadId)
    this.#select(option.dataset.threadId)
  }

  // A morph puts the server's markup back; re-apply the live query over it.
  resync() {
    if (this.#resyncQueued) return

    this.#resyncQueued = true
    queueMicrotask(() => {
      this.#resyncQueued = false
      if (this.hasInputTarget) this.#apply(this.inputTarget.value)
    })
  }

  #optionFrom(event) {
    const option = event.target.closest?.(OPTION)
    return option && this.element.contains(option) ? option : null
  }

  #options() {
    return Array.from(this.element.querySelectorAll(OPTION))
  }

  #ordered() {
    return this.#options().filter((option) => !option.hidden && !option.closest(GROUP)?.hidden)
  }

  #activeId() {
    return this.#options().find((option) => option.getAttribute("aria-selected") === "true")?.dataset.threadId ?? null
  }

  #matches(option, needle) {
    const title = option.querySelector(TITLE)?.textContent ?? ""
    const preview = option.querySelector(PREVIEW)?.textContent ?? ""
    return `${title} ${preview}`.toLowerCase().includes(needle)
  }

  #apply(query) {
    const needle = query.toLowerCase()
    let any = false

    for (const option of this.#options()) {
      const show = this.#matches(option, needle)
      if (option.hidden === show) option.hidden = !show
      if (show) any = true
    }

    const list = this.element.querySelector(LIST)
    const groups = Array.from(this.element.querySelectorAll(GROUP))
    for (const group of groups) {
      const show = Array.from(group.querySelectorAll(OPTION)).some((option) => !option.hidden)
      if (group.hidden === show) group.hidden = !show
    }

    // Pinned first, then each group in the order its first match appears.
    const key = (group) => {
      if (group.dataset.pinned === "true") return [-1, -1]
      const first = Array.from(group.querySelectorAll(OPTION)).find((option) => !option.hidden)
      return [first ? Number(first.dataset.index) : Infinity, Number(group.dataset.order)]
    }
    const sorted = [...groups].sort((a, b) => {
      const [a1, a2] = key(a)
      const [b1, b2] = key(b)
      return a1 === b1 ? a2 - b2 : a1 - b1
    })
    if (list && sorted.some((group, i) => group !== groups[i])) {
      for (const group of sorted) list.appendChild(group)
    }

    const empty = this.element.querySelector(EMPTY)
    if (empty && empty.hidden === !any) empty.hidden = any
    const echo = this.element.querySelector(QUERY)
    if (echo && echo.textContent !== query) echo.textContent = query

    this.#describe()
  }

  #describe() {
    if (!this.hasInputTarget) return

    const id = this.#activeId()
    const active = this.#ordered().find((option) => option.dataset.threadId === id)
    if (active) {
      if (this.inputTarget.getAttribute("aria-activedescendant") !== active.id) {
        this.inputTarget.setAttribute("aria-activedescendant", active.id)
      }
    } else if (this.inputTarget.hasAttribute("aria-activedescendant")) {
      this.inputTarget.removeAttribute("aria-activedescendant")
    }
  }

  #move(delta) {
    const ordered = this.#ordered()
    if (ordered.length === 0) return false

    const at = ordered.findIndex((option) => option.dataset.threadId === this.#activeId())
    const from = at === -1 ? (delta > 0 ? -1 : 0) : at
    const next = ordered[(from + delta + ordered.length) % ordered.length]
    if (!next) return false

    this.#activate(next.dataset.threadId)
    next.scrollIntoView({ block: "nearest" })
    return true
  }

  #activate(id) {
    for (const option of this.#options()) {
      const selected = String(option.dataset.threadId === id)
      if (option.getAttribute("aria-selected") !== selected) option.setAttribute("aria-selected", selected)
    }
    this.#describe()
    this.dispatch("active-change", { detail: { id } })
  }

  #select(id) {
    const field = this.formTarget.querySelector('input[name="thread_id"]')
    if (field) field.value = id
    this.formTarget.requestSubmit()
  }
}
