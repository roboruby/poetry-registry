// The prompt library's browser half. Choosing a row in the popover's
// command list (click or Enter; poetry:command:select, bridged home from
// the portaled panel) copies its prompt to the clipboard (unless copy is
// off), marks it as the last one chosen (data-state), closes the list with
// focus back on the trigger and dispatches a select event. The arrow keys
// open the highlighted row's preview, as a pointer resting on it does. The
// footer row closes the popover and opens the dialog; the dialog's form
// adds a row to the Custom group, cloned from the server's prototype, and
// dispatches a create event. Closing the dialog empties its form; closing
// the popover clears the search. The server renders the first state; this
// re-applies the last-chosen mark after a morph.
//
// Adapted from cult-ui's prompt-library (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const ITEM = "[data-cult-ui-prompt-library-item]"
const PREVIEW = "[data-cult-ui-prompt-library-preview]"
const PREVIEW_OPEN = "data-poetry--core--hover-card-open-value"

export default class extends Controller {
  static values = { copy: { type: Boolean, default: true } }

  #last = null
  #panel = null
  #onPanelClick = (event) => this.#panelClick(event)
  #onPanelKeydown = (event) => this.#panelKeydown(event)
  #onPanelInput = () => this.#closePreviews()
  #onDialogClose = (event) => {
    if (event.target instanceof HTMLDialogElement) this.#form()?.reset()
  }
  #reapply = () => queueMicrotask(() => this.#mark())

  connect() {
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

    const prompt = this.#read(item)
    this.#last = prompt.id
    this.#mark()
    if (this.copyValue) {
      try {
        Promise.resolve(navigator.clipboard?.writeText(prompt.prompt)).catch((error) => console.error(error))
      } catch (error) {
        console.error(error)
      }
    }
    this.#controller(this.element.querySelector('[data-controller~="poetry--core--popover"]'), "poetry--core--popover")?.close()
    this.#trigger()?.focus()
    this.dispatch("select", { detail: prompt })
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

  // The dialog's submit: the three required fields, trimmed, or nothing happens.
  create(event) {
    event.preventDefault()
    const form = event.currentTarget
    const field = (key) => form.querySelector(`[name$="[${key}]"]`)?.value.trim() ?? ""
    const prompt = {
      id: `custom-${Date.now()}-${Math.random().toString(36).slice(2, 9)}`,
      title: field("title"),
      description: field("description"),
      prompt: field("prompt"),
      category: field("category") || undefined,
      isCustom: true
    }
    if (!prompt.title || !prompt.description || !prompt.prompt) return

    this.#add(prompt)
    form.reset()
    this.#controller(this.element.querySelector('[data-controller~="poetry--core--dialog"]'), "poetry--core--dialog")?.close()
    this.dispatch("create", { detail: { prompt } })
  }

  // --- the panel (listeners ride it, so they travel when it portals) ---

  #panelClick(event) {
    if (event.target.closest?.("[data-cult-ui-prompt-library-create]")) this.#openCreate()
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

  // The prompt's text lives in the row's preview, which moves out of the
  // row while open: the row's description names it.
  #read(item) {
    const text = (selector) => item.querySelector(selector)?.textContent ?? ""
    return {
      id: item.dataset.value,
      title: text("[data-cult-ui-prompt-library-title]"),
      prompt: document.getElementById(item.getAttribute("aria-describedby"))?.textContent ?? "",
      category: item.dataset.category || undefined
    }
  }

  #mark() {
    this.#bindPanel()
    for (const item of this.#panel?.querySelectorAll(ITEM) ?? []) {
      const state = item.dataset.value === this.#last ? "selected" : "idle"
      if (item.dataset.state !== state) item.dataset.state = state
    }
  }

  // A row cloned from the prototype template into the Custom group (made
  // from the template when the list has none yet): new ids, the given
  // text and category.
  #add(prompt) {
    const prototype = this.element.querySelector("template[data-cult-ui-prompt-library-prototype]")?.content
    const list = this.#panel?.querySelector('[data-slot="command-list"]')
    if (!prototype || !list) return

    let group = list.querySelector("[data-cult-ui-prompt-library-custom-group]")
    if (!group) {
      group = prototype.querySelector("[data-cult-ui-prompt-library-custom-group]").cloneNode(true)
      group.querySelectorAll(ITEM).forEach((item) => item.remove())
      list.append(group)
    }

    const item = prototype.querySelector(ITEM).cloneNode(true)
    const key = `${list.id}-${prompt.id}`
    item.id = key
    item.dataset.value = prompt.id
    item.dataset.filterValue = prompt.title
    item.dataset.state = "idle"
    item.removeAttribute("data-highlighted")
    item.querySelectorAll("[data-cult-ui-prompt-library-title]").forEach((node) => { node.textContent = prompt.title })
    item.querySelectorAll("[data-cult-ui-prompt-library-description]").forEach((node) => { node.textContent = prompt.description })

    const text = item.querySelector("[data-cult-ui-prompt-library-content]")
    text.textContent = prompt.prompt
    text.id = `${key}-text`
    item.setAttribute("aria-describedby", text.id)
    item.querySelector('[data-slot="hover-card-trigger"]').id = `${key}-trigger`
    item.querySelector('[data-slot="hover-card-content"]').id = `${key}-content`

    const category = item.querySelector("[data-cult-ui-prompt-library-category]")
    if (prompt.category) {
      item.dataset.category = prompt.category
      category.textContent = category.textContent.replace("{category}", prompt.category)
    } else {
      item.removeAttribute("data-category")
      category.remove()
    }

    group.append(item)
    group.hidden = false
    group.removeAttribute("data-hidden")
  }

  // --- the parts, portal-safe ---

  #trigger() {
    return this.element.querySelector("[data-cult-ui-prompt-library-trigger]")
  }

  #form() {
    return this.element.querySelector('form[data-slot="cult-ui-prompt-library-form"]')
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
