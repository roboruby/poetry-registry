// The grid list's selection, row navigation and typeahead. Poetry's roving
// focus (on the same element) moves focus with Left, Right, Home and End;
// this controller moves Up and Down (one column over in grid layout, found
// by position, or the previous and next card in stack layout), toggles the
// focused card on Space, Enter or a click, clears on Escape, selects all
// on Ctrl or Cmd+A in multiple mode, and jumps to a matching title as the
// visitor types. Each change is shown at once (the card and its checkbox),
// written to the hidden fields when the grid has a name, dispatched as
// community--react-aria-css-gridlist:change with detail { value, selected, values },
// and announced as the original announces it (screen readers do not read
// a grid row's aria-selected): the one card added or removed by name, and
// in multiple mode the count, except when the first card is selected.
//
// A card with data-href, and every card when the grid has actions, acts as
// the original's onAction and links do: while nothing is selected, Enter or
// a press (and Space where nothing can be selected) dispatches
// community--react-aria-css-gridlist:action with detail { value, href },
// then follows the card's link unless a listener prevented it. Once a card
// is selected they toggle instead, Space selects, and the checkbox always
// toggles.
//
// Adapted from React Aria's css-gridlist (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"
import { announce } from "@poetry/controllers/helpers/announce"
import { createTypeahead } from "@poetry/controllers/helpers/typeahead"

const ITEM = '[data-slot="react-aria-css-gridlist-item"]'

export default class extends Controller {
  static values = {
    selectionMode: { type: String, default: "none" }, layout: { type: String, default: "grid" }, name: String, actions: Boolean
  }
  static events = ["change", "action"]

  #wasAll = false

  connect() {
    this.typeahead = createTypeahead()
    this.morphed = () => this.syncFields()
    this.element.addEventListener("turbo:morph-element", this.morphed)
  }

  disconnect() {
    this.typeahead.reset()
    this.element.removeEventListener("turbo:morph-element", this.morphed)
  }

