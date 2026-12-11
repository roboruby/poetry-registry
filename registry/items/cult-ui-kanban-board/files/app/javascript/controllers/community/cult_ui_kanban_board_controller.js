// Kanban board: the browser half. The server renders every column, card
// and count. A card dragged onto another column's drop target, or moved
// with Left and Right while it has focus, goes to the end of that column;
// both counts change and pop, the done look follows the column (it is CSS
// on the column's status), and move is dispatched with the card's id and
// both column ids so the page can keep the move. While a card is dragged
// it carries data-dragging (the raised shadow), and the target under it
// carries data-drag-over (the tint, the scale and the drop line), cleared
// 60 ms after the pointer leaves. With motion on, the cards a move shifts
// slide to their new places on a spring (stiffness 500, damping 30); the
// moved card fades out of its old place as a copy that travels with it
// and fades in, unblurred, at its new one (stiffness 300, damping 26,
// 50 ms later for each card above it). Under reduced motion (the
// visitor's setting, or data-motion="reduce" on <html> unless
// data-motion="full") it lands at once. A move made by keyboard keeps
// focus on the card and is announced politely, in the server's words. A
// morph puts the server's board back, which is the server's word.
//
// Adapted from cult-ui's kanban-board (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

// The 500/30 spring as an easing over its 464 ms: a card's new place and
// a count's pop.
const LAYOUT = "linear(0, 0.077, 0.248, 0.45, 0.639, 0.795, 0.912, 0.989, 1.034, 1.054, 1.058, 1.052, 1.042, 1.03, 1.019, 1.01, 1.004, 1, 0.998, 0.997, 0.997, 0.997, 0.998, 0.998, 1)"
const LAYOUT_MS = 464
// The 300/26 spring over its 463 ms: a card fading in or out.
const GENTLE = "linear(0, 0.047, 0.158, 0.299, 0.445, 0.581, 0.701, 0.799, 0.876, 0.933, 0.974, 1.001, 1.017, 1.025, 1.028, 1.027, 1.025, 1.021, 1.017, 1.013, 1.009, 1.006, 1.004, 1.002, 1)"
const GENTLE_MS = 463
// Each card above the moved one waits this long more (ms).
const STAGGER_MS = 50
// A drop target stays lit this long after the pointer leaves it (ms).
const LEAVE_MS = 60
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const DRAG_TYPE = "application/x-cult-ui-kanban-board-card"
const CARD_TITLE = '[data-slot="cult-ui-kanban-board-card-title"]'
const COLUMN_TITLE = '[data-slot="cult-ui-kanban-board-title"]'

export default class extends Controller {
  static targets = ["column", "count", "zone", "list", "card", "live"]
  static events = ["move"]

  static values = {
    // The announcement of a move, with %{card} and %{column}.
    movedMessage: String
  }

  #drag = null
  #leaving = new Map()
  #copies = new Set()
  #speaking = 0

