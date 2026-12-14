// Kanban: cards a person drags into a new order or another column. The
// server renders every column and card; this controller moves them.
//
// The pointer: poetry-motion's useDrag holds the pointer on the pressed
// card and reports its travel; the card itself never moves (its translate
// is taken off again on every move). After 5px of travel the card lifts:
// it is hidden in its list, a faded copy of it (the ghost) takes its place,
// and a copy ringed in the primary colour (the overlay) follows the pointer
// from where the card was. On every move the landing is the column or card
// whose centre is nearest the overlay's centre: a card puts the ghost above
// it when the overlay's centre is above its middle and below it otherwise;
// a column puts the ghost at its end (unless it is there already) and
// wears its ring. Letting go puts the card where the ghost is; Escape or a
// cancelled pointer puts it back. Cards that make room slide there, and
// the overlay settles onto the dropped card, unless motion is reduced.
// Held near an edge of the board, or of the column under it, the card
// scrolls that way, faster the nearer the edge.
//
// The keyboard: Space or Enter lifts the focused card in place (ringed),
// ArrowUp and ArrowDown move it within its column, ArrowLeft and ArrowRight
// to the column beside it at the same place, Space, Enter, Tab or leaving
// it drops it, Escape puts it back. Every step is announced.
//
// Events, each { active, over } with card or column ids: dragstart,
// dragover (the target nearest the lifted card changed), dragend,
// dragcancel; and change with { data } (every card as { id, column },
// column by column, in order) after a drop that changed the order. A Turbo
// morph puts the server's board back and drops a drag in progress.
//
// Adapted from Kibo UI's kanban (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useAnnounce } from "@poetry/controllers/behaviors/announce"
import { useDrag } from "@poetry/motion/behaviors/drag"
import { prefersReducedMotion } from "@poetry/motion/policy"

// A press lifts its card after this much travel (px, both axes added).
const DRAG_THRESHOLD = 5
// Cards making room slide for this long; the overlay settles for this long.
const SHIFT_MS = 200
const DROP_MS = 250
// A carried card scrolls a column or the board within this many px of its
// edge, by up to this many px a frame.
const EDGE = 48
const SPEED = 12
// The board's own data attributes, as dataset keys.
const KEY = { id: "kiboUiKanbanId", column: "kiboUiKanbanColumn", name: "kiboUiKanbanName" }
// A press on one of these inside a card is the control's, not a drag.
const CONTROLS = 'a[href], button, input, select, textarea, label, [contenteditable="true"], [role="button"], [role="link"]'
// Attributes the copies drop, so they name nothing, wire nothing and are no card.
const WIRING = ["id", "for", "role", "tabindex", "aria-describedby", "aria-roledescription", "aria-pressed",
  "aria-controls", "aria-labelledby", "data-controller", "data-action", "data-dragging"]

export default class extends Controller {
  static targets = ["board", "list", "item"]
  static events = ["dragstart", "dragover", "dragend", "dragcancel", "change"]

  static values = {
    // The announcements, with %{card}, %{column}, %{position} and %{count}.
    pickedMessage: String,
    overMessage: String,
    movedMessage: String,
    droppedMessage: String,
    cancelledMessage: String
  }

  // The cards useDrag already holds, since this connect.
  #bound = new WeakSet()
  // The drag in progress: { item, mode, home, order, ... }, or null.
  #drag = null
  #announce = () => {}
  // The edge-scroll frame, while one is asked for.
  #frame = 0