  keydown(event) {
    if (event.defaultPrevented || event.altKey) return
    const item = event.target.closest?.(ITEM)
    const multiple = this.selectionModeValue === "multiple"

    if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === "a" && multiple) {
      event.preventDefault()
      this.selectAll(true)
      return
    }
    if (event.ctrlKey || event.metaKey) return

    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      const next = this.vertical(item, event.key === "ArrowDown" ? 1 : -1)
      if (!item) return
      event.preventDefault()
      if (next) this.focus(next)
    } else if (event.key === "Escape") {
      if (this.selectedItems().length === 0) return
      event.preventDefault()
      this.selectAll(false)
    } else if (event.key === " " && this.typeahead.pending()) {
      event.preventDefault()
      this.search(event.key, item)
    } else if (event.key === " " || event.key === "Enter") {
      if (!item) return
      event.preventDefault()
      if (item.hasAttribute("data-disabled")) return
      const selectable = this.selectionModeValue !== "none"
      const primary = this.acts(item) && (!selectable || this.selectedItems().length === 0)
      if (primary && (event.key === "Enter" || !selectable)) this.act(item, event)
      else this.toggle(item)
    } else if (event.key.length === 1) {
      this.search(event.key, item)
    }
  }

  press(event) {
    const item = event.target.closest(ITEM)
    if (!item || item.hasAttribute("data-disabled") || !this.element.contains(item)) return

    this.focus(item)
    const onBox = event.target.closest('[data-slot="checkbox"]')
    if (!onBox && this.acts(item) && this.selectedItems().length === 0) this.act(item, event)
    else this.toggle(item)
  }

  acts(item) {
    return this.actionsValue || item.hasAttribute("data-href")
  }

  // The action event, then the card's link: a link the page builds and
  // presses, so Turbo, a new tab with a modifier key, and the browser's
  // own rules for links all apply.
  act(item, event) {
    const href = item.dataset.href || null
    const proceed = this.dispatch("action", { detail: { value: item.dataset.value, href }, cancelable: true })
    if (!href || proceed.defaultPrevented) return

    const link = document.createElement("a")
    link.href = href
    link.hidden = true
    this.element.append(link)
    link.dispatchEvent(new MouseEvent("click", {
      bubbles: true, cancelable: true, button: 0,
      ctrlKey: event.ctrlKey, metaKey: event.metaKey, shiftKey: event.shiftKey, altKey: event.altKey
    }))
    link.remove()
  }

  // The card a row above or below: in stack layout the neighbour, in grid
  // layout the nearest card by horizontal centre among the next row's.
  vertical(item, direction) {
    const items = this.enabledItems()
    if (!item) return null
    if (this.layoutValue !== "grid") return items[items.indexOf(item) + direction] || null

    const from = item.getBoundingClientRect()
    const centre = from.left + from.width / 2
    const rows = items
      .filter((other) => other !== item)
      .map((other) => ({ other, rect: other.getBoundingClientRect() }))
      .filter(({ rect }) => (direction > 0 ? rect.top >= from.bottom - 1 : rect.bottom <= from.top + 1))
    if (rows.length === 0) return null

    const edge = direction > 0 ? Math.min(...rows.map((r) => r.rect.top)) : Math.max(...rows.map((r) => r.rect.top))
    const row = rows.filter((r) => Math.abs(r.rect.top - edge) < 1)
    row.sort((a, b) => Math.abs(a.rect.left + a.rect.width / 2 - centre) - Math.abs(b.rect.left + b.rect.width / 2 - centre))
    return row[0].other
  }

  search(key, active) {
    const match = this.typeahead.search(key, this.enabledItems(), { active })
    if (match) this.focus(match)
  }

  focus(item) {
    for (const other of this.enabledItems()) other.setAttribute("tabindex", other === item ? "0" : "-1")
    item.focus({ preventScroll: false })
  }

  toggle(item) {
    const mode = this.selectionModeValue
    if (mode === "none" || item.hasAttribute("data-disabled")) return

    const before = this.selectedItems()
    const on = !item.hasAttribute("data-selected")
    if (mode === "single") for (const other of this.items()) if (other !== item) this.mark(other, false)
    this.mark(item, on)
    this.changed(item.dataset.value, on, before)
  }

  selectAll(on) {
    const before = this.selectedItems()
    for (const item of this.enabledItems()) this.mark(item, on)
    this.changed(null, on, before, on)
  }

  changed(value, on, before, all = false) {
    this.syncFields()
    const after = this.selectedItems()
    this.announceChange(before, after, all)
    const values = after.map((i) => i.dataset.value)
    this.dispatch("change", { detail: { value, selected: on, values } })
  }

  // The original's words: "Mountain lake selected.", "Mountain lake not
  // selected.", then in multiple mode "3 items selected." (or "All items
  // selected.", "No items selected.") unless one card was added to none.
  // Select-all, and the change after it, name no single card.
  announceChange(before, after, all) {
    const messages = []
    if (!all && !this.#wasAll) {
      const added = after.filter((item) => !before.includes(item))
      const removed = before.filter((item) => !after.includes(item))
      if (added.length === 1 && removed.length === 0) messages.push(`${this.textOf(added[0])} selected.`)
      else if (removed.length === 1 && added.length === 0) messages.push(`${this.textOf(removed[0])} not selected.`)
    }
    const counted = messages.length === 0 || all || this.#wasAll || after.length > 1 || before.length > 1
    if (this.selectionModeValue === "multiple" && counted) {
      messages.push(all ? "All items selected." : this.countText(after.length))
    }
    this.#wasAll = all
    if (messages.length > 0) announce(messages.join(" "), "assertive")
  }

  textOf(item) {
    return item.dataset.textValue || item.textContent.trim()
  }

  countText(count) {
    if (count === 0) return "No items selected."
    return count === 1 ? "1 item selected." : `${count} items selected.`
  }

  // The card and its checkbox together: aria-selected and data-selected on
  // the row, aria-checked and the checked pair on the box and its indicator.
  mark(item, on) {
    item.toggleAttribute("data-selected", on)
    item.setAttribute("aria-selected", String(on))

    const box = item.querySelector('[data-slot="checkbox"]')
    if (!box) return
    box.setAttribute("aria-checked", String(on))
    for (const part of [box, ...box.querySelectorAll('[data-slot="checkbox-indicator"]')]) {
      part.removeAttribute("data-indeterminate")
      part.toggleAttribute("data-checked", on)
      part.toggleAttribute("data-unchecked", !on)
    }
  }

  syncFields() {
    const holder = this.element.querySelector('[data-slot="react-aria-css-gridlist-fields"]')
    if (!holder || !this.nameValue) return

    const name = this.selectionModeValue === "multiple" ? `${this.nameValue}[]` : this.nameValue
    const inputs = this.selectedItems().map((i) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = name
      input.value = i.dataset.value
      return input
    })
    holder.replaceChildren(...inputs)
  }

  items() {
    return Array.from(this.element.querySelectorAll(ITEM))
  }

  enabledItems() {
    return this.items().filter((i) => !i.hasAttribute("data-disabled"))
  }

  selectedItems() {
    return this.items().filter((i) => i.hasAttribute("data-selected"))
  }
}
