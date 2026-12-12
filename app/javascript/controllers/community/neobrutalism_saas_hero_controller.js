// The hero's task board. A card's button moves it to the end of the next
// column (the last column's cards go back to the first), and a card dropped
// on a column moves to the end of that one; New issue adds the next
// numbered card, from the templates the server hands down, to the end of
// the first column. Each change rewrites the card's status (the stylesheet
// strikes a Done title and swaps the arrow from it), its button's name, the
// column counts and the live line at the foot. While a card is dragged it
// is marked, and the column under it draws its frame. The board's state is
// kept here, so after a Turbo morph puts the server's board back it is
// applied again.
//
// Adapted from neobrutalism components' saas-hero (MIT, Copyright (c)
// 2023 Samuel Breznjak), https://github.com/ekmas/neobrutalism-components.
import { Controller } from "@hotwired/stimulus"

const CARD = '[data-slot="neobrutalism-saas-hero-card"]'

export default class extends Controller {
  static targets = ["column", "card", "template", "actor", "activity"]
  static values = {
    issues: Array,
    nextNumber: Number,
    prefix: String,
    you: String,
    moveLabel: String,
    movedText: String,
    createdText: String
  }

  connect() {
    if (!this.tasks) {
      this.tasks = this.cardTargets.map((card) => ({ id: card.dataset.id, status: card.dataset.status }))
      this.number = this.nextNumberValue
      this.line = {
        actor: this.hasActorTarget ? this.actorTarget.textContent : "",
        text: this.hasActivityTarget ? this.activityTarget.textContent : ""
      }
    }
    this.dragId = null
    this.morphQueued = false
    this.#apply()
  }

  disconnect() {
    this.#endDrag()
  }

  move(event) {
    const button = event.currentTarget
    const card = button.closest(CARD)
    const task = card && this.#task(card.dataset.id)
    if (!task) return

    const focused = document.activeElement === button
    const keyboard = focused && button.matches(":focus-visible")
    this.#move(task.id, this.#next(task.status))
    // Moving the card takes focus off its button: give it back, and follow
    // it into view only for the keyboard, as a pointer leaves the board be.
    if (focused && button.isConnected && document.activeElement !== button) button.focus({ preventScroll: !keyboard })
  }

