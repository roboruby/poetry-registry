// List: rows a person drags from one group to another. The server renders
// every group and row; this controller moves them.
//
// The pointer: poetry-motion's useDrag holds the pointer on the pressed row
// and moves the row itself up and down (axis y). After 5px of travel the
// row lifts. The group whose box the row overlaps most wears data-over.
// Nothing reorders while the row is carried. Letting go over another group
// moves the row into it, placed by its place in the data the page rendered;
// over its own group or over none it goes back. Escape, or a cancelled
// pointer, puts it back.
//
// The keyboard: Space or Enter lifts the focused row in place (ringed),
// ArrowUp and ArrowDown move it to the group above or below, Space, Enter,
// Tab or leaving it drops it, Escape puts it back. Every step is announced.
//
// Events, each { active, over } with a row's id and a group's id: dragstart,
// dragover (the group under the row changed), dragend, dragcancel; and
// change with { data } (every row as { id, group }, group by group, in
// order) after a drop that moved a row. A Turbo morph puts the server's
// list back and drops a drag in progress.
//
// Adapted from Kibo UI's list (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useAnnounce } from "@poetry/controllers/behaviors/announce"
import { useDrag } from "@poetry/motion/behaviors/drag"

// A press lifts its row after this much travel (px).
const DRAG_THRESHOLD = 5
// The list's own data attributes, as dataset keys.
const KEY = { id: "kiboUiListId", group: "kiboUiListGroup", name: "kiboUiListName", index: "kiboUiListIndex" }
// A press on one of these inside a row is the control's, not a drag.
const CONTROLS = 'a[href], button, input, select, textarea, label, [contenteditable="true"], [role="button"], [role="link"]'
const GROUP = "[data-slot='kibo-ui-list-group']"

export default class extends Controller {
  static targets = ["group", "list", "item"]
  static events = ["dragstart", "dragover", "dragend", "dragcancel", "change"]

  static values = {
    // The announcements, with %{item} and %{group}.
    pickedMessage: String,
    overMessage: String,
    movedMessage: String,
    droppedMessage: String,
    cancelledMessage: String
  }

  // The rows useDrag already holds, since this connect.
  #bound = new WeakSet()
  // The drag in progress: { item, mode, order, ... }, or null.
  #drag = null
  #announce = () => {}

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

