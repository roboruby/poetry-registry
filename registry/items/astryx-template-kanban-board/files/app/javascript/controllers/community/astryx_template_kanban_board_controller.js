// The kanban board block's browser work; the server draws every lane, card,
// count and menu row. A press on a card (not on its menu button) lifts it
// once a mouse or pen has travelled 5px, or once a finger has held still
// for 500ms (a finger that moves 10px first is scrolling, and is left
// alone). While a card is carried it is hidden in its lane, a copy of it
// follows the pointer at the grab offset with the high shadow, and a
// landing slot of the card's height sits in the lane under the pointer,
// before the first card whose middle is below the pointer. Letting go over
// a lane drops the card at the slot; letting go anywhere else, or a
// cancelled pointer, puts it back. A card's "Move to" row changes only its
// lane: it keeps its place in the board's one order of cards. After a move
// the lane counts follow, each card's menu offers the other lanes, and
// community--astryx-template-kanban-board:move carries { id, column,
// index } for the page to keep. A lane with no card shows its empty state
// (CSS reads the lane). The demo controls stamp their toasts, one of each
// at a time. A Turbo morph puts the server's board back, which is the
// server's word, and drops a drag in progress.
//
// Adapted from Astryx's template-kanban-board (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOAST = "poetry--core--toast"
// A mouse or pen press lifts its card after this much travel (px, both axes added).
const DRAG_THRESHOLD = 5
// A finger lifts its card after holding this long (ms)...
const HOLD_MS = 500
// ...unless it first moves this far on either axis (px): then it scrolls.
const HOLD_SLOP = 10
const SCOPE = "astryx-template-kanban-board"
// The block's own data attributes, as dataset keys.
const KEY = {
  item: "astryxTemplateKanbanBoardItem",
  column: "astryxTemplateKanbanBoardColumn",
  order: "astryxTemplateKanbanBoardOrder",
  card: "astryxTemplateKanbanBoardCard",
  move: "astryxTemplateKanbanBoardMove",
  toast: "astryxTemplateKanbanBoardToast"
}
// What a press on a card leaves to the card's own controls.
const CONTROLS = 'button, [role="menuitem"], [role="menu"]'
// Attributes the floating copy drops, so it names nothing and wires nothing.
const WIRING = ["id", "for", "data-controller", "data-action", "aria-controls", "aria-describedby", "aria-labelledby", "tabindex"]

export default class extends Controller {
  static targets = ["card", "list", "region", "count"]
  static values = { id: String }

  disconnect() {
    this.#end(false)
  }

  // --- the drag -------------------------------------------------------------

  /** A card's pointerdown: the start of a press that may become a drag. */
  press(event) {
    if (event.button !== 0 || this.drag) return
    if (event.target.closest(CONTROLS)) return

    const card = event.currentTarget
    const box = card.getBoundingClientRect()
    const drag = {
      card,
      startX: event.clientX,
      startY: event.clientY,
      offsetX: event.clientX - box.left,
      offsetY: event.clientY - box.top,
      width: box.width,
      height: box.height,
      pointer: event.pointerType,
      started: false,
      target: null,
      timer: 0
    }
    drag.move = (moved) => this.#moved(drag, moved)
    drag.up = () => this.#end(true)
    drag.cancel = () => this.#end(false)
    this.drag = drag

    // A finger lifts the card with a long press, so a swipe that starts on
    // a card still scrolls the board.
    if (drag.pointer === "touch") drag.timer = setTimeout(() => this.#lift(drag.startX, drag.startY), HOLD_MS)
    window.addEventListener("pointermove", drag.move)
    window.addEventListener("pointerup", drag.up)
    window.addEventListener("pointercancel", drag.cancel)
  }

  /** A card's touchmove (not passive): while a finger or pen carries a card, the board does not scroll. */
  hold(event) {
    if (this.drag?.carrying && event.cancelable) event.preventDefault()
  }

  /** A Turbo morph of the block: the server's board is back, and a drag in progress is dropped. */
  morphed(event) {
    if (event.target === this.element) this.#end(false)
  }

  // --- the menus and toasts -------------------------------------------------

  /** A card menu's row (Poetry's select, bridged home from the open panel): a move or a demo toast. */
  choose(event) {
    const row = event.detail?.item?.dataset ?? {}
    if (row[KEY.move]) {
      const card = this.cardTargets.find((each) => each.id === row[KEY.card])
      if (card) this.#move(card, row[KEY.move])
    } else if (row[KEY.toast]) {
      this.#toast(row[KEY.toast])
    }
  }

  /** A demo button of the toolbar: its toast. */
  toast(event) {
    const key = event.currentTarget.dataset[KEY.toast]
    if (key) this.#toast(key)
  }

  // --- internals ------------------------------------------------------------

  /** A pointermove while pressed: past the threshold the card lifts, then it follows. */
  #moved(drag, event) {
    if (!drag.started && drag.pointer === "touch") {
      // The finger moved before the long press: it is a scroll.
      if (Math.abs(event.clientX - drag.startX) > HOLD_SLOP || Math.abs(event.clientY - drag.startY) > HOLD_SLOP) this.#end(false)
      return
    }
    if (!drag.started && Math.abs(event.clientX - drag.startX) + Math.abs(event.clientY - drag.startY) < DRAG_THRESHOLD) return

    if (drag.started) {
      this.#follow(event.clientX, event.clientY)
    } else {
      this.#lift(event.clientX, event.clientY)
    }
  }

