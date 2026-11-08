// The product list's client state. A card press selects that product (one at
// a time, in every layout that shows it) and dispatches
// community--manifest-product-list:select with { index, product }. The
// carousel keeps one index: a phone shows that card, a tablet the pair from
// it, a desktop slides its row by one card per arrow press. The picker
// toggles products (a mobile card, a table row or its checkbox, or Select
// all), keeps the count and total in the footer, and Add to cart dispatches
// :add-to-cart with { indexes, products }. Cards are server-rendered.
//
// Adapted from manifest's product-list (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["card", "motion", "dot", "track", "previous", "next", "pick", "all", "summary", "count", "total", "add"]
  static values = { currency: { type: String, default: "EUR" }, products: Array }
  static events = ["select", "add-to-cart"]

  connect() {
    this.chosenIndex = this.#initialChoice()
    this.slideIndex = 0
    this.picked = new Set()
    this.#reflect()
  }

  // A Turbo morph puts the server's markup back; lay the state over it again.
  reapply(event) {
    if (event.target !== this.element) return
    this.#reflect()
  }

  choose(event) {
    const card = event.currentTarget
    if (card.disabled) return
    this.chosenIndex = Number(card.dataset.index)
    this.#reflect()
    this.dispatch("select", { detail: { index: this.chosenIndex, product: this.productsValue[this.chosenIndex] } })
  }

  go(event) {
    this.#slideTo(Number(event.currentTarget.dataset.index))
  }

  previous() {
    if (this.slideIndex > 0) this.#slideTo(this.slideIndex - 1)
  }

  next() {
    if (this.slideIndex < this.#desktopMax()) this.#slideTo(this.slideIndex + 1)
  }

  toggle(event) {
    this.#flip(Number(event.currentTarget.dataset.index))
  }

  toggleRow(event) {
    const row = event.currentTarget
    if (row.dataset.stock === "false") return
    this.#flip(Number(row.dataset.index))
  }

  toggleAll() {
    const available = this.#available()
    const all = available.length > 0 && available.every((i) => this.picked.has(i))
    this.picked = all ? new Set() : new Set(available)
    this.#reflect()
  }

  add(event) {
    event.preventDefault()
    if (this.picked.size === 0) return
    const indexes = [...this.picked].sort((a, b) => a - b)
    this.dispatch("add-to-cart", { detail: { indexes, products: indexes.map((i) => this.productsValue[i]) } })
  }

  #initialChoice() {
    const chosen = this.cardTargets.find((card) => card.dataset.selected === "true")
    return chosen ? Number(chosen.dataset.index) : null
  }

  #flip(index) {
    if (!this.#available().includes(index)) return
    if (this.picked.has(index)) this.picked.delete(index)
    else this.picked.add(index)
    this.#reflect()
  }

  #slideTo(index) {
    const count = this.productsValue.length
    this.slideIndex = Math.max(0, Math.min(index, count - 1))
    this.motionTargets.forEach((wrap) => {
      wrap.style.animation = "none"
      void wrap.offsetWidth
      wrap.style.animation = ""
    })
    this.#reflect()
  }

  #available() {
    return this.productsValue.map((p, i) => (p.in_stock === false ? -1 : i)).filter((i) => i !== -1)
  }

  #desktopMax() {
    return Math.max(0, this.productsValue.length - 4)
  }

  #reflect() {
    this.cardTargets.forEach((card) => {
      card.dataset.selected = String(Number(card.dataset.index) === this.chosenIndex)
    })
    this.#reflectCarousel()
    this.#reflectPicker()
  }

  #reflectCarousel() {
    if (!this.hasTrackTarget) return
    const index = this.slideIndex
    const pairStart = Math.min(index, Math.max(0, this.productsValue.length - 2))
    this.cardTargets.forEach((card) => {
      const at = Number(card.dataset.index)
      if (card.dataset.layout === "phone") card.dataset.active = String(at === index)
      if (card.dataset.layout === "tablet") card.dataset.active = String(at === pairStart || at === pairStart + 1)
    })
    this.dotTargets.forEach((dot) => {
      const active = dot.dataset.layout === "tablet" ? pairStart : index
      dot.dataset.active = String(Number(dot.dataset.index) === active)
    })
    this.trackTarget.style.transform = `translateX(-${index * Number(this.trackTarget.dataset.step)}px)`
    if (this.hasPreviousTarget) this.previousTarget.disabled = index === 0
    if (this.hasNextTarget) this.nextTarget.disabled = index >= this.#desktopMax()
  }

  #reflectPicker() {
    if (!this.hasAddTarget) return
    this.pickTargets.forEach((pick) => pick.setAttribute("aria-checked", String(this.picked.has(Number(pick.dataset.index)))))
    const available = this.#available()
    const all = available.length > 0 && available.every((i) => this.picked.has(i))
    this.allTargets.forEach((box) => box.setAttribute("aria-checked", String(all)))
    const size = this.picked.size
    const total = [...this.picked].reduce((sum, i) => sum + (Number(this.productsValue[i]?.price) || 0), 0)
    if (this.hasSummaryTarget) {
      this.summaryTarget.querySelector("[data-when='empty']").hidden = size > 0
      this.summaryTarget.querySelector("[data-when='chosen']").hidden = size === 0
    }
    if (this.hasCountTarget) this.countTarget.textContent = `${size} item${size === 1 ? "" : "s"}`
    if (this.hasTotalTarget) this.totalTarget.textContent = this.#money(total)
    this.addTarget.disabled = size === 0
  }

  #money(value) {
    try {
      return new Intl.NumberFormat("en-US", { style: "currency", currency: this.currencyValue, minimumFractionDigits: 0 }).format(value)
    } catch {
      return `${this.currencyValue} ${value}`
    }
  }
}
