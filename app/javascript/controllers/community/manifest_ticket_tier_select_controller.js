// The ticket tier select's state: minus and plus step each tier's quantity
// (capped by its data-cap), and the quantities, the order summary and the
// Check out button follow at once. Check out dispatches
// community--manifest-ticket-tier-select:checkout with { selections, total }.
// The server renders the first state; this only moves it.
//
// Adapted from manifest's ticket-tier-select (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tier", "minus", "plus", "qty", "checkout", "empty", "filled", "lines", "lineTemplate", "subtotal", "fees", "total"]
  static values = { currency: { type: String, default: "USD" } }

  #quantities = []
  #reapply = () => queueMicrotask(() => this.#reflect())

  connect() {
    this.#quantities = this.tierTargets.map((tier) => Number(tier.querySelector("[data-community--manifest-ticket-tier-select-target~='qty']")?.textContent) || 0)
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
  }

  decrement(event) { this.#step(event, -1) }

  increment(event) { this.#step(event, 1) }

  checkout() {
    const selections = this.#selections()
    if (selections.length === 0) return
    this.dispatch("checkout", { detail: { selections, total: this.#totals().total } })
  }

  #step(event, delta) {
    const index = this.tierTargets.indexOf(event.currentTarget.closest("[data-slot='manifest-ticket-tier-select-tier']"))
    if (index < 0) return
    const cap = Number(this.tierTargets[index].dataset.cap)
    this.#quantities[index] = Math.max(0, Math.min(this.#quantities[index] + delta, cap))
    this.#reflect()
  }

  #selections() {
    return this.tierTargets.flatMap((tier, i) => this.#quantities[i] > 0
      ? [{ tierName: tier.dataset.name, quantity: this.#quantities[i], price: Number(tier.dataset.price), fee: Number(tier.dataset.fee) }]
      : [])
  }

  #totals() {
    const list = this.#selections()
    const subtotal = list.reduce((sum, s) => sum + s.price * s.quantity, 0)
    const fees = list.reduce((sum, s) => sum + s.fee * s.quantity, 0)
    return { list, subtotal, fees, total: subtotal + fees }
  }

  #money(amount) {
    return new Intl.NumberFormat("en-US", { style: "currency", currency: this.currencyValue, minimumFractionDigits: 2 }).format(amount)
  }

  #reflect() {
    this.tierTargets.forEach((tier, i) => {
      const qty = this.#quantities[i]
      const cap = Number(tier.dataset.cap)
      tier.dataset.selected = String(qty > 0)
      const part = (name) => tier.querySelector(`[data-community--manifest-ticket-tier-select-target~='${name}']`)
      part("qty").textContent = String(qty)
      part("minus").disabled = qty <= 0
      part("plus").disabled = qty >= cap
    })
    const { list, subtotal, fees, total } = this.#totals()
    if (this.hasCheckoutTarget) this.checkoutTarget.disabled = list.length === 0
    if (this.hasEmptyTarget) this.emptyTarget.hidden = list.length > 0
    if (this.hasFilledTarget) this.filledTarget.hidden = list.length === 0
    if (this.hasLinesTarget && this.hasLineTemplateTarget) {
      this.linesTarget.replaceChildren(...list.map((s) => {
        const row = this.lineTemplateTarget.content.firstElementChild.cloneNode(true)
        row.children[0].textContent = `${s.quantity} x ${s.tierName ?? "Ticket"}`
        row.children[1].textContent = this.#money(s.price * s.quantity)
        return row
      }))
    }
    if (this.hasSubtotalTarget) this.subtotalTarget.textContent = this.#money(subtotal)
    if (this.hasFeesTarget) this.feesTarget.textContent = this.#money(fees)
    if (this.hasTotalTarget) this.totalTarget.textContent = this.#money(total)
  }
}
