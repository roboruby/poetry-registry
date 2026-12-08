// The list box's selection, actions, typeahead and load-more. Poetry's
// roving focus (on the same element) moves focus with the arrows along the
// list's axis, Home and End; in a grid layout this controller moves the
// other axis by position (the item above, below, left or right). It
// toggles the focused item on Space, Enter or a click, jumps to a matching
// label as the visitor types, and in the dropdown variant focuses the item
// under the pointer. Each change is shown at once, written to the hidden
// fields when the list has a name, and dispatched as
// community--react-aria-css-listbox:change with detail { value, values }.
//
// Items act as the original's onAction and links do. A link item (an a
// element) is never selected: a press, Enter or Space dispatches
// community--react-aria-css-listbox:action with detail { value, href } and
// the browser follows the link unless a listener prevented the action.
// With actions, every item acts while nothing is selected: Enter or a press
// (Space too where nothing can be selected) dispatches the action; once
// anything is selected they toggle, as Space always does.
//
// With a sentinel (load_more:), the list dispatches
// community--react-aria-css-listbox:load-more when the sentinel comes within
// one list's length of view, marks itself aria-busy and shows the spinner;
// options inserted before the sentinel end the wait, and the sentinel is
// watched again, so a list still short of its end asks once more. Removing
// the sentinel ends loading for good.
//
// Adapted from React Aria's css-listbox (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"
import { createTypeahead } from "@poetry/controllers/helpers/typeahead"

const ITEM = '[data-slot="react-aria-css-listbox-item"]'
const SENTINEL = '[data-slot="react-aria-css-listbox-sentinel"]'
const LOADER = '[data-slot="react-aria-css-listbox-loader"]'

export default class extends Controller {
  static values = {
    selectionMode: { type: String, default: "none" }, variant: String, name: String,
    layout: { type: String, default: "stack" }, orientation: { type: String, default: "vertical" }, actions: Boolean
  }
  static events = ["change", "action", "load-more"]

  connect() {
    this.typeahead = createTypeahead()
    this.morphed = () => this.syncFields()
    this.element.addEventListener("turbo:morph-element", this.morphed)
    this.watchSentinel()
  }

  disconnect() {
    this.typeahead.reset()
    this.element.removeEventListener("turbo:morph-element", this.morphed)
    this.nearing?.disconnect()
    this.arrivals?.disconnect()
  }

  keydown(event) {
    if (event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey) return
    const item = event.target.closest?.(ITEM)

    const across = this.crossAxis(event.key)
    if (across) {
      if (!item) return
      event.preventDefault()
      const next = this.neighbour(item, across)
      if (next) this.focus(next)
    } else if (event.key === " " && this.typeahead.pending()) {
      event.preventDefault()
      this.search(event.key, item)
    } else if (event.key === " " || event.key === "Enter") {
      if (!item) return
      if (this.isLink(item)) {
        // Enter: the browser presses the link itself, and press() sees it.
        if (event.key === " ") {
          event.preventDefault()
          if (!item.hasAttribute("data-disabled")) item.click()
        }
        return
      }
      event.preventDefault()
      if (item.hasAttribute("data-disabled")) return
      const selectable = this.selectionModeValue !== "none"
      if (this.primaryAction() && (event.key === "Enter" || !selectable)) this.act(item)
      else this.toggle(item)
    } else if (event.key.length === 1) {
      this.search(event.key, item)
    }
  }

  press(event) {
    const item = event.target.closest(ITEM)
    if (!item || !this.element.contains(item)) return
    if (item.hasAttribute("data-disabled")) {
      event.preventDefault()
      return
    }

    this.focus(item)
    if (this.isLink(item)) {
      if (this.act(item).defaultPrevented) event.preventDefault()
    } else if (this.primaryAction()) {
      this.act(item)
    } else {
      this.toggle(item)
    }
  }

  // Dropdown only: the highlight follows the pointer, as in a menu.
  hover(event) {
    if (this.variantValue !== "dropdown" || event.pointerType === "touch") return
    const item = event.target.closest(ITEM)
    if (item && !item.hasAttribute("data-disabled") && document.activeElement !== item) this.focus(item)
  }

  // --- actions -----------------------------------------------------------------

  isLink(item) {
    return item.localName === "a"
  }

