// The combo box's filtering, highlight and selection. Focus stays in the
// input (aria-activedescendant moves the highlight); typing filters the
// options by label and opens the list, the chevron button or an arrow key
// opens the whole list, Enter or a click picks, Escape and blur close. In
// single mode a pick writes its label into the input and closes, and blur
// reverts the text to the picked label (or clears the pick when the input
// is empty). With custom values allowed, blur, Enter and Escape keep typed
// text that matches no option as the value instead. In multiple mode a
// pick toggles, the input clears, the list stays open and the line under
// the field names the selection. Each change is shown at once, written to
// the hidden fields, and dispatched as
// community--react-aria-css-combobox:change with detail { value, values }.
// A section whose options are all filtered away hides with them.
//
// With a src value the options come from the host: typing (and opening)
// asks src for JSON options matching the text, a quarter second after the
// last key, and the list shows what it answers; the listbox is aria-busy
// meanwhile. As the original does, a polite log announces how many
// options the list shows when it opens and whenever the count changes, and
// a single pick ("Kangaroo, selected").
//
// The popup is a manual popover shown in the browser's top layer while it
// is open, so no ancestor's overflow clips it and no stacking context
// covers it; it stays where it was rendered, so its styles and actions
// still apply. Positioning is Poetry's popper on the same root.
//
// Adapted from React Aria's css-combobox (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const ITEM = '[data-slot="react-aria-css-combobox-item"]'
const SECTION = '[data-slot="react-aria-css-combobox-section"]'
const LIST = '[data-slot="react-aria-css-combobox-list"]'
const TEMPLATE = '[data-slot="react-aria-css-combobox-template"]'

export default class extends Controller {
  static targets = ["input", "button", "popover", "announcer"]
  static values = { multiple: Boolean, custom: Boolean, src: String, queryParam: { type: String, default: "q" } }
  static events = ["change"]

  connect() {
    this.morphed = () => this.closeNow()
    this.element.addEventListener("turbo:morph-element", this.morphed)
    this.loaded = 0
    if (this.isOpen()) this.raise()
  }

  disconnect() {
    clearTimeout(this.hideTimer)
    clearTimeout(this.loadTimer)
    this.request?.abort()
    this.element.removeEventListener("turbo:morph-element", this.morphed)
    this.lower()
  }

  // --- actions -------------------------------------------------------------

  typed() {
    if (this.srcValue) {
      this.open()
      this.load(this.inputTarget.value, { wait: true })
      return
    }

    const any = this.filter(this.inputTarget.value)
    if (any) this.open()
    else this.close()
  }

  keydown(event) {
    if (event.isComposing || event.keyCode === 229) return

    switch (event.key) {
      case "ArrowDown":
      case "ArrowUp": {
        event.preventDefault()
        const down = event.key === "ArrowDown"
        if (!this.isOpen()) {
          this.reveal()
          const items = this.visibleItems()
          this.highlight(down ? items[0] : items[items.length - 1])
        } else {
          this.move(down ? 1 : -1)
        }
        break
      }
      case "Enter": {
        const item = this.highlighted()
        if (this.isOpen() && item) {
          event.preventDefault()
          this.pick(item)
        } else if (this.customValue && this.inputTarget.value.trim() !== "") {
          if (this.isOpen()) event.preventDefault()
          this.close()
          this.settle()
        }
        break
      }
      case "Escape": {
        if (!this.isOpen()) return
        event.preventDefault()
        event.stopPropagation()
        this.close()
        if (this.customValue && !this.selectedItems().length) return
        if (!this.multipleValue) this.revert()
        break
      }
      case "Tab":
        this.close()
        break
    }
  }

  blurred() {
    this.close()
    if (this.multipleValue) {
      this.inputTarget.value = ""
    } else if (this.inputTarget.value.trim() === "") {
      if (this.selectedItems().length || this.customText()) this.commit(null)
    } else if (this.customValue) {
      this.settle()
    } else {
      this.revert()
    }
  }

  // Keeps focus in the input while the button or the list is pressed.
  hold(event) {
    event.preventDefault()
    if (document.activeElement !== this.inputTarget) this.inputTarget.focus()
  }

  toggle() {
    if (this.isOpen()) return this.close()

    this.inputTarget.focus()
    this.reveal()
  }

  press(event) {
    const item = event.target.closest(ITEM)
    if (item && this.element.contains(item)) this.pick(item)
  }

  hover(event) {
    if (event.pointerType === "touch") return
    const item = event.target.closest(ITEM)
    if (item && !item.hasAttribute("data-disabled") && !item.hasAttribute("data-focused")) this.highlight(item)
  }

  // --- internals -------------------------------------------------------------