  // A row joins the list: useDrag holds its pointer. Moving a row fires this
  // again, so each row is bound once per connect.
  itemTargetConnected(item) {
    if (this.#bound.has(item)) return
    this.#bound.add(item)
    const scope = scopeOf(this)
    scope.listen(item, "pointerdown", (event) => this.#press(event, item))
    scope.listen(item, "pointercancel", () => {
      if (this.#drag?.item === item) this.#drag.cancelled = true
    })
    useDrag(this, item, {
      axis: "y",
      onMove: (offset) => this.#move(item, offset),
      onEnd: () => this.#release(item)
    })
    // After useDrag's own pointerdown: a press that is not a drag (on a
    // control inside the row) gives the pointer back, so the control's click
    // still lands on it.
    scope.listen(item, "pointerdown", (event) => {
      if (this.#drag?.item === item) return
      try {
        item.releasePointerCapture(event.pointerId)
      } catch (_error) {
        // the pointer was not held
      }
    })
  }

  /** A row's keydown: the keyboard path. */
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
    if (event.key === "ArrowUp" || event.key === "ArrowDown") {
      event.preventDefault()
      this.#step(drag, event.key === "ArrowUp" ? -1 : 1)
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

  // A press on a row, not on a control inside it, may become a drag.
  #press(event, item) {
    if (event.button !== 0 || this.#drag) return
    const control = event.target.closest(CONTROLS)
    if (control && control !== item && item.contains(control)) return
    this.#drag = { item, mode: "pointer", started: false, cancelled: false, order: this.#order(), over: null }
  }

  // The pointer moved with the row held: under the threshold the row stays
  // put; past it the row follows and the group under it is marked.
  #move(item, offset) {
    const drag = this.#drag
    if (!drag || drag.item !== item || drag.mode !== "pointer" || drag.cancelled) {
      item.style.removeProperty("translate")
      return
    }
    if (!drag.started) {
      if (Math.abs(offset.y) < DRAG_THRESHOLD) {
        item.style.removeProperty("translate")
        return
      }
      drag.started = true
      this.element.setAttribute("data-dragging", "")
      this.#say(this.pickedMessageValue, item, this.#groupName(item))
      this.dispatch("dragstart", { detail: { active: item.dataset[KEY.id], over: null } })
    }
    this.#mark(drag, this.#overlapping(item))
  }

  // The pointer let go (or was cancelled): drop or put back.
  #release(item) {
    const drag = this.#drag
    // Where the row is carried to, read before it goes home.
    const group = drag?.item === item && drag.started && !drag.cancelled ? this.#overlapping(item) : null
    for (const name of ["--motion-drag-x", "--motion-drag-y", "translate"]) item.style.removeProperty(name)
    if (!drag || drag.item !== item || drag.mode !== "pointer") return true
    if (drag.started) this.#finish(drag, !drag.cancelled, true, group)
    else this.#drag = null
    return true
  }

  // The group the row's box overlaps most, or null when it overlaps none.
  #overlapping(item) {
    const box = item.getBoundingClientRect()
    let best = null
    let area = 0
    for (const group of this.groupTargets) {
      const edges = group.getBoundingClientRect()
      const width = Math.min(box.right, edges.right) - Math.max(box.left, edges.left)
      const height = Math.min(box.bottom, edges.bottom) - Math.max(box.top, edges.top)
      if (width > 0 && height > 0 && width * height > area) {
        area = width * height
        best = group
      }
    }
    return best
  }

  // Marks the group under the row, and says when it changes.
  #mark(drag, group) {
    for (const each of this.groupTargets) {
      const over = each === group
      if (each.hasAttribute("data-over") !== over) each.toggleAttribute("data-over", over)
    }
    const id = group?.dataset[KEY.group] ?? null
    if (id === drag.over) return
    drag.over = id
    this.dispatch("dragover", { detail: { active: drag.item.dataset[KEY.id], over: id } })
    if (group) this.#say(this.overMessageValue, drag.item, group.dataset[KEY.name])
  }

  // Escape while the pointer carries a row puts it back.
  #escape(event) {
    const drag = this.#drag
    if (event.key !== "Escape" || drag?.mode !== "pointer" || !drag.started || drag.cancelled) return
    event.preventDefault()
    drag.cancelled = true
    drag.item.style.removeProperty("translate")
    this.#finish(drag, false)
  }

  // --- the keyboard ---------------------------------------------------------

