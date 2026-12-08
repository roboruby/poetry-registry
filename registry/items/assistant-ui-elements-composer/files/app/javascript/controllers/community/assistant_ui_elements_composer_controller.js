// The composer's browser half. The server renders the bar, every menu row
// and the first state; this filters the slash menu (the field starts with
// "/") and the mention menu (a trailing @word) as you type, moves the
// active row with Up and Down, writes the chosen row into the field on
// Enter or click, toggles the model menu and fills its hidden input, closes
// any menu on Escape or an outside click, keeps every menu inside the
// composer's box (useFitInComposer), and inks the send button as the field
// fills. Enter submits the form unless an open menu takes it, never while
// an IME is composing. The voice button dispatches
// "community--assistant-ui-elements-composer:voice" for the host to act on.
// Files dragged over the bar tint it (ComposerBar's dragActive) while the
// composer takes attachments, and dropped there they go to the host as
// "community--assistant-ui-elements-composer:drop" with {files}.
//
// Adapted from @assistant-ui/elements-composer (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-composer"

export default class extends Controller {
  #active = { slash: 0, mention: 0 }
  #dismissed = null
  #model = null
  #observer = null
  #onInput = () => { this.#dismissed = null; this.#sync() }
  #onKeydown = (event) => this.#keydown(event)
  #onClick = (event) => this.#click(event)
  #onPointerdown = (event) => this.#pointerdown(event)
  #onOutside = (event) => this.#outside(event)
  #onMorph = () => queueMicrotask(() => this.#reapply())
  #onDragOver = (event) => this.#dragOver(event)
  #onDragLeave = (event) => this.#dragLeave(event)
  #onDrop = (event) => this.#drop(event)