  // Opens the whole list: every option, or src's answer for no text.
  reveal() {
    if (this.srcValue) {
      this.open()
      this.load("")
    } else {
      this.filter("")
      this.open()
    }
  }

  pick(item) {
    if (item.hasAttribute("data-disabled")) return

    if (this.multipleValue) {
      this.mark(item, !item.hasAttribute("data-selected"))
      this.inputTarget.value = ""
      if (this.srcValue) this.load("")
      else this.filter("")
      this.highlight(item)
      this.sync(item)
    } else {
      this.commit(item)
      this.close()
      this.announce(`${item.dataset.label}, selected`)
    }
  }

  commit(item) {
    for (const other of this.items()) this.mark(other, other === item)
    this.inputTarget.value = item ? item.dataset.label : ""
    this.sync(item)
  }

  // Custom values: text that names an option picks it; any other text is
  // the value itself, and no option is selected.
  settle() {
    const text = this.inputTarget.value
    const named = this.items().find((i) => i.dataset.label === text && !i.hasAttribute("data-disabled"))
    if (named) {
      if (!named.hasAttribute("data-selected")) this.commit(named)
      return
    }
    if (!this.selectedItems().length && this.customText() === text) return

    for (const other of this.items()) this.mark(other, false)
    this.sync(null, text)
  }

  revert() {
    const [item] = this.selectedItems()
    this.inputTarget.value = item ? item.dataset.label : ""
  }

  mark(item, on) {
    item.toggleAttribute("data-selected", on)
    item.setAttribute("aria-selected", String(on))
  }

  sync(item, text = null) {
    const selected = this.selectedItems()
    const values = text === null ? selected.map((i) => i.dataset.value) : [ text ]

    const line = this.element.querySelector('[data-slot="react-aria-css-combobox-value"]')
    if (line) {
      const labels = selected.map((i) => i.dataset.label)
      line.toggleAttribute("data-placeholder", labels.length === 0)
      line.textContent = labels.length ? this.list(labels) : line.dataset.placeholderText
    }

    const holder = this.fields()
    if (holder) {
      const name = holder.dataset.name
      holder.replaceChildren(...values.map((value) => {
        const input = document.createElement("input")
        input.type = "hidden"
        input.name = name
        input.value = value
        return input
      }))
    }

    const value = text === null ? item?.dataset.value ?? null : text
    this.dispatch("change", { detail: { value, values } })
  }

  // The custom value last kept, when no option is selected.
  customText() {
    if (!this.customValue) return null
    const kept = this.fields()?.querySelector("input")?.value
    return kept && !this.selectedItems().length ? kept : null
  }

  fields() {
    return this.element.querySelector('[data-slot="react-aria-css-combobox-fields"]')
  }

  list(labels) {
    try {
      return new Intl.ListFormat(document.documentElement.lang || undefined, { type: "conjunction" }).format(labels)
    } catch {
      return labels.join(", ")
    }
  }

  filter(query) {
    const needle = query.trim().toLocaleLowerCase()
    let any = false
    for (const item of this.items()) {
      const match = needle === "" || item.dataset.label.toLocaleLowerCase().includes(needle)
      item.hidden = !match
      any ||= match
    }
    this.hideEmptySections()
    this.clearHighlight()
    if (any && this.isOpen()) this.announceCount()
    return any
  }

  hideEmptySections() {
    for (const section of this.popoverTarget.querySelectorAll(SECTION)) {
      section.hidden = !Array.from(section.querySelectorAll(ITEM)).some((i) => !i.hidden)
    }
  }

  // --- src: options from the host -------------------------------------------

  load(query, { wait = false } = {}) {
    clearTimeout(this.loadTimer)
    if (wait) {
      this.loadTimer = setTimeout(() => this.load(query), 250)
      return
    }

    this.request?.abort()
    const request = this.request = new AbortController()
    const url = new URL(this.srcValue, document.baseURI)
    url.searchParams.set(this.queryParamValue, query.trim())
    this.listbox().setAttribute("aria-busy", "true")

    fetch(url, { headers: { Accept: "application/json" }, signal: request.signal })
      .then((response) => (response.ok ? response.json() : []))
      .then((answer) => {
        if (request !== this.request) return
        this.fill(Array.isArray(answer) ? answer : answer.items || [])
      })
      .catch(() => {})
      .finally(() => {
        if (request === this.request) this.listbox().removeAttribute("aria-busy")
      })
  }

