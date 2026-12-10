// The instructions manager's browser half. Choosing a row in the
// popover's command list (click or Enter; poetry:command:select, bridged
// home from the portaled panel) toggles it at once: its square and accent
// (data-state), its aria-checked, the trigger's count and the hidden
// inputs, then a change event carries the active ids. The arrow keys open
// the highlighted row's preview, as a pointer resting on it does. The
// footer row closes the popover and opens the dialog; the dialog's form
// adds a custom row, not active, cloned from the server's prototype, and
// dispatches a create event. Closing the dialog empties its form; closing
// the popover clears the search. The server renders the first state; this
// re-applies it after a morph.
//
// Adapted from cult-ui's ai-instructions (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const ITEM = "[data-cult-ui-ai-instructions-item]"
const PREVIEW = "[data-cult-ui-ai-instructions-preview]"
const PREVIEW_OPEN = "data-poetry--core--hover-card-open-value"

export default class extends Controller {
  static values = { value: Array, name: String }

  #active = []
  #panel = null
  #onPanelClick = (event) => this.#panelClick(event)
  #onPanelKeydown = (event) => this.#panelKeydown(event)
  #onPanelInput = () => this.#closePreviews()
  #onDialogClose = (event) => {
    if (event.target instanceof HTMLDialogElement) this.#form()?.reset()
  }
  #reapply = () => queueMicrotask(() => this.#render())

  connect() {
    this.#active = [...new Set(this.valueValue.map(String))]
    this.element.addEventListener("close", this.#onDialogClose, true)
    this.element.addEventListener("turbo:morph-element", this.#reapply)
    this.#bindPanel()
  }

  disconnect() {
    this.element.removeEventListener("close", this.#onDialogClose, true)
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
    this.#unbindPanel()
  }

  // poetry:command:select: the row comes from detail once the panel has portaled.
  select(event) {
    const item = event.detail?.item
    if (!item?.matches?.(ITEM)) return

    const id = item.dataset.value
    this.#active = this.#active.includes(id) ? this.#active.filter((other) => other !== id) : [...this.#active, id]
    this.#render()
    const input = this.#input()
    if (input && document.activeElement !== input) input.focus()
    this.dispatch("change", { detail: { value: [...this.#active] } })
  }

  // poetry:command:highlight: a preview open for another row closes.
  highlight(event) {
    this.#closePreviews(event.detail?.item)
  }

  opened() {
    this.#bindPanel()
  }

  closed() {
    this.#closePreviews()
    this.#controller(this.#panel?.querySelector('[data-controller~="poetry--core--command"]'), "poetry--core--command")?.reset()
  }

  // The dialog's submit: both required fields, trimmed, or nothing happens.
  create(event) {
    event.preventDefault()
    const form = event.currentTarget
    const field = (key) => form.querySelector(`[name$="[${key}]"]`)?.value.trim() ?? ""
    const instruction = {
      id: `custom-${Date.now()}-${Math.random().toString(36).slice(2, 9)}`,
      title: field("title"),
      description: field("description"),
      content: field("content") || undefined,
      isCustom: true
    }
    if (!instruction.title || !instruction.description) return

    this.#add(instruction)
    form.reset()
    this.#controller(this.element.querySelector('[data-controller~="poetry--core--dialog"]'), "poetry--core--dialog")?.close()
    this.dispatch("create", { detail: { instruction } })
  }

  // --- the panel (listeners ride it, so they travel when it portals) ---

  #panelClick(event) {
    if (event.target.closest?.("[data-cult-ui-ai-instructions-create]")) this.#openCreate()
  }

  #panelKeydown(event) {
    if (event.key !== "ArrowDown" && event.key !== "ArrowUp") return
    if (!event.target.matches?.('[data-slot="command-input"]')) return

    const item = this.#panel?.querySelector(`${ITEM}[data-highlighted]`)
    this.#closePreviews(item)
    const preview = item?.querySelector(PREVIEW)
    if (preview && preview.getAttribute(PREVIEW_OPEN) !== "true") preview.setAttribute(PREVIEW_OPEN, "true")
  }

  #closePreviews(except = null) {
    for (const preview of this.#panel?.querySelectorAll(PREVIEW) ?? []) {
      if (except?.contains(preview)) continue
      if (preview.getAttribute(PREVIEW_OPEN) === "true") preview.setAttribute(PREVIEW_OPEN, "false")
    }
  }

  // The popover closes first; the dialog opens once it has, with focus
  // back on the trigger so the dialog returns it there.
  #openCreate() {
    const popover = this.#controller(this.element.querySelector('[data-controller~="poetry--core--popover"]'), "poetry--core--popover")
    const open = () => {
      this.#trigger()?.focus()
      this.#controller(this.element.querySelector('[data-controller~="poetry--core--dialog"]'), "poetry--core--dialog")?.open()
    }
    if (!popover || this.#panel?.hidden) return open()

    this.element.addEventListener("poetry:popover:closed", open, { once: true })
    popover.close()
  }

  // --- state to DOM ---

  #render() {
    this.#bindPanel()
    for (const item of this.#panel?.querySelectorAll(ITEM) ?? []) {
      const on = this.#active.includes(item.dataset.value)
      if (item.dataset.state === (on ? "active" : "inactive")) continue

      item.dataset.state = on ? "active" : "inactive"
      item.dataset.checked = String(on)
      item.setAttribute("aria-checked", String(on))
    }

    const count = this.element.querySelector('[data-slot="cult-ui-ai-instructions-count"]')
    if (count && count.textContent !== String(this.#active.length)) count.textContent = String(this.#active.length)
    if (count) count.hidden = this.#active.length === 0
    this.#trigger()?.toggleAttribute("data-active", this.#active.length > 0)
    this.#writeInputs()
  }

  #writeInputs() {
    const blank = this.element.querySelector("input[data-cult-ui-ai-instructions-blank]")
    if (!this.nameValue || !blank) return

    const inputs = Array.from(this.element.querySelectorAll("input[data-cult-ui-ai-instructions-input]"))
    if (inputs.map((input) => input.value).join("\n") === this.#active.join("\n")) return

    inputs.forEach((input) => input.remove())
    blank.after(...this.#active.map((id) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = `${this.nameValue}[]`
      input.value = id
      input.setAttribute("data-cult-ui-ai-instructions-input", "")
      return input
    }))
  }

  // A row cloned from the prototype template: new ids, the given text, a
  // preview only when there is full text.
  #add(instruction) {
    const prototype = this.element.querySelector("template[data-cult-ui-ai-instructions-prototype]")?.content
    const list = this.#panel?.querySelector('[data-slot="command-list"]')
    if (!prototype || !list) return

    let group = list.querySelector('[data-slot="command-group"]')
    if (!group) {
      group = prototype.querySelector('[data-slot="command-group"]').cloneNode(true)
      group.querySelectorAll(ITEM).forEach((item) => item.remove())
      list.append(group)
    }

    const item = prototype.querySelector(ITEM).cloneNode(true)
    const key = `${list.id}-${instruction.id}`
    item.id = key
    item.dataset.value = instruction.id
    item.dataset.filterValue = instruction.title
    item.removeAttribute("data-highlighted")
    item.querySelectorAll("[data-cult-ui-ai-instructions-title]").forEach((node) => { node.textContent = instruction.title })
    item.querySelectorAll("[data-cult-ui-ai-instructions-description]").forEach((node) => { node.textContent = instruction.description })

    const preview = item.querySelector(PREVIEW)
    const text = item.querySelector("[data-cult-ui-ai-instructions-content]")
    if (instruction.content && preview && text) {
      text.textContent = instruction.content
      text.id = `${key}-text`
      item.setAttribute("aria-describedby", text.id)
      preview.querySelector('[data-slot="hover-card-trigger"]').id = `${key}-trigger`
      preview.querySelector('[data-slot="hover-card-content"]').id = `${key}-content`
    } else {
      preview?.remove()
      item.removeAttribute("aria-describedby")
    }
    group.append(item)
  }

  // --- the parts, portal-safe ---

  #trigger() {
    return this.element.querySelector("[data-cult-ui-ai-instructions-trigger]")
  }

  #input() {
    return this.#panel?.querySelector('[data-slot="command-input"]')
  }

  #form() {
    return this.element.querySelector('form[data-slot="cult-ui-ai-instructions-form"]')
  }

  #controller(element, identifier) {
    return element && this.application.getControllerForElementAndIdentifier(element, identifier)
  }

  // The panel is found through the trigger's aria-controls id: it moves to
  // body while open, out of this element.
  #bindPanel() {
    const id = this.#trigger()?.getAttribute("aria-controls")
    const panel = (id && document.getElementById(id)) || this.element.querySelector('[data-slot="popover-content"]')
    if (panel === this.#panel) return

    this.#unbindPanel()
    this.#panel = panel
    panel?.addEventListener("click", this.#onPanelClick)
    panel?.addEventListener("keydown", this.#onPanelKeydown)
    panel?.addEventListener("input", this.#onPanelInput)
  }

  #unbindPanel() {
    this.#panel?.removeEventListener("click", this.#onPanelClick)
    this.#panel?.removeEventListener("keydown", this.#onPanelKeydown)
    this.#panel?.removeEventListener("input", this.#onPanelInput)
    this.#panel = null
  }
}