  connect() {
    this.element.addEventListener("input", this.#onInput)
    this.element.addEventListener("keydown", this.#onKeydown)
    this.element.addEventListener("click", this.#onClick)
    this.element.addEventListener("pointerdown", this.#onPointerdown)
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    this.element.addEventListener("dragenter", this.#onDragOver)
    this.element.addEventListener("dragover", this.#onDragOver)
    this.element.addEventListener("dragleave", this.#onDragLeave)
    this.element.addEventListener("drop", this.#onDrop)
    document.addEventListener("pointerdown", this.#onOutside)
    if (typeof ResizeObserver !== "undefined") {
      this.#observer = new ResizeObserver(() => this.#fitAll())
      this.#observer.observe(this.element)
      this.#menus().forEach((menu) => this.#observer.observe(menu))
    }
    this.#sync()
  }

  disconnect() {
    this.element.removeEventListener("input", this.#onInput)
    this.element.removeEventListener("keydown", this.#onKeydown)
    this.element.removeEventListener("click", this.#onClick)
    this.element.removeEventListener("pointerdown", this.#onPointerdown)
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    this.element.removeEventListener("dragenter", this.#onDragOver)
    this.element.removeEventListener("dragover", this.#onDragOver)
    this.element.removeEventListener("dragleave", this.#onDragLeave)
    this.element.removeEventListener("drop", this.#onDrop)
    document.removeEventListener("pointerdown", this.#onOutside)
    this.#observer?.disconnect()
    this.#observer = null
  }

  // --- the parts ---

  #part(name) { return this.element.querySelector(`[data-slot="${SLOT}-${name}"]`) }
  #input() { return this.element.querySelector("[data-composer-input]") }
  #menus() { return Array.from(this.element.querySelectorAll(`[data-slot="${SLOT}-menu"]`)) }
  #menu(kind) { return this.element.querySelector(`[data-slot="${SLOT}-menu"][data-kind="${kind}"]`) }
  #items(menu) { return Array.from(menu?.querySelectorAll(`[data-slot="${SLOT}-menu-item"]`) ?? []) }
  #visible(menu) { return this.#items(menu).filter((item) => !item.hidden) }
  #isOpen(menu) { return !!menu?.hasAttribute("data-open") }
  #openText() { return ["slash", "mention"].map((kind) => this.#menu(kind)).find((menu) => this.#isOpen(menu)) }

  // --- matching, as useSlashMatches and useMentionMatches ---

  #sync() {
    const input = this.#input()
    if (!input) return
    const value = input.value
    const dismissed = this.#dismissed !== null && this.#dismissed === value
    const query = value.startsWith("/") ? value.slice(1).toLowerCase() : null
    this.#filter("slash", (name) => query !== null && name.startsWith(query), dismissed)
    const mention = /@([\w]*)$/.exec(value)
    const handle = mention ? (mention[1] ?? "").toLowerCase() : null
    this.#filter("mention", (name) => handle !== null && name.toLowerCase().startsWith(handle), dismissed)
    this.#ink(value)
  }

  #filter(kind, matches, dismissed) {
    const menu = this.#menu(kind)
    if (!menu) return
    let count = 0
    this.#items(menu).forEach((item) => {
      item.hidden = !matches(item.dataset.name ?? "")
      if (!item.hidden) count += 1
    })
    this.#active[kind] = Math.min(this.#active[kind], Math.max(0, count - 1))
    if (!this.#isOpen(menu) || count === 0) this.#active[kind] = 0
    this.#setOpen(menu, count > 0 && !dismissed)
    this.#mark(menu, this.#active[kind])
  }

  #mark(menu, index) {
    this.#visible(menu).forEach((item, position) => {
      const on = position === index
      item.toggleAttribute("data-active", on)
      const kbd = item.querySelector("[data-composer-kbd]")
      if (kbd) kbd.hidden = !on
    })
    this.#items(menu).filter((item) => item.hidden).forEach((item) => item.removeAttribute("data-active"))
  }

  #setOpen(menu, open) {
    if (!menu) return
    const was = this.#isOpen(menu)
    menu.toggleAttribute("data-open", open)
    menu.toggleAttribute("inert", !open)
    if (open && !was) this.#fit(menu)
  }

  // The send button's ink follows the field (ComposerSend's idle).
  #ink(value) {
    const send = this.#part("send")
    if (!send) return
    const ink = this.element.hasAttribute("data-streaming") || value.trim() !== ""
    const on = (send.dataset.inkClass ?? "").split(/\s+/).filter(Boolean)
    const off = (send.dataset.idleClass ?? "").split(/\s+/).filter(Boolean)
    send.classList.remove(...(ink ? off : on))
    send.classList.add(...(ink ? on : off))
  }

  // --- keys ---

  #keydown(event) {
    if (event.defaultPrevented) return
    const modelMenu = this.#menu("model")
    if (modelMenu && this.#isOpen(modelMenu) && modelMenu.contains(event.target)) return this.#modelKeydown(event, modelMenu)
    if (event.target !== this.#input()) return
    if (event.isComposing || event.keyCode === 229) return
    const menu = this.#openText()
    if (menu) {
      const kind = menu.dataset.kind
      const count = this.#visible(menu).length
      if (event.key === "ArrowDown" || event.key === "ArrowUp") {
        event.preventDefault()
        const step = event.key === "ArrowDown" ? 1 : -1
        this.#active[kind] = (this.#active[kind] + step + count) % count
        this.#mark(menu, this.#active[kind])
        return
      }
      if (event.key === "Enter") {
        event.preventDefault()
        const item = this.#visible(menu)[this.#active[kind]]
        if (item) this.#choose(menu, item)
        return
      }
      if (event.key === "Escape") {
        event.preventDefault()
        this.#dismiss()
        return
      }
    }
    if (event.key === "Enter") {
      event.preventDefault()
      this.element.querySelector("form[data-composer-form]")?.requestSubmit()
    }
  }

  #modelKeydown(event, menu) {
    const items = this.#items(menu)
    const index = items.indexOf(document.activeElement)
    if (event.key === "Escape") {
      event.preventDefault()
      this.#closeModel(true)
    } else if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault()
      const step = event.key === "ArrowDown" ? 1 : -1
      items[(index + step + items.length) % items.length]?.focus()
    } else if (event.key === "Tab") {
      this.#closeModel(false)
    }
  }

  // --- pointer ---

  // A text menu's row keeps the field focused while it is pressed.
  #pointerdown(event) {
    const item = event.target.closest?.(`[data-slot="${SLOT}-menu-item"]`)
    if (item && item.closest(`[data-slot="${SLOT}-menu"]`)?.dataset.kind !== "model") event.preventDefault()
  }

  #click(event) {
    const item = event.target.closest?.(`[data-slot="${SLOT}-menu-item"]`)
    if (item) return this.#choose(item.closest(`[data-slot="${SLOT}-menu"]`), item)
    if (event.target.closest?.(`[data-slot="${SLOT}-model-trigger"]`)) return this.#toggleModel()
    const voice = event.target.closest?.(`[data-slot="${SLOT}-voice-button"]`)
    if (voice) this.dispatch("voice", { detail: { recording: !!this.#part("voice")?.hasAttribute("data-recording") } })
  }

  #outside(event) {
    const modelMenu = this.#menu("model")
    if (modelMenu && this.#isOpen(modelMenu) && !event.target.closest?.(`[data-slot="${SLOT}-model-trigger"]`) && !modelMenu.contains(event.target)) {
      this.#closeModel(!this.element.contains(event.target))
    }
    if (!this.element.contains(event.target) && this.#openText()) this.#dismiss()
  }

  // --- dropping files on the bar ---

  // The bar a file drag is over, when the composer takes attachments (its
  // attach button is live). A text drag into the field keeps the browser's
  // own drop.
  #dropBar(event) {
    const bar = this.#part("bar")
    const attach = this.#part("attach")
    if (!bar || !attach || attach.disabled || !bar.contains(event.target)) return null
    return Array.from(event.dataTransfer?.types ?? []).includes("Files") ? bar : null
  }

  #dragOver(event) {
    const bar = this.#dropBar(event)
    if (!bar) return
    event.preventDefault()
    if (!bar.hasAttribute("data-drag-active")) bar.setAttribute("data-drag-active", "")
  }

  #dragLeave(event) {
    const bar = this.#part("bar")
    if (!bar || (event.relatedTarget && bar.contains(event.relatedTarget))) return
    bar.removeAttribute("data-drag-active")
  }

  #drop(event) {
    const bar = this.#dropBar(event)
    this.#part("bar")?.removeAttribute("data-drag-active")
    if (!bar) return
    event.preventDefault()
    const files = Array.from(event.dataTransfer.files)
    if (files.length > 0) this.dispatch("drop", { detail: { files } })
  }

  // --- choosing ---

  #choose(menu, item) {
    const kind = menu?.dataset.kind
    const name = item.dataset.name ?? ""
    if (kind === "model") return this.#chooseModel(name)
    const input = this.#input()
    if (!input) return
    input.value = kind === "slash" ? `/${name} ` : input.value.replace(/@[\w]*$/, `@${name} `)
    this.#dismissed = null
    this.#sync()
    input.focus()
    input.setSelectionRange(input.value.length, input.value.length)
  }

  #dismiss() {
    const input = this.#input()
    this.#dismissed = input?.value ?? null
    this.#sync()
    input?.focus()
  }

  // --- the model menu ---

  #toggleModel() {
    const menu = this.#menu("model")
    if (this.#isOpen(menu)) return this.#closeModel(true)
    this.#setOpen(menu, true)
    this.#part("model-trigger")?.setAttribute("aria-expanded", "true")
    const chosen = this.#items(menu).find((row) => row.hasAttribute("data-active")) ?? this.#items(menu)[0]
    chosen?.focus({ preventScroll: true })
  }

  #closeModel(refocus) {
    const menu = this.#menu("model")
    if (!this.#isOpen(menu)) return
    this.#setOpen(menu, false)
    const trigger = this.#part("model-trigger")
    trigger?.setAttribute("aria-expanded", "false")
    if (refocus) trigger?.focus()
  }

  #chooseModel(name) {
    this.#model = name
    this.#applyModel()
    this.#closeModel(true)
  }

  #applyModel() {
    if (this.#model === null) return
    const field = this.element.querySelector("[data-composer-model-input]")
    if (field) field.value = this.#model
    const label = this.element.querySelector("[data-composer-model-label]")
    if (label) label.textContent = this.#model
    this.#items(this.#menu("model")).forEach((row) => {
      const on = row.dataset.name === this.#model
      row.toggleAttribute("data-active", on)
      row.setAttribute("aria-pressed", String(on))
      const check = row.querySelector("[data-composer-check]")
      if (check) check.toggleAttribute("hidden", !on)
    })
  }

  #reapply() {
    this.#applyModel()
    this.#sync()
    this.#fitAll()
  }

  // --- useFitInComposer: shift and cap a menu inside the composer's box ---

  #fitAll() { this.#menus().forEach((menu) => this.#fit(menu)) }

  #fit(menu) {
    const parent = menu.offsetParent
    if (!parent) return
    const { left: min, right: max } = this.element.getBoundingClientRect()
    const left = parent.getBoundingClientRect().left + menu.offsetLeft
    const width = Math.min(menu.offsetWidth, max - min)
    const shift = Math.max(min - left, Math.min(0, max - left - width))
    menu.style.maxWidth = `${max - min}px`
    menu.style.translate = `${shift}px 0`
  }
}