  /** The card leaves its place: hidden in its lane, a copy in hand, the page's text unselectable. */
  #lift(x, y) {
    const drag = this.drag
    if (!drag || drag.started) return

    drag.started = true
    drag.carrying = drag.pointer !== "mouse"
    drag.target = this.#targetAt(x, y)
    drag.floating = this.#copy(drag.card, drag.width)
    drag.slot = this.#slot(drag.height)
    drag.userSelect = document.body.style.userSelect
    document.body.style.userSelect = "none"
    drag.card.setAttribute("data-carried", "")
    this.element.setAttribute("data-dragging", "")
    this.element.append(drag.floating)
    this.#place(x, y)
  }

  /** The pointer moved with a card in hand: the copy follows, the slot moves to the lane and place under it. */
  #follow(x, y) {
    this.drag.target = this.#targetAt(x, y)
    this.#place(x, y)
  }

  #place(x, y) {
    const { floating, slot, target, offsetX, offsetY } = this.drag
    floating.style.transform = `translate(${x - offsetX}px, ${y - offsetY}px)`
    if (!target) {
      slot.remove()
      return
    }

    const list = this.#list(target.column)
    const anchor = this.#cardsIn(list)[target.index] ?? null
    if (slot.parentNode !== list || slot.nextElementSibling !== anchor) list.insertBefore(slot, anchor)
  }

  /** The drag's end: dropped at the slot when commit and over a lane, else put back. */
  #end(commit) {
    const drag = this.drag
    if (!drag) return

    this.drag = null
    clearTimeout(drag.timer)
    window.removeEventListener("pointermove", drag.move)
    window.removeEventListener("pointerup", drag.up)
    window.removeEventListener("pointercancel", drag.cancel)
    if (!drag.started) return

    drag.floating.remove()
    drag.slot.remove()
    drag.card.removeAttribute("data-carried")
    this.element.removeAttribute("data-dragging")
    document.body.style.userSelect = drag.userSelect
    if (commit && drag.target) this.#drop(drag.card, drag.target)
  }

  /**
   * The lane and insertion index under a point: the lane whose content
   * holds it, and the first of its cards (the carried one aside) whose
   * vertical middle is below it.
   */
  #targetAt(x, y) {
    for (const region of this.regionTargets) {
      const box = region.getBoundingClientRect()
      if (x < box.left || x > box.right || y < box.top || y > box.bottom) continue

      const column = region.dataset[KEY.column]
      const cards = this.#cardsIn(this.#list(column))
      let index = cards.length
      for (let i = 0; i < cards.length; i++) {
        const card = cards[i].getBoundingClientRect()
        if (y < card.top + card.height / 2) {
          index = i
          break
        }
      }
      return { column, index }
    }
    return null
  }

  /** A drop: the board's order rebuilt so the card lands before the card at the index, the rest keeping their order. */
  #drop(card, target) {
    const rest = this.#ordered().filter((each) => each !== card)
    const anchor = rest.filter((each) => each.dataset[KEY.column] === target.column)[target.index]
    const order = anchor ? [...rest.slice(0, rest.indexOf(anchor)), card, ...rest.slice(rest.indexOf(anchor))] : [...rest, card]
    card.dataset[KEY.column] = target.column
    this.#arrange(order, card)
  }

  /** A "Move to" row: only the card's lane changes; its place in the board's order stays. */
  #move(card, column) {
    if (card.dataset[KEY.column] === column) return

    card.dataset[KEY.column] = column
    this.#arrange(this.#ordered(), card)
  }

  /** Puts every card in its lane in the board's order, then the counts, the menus and the event follow. */
  #arrange(order, moved) {
    order.forEach((card, index) => {
      if (card.dataset[KEY.order] !== String(index)) card.dataset[KEY.order] = String(index)
    })
    // Focus inside a card a move takes out of the page for a moment comes back to it.
    const focused = moved.contains(document.activeElement) ? document.activeElement : null
    for (const list of this.listTargets) {
      const column = list.dataset[KEY.column]
      const wanted = order.filter((each) => each.dataset[KEY.column] === column)
      let next = list.firstElementChild
      for (const card of wanted) {
        // A card on its way to another lane is passed over, not moved here.
        while (next && next !== card && !wanted.includes(next)) next = next.nextElementSibling
        if (card === next) {
          next = next.nextElementSibling
        } else {
          list.insertBefore(card, next)
        }
      }
    }
    if (focused?.isConnected && document.activeElement !== focused) focused.focus({ preventScroll: true })

    for (const count of this.countTargets) {
      const words = String(order.filter((card) => card.dataset[KEY.column] === count.dataset[KEY.column]).length)
      if (count.textContent !== words) count.textContent = words
    }
    this.#offerLanes(moved)

    const column = moved.dataset[KEY.column]
    const index = order.filter((card) => card.dataset[KEY.column] === column).indexOf(moved)
    this.dispatch("move", { detail: { id: moved.dataset[KEY.item], column, index } })
  }

  /** A card's menu offers a move to every lane but its own: the row for its lane is hidden and disabled. */
  #offerLanes(card) {
    const column = card.dataset[KEY.column]
    for (const row of document.querySelectorAll(`[data-astryx-template-kanban-board-card="${CSS.escape(card.id)}"]`)) {
      const own = row.dataset[KEY.move] === column
      if (row.hidden !== own) row.hidden = own
      if (row.hasAttribute("data-disabled") !== own) row.toggleAttribute("data-disabled", own)
    }
  }

  /** The cards in the board's order. */
  #ordered() {
    return [...this.cardTargets].sort((a, b) => Number(a.dataset[KEY.order]) - Number(b.dataset[KEY.order]))
  }

  #list(column) {
    return this.listTargets.find((list) => list.dataset[KEY.column] === column)
  }

  /** A lane's cards as they stand, the carried one aside (still shown while it lifts). */
  #cardsIn(list) {
    const carried = this.drag?.card
    return [...list.children].filter((child) => child !== carried && this.cardTargets.includes(child))
  }

  /** The copy in hand: the card's look at its width, with no ids, wiring or hidden parts, inert. */
  #copy(card, width) {
    const copy = card.cloneNode(true)
    copy.querySelectorAll("template, [hidden]").forEach((part) => part.remove())
    for (const element of [copy, ...copy.querySelectorAll("*")]) {
      for (const name of WIRING) element.removeAttribute(name)
      for (const { name } of [...element.attributes]) {
        if (name.startsWith(`data-${SCOPE}-`) || name.startsWith(`data-${this.identifier}-`)) element.removeAttribute(name)
      }
    }
    copy.classList.add(`${SCOPE}-floating`, "astryx-component-card-elevation-high")
    copy.setAttribute("aria-hidden", "true")
    copy.inert = true
    copy.style.width = `${width}px`
    return copy
  }

  /** The landing slot: the card's height in the lane's muted fill. */
  #slot(height) {
    const slot = document.createElement("div")
    slot.className = `${SCOPE}-slot`
    slot.setAttribute("data-slot", `${SCOPE}-slot`)
    slot.style.height = `${height}px`
    return slot
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-kanban-board-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