  // Actions lead while nothing is (or can be) selected.
  primaryAction() {
    return this.actionsValue && (this.selectionModeValue === "none" || this.selectedItems().length === 0)
  }

  act(item) {
    return this.dispatch("action", { detail: { value: item.dataset.value, href: item.getAttribute("href") }, cancelable: true })
  }

  // --- the grid's second axis ----------------------------------------------------

  // In a grid the roving focus takes one axis (Left and Right in rows, Up
  // and Down in columns); the other moves by position.
  crossAxis(key) {
    if (this.layoutValue !== "grid") return null
    const rows = this.orientationValue !== "horizontal"
    if (rows && (key === "ArrowDown" || key === "ArrowUp")) return { vertical: true, forward: key === "ArrowDown" }
    if (!rows && (key === "ArrowRight" || key === "ArrowLeft")) return { vertical: false, forward: key === "ArrowRight" }
    return null
  }

  // The nearest enabled item in the next row (or column) that way, by the
  // centre on the other axis.
  neighbour(item, { vertical, forward }) {
    const from = item.getBoundingClientRect()
    const [start, end, size, cross, crossSize] = vertical
      ? ["top", "bottom", "height", "left", "width"]
      : ["left", "right", "width", "top", "height"]
    const centre = from[cross] + from[crossSize] / 2
    const candidates = this.enabledItems()
      .filter((other) => other !== item)
      .map((other) => ({ other, rect: other.getBoundingClientRect() }))
      .filter(({ rect }) => (forward ? rect[start] >= from[end] - 1 : rect[end] <= from[start] + 1))
    if (candidates.length === 0) return null

    const edge = forward ? Math.min(...candidates.map((c) => c.rect[start])) : Math.max(...candidates.map((c) => c.rect[start]))
    const line = candidates.filter((c) => Math.abs(c.rect[start] - edge) < 1)
    line.sort((a, b) => Math.abs(a.rect[cross] + a.rect[crossSize] / 2 - centre) - Math.abs(b.rect[cross] + b.rect[crossSize] / 2 - centre))
    return line[0].other
  }

  // --- load more -------------------------------------------------------------------

  watchSentinel() {
    const sentinel = this.element.querySelector(SENTINEL)
    if (!sentinel || typeof IntersectionObserver !== "function") return

    this.nearing = new IntersectionObserver((entries) => {
      if (entries.some((entry) => entry.isIntersecting)) this.loadMore()
    }, { root: this.element, rootMargin: "100%" })
    this.nearing.observe(sentinel)
    this.arrivals = new MutationObserver((records) => this.arrived(records))
    this.arrivals.observe(this.element, { childList: true, subtree: true })
  }

  loadMore() {
    if (this.waiting) return
    this.waiting = true
    this.element.setAttribute("aria-busy", "true")
    const loader = this.element.querySelector(LOADER)
    if (loader) loader.hidden = false
    this.dispatch("load-more")
  }

  arrived(records) {
    const sentinel = this.element.querySelector(SENTINEL)
    const added = records.some((record) => Array.from(record.addedNodes).some((node) =>
      node.nodeType === Node.ELEMENT_NODE && (node.matches(ITEM) || node.querySelector(ITEM))))
    if (!added && sentinel) return

    this.waiting = false
    this.element.removeAttribute("aria-busy")
    const loader = this.element.querySelector(LOADER)
    if (loader) loader.hidden = true
    this.nearing.disconnect()
    if (sentinel) this.nearing.observe(sentinel)
    else this.arrivals.disconnect()
  }

  // --- selection ---------------------------------------------------------------------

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
    if (mode === "none" || item.hasAttribute("data-disabled") || this.isLink(item)) return

    const on = !item.hasAttribute("data-selected")
    if (mode === "single") for (const other of this.items()) if (other !== item) this.mark(other, false)
    this.mark(item, on)
    this.syncFields()

    const values = this.selectedItems().map((i) => i.dataset.value)
    this.dispatch("change", { detail: { value: item.dataset.value, selected: on, values } })
  }

  mark(item, on) {
    item.toggleAttribute("data-selected", on)
    item.setAttribute("aria-selected", String(on))
  }

  syncFields() {
    const holder = this.element.querySelector('[data-slot="react-aria-css-listbox-fields"]')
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
