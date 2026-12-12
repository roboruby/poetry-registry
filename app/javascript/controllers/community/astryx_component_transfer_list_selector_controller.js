// Transfer list selector: the complex selector's trigger opening a transfer
// list. This controller keeps the committed value:
//
// - immediate (the default): each move in the list commits at once, through
//   the complex selector's choose with { value, label, close: false }. The
//   selector relabels its trigger and keeps the panel open, and the list
//   takes the move as its committed value, so closing the panel keeps it;
// - staged: the list's moves are a draft. Apply commits it through the
//   complex selector (which relabels the trigger and closes the panel);
//   Cancel and any other close drop the draft, as the list does itself;
// - either way, the selector's change event is the commit: this controller
//   then posts the value (with a change event a form hears) and dispatches
//   community--astryx-component-transfer-list-selector:change with { value };
// - while loading, a press on a row's Add or Remove, Add all or Clear moves
//   nothing;
// - a host sets the committed value by writing the value attribute: the
//   list takes it and the same choose relabels the trigger, with no change
//   event of this controller's.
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
const MOVES = "[data-astryx-component-transfer-list-action], [data-astryx-component-transfer-list-bulk]"

export default class extends Controller {
  static targets = ["values"]
  static values = { commit: String, value: Array, name: String, triggerLabel: String, loading: Boolean }
  static events = ["change"]

  #value = []
  #ready = false

  /** Listens for the list's moves, the selector's commit and a morph. */
  connect() {
    this.#value = unique(this.valueValue)
    const scope = scopeOf(this)
    scope.listen(document, `${LIST}:change`, (event) => this.#moved(event))
    scope.listen(document, "click", (event) => this.#busyPress(event), { capture: true })
    scope.listen(this.element, `${SELECTOR}:change`, () => this.#committed())
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#post()))
    this.#ready = true
  }

  /** Removes the listeners. */
  disconnect() {
    this.#ready = false
    teardown(this)
  }

  /**
   * A host's new value attribute: the list takes it as its value, then the
   * selector's choose relabels the trigger and makes it the list's
   * committed value. No change event of this controller's.
   */
  valueValueChanged() {
    if (!this.#ready) return

    const next = unique(this.valueValue)
    if (same(next, this.#value)) return
    this.#value = next
    this.#post()
    const list = this.#list()
    if (!list) return
    setAttribute(list, `data-${LIST}-value-value`, JSON.stringify(next))
    // The list reads its value attribute on a microtask; the choose comes
    // after, so it carries the list's own value.
    queueMicrotask(() => this.#choose(list, next))
  }

  // --- commits ---

  // Immediate: a move in this selector's list commits it, the panel left
  // open.
  #moved(event) {
    if (this.commitValue !== "immediate" || !this.#inPanel(event.target)) return

    const next = unique(event.detail?.value)
    if (!same(next, this.#value)) this.#choose(event.target, next)
  }

  // The selector's choose, from inside the list: the value joined by
  // commas, the trigger's words, and the panel left open.
  #choose(list, next) {
    const label = this.triggerLabelValue.replaceAll("%{count}", this.#number(next.length))
    list.dispatchEvent(new CustomEvent(`${SELECTOR}:choose`, {
      bubbles: true, detail: { value: next.join(","), label, close: false }
    }))
  }

  // The selector committed (immediate's choose or staged's Apply): the
  // list holds the value.
  #committed() {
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

  // The committed value: the posted fields, then the change events.
  #commit(next) {
    this.#value = next
    if (!same(this.valueValue, next)) this.valueValue = next
    this.#post()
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