  connect() {
    const scope = scopeOf(this)
    this.#announce = useAnnounce(this)
    scope.listen(document, "keydown", (event) => this.#escape(event))
    scope.listen(this.element, "focusout", (event) => this.#left(event))
    scope.listen(this.element, "turbo:morph-element", (event) => {
      if (event.target === this.element) this.#abandon()
    })
  }

  disconnect() {
    this.#abandon()
    teardown(this)
    this.#bound = new WeakSet()
  }

  // A card joins the board: useDrag holds its pointer. Moving a card fires
  // this again, so each card is bound once per connect.
  itemTargetConnected(item) {
    if (this.#bound.has(item)) return
    this.#bound.add(item)
    const scope = scopeOf(this)
    scope.listen(item, "pointerdown", (event) => this.#press(event, item))
    scope.listen(item, "pointercancel", () => {
      if (this.#drag?.item === item) this.#drag.cancelled = true
    })
    useDrag(this, item, {
      onMove: (offset) => this.#move(item, offset),
      onEnd: () => this.#release(item)
    })
    // After useDrag's own pointerdown: a press that is not a drag (on a
    // control inside the card) gives the pointer back, so the control's
    // click still lands on it.
    scope.listen(item, "pointerdown", (event) => {
      if (this.#drag?.item === item) return
      try {
        item.releasePointerCapture(event.pointerId)
      } catch (_error) {
        // the pointer was not held
      }
    })
  }

  /** A card's keydown: the keyboard path. */
  key(event) {
    const item = event.currentTarget
    if (event.target !== item) return
    const drag = this.#drag
    if (!drag) {
      if (event.key === " " || event.key === "Enter") {
        event.preventDefault()
        this.#pick(item)
      }
      return
    }
    if (drag.item !== item || drag.mode !== "keyboard") return
    if (event.key.startsWith("Arrow")) {
      event.preventDefault()
      this.#step(drag, event.key)
    } else if (event.key === " " || event.key === "Enter") {
      event.preventDefault()
      this.#finish(drag, true)
    } else if (event.key === "Escape") {
      event.preventDefault()
      this.#finish(drag, false)
    } else if (event.key === "Tab") {
      this.#finish(drag, true)
    }
  }

  // --- the pointer ----------------------------------------------------------

  // A press on a card, not on a control inside it, may become a drag.
  #press(event, item) {
    if (event.button !== 0 || this.#drag) return
    const control = event.target.closest(CONTROLS)
    if (control && control !== item && item.contains(control)) return
    this.#drag = { item, mode: "pointer", started: false, cancelled: false, press: { x: event.clientX, y: event.clientY } }
  }

  // The pointer moved with the card held: past the threshold it lifts, then
  // the overlay follows and the ghost moves to the landing.
  #move(item, offset) {
    item.style.removeProperty("translate")
    const drag = this.#drag
    if (!drag || drag.item !== item || drag.mode !== "pointer") return
    if (!drag.started) {
      if (Math.abs(offset.x) + Math.abs(offset.y) < DRAG_THRESHOLD) return
      this.#lift(drag)
    }
    drag.offset = offset
    drag.overlay.style.translate = `${offset.x}px ${offset.y}px`
    this.#follow(drag)
    if (!this.#frame) this.#frame = requestAnimationFrame(() => this.#scroll())
  }

  // The landing and the column marked, from where the overlay is now.
  #follow(drag) {
    const { box, offset } = drag
    const point = { x: box.left + box.width / 2 + offset.x, y: box.top + box.height / 2 + offset.y }
    const nearest = this.#nearest(point, drag)
    this.#land(drag, nearest, point)
    this.#over(drag, nearest)
  }

  // One frame of edge scrolling: the board sideways, and the column under
  // the pointer up or down, while the pointer is near their edges. The
  // landing follows what moved under the overlay.
  #scroll() {
    this.#frame = 0
    const drag = this.#drag
    if (drag?.mode !== "pointer" || !drag.started) return
    const pointer = { x: drag.press.x + drag.offset.x, y: drag.press.y + drag.offset.y }
    const board = this.boardTargets.find((each) => {
      const edges = each.getBoundingClientRect()
      return pointer.x >= edges.left && pointer.x <= edges.right
    })
    const viewport = board?.querySelector("[data-slot='scroll-area-viewport']")
    const moved = [this.#nudge(this.element, "x", pointer), viewport && this.#nudge(viewport, "y", pointer)].some(Boolean)
    if (!moved) return
    this.#follow(drag)
    this.#frame = requestAnimationFrame(() => this.#scroll())
  }

  // Scrolls a scroller along one axis when the pointer is near its edge;
  // answers whether it moved.
  #nudge(scroller, axis, pointer) {
    const edges = scroller.getBoundingClientRect()
    const [low, high, at, start, room] = axis === "x"
      ? [edges.left, edges.right, pointer.x, "scrollLeft", scroller.scrollWidth - scroller.clientWidth]
      : [edges.top, edges.bottom, pointer.y, "scrollTop", scroller.scrollHeight - scroller.clientHeight]
    if (room <= 0) return false
    const reach = Math.min(EDGE, (high - low) / 4)
    let step = 0
    if (at < low + reach) step = -SPEED * Math.min(1, (low + reach - at) / reach)
    else if (at > high - reach) step = SPEED * Math.min(1, (at - (high - reach)) / reach)
    const was = scroller[start]
    if (step) scroller[start] = Math.min(room, Math.max(0, was + step))
    return scroller[start] !== was
  }

  // The pointer let go (or was cancelled): drop or put back.
  #release(item) {
    for (const name of ["--motion-drag-x", "--motion-drag-y", "translate"]) item.style.removeProperty(name)
    const drag = this.#drag
    if (!drag || drag.item !== item || drag.mode !== "pointer") return true
    if (drag.started) this.#finish(drag, !drag.cancelled)
    else this.#drag = null
    return true
  }

  // The card leaves its place for the ghost; the overlay takes the pointer.
  #lift(drag) {
    const { item } = drag
    drag.started = true
    drag.order = this.#order()
    drag.box = item.getBoundingClientRect()
    drag.ghost = this.#copy(item, "data-ghost")
    drag.overlay = this.#copy(item, "data-overlay")
    drag.overlay.setAttribute("data-lifted", "")
    for (const [name, value] of Object.entries({ left: drag.box.left, top: drag.box.top, width: drag.box.width, height: drag.box.height })) {
      drag.overlay.style.setProperty(name, `${value}px`)
    }
    item.before(drag.ghost)
    item.hidden = true
    this.element.append(drag.overlay)
    this.#begin(drag)
  }

  // The column or card whose centre is nearest the point: the ghost is the
  // dragged card's own place.
  #nearest(point, drag) {
    let best = null
    const consider = (element, kind) => {
      const box = element.getBoundingClientRect()
      const middle = box.top + box.height / 2
      const distance = Math.hypot(box.left + box.width / 2 - point.x, middle - point.y)
      if (!best || distance < best.distance) best = { element, kind, middle, distance }
    }
    for (const board of this.boardTargets) consider(board, "board")
    for (const list of this.listTargets) {
      for (const card of this.#cardsIn(list)) consider(card, card === drag.ghost ? "self" : "card")
    }
    return best
  }

  // The ghost moves to the landing: beside the nearest card by its middle,
  // or to the end of the nearest column when it is in another.
  #land(drag, nearest, point) {
    const { ghost } = drag
    if (!nearest || nearest.kind === "self") return
    let list = null
    let before = null
    if (nearest.kind === "board") {
      list = this.listTargets.find((each) => nearest.element.contains(each))
      if (!list || ghost.parentElement === list) return
    } else {
      list = nearest.element.parentElement
      before = point.y < nearest.middle ? nearest.element : nearest.element.nextElementSibling
    }
    if (ghost.parentElement === list && (before === ghost || ghost.nextElementSibling === before)) return
    this.#shift(() => list.insertBefore(ghost, before), [ghost.parentElement, list], ghost)
  }

  // Marks the nearest column, and says when the target under the card changes.
  #over(drag, nearest) {
    for (const board of this.boardTargets) {
      const over = nearest?.kind === "board" && nearest.element === board
      if (board.hasAttribute("data-over") !== over) board.toggleAttribute("data-over", over)
    }
    const id = !nearest ? null
      : nearest.kind === "self" ? drag.item.dataset[KEY.id]
        : nearest.kind === "board" ? nearest.element.dataset[KEY.column]
          : nearest.element.dataset[KEY.id] ?? null
    if (id === drag.over) return
    drag.over = id
    this.dispatch("dragover", { detail: { active: drag.item.dataset[KEY.id], over: id } })
    const column = this.#columnName(nearest?.element)
    if (column && column !== drag.overColumn) {
      drag.overColumn = column
      this.#say(this.overMessageValue, drag.item, { column })
    }
  }

