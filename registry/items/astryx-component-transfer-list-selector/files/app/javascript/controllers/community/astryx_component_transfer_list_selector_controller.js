// Transfer list selector: the complex selector's trigger opening a transfer
// list. This controller keeps the committed value:
//
// - immediate (the default): each move in the list commits at once. The
//   trigger relabels, the posted name[] fields follow (with a change event
//   a form hears) and community--astryx-component-transfer-list-selector:change
//   fires with { value }, while the panel stays open. The list's applied
//   value follows too, so closing the panel keeps the move;
// - staged: the list's moves are a draft. Apply commits it through the
//   complex selector (which relabels the trigger and closes the panel), and
//   this controller then posts the value and dispatches the change event;
//   Cancel and any other close drop the draft, as the list does itself;
// - while loading, a press on a row's Add or Remove, Add all or Clear moves
//   nothing;
// - a host sets the committed value by writing the value attribute, with no
//   change event.
//
// The panel moves to the end of body while open, so its events are heard on
// the document and kept to the panel the trigger controls.
//
// Adapted from Astryx's TransferListSelector (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: packages/core/src/
// TransferList/TransferListSelector.tsx at v0.7.22. The original's onChange
// is the change event.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const LIST = "community--astryx-component-transfer-list"
const SELECTOR = "community--astryx-component-complex-selector"
const TRIGGER = '[data-slot="astryx-component-complex-selector"] [role="combobox"][aria-controls]'
const TEXT = '[data-slot="astryx-component-complex-selector-text"]'
const MOVES = "[data-astryx-component-transfer-list-action], [data-astryx-component-transfer-list-bulk]"

export default class extends Controller {
  static targets = ["values"]
  static values = { commit: String, value: Array, name: String, triggerLabel: String, loading: Boolean }
  static events = ["change"]

  #value = []
  #ready = false

  /** Listens for the list's moves, the selector's choice and a morph. */
  connect() {
    this.#value = unique(this.valueValue)
    const scope = scopeOf(this)
    scope.listen(document, `${LIST}:change`, (event) => this.#moved(event))
    scope.listen(document, "click", (event) => this.#busyPress(event), { capture: true })
    scope.listen(this.element, `${SELECTOR}:change`, () => this.#applied())
    // The selector writes its own label back after a morph; this runs after it.
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => queueMicrotask(() => this.#show())))
    this.#ready = true
  }

  /** Removes the listeners. */
  disconnect() {
    this.#ready = false
    teardown(this)
  }

  /** A host's new value attribute shows at once, with no change event. */
  valueValueChanged() {
    if (!this.#ready) return

    const next = unique(this.valueValue)
    if (same(next, this.#value)) return
    this.#value = next
    const list = this.#list()
    if (list) {
      setAttribute(list, `data-${LIST}-applied-value`, JSON.stringify(next))
      setAttribute(list, `data-${LIST}-value-value`, JSON.stringify(next))
    }
    this.#show()
  }

  // --- commits ---

  // Immediate: a move in this selector's list commits it.
  #moved(event) {
    if (this.commitValue !== "immediate" || !this.#inPanel(event.target)) return

    const next = unique(event.detail?.value)
    if (!same(next, this.#value)) this.#commit(next)
  }

  // Staged: the selector took Apply's choice; the list holds the value.
  #applied() {
    if (this.commitValue !== "staged") return

    const list = this.#list()
    if (!list) return
    let next
    try {
      next = unique(JSON.parse(list.getAttribute(`data-${LIST}-value-value`) ?? "[]"))
    } catch {
      return
    }
    if (!same(next, this.#value)) this.#commit(next)
  }

  // The committed value: the list's applied value (so a close keeps it), the
  // trigger's words and the posted fields, then the change events.
  #commit(next) {
    this.#value = next
    if (!same(this.valueValue, next)) this.valueValue = next
    const list = this.#list()
    if (list) setAttribute(list, `data-${LIST}-applied-value`, JSON.stringify(next))
    this.#show()
    if (this.hasValuesTarget) this.valuesTarget.querySelector("input")?.dispatchEvent(new Event("change", { bubbles: true }))
    this.dispatch("change", { detail: { value: [...next] } })
  }

  // While loading, the list's moves hold: the press stops before the list
  // hears it, and focus stays on the button.
  #busyPress(event) {
    if (!this.loadingValue) return

    const control = event.target instanceof Element ? event.target.closest(MOVES) : null
    if (!control || !this.#inPanel(control)) return
    event.stopPropagation()
    event.preventDefault()
  }

  // --- the DOM, written only where it differs ---

  #show() {
    const text = this.element.querySelector(TEXT)
    const label = this.triggerLabelValue.replaceAll("%{count}", this.#number(this.#value.length))
    if (text && label && text.textContent !== label) text.textContent = label
    this.#post()
  }

  // The posted fields: a blank name[], then one per value in order.
  #post() {
    if (!this.hasValuesTarget || !this.nameValue) return

    const wanted = ["", ...this.#value]
    const inputs = Array.from(this.valuesTarget.querySelectorAll("input"))
    if (inputs.length === wanted.length && inputs.every((input, index) => input.value === wanted[index])) return

    this.valuesTarget.replaceChildren(...wanted.map((item) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = `${this.nameValue}[]`
      input.value = item
      input.autocomplete = "off"
      return input
    }))
  }

  // --- the parts, portal-safe ---

  #panel() {
    const id = this.element.querySelector(TRIGGER)?.getAttribute("aria-controls")
    return id ? document.getElementById(id) : null
  }

  #inPanel(element) {
    return element instanceof Element && Boolean(this.#panel()?.contains(element))
  }

  #list() {
    return this.#panel()?.querySelector(`[data-controller~="${LIST}"]`) ?? null
  }

  #number(count) {
    return new Intl.NumberFormat(document.documentElement.lang || undefined).format(count)
  }
}

function unique(values) {
  return [...new Set((values ?? []).map(String))]
}

function same(first, second) {
  return first.length === second.length && first.every((item, index) => item === second[index])
}

// Writes an attribute only when it changes.
function setAttribute(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}