  create() {
    const first = this.#first()
    if (!first) return

    const number = this.number
    const id = `${this.prefixValue}${number}`
    const issues = this.issuesValue
    const issue = issues.length > 0 ? issues[number % issues.length] : { title: "", tag: "", fill: "" }
    this.number = number + 1
    this.tasks.push({ id, status: first, issue })
    this.line = { actor: this.youValue, text: this.#words(this.createdTextValue, id) }
    this.#apply()
  }

  dragStart(event) {
    const card = event.currentTarget
    this.dragId = card.dataset.id
    if (event.dataTransfer) {
      event.dataTransfer.setData("text/plain", this.dragId)
      event.dataTransfer.effectAllowed = "move"
    }
    if (!card.hasAttribute("data-dragging")) card.setAttribute("data-dragging", "")
  }

  dragEnd() {
    this.#endDrag()
  }

  dragOver(event) {
    event.preventDefault()
    if (this.dragId) this.#over(event.currentTarget)
  }

  dragLeave(event) {
    const column = event.currentTarget
    if (!column.contains(event.relatedTarget) && column.hasAttribute("data-over")) this.#over(null)
  }

  drop(event) {
    event.preventDefault()
    const id = event.dataTransfer ? event.dataTransfer.getData("text/plain") : ""
    if (id && this.#task(id)) this.#move(id, event.currentTarget.dataset.status)
    this.#endDrag()
  }

  morphed() {
    if (this.morphQueued) return
    this.morphQueued = true
    queueMicrotask(() => {
      this.morphQueued = false
      this.#apply()
    })
  }

  // Moves a task to the end of a column. A task dropped on its own column
  // stays where it is, and the line still says so.
  #move(id, status) {
    const index = this.tasks.findIndex((task) => task.id === id)
    if (index !== -1 && this.tasks[index].status !== status) {
      const [task] = this.tasks.splice(index, 1)
      this.tasks.push({ ...task, status })
    }
    this.line = { actor: this.youValue, text: this.#words(this.movedTextValue, id, status) }
    this.#apply()
  }

  // Puts the page in the board's state, writing only what differs.
  #apply() {
    for (const column of this.columnTargets) {
      const status = column.dataset.status
      const cards = []
      for (const task of this.tasks.filter((each) => each.status === status)) {
        const card = this.#card(task)
        if (card) cards.push([task, card])
      }
      this.#place(column, cards.map(([, card]) => card))

      for (const [task, card] of cards) {
        if (card.dataset.status !== task.status) card.dataset.status = task.status
        const button = card.querySelector('[data-slot="neobrutalism-saas-hero-move"]')
        const label = this.#words(this.moveLabelValue, task.id, this.#next(task.status))
        if (button && button.getAttribute("aria-label") !== label) button.setAttribute("aria-label", label)
      }

      const count = column.querySelector('[data-slot="neobrutalism-saas-hero-count"]')
      if (count && count.textContent !== String(cards.length)) count.textContent = String(cards.length)
    }

    if (this.hasActorTarget && this.actorTarget.textContent !== this.line.actor) this.actorTarget.textContent = this.line.actor
    if (this.hasActivityTarget && this.activityTarget.textContent !== this.line.text) this.activityTarget.textContent = this.line.text
  }

  // Orders a column's cards before its New issue button, moving only the
  // ones out of place. A card that belongs to another column is passed
  // over; that column takes it.
  #place(column, cards) {
    const keep = new Set(cards)
    const anchor = column.querySelector(':scope > [data-slot="neobrutalism-saas-hero-new"]')
    const settle = (element) => {
      let next = element
      while (next && next !== anchor && !keep.has(next)) next = next.nextElementSibling
      return next
    }
    let ref = settle(column.firstElementChild)
    for (const card of cards) {
      if (card === ref) {
        ref = settle(ref.nextElementSibling)
      } else {
        column.insertBefore(card, ref)
      }
    }
  }

  // The task's card on the page, or a new one from the template for an
  // issue made here. A server card a morph removed is dropped from the board.
  #card(task) {
    const found = this.element.querySelector(`${CARD}[data-id="${CSS.escape(task.id)}"]`)
    if (found) return found
    if (!task.issue || !this.hasTemplateTarget) {
      this.tasks = this.tasks.filter((each) => each !== task)
      return null
    }

    const card = this.templateTarget.content.firstElementChild.cloneNode(true)
    card.dataset.id = task.id
    card.dataset.status = task.status
    this.#fill(card, "id", task.id)
    this.#fill(card, "title", task.issue.title)
    const tag = this.#fill(card, "tag", task.issue.tag)
    const fills = String(task.issue.fill || "").split(/\s+/).filter(Boolean)
    if (tag && fills.length > 0) tag.classList.add(...fills)
    return card
  }

  #fill(card, part, text) {
    const element = card.querySelector(`[data-slot="neobrutalism-saas-hero-card-${part}"]`)
    if (element) element.textContent = text || ""
    return element
  }

  #over(column) {
    for (const each of this.columnTargets) {
      const over = each === column
      if (each.hasAttribute("data-over") !== over) each.toggleAttribute("data-over", over)
    }
  }

  #endDrag() {
    this.dragId = null
    for (const card of this.element.querySelectorAll(`${CARD}[data-dragging]`)) card.removeAttribute("data-dragging")
    this.#over(null)
  }

  #task(id) {
    return this.tasks.find((task) => task.id === id)
  }

  #first() {
    return this.columnTargets[0]?.dataset.status
  }

  #next(status) {
    const columns = this.columnTargets
    const index = columns.findIndex((column) => column.dataset.status === status)
    return columns[(index + 1) % columns.length]?.dataset.status
  }

  #title(status) {
    return this.columnTargets.find((column) => column.dataset.status === status)?.dataset.title || status
  }

  #words(template, id, status) {
    return template.replace("{id}", () => id).replace("{column}", () => this.#title(status))
  }
}