  disconnect() {
    for (const timer of this.#leaving.values()) clearTimeout(timer)
    this.#leaving.clear()
    for (const copy of this.#copies) copy.remove()
    this.#copies.clear()
    cancelAnimationFrame(this.#speaking)
    this.#drag = null
  }

  // A card's dragstart: it is the card in hand.
  start(event) {
    const card = event.currentTarget
    this.#drag = { card }
    card.setAttribute("data-dragging", "")
    if (!event.dataTransfer) return

    event.dataTransfer.effectAllowed = "move"
    try { event.dataTransfer.setData(DRAG_TYPE, card.dataset.cardId) } catch {}
  }

  // A card's dragend, dropped or not: nothing is in hand or lit.
  finish(event) {
    event.currentTarget.removeAttribute("data-dragging")
    this.#drag = null
    for (const zone of this.zoneTargets) this.#unlight(zone)
  }

  // A drop target's dragover: lit while one of the board's cards is over it.
  over(event) {
    if (!this.#drag) return

    event.preventDefault()
    if (event.dataTransfer) event.dataTransfer.dropEffect = "move"
    const zone = event.currentTarget
    clearTimeout(this.#leaving.get(zone))
    this.#leaving.delete(zone)
    if (!zone.hasAttribute("data-drag-over")) zone.setAttribute("data-drag-over", "")
  }

  // A drop target's dragleave: unlit a moment later, unless the card comes
  // back over it (crossing a card inside it leaves and comes back at once).
  leave(event) {
    if (!this.#drag) return

    const zone = event.currentTarget
    clearTimeout(this.#leaving.get(zone))
    this.#leaving.set(zone, setTimeout(() => this.#unlight(zone), LEAVE_MS))
  }

  // A drop target's drop: the card in hand goes to the end of its column.
  drop(event) {
    if (!this.#drag) return

    event.preventDefault()
    const zone = event.currentTarget
    const { card } = this.#drag
    this.#unlight(zone)
    card.removeAttribute("data-dragging")
    this.#drag = null
    this.#move(card, this.columnTargets.find((column) => column.contains(zone)), false)
  }

  // A card's keydown: Left and Right move it to the column before or after
  // (the other way round in a right-to-left page).
  key(event) {
    if (event.target !== event.currentTarget || event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return

    let step = { ArrowLeft: -1, ArrowRight: 1 }[event.key]
    if (!step) return

    event.preventDefault()
    if (getComputedStyle(this.element).direction === "rtl") step = -step
    const card = event.currentTarget
    const columns = this.columnTargets
    const to = columns[columns.indexOf(this.#columnOf(card)) + step]
    if (to) this.#move(card, to, true)
  }

  /** Moves a card to the end of a column, then tells the page. */
  #move(card, to, byKey) {
    const from = this.#columnOf(card)
    if (!from || !to || from === to) return

    const list = this.#listOf(to)
    const motion = !this.#reduced()
    const before = motion ? new Map(this.cardTargets.map((each) => [each, each.getBoundingClientRect()])) : null
    const copy = motion ? this.#copyOf(card, from) : null
    list.append(card)
    if (byKey) card.focus()
    this.#recount(from, motion)
    this.#recount(to, motion)
    if (motion) this.#settle(card, before, copy)
    this.#announce(card, to)
    this.dispatch("move", {
      detail: { cardId: card.dataset.cardId, fromColumnId: from.dataset.columnId, toColumnId: to.dataset.columnId }
    })
  }

  /**
   * Slides every card the move shifted from where it was drawn, sends the
   * copy left behind towards the card's new place as it fades out, and
   * fades the card in there.
   */
  #settle(card, before, copy) {
    for (const [each, was] of before) {
      if (each === card) continue

      const now = each.getBoundingClientRect()
      this.#slide(each, was.left - now.left, was.top - now.top, false)
    }
    const was = before.get(card)
    const now = card.getBoundingClientRect()
    this.#slide(card, was.left - now.left, was.top - now.top, false)
    const index = Array.prototype.indexOf.call(card.parentElement.children, card)
    card.animate(
      [{ opacity: 0, translate: "0 8px", scale: "0.97", filter: "blur(4px)" },
        { opacity: getComputedStyle(card).opacity, translate: "0 0", scale: "1", filter: "blur(0px)" }],
      { duration: GENTLE_MS, easing: GENTLE, delay: index * STAGGER_MS, fill: "backwards" }
    )
    if (!copy) return

    this.#slide(copy.element, now.left - was.left, now.top - was.top, true)
    const fade = copy.element.animate(
      [{ opacity: copy.opacity, translate: "0 0", scale: "1", filter: "blur(0px)" },
        { opacity: 0, translate: "0 -6px", scale: "0.98", filter: "blur(3px)" }],
      { duration: GENTLE_MS, easing: GENTLE, delay: copy.index * STAGGER_MS, fill: "both" }
    )
    fade.finished.catch(() => {}).finally(() => this.#discard(copy.element))
  }

  /** Moves an element by an offset on the layout spring: from it, or to it. */
  #slide(element, dx, dy, away) {
    if (!dx && !dy) return

    const offset = { transform: `translate(${dx}px, ${dy}px)` }
    const home = { transform: "translate(0px, 0px)" }
    element.animate(away ? [home, offset] : [offset, home], { duration: LAYOUT_MS, easing: LAYOUT, fill: away ? "forwards" : "none" })
  }

  /**
   * A copy of a card where it is drawn, left in its column's drop target as
   * the card leaves: hidden from assistive technology, out of the tab order
   * and the controller's targets.
   */
  #copyOf(card, column) {
    const zone = this.zoneTargets.find((each) => column.contains(each))
    if (!zone || typeof card.animate !== "function") return null

    const box = card.getBoundingClientRect()
    const origin = zone.getBoundingClientRect()
    const element = document.createElement("div")
    element.className = card.className
    element.setAttribute("data-slot", card.getAttribute("data-slot"))
    element.setAttribute("data-copy", "")
    element.setAttribute("aria-hidden", "true")
    element.inert = true
    element.innerHTML = card.innerHTML
    for (const each of element.querySelectorAll("[id]")) each.removeAttribute("id")
    Object.assign(element.style, {
      left: `${box.left - origin.left - zone.clientLeft}px`,
      top: `${box.top - origin.top - zone.clientTop}px`,
      width: `${box.width}px`,
      height: `${box.height}px`
    })
    const index = Array.prototype.indexOf.call(card.parentElement.children, card)
    const opacity = getComputedStyle(card).opacity
    zone.append(element)
    this.#copies.add(element)
    return { element, index, opacity }
  }

  #discard(copy) {
    copy.remove()
    this.#copies.delete(copy)
  }

  /** Writes a column's count, popping it from small and clear when it changed. */
  #recount(column, motion) {
    const count = this.countTargets.find((each) => column.contains(each))
    const size = String(this.#listOf(column).children.length)
    if (!count || count.textContent === size) return

    count.textContent = size
    if (motion) count.animate([{ scale: "0.6", opacity: 0 }, { scale: "1", opacity: 1 }], { duration: LAYOUT_MS, easing: LAYOUT })
  }

  /** Says the move in the live region, a frame after clearing it. */
  #announce(card, column) {
    if (!this.hasLiveTarget || !this.movedMessageValue) return

    const words = this.movedMessageValue
      .replace("%{card}", card.querySelector(CARD_TITLE)?.textContent.trim() ?? "")
      .replace("%{column}", column.querySelector(COLUMN_TITLE)?.textContent.trim() ?? "")
    this.liveTarget.textContent = ""
    cancelAnimationFrame(this.#speaking)
    this.#speaking = requestAnimationFrame(() => { this.liveTarget.textContent = words })
  }

  #unlight(zone) {
    clearTimeout(this.#leaving.get(zone))
    this.#leaving.delete(zone)
    zone.removeAttribute("data-drag-over")
  }

  #columnOf(card) {
    return this.columnTargets.find((column) => column.contains(card))
  }

  #listOf(column) {
    return this.listTargets.find((list) => column.contains(list))
  }

  /** The page's motion setting: data-motion on <html> over the media query. */
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
  }
}
