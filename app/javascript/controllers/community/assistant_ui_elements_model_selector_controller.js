// The model selector's browser half. Picking a model in the popover's
// command list (poetry:command:select, bridged home from the portaled
// panel) moves the check, rewrites the trigger, closes the panel and
// fills the hidden inputs at once; the effort row is a radio group
// (click, arrow keys, Home and End) rebuilt from the chosen model's
// levels. The effort is sticky across models, as in the original's
// model-selection util: it is kept as picked and resolved against each
// model's levels. With a form of its own (url:), a change submits it.
// The server renders the first state; this re-applies it after a morph.
//
// Adapted from assistant-ui's elements-model-selector and
// elements-model-selection (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
// https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { value: String, effort: String, efforts: Object }

  #model = ""
  #effort = ""
  #content = null
  #reapply = () => queueMicrotask(() => this.#render())
  #onKeydown = (event) => this.#triggerKeydown(event)
  #onContentClick = (event) => this.#effortClick(event)
  #onContentKeydown = (event) => this.#effortKeydown(event)

  connect() {
    this.#model = this.valueValue
    this.#effort = this.effortValue
    this.element.addEventListener("keydown", this.#onKeydown)
    this.element.addEventListener("turbo:morph-element", this.#reapply)
    this.#bindContent()
  }

  disconnect() {
    this.element.removeEventListener("keydown", this.#onKeydown)
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
    this.#unbindContent()
  }

  // poetry:command:select: the event's target is the home anchor once the
  // panel has portaled, so the item comes from detail.
  select(event) {
    const item = event.detail?.item
    const id = event.detail?.value ?? item?.dataset.value
    if (!id || item?.hasAttribute("data-disabled")) return
    const changed = id !== this.#model
    this.#model = id
    this.#render()
    this.#clearQuery()
    this.#popover()?.close("item-press")
    this.#trigger()?.focus()
    if (changed) this.#submit()
  }

  // --- the trigger ---

  // ARIA combobox: the vertical arrows open the panel from the trigger.
  #triggerKeydown(event) {
    if (event.defaultPrevented) return
    if (event.key !== "ArrowDown" && event.key !== "ArrowUp") return
    if (!event.target.closest?.("[data-model-selector-trigger]")) return
    event.preventDefault()
    this.#popover()?.open()
  }

  // --- the effort radios (listeners ride the panel, which portals) ---

  #effortClick(event) {
    const radio = event.target.closest?.("[data-effort-id]")
    if (!radio || !this.#content?.contains(radio)) return
    this.#pickEffort(radio.dataset.effortId)
  }

  #effortKeydown(event) {
    const radio = event.target.closest?.("[data-effort-id]")
    if (!radio) return
    const radios = this.#radios()
    const index = radios.indexOf(radio)
    let next = null
    if (event.key === "ArrowRight") next = radios[(index + 1) % radios.length]
    else if (event.key === "ArrowLeft") next = radios[(index - 1 + radios.length) % radios.length]
    else if (event.key === "Home") next = radios[0]
    else if (event.key === "End") next = radios[radios.length - 1]
    else if (event.key === "ArrowUp" || event.key === "ArrowDown") {
      // Back to the list: the command input owns the highlight keys.
      this.#content?.querySelector("[data-slot=command-input]")?.focus()
      return
    } else if (event.key === " " || event.key === "Enter") {
      event.preventDefault()
      this.#pickEffort(radio.dataset.effortId)
      return
    } else return
    event.preventDefault()
    event.stopPropagation()
    if (!next) return
    this.#pickEffort(next.dataset.effortId)
    next.focus()
  }

  #pickEffort(id) {
    if (!id || id === this.#effort) return
    this.#effort = id
    this.#render()
    this.#submit()
  }

  // --- state to DOM ---

  #levels(model = this.#model) {
    return this.effortsValue?.[model] ?? []
  }

  #activeEffort() {
    return this.#levels().some((level) => level.id === this.#effort) ? this.#effort : ""
  }

  #render() {
    this.#bindContent()
    const effort = this.#activeEffort()
    const levels = this.#levels()
    const items = Array.from(this.#content?.querySelectorAll("[data-model-selector-item]") ?? [])
    const item = items.find((candidate) => candidate.dataset.value === this.#model)

    items.forEach((candidate) => {
      const on = candidate === item
      candidate.toggleAttribute("data-checked", on)
      const check = candidate.querySelector("[data-model-selector-check]")
      if (check) check.hidden = !on
    })

    this.#input("model", this.#model)
    this.#input("effort", effort)

    const name = item?.dataset.name ?? ""
    const effortName = levels.find((level) => level.id === effort)?.name ?? ""
    const valueName = this.element.querySelector("[data-model-selector-value-name]")
    if (valueName && item) valueName.textContent = name
    const valueIcon = this.element.querySelector("[data-model-selector-value-icon]")
    if (valueIcon && item) {
      const icon = item.querySelector("[data-model-selector-icon]")
      valueIcon.innerHTML = icon ? icon.innerHTML : ""
      valueIcon.hidden = !icon
    }
    const valueEffort = this.element.querySelector("[data-model-selector-value-effort]")
    if (valueEffort) {
      valueEffort.textContent = effortName
      valueEffort.hidden = !effortName
    }
    const trigger = this.#trigger()
    if (trigger && item) trigger.setAttribute("aria-label", ["Model: " + name, effortName].filter(Boolean).join(" "))

    this.#renderEfforts(levels, effort)
  }

  #renderEfforts(levels, effort) {
    const row = this.#content?.querySelector("[data-model-selector-effort]")
    const group = row?.querySelector("[data-model-selector-effort-group]")
    if (!row || !group) return
    row.hidden = levels.length === 0

    const current = this.#radios().map((radio) => radio.dataset.effortId).join(" ")
    if (current !== levels.map((level) => level.id).join(" ")) {
      const template = row.querySelector("template[data-model-selector-radio-template]")
      const blank = template?.content.firstElementChild
      if (!blank) return
      group.replaceChildren(...levels.map((level) => {
        const radio = blank.cloneNode(true)
        radio.dataset.effortId = level.id
        radio.textContent = level.name
        return radio
      }))
    }
    this.#radios().forEach((radio, index) => {
      const on = radio.dataset.effortId === effort
      radio.setAttribute("aria-checked", String(on))
      radio.dataset.state = on ? "checked" : "unchecked"
      radio.tabIndex = on || (!effort && index === 0) ? 0 : -1
    })
  }

  #radios() {
    return Array.from(this.#content?.querySelectorAll("[data-model-selector-effort-group] [data-effort-id]") ?? [])
  }

  #input(kind, value) {
    const input = this.element.querySelector(`[data-model-selector-input="${kind}"]`)
    if (input) input.value = value
  }

  #clearQuery() {
    const input = this.#content?.querySelector("[data-slot=command-input]")
    if (input && input.value) {
      input.value = ""
      input.dispatchEvent(new Event("input", { bubbles: true }))
    }
  }

  #submit() {
    this.element.querySelector("form[data-model-selector-form]")?.requestSubmit()
  }

  // --- the parts, portal-safe ---

  #trigger() {
    return this.element.querySelector("[data-model-selector-trigger]")
  }

  // The panel is found through the trigger's aria-controls id: it moves to
  // body while open, out of this element.
  #panel() {
    const id = this.#trigger()?.getAttribute("aria-controls")
    return (id && document.getElementById(id)) || this.element.querySelector("[data-slot=popover-content]")
  }

  #bindContent() {
    const panel = this.#panel()
    if (panel === this.#content) return
    this.#unbindContent()
    this.#content = panel
    panel?.addEventListener("click", this.#onContentClick)
    panel?.addEventListener("keydown", this.#onContentKeydown)
  }

  #unbindContent() {
    this.#content?.removeEventListener("click", this.#onContentClick)
    this.#content?.removeEventListener("keydown", this.#onContentKeydown)
    this.#content = null
  }

  #popover() {
    const root = this.element.querySelector('[data-controller~="poetry--core--popover"]')
    return root && this.application.getControllerForElementAndIdentifier(root, "poetry--core--popover")
  }
}