  // Space or Enter on a row: it lifts in place, ringed.
  #pick(item) {
    const drag = { item, mode: "keyboard", order: this.#order(),
      home: { list: item.parentElement, next: item.nextElementSibling } }
    this.#drag = drag
    item.setAttribute("data-lifted", "")
    item.setAttribute("aria-pressed", "true")
    this.element.setAttribute("data-dragging", "")
    this.#say(this.pickedMessageValue, item, this.#groupName(item))
    this.dispatch("dragstart", { detail: { active: item.dataset[KEY.id], over: null } })
  }

  // An arrow key moves the lifted row to the group above or below.
  #step(drag, direction) {
    const { item } = drag
    const lists = this.listTargets
    const target = lists[lists.indexOf(item.parentElement) + direction]
    if (!target) return
    this.#keep(item, () => this.#place(item, target))
    item.scrollIntoView({ block: "nearest", inline: "nearest" })
    this.dispatch("dragover", { detail: { active: item.dataset[KEY.id], over: target.dataset[KEY.group] } })
    this.#say(this.movedMessageValue, item, this.#groupName(item))
  }

  // Focus leaving a row the keyboard lifted drops it there.
  #left(event) {
    const drag = this.#drag
    if (drag?.mode !== "keyboard" || drag.moving || event.target !== drag.item) return
    this.#finish(drag, true, false)
  }

  // --- both -----------------------------------------------------------------

  // The drop (commit) or the way back, then the events. Focus comes back to
  // the row unless it left for somewhere else. A pointer drop names the
  // group it was over; the row moves when that is not its own.
  #finish(drag, commit, refocus = true, group = null) {
    this.#drag = null
    const { item } = drag
    let over = null
    if (drag.mode === "pointer") {
      for (const each of this.groupTargets) each.removeAttribute("data-over")
      if (commit && group && group !== item.closest(GROUP)) {
        this.#place(item, this.listTargets.find((list) => group.contains(list)))
      }
      over = group?.dataset[KEY.group] ?? null
    } else {
      if (!commit) this.#keep(item, () => this.#home(drag))
      item.removeAttribute("data-lifted")
      item.removeAttribute("aria-pressed")
      over = item.parentElement.dataset[KEY.group]
    }
    this.element.removeAttribute("data-dragging")
    if (refocus && item.isConnected && document.activeElement !== item) item.focus({ preventScroll: true })
    const active = item.dataset[KEY.id]
    if (!commit) {
      this.#say(this.cancelledMessageValue, item, "")
      this.dispatch("dragcancel", { detail: { active, over: null } })
      return
    }
    this.#say(this.droppedMessageValue, item, this.#groupName(item))
    this.dispatch("dragend", { detail: { active, over } })
    const data = this.#data()
    if (JSON.stringify(data) !== drag.order) this.dispatch("change", { detail: { data } })
  }

  // A morph or a disconnect: the row goes back, nothing is said.
  #abandon() {
    const drag = this.#drag
    if (!drag) return
    this.#drag = null
    drag.item.style.removeProperty("translate")
    drag.item.removeAttribute("data-lifted")
    drag.item.removeAttribute("aria-pressed")
    if (drag.mode === "keyboard") this.#home(drag)
    for (const group of this.groupTargets) group.removeAttribute("data-over")
    this.element.removeAttribute("data-dragging")
  }

  // Puts a keyboard-lifted row back where it began.
  #home(drag) {
    const { list, next } = drag.home
    const before = next?.parentElement === list ? next : null
    if (drag.item.parentElement === list && drag.item.nextElementSibling === before) return
    list.insertBefore(drag.item, before)
  }

  // Moves a row into a group's list, before the first row that comes after
  // it in the data the page rendered, or at the end.
  #place(item, list) {
    const index = Number(item.dataset[KEY.index])
    const before = [...list.children].find((child) => child !== item && KEY.id in child.dataset &&
      Number(child.dataset[KEY.index]) > index) ?? null
    list.insertBefore(item, before)
  }

  // Moves the focused row and gives it its focus back: a node taken out of
  // the page for a moment loses it.
  #keep(item, change) {
    const drag = this.#drag
    if (drag) drag.moving = true
    change()
    if (document.activeElement !== item) item.focus({ preventScroll: true })
    if (drag) drag.moving = false
  }

  // --- reading the list -----------------------------------------------------

  // Every row as { id, group }, group by group, in order.
  #data() {
    return this.listTargets.flatMap((list) => [...list.children]
      .filter((child) => KEY.id in child.dataset)
      .map((child) => ({ id: child.dataset[KEY.id], group: list.dataset[KEY.group] })))
  }

  #order() {
    return JSON.stringify(this.#data())
  }

  // The name of the group a row is in.
  #groupName(item) {
    return item.closest(GROUP)?.dataset[KEY.name] ?? ""
  }

  #say(template, item, group) {
    if (!template) return
    const words = { item: item.dataset[KEY.name] ?? "", group }
    this.#announce(template.replace(/%\{(\w+)\}/g, (_match, key) => String(words[key] ?? "")))
  }
}