  // Escape while the pointer carries a card puts it back.
  #escape(event) {
    const drag = this.#drag
    if (event.key !== "Escape" || drag?.mode !== "pointer" || !drag.started) return
    event.preventDefault()
    this.#finish(drag, false)
  }

  // --- the keyboard ---------------------------------------------------------

  // Space or Enter on a card: it lifts in place, ringed.
  #pick(item) {
    const drag = { item, mode: "keyboard", order: this.#order(),
      home: { list: item.parentElement, next: item.nextElementSibling } }
    this.#drag = drag
    item.setAttribute("data-lifted", "")
    item.setAttribute("aria-pressed", "true")
    this.#begin(drag)
  }

  // An arrow key moves the lifted card one place, or to the next column.
  #step(drag, key) {
    const { item } = drag
    const list = item.parentElement
    const cards = this.#cardsIn(list)
    const index = cards.indexOf(item)
    let target = list
    let before = null
    if (key === "ArrowUp" || key === "ArrowDown") {
      const next = index + (key === "ArrowUp" ? -1 : 1)
      if (next < 0 || next >= cards.length) return
      before = key === "ArrowUp" ? cards[next] : cards[next].nextElementSibling
    } else if (key === "ArrowLeft" || key === "ArrowRight") {
      const rtl = getComputedStyle(this.element).direction === "rtl"
      const lists = this.listTargets
      const at = lists.indexOf(list) + ((key === "ArrowRight") !== rtl ? 1 : -1)
      if (at < 0 || at >= lists.length) return
      target = lists[at]
      before = this.#cardsIn(target)[index] ?? null
    } else {
      return
    }
    this.#keep(item, () => this.#shift(() => target.insertBefore(item, before), [list, target], null))
    item.scrollIntoView({ block: "nearest", inline: "nearest" })
    const column = this.#columnName(target)
    const placed = this.#cardsIn(target)
    this.dispatch("dragover", { detail: { active: item.dataset[KEY.id], over: target.dataset[KEY.column] } })
    this.#say(this.movedMessageValue, item, { column, position: placed.indexOf(item) + 1, count: placed.length })
  }

  // Focus leaving a card the keyboard lifted drops it there.
  #left(event) {
    const drag = this.#drag
    if (drag?.mode !== "keyboard" || drag.moving || event.target !== drag.item) return
    this.#finish(drag, true, false)
  }

  // --- both -----------------------------------------------------------------

  #begin(drag) {
    this.element.setAttribute("data-dragging", "")
    this.#say(this.pickedMessageValue, drag.item, { column: this.#columnName(drag.item) })
    this.dispatch("dragstart", { detail: { active: drag.item.dataset[KEY.id], over: null } })
  }

  // The drop (commit) or the way back, then the events. Focus comes back
  // to the card unless it left for somewhere else.
  #finish(drag, commit, refocus = true) {
    this.#drag = null
    cancelAnimationFrame(this.#frame)
    this.#frame = 0
    const { item } = drag
    let over = drag.over ?? null
    if (drag.mode === "pointer") {
      if (commit) drag.ghost.replaceWith(item)
      else drag.ghost.remove()
      item.hidden = false
      this.#settle(drag.overlay, item)
      for (const board of this.boardTargets) board.removeAttribute("data-over")
    } else {
      if (!commit) this.#keep(item, () => drag.home.list.insertBefore(item, drag.home.next?.parentElement === drag.home.list ? drag.home.next : null))
      item.removeAttribute("data-lifted")
      item.removeAttribute("aria-pressed")
      over = item.parentElement.dataset[KEY.column]
    }
    this.element.removeAttribute("data-dragging")
    if (refocus && item.isConnected && document.activeElement !== item) item.focus({ preventScroll: true })
    const active = item.dataset[KEY.id]
    if (!commit) {
      this.#say(this.cancelledMessageValue, item, {})
      this.dispatch("dragcancel", { detail: { active, over: null } })
      return
    }
    this.#say(this.droppedMessageValue, item, { column: this.#columnName(item) })
    this.dispatch("dragend", { detail: { active, over } })
    const data = this.#data()
    if (JSON.stringify(data) !== drag.order) this.dispatch("change", { detail: { data } })
  }

  // A morph or a disconnect: the copies go, every card shows, nothing is said.
  #abandon() {
    const drag = this.#drag
    if (!drag) return
    this.#drag = null
    cancelAnimationFrame(this.#frame)
    this.#frame = 0
    drag.ghost?.remove()
    drag.overlay?.remove()
    drag.item.hidden = false
    drag.item.removeAttribute("data-lifted")
    drag.item.removeAttribute("aria-pressed")
    for (const board of this.boardTargets) board.removeAttribute("data-over")
    this.element.removeAttribute("data-dragging")
  }

  // The overlay settles onto the dropped card, which shows when it is gone.
  #settle(overlay, item) {
    if (prefersReducedMotion() || !overlay.isConnected) {
      overlay.remove()
      return
    }
    const from = overlay.getBoundingClientRect()
    const to = item.getBoundingClientRect()
    const [x, y] = (overlay.style.translate || "0px 0px").split(" ").map((part) => Number.parseFloat(part) || 0)
    item.setAttribute("data-settling", "")
    const done = () => {
      overlay.remove()
      item.removeAttribute("data-settling")
    }
    overlay.animate([{ translate: `${x}px ${y}px` }, { translate: `${x + to.left - from.left}px ${y + to.top - from.top}px` }],
      { duration: DROP_MS, easing: "ease" }).finished.then(done, done)
  }

  // Runs a change to the lists, and slides the cards it moved from where
  // they showed to their new places (the ghost only within its list).
  #shift(change, lists, ghost) {
    const cards = [...new Set(lists)].filter(Boolean).flatMap((list) => this.#cardsIn(list))
    const from = new Map(cards.map((card) => [card, card.firstElementChild?.getBoundingClientRect()]))
    const ghostList = ghost?.parentElement
    change()
    if (prefersReducedMotion()) return
    for (const [card, was] of from) {
      const surface = card.firstElementChild
      if (!surface || !was || (card === ghost && ghost.parentElement !== ghostList)) continue
      for (const animation of surface.getAnimations()) animation.cancel()
      const now = surface.getBoundingClientRect()
      const dx = was.left - now.left
      const dy = was.top - now.top
      if (Math.abs(dx) < 0.5 && Math.abs(dy) < 0.5) continue
      surface.animate([{ translate: `${dx}px ${dy}px` }, { translate: "0px 0px" }], { duration: SHIFT_MS, easing: "ease" })
    }
  }

  // Moves the focused card and gives it its focus back: a node taken out
  // of the page for a moment loses it.
  #keep(item, change) {
    const drag = this.#drag
    if (drag) drag.moving = true
    change()
    if (document.activeElement !== item) item.focus({ preventScroll: true })
    if (drag) drag.moving = false
  }

  // --- reading the board ----------------------------------------------------

  // A list's cards as they show: the ghost, and every card not hidden.
  #cardsIn(list) {
    return [...list.children].filter((child) => child === this.#drag?.ghost || (KEY.id in child.dataset && !child.hidden))
  }

  // Every card as { id, column }, column by column, in order.
  #data() {
    return this.listTargets.flatMap((list) => [...list.children]
      .filter((child) => KEY.id in child.dataset)
      .map((child) => ({ id: child.dataset[KEY.id], column: list.dataset[KEY.column] })))
  }

  #order() {
    return JSON.stringify(this.#data())
  }

  // The name of the column an element is in (or is).
  #columnName(element) {
    const board = element?.closest?.("[data-kibo-ui-kanban-name][data-slot='kibo-ui-kanban-board']")
    return board?.dataset[KEY.name] ?? ""
  }

  #say(template, item, fill) {
    if (!template) return
    const words = { card: item.dataset[KEY.name] ?? "", position: "", count: "", ...fill }
    this.#announce(template.replace(/%\{(\w+)\}/g, (_match, key) => String(words[key] ?? "")))
  }

  // A copy of a card that looks like it and is nothing else: no ids, no
  // wiring, not a card of the board, inert and hidden from assistive tech.
  #copy(item, marker) {
    const copy = item.cloneNode(true)
    for (const element of [copy, ...copy.querySelectorAll("*")]) {
      for (const name of WIRING) element.removeAttribute(name)
      for (const { name } of [...element.attributes]) {
        if (name.startsWith(`data-${this.identifier}-`) || name.startsWith("data-kibo-ui-kanban-")) element.removeAttribute(name)
      }
    }
    copy.setAttribute(marker, "")
    copy.setAttribute("aria-hidden", "true")
    copy.inert = true
    return copy
  }
}
