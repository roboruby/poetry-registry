// The combo box's filtering, highlight and selection. Focus stays in the
// input (aria-activedescendant moves the highlight); typing filters the
// options by label and opens the list, the chevron button or an arrow key
// opens the whole list, Enter or a click picks, Escape and blur close. In
// single mode a pick writes its label into the input and closes, and blur
// reverts the text to the picked label (or clears the pick when the input
// is empty). In multiple mode a pick toggles, the input clears, the list
// stays open and the line under the field names the selection. Each change
// is shown at once, written to the hidden fields, and dispatched as
// community--react-aria-css-combobox:change with detail { value, values }.
// As the original does, a polite log announces how many options the list
// shows when it opens and whenever filtering changes the count, and a
// single pick ("Kangaroo, selected").
// Positioning is Poetry's popper on the same root.
//
// Adapted from React Aria's css-combobox (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const ITEM = '[data-slot="react-aria-css-combobox-item"]'

export default class extends Controller {
  static targets = ["input", "button", "popover", "announcer"]
  static values = { multiple: Boolean }
  static events = ["change"]

  connect() {
    this.morphed = () => this.closeNow()
    this.element.addEventListener("turbo:morph-element", this.morphed)
  }

  disconnect() {
    clearTimeout(this.hideTimer)
    this.element.removeEventListener("turbo:morph-element", this.morphed)
  }

  // --- actions -------------------------------------------------------------

  typed() {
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
          this.filter("")
          this.open()
          const items = this.visibleItems()
          this.highlight(down ? items[0] : items[items.length - 1])
        } else {
          this.move(down ? 1 : -1)
        }
        break
      }
      case "Enter": {
        const item = this.highlighted()
        if (!this.isOpen() || !item) return
        event.preventDefault()
        this.pick(item)
        break
      }
      case "Escape": {
        if (!this.isOpen()) return
        event.preventDefault()
        event.stopPropagation()
        this.close()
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
      if (this.selectedItems().length) this.commit(null)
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
    this.filter("")
    this.open()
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

  pick(item) {
    if (item.hasAttribute("data-disabled")) return

    if (this.multipleValue) {
      this.mark(item, !item.hasAttribute("data-selected"))
      this.inputTarget.value = ""
      this.filter("")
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

  revert() {
    const [item] = this.selectedItems()
    this.inputTarget.value = item ? item.dataset.label : ""
  }

  mark(item, on) {
    item.toggleAttribute("data-selected", on)
    item.setAttribute("aria-selected", String(on))
  }

  sync(item) {
    const selected = this.selectedItems()
    const values = selected.map((i) => i.dataset.value)

    const line = this.element.querySelector('[data-slot="react-aria-css-combobox-value"]')
    if (line) {
      const labels = selected.map((i) => i.dataset.label)
      line.toggleAttribute("data-placeholder", labels.length === 0)
      line.textContent = labels.length ? this.list(labels) : line.dataset.placeholderText
    }

    const holder = this.element.querySelector('[data-slot="react-aria-css-combobox-fields"]')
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

    this.dispatch("change", { detail: { value: item?.dataset.value ?? null, values } })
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
    this.clearHighlight()
    if (any && this.isOpen()) this.announceCount()
    return any
  }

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
    this.expanded(true)
    this.announced = null
    this.announceCount()
    requestAnimationFrame(() => requestAnimationFrame(() => popover.removeAttribute("data-starting-style")))
  }

  close() {
    if (!this.isOpen()) return
    const popover = this.popoverTarget
    popover.removeAttribute("data-open")
    popover.setAttribute("data-closed", "")
    this.expanded(false)
    this.clearHighlight()
    const ms = parseFloat(getComputedStyle(popover).transitionDuration) * 1000 || 0
    this.hideTimer = setTimeout(() => { if (!this.isOpen()) popover.hidden = true }, ms)
  }

  closeNow() {
    clearTimeout(this.hideTimer)
    if (this.hasPopoverTarget && !this.popoverTarget.hasAttribute("data-open")) this.popoverTarget.hidden = true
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
    return Array.from(this.element.querySelectorAll(ITEM))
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