  // Replaces the options with src's answer; the selection keeps its marks.
  fill(options) {
    const template = this.popoverTarget.querySelector(TEMPLATE)
    if (!template) return

    const chosen = new Set(this.fields() ? Array.from(this.fields().querySelectorAll("input"), (i) => i.value) : [])
    for (const item of this.selectedItems()) chosen.add(item.dataset.value)
    const listbox = this.listbox()
    const base = listbox.id
    const items = options.map((option) => {
      const item = template.content.firstElementChild.cloneNode(true)
      const value = String(option.value ?? option.label ?? "")
      const label = String(option.label ?? option.value ?? "")
      item.id = `${base}-${this.loaded += 1}`
      item.dataset.value = value
      item.dataset.label = label
      item.lastElementChild.textContent = label
      this.mark(item, chosen.has(value))
      if (option.disabled) {
        item.setAttribute("aria-disabled", "true")
        item.setAttribute("data-disabled", "")
      }
      return item
    })
    listbox.replaceChildren(...items)
    this.clearHighlight()
    if (!items.length) return this.close()
    if (this.isOpen()) this.announceCount()
  }

  listbox() {
    return this.popoverTarget.querySelector(LIST)
  }

  // --- the highlight -----------------------------------------------------------

  move(direction) {
    const items = this.visibleItems()
    if (!items.length) return
    const current = items.indexOf(this.highlighted())
    const next = current === -1 ? (direction > 0 ? 0 : items.length - 1) : Math.min(Math.max(current + direction, 0), items.length - 1)
    this.highlight(items[next])
  }

  highlight(item) {
    this.clearHighlight()
    if (!item) return
    item.setAttribute("data-focused", "")
    this.inputTarget.setAttribute("aria-activedescendant", item.id)
    item.scrollIntoView({ block: "nearest" })
  }

  clearHighlight() {
    for (const item of this.items()) item.removeAttribute("data-focused")
    this.inputTarget.removeAttribute("aria-activedescendant")
  }

  // --- the popup -----------------------------------------------------------------

  isOpen() {
    return this.popoverTarget.hasAttribute("data-open")
  }

  open() {
    if (this.isOpen()) return
    clearTimeout(this.hideTimer)
    const popover = this.popoverTarget
    popover.hidden = false
    popover.setAttribute("data-starting-style", "")
    popover.removeAttribute("data-closed")
    popover.setAttribute("data-open", "")
    this.raise()
    this.expanded(true)
    this.announced = null
    this.announceCount()
    requestAnimationFrame(() => requestAnimationFrame(() => popover.removeAttribute("data-starting-style")))
  }

  close() {
    clearTimeout(this.loadTimer)
    if (!this.isOpen()) return
    const popover = this.popoverTarget
    popover.removeAttribute("data-open")
    popover.setAttribute("data-closed", "")
    this.expanded(false)
    this.clearHighlight()
    const ms = parseFloat(getComputedStyle(popover).transitionDuration) * 1000 || 0
    this.hideTimer = setTimeout(() => {
      if (this.isOpen()) return
      this.lower()
      popover.hidden = true
    }, ms)
  }

  closeNow() {
    clearTimeout(this.hideTimer)
    if (this.hasPopoverTarget && !this.popoverTarget.hasAttribute("data-open")) {
      this.lower()
      this.popoverTarget.hidden = true
    }
  }

  // The top layer, where the browser has one: shown there, the popup is
  // clipped by no ancestor. The popper then places it again.
  raise() {
    const popover = this.popoverTarget
    if (typeof popover.showPopover !== "function" || popover.matches(":popover-open")) return
    popover.showPopover()
    this.application.getControllerForElementAndIdentifier(this.element, "poetry--core--popper")?.reposition()
  }

  lower() {
    if (!this.hasPopoverTarget) return
    const popover = this.popoverTarget
    if (typeof popover.hidePopover === "function" && popover.matches(":popover-open")) popover.hidePopover()
  }

  // The count the original announces is every option the filter leaves,
  // disabled ones included; said again only when it changes while open.
  announceCount() {
    const count = this.items().filter((i) => !i.hidden).length
    if (count === this.announced) return
    this.announced = count
    this.announce(`${count} ${count === 1 ? "option" : "options"} available.`)
  }

  announce(message) {
    if (!this.hasAnnouncerTarget) return
    const line = document.createElement("div")
    line.textContent = message
    this.announcerTarget.replaceChildren(line)
  }

  expanded(on) {
    this.inputTarget.setAttribute("aria-expanded", String(on))
    if (this.hasButtonTarget) this.buttonTarget.setAttribute("aria-expanded", String(on))
  }

  items() {
    return Array.from(this.popoverTarget.querySelectorAll(`${LIST} ${ITEM}`))
  }

  visibleItems() {
    return this.items().filter((i) => !i.hidden && !i.hasAttribute("data-disabled"))
  }

  selectedItems() {
    return this.items().filter((i) => i.hasAttribute("data-selected"))
  }

  highlighted() {
    return this.items().find((i) => i.hasAttribute("data-focused") && !i.hidden)
  }
}
