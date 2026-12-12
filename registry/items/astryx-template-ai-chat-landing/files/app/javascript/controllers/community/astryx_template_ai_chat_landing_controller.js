// The AI chat landing block's browser work, nothing the server owns. A
// pressed category shows its four suggestion cards and hides the others;
// pressing it again hides them. A card writes its prompt into the
// composer in place of the draft (through the composer's own prompt
// event, without sending) and switches the mode to its category. The
// mode menu's Auto and category rows switch the word and the icon its
// trigger shows; its Sensitive and Deep Mode rows, and the Reference
// menu's people, add their command or mention at the end of the draft.
// A removed file leaves the drawer, whose count follows, and the drawer
// goes with the last one. The Settings rows stamp their demo toasts, one
// of each at a time, and while the block has no send address a send
// shows the demo toast in place of posting. A Turbo morph puts the
// server's markup back, so the mode and the shown suggestions are
// written again after one.
//
// Adapted from Astryx's template-ai-chat-landing (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOAST = "poetry--core--toast"
const TOKEN = '[data-slot="astryx-component-token"]'
const DRAWER = '[data-slot="astryx-component-chat-composer-drawer"]'
const COUNT = '[data-slot="astryx-component-chat-composer-drawer-summary"] [data-slot="badge"]'
// The original waits this long after its menu closes before it focuses
// the composer, so the menu's own return of focus to its trigger is over.
const AFTER_MENU = 50

export default class extends Controller {
  static targets = ["modeLabel"]
  static values = {
    id: String,
    modes: Object,
    demoSend: Boolean
  }

  connect() {
    this.mode = this.element.dataset.mode || "auto"
    this.shownCategory = null
    this.timers = new Set()
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#applyMode()
        this.#showSuggestions()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.timers.forEach((timer) => clearTimeout(timer))
    this.timers.clear()
  }

  // --- the categories and their suggestions ------------------------------

  /** The category group's change: its value's suggestions show, or none. */
  pickCategory(event) {
    if (!event.target.closest?.(`#${CSS.escape(`${this.idValue}-categories`)}`)) return

    this.shownCategory = event.detail?.value ?? null
    this.#showSuggestions()
  }

  /** A suggestion card: its prompt in place of the draft, its category as the mode. */
  suggest(event) {
    const { astryxTemplateAiChatLandingPrompt: prompt, astryxTemplateAiChatLandingCategory: category } = event.currentTarget.dataset
    if (prompt) this.#prompt(prompt)
    if (category && this.modesValue[category]) {
      this.mode = category
      this.#applyMode()
    }
  }

  // --- the menus ------------------------------------------------------------

  /** A menu row of this block (Poetry's select, bridged home from the open panel). */
  choose(event) {
    const row = event.detail?.item?.dataset ?? {}
    if (row.astryxTemplateAiChatLandingMode) {
      this.mode = row.astryxTemplateAiChatLandingMode
      this.#applyMode()
    } else if (row.astryxTemplateAiChatLandingCommand) {
      this.#later(() => this.#append(row.astryxTemplateAiChatLandingCommand))
    } else if (row.astryxTemplateAiChatLandingMention) {
      this.#later(() => this.#append(`@${row.astryxTemplateAiChatLandingMention}`))
    } else if (row.astryxTemplateAiChatLandingToast) {
      this.#toast(row.astryxTemplateAiChatLandingToast)
    }
  }

  // --- the files --------------------------------------------------------------

  /** A file token's remove: once it has left, the count follows and an empty drawer goes. */
  removeFile(event) {
    const drawer = event.target.closest?.(DRAWER)
    if (!drawer || !this.element.contains(drawer)) return

    queueMicrotask(() => {
      if (event.defaultPrevented) return
      const left = drawer.querySelectorAll(TOKEN).length
      const count = drawer.querySelector(COUNT)
      if (count && count.textContent !== String(left)) count.textContent = String(left)
      if (left > 0) return

      drawer.hidden = true
      // The last remove button went with its token: the composer's field takes focus.
      if (!document.activeElement || document.activeElement === document.body) this.#field()?.focus()
    })
  }

  // --- the composer ---------------------------------------------------------

  /** The composer's send, while the block has no address to post to. */
  send(event) {
    if (!this.demoSendValue || event.defaultPrevented) return
    if (!event.target.closest?.("[data-slot='astryx-component-chat-composer']")) return

    event.preventDefault()
    this.#toast("send")
  }

  // --- internals ------------------------------------------------------------

  #field() {
    return document.getElementById(`${this.idValue}-composer-input`)
  }

  // The composer's own prompt event writes the text in place of the draft
  // and puts the caret after it, without sending.
  #prompt(text) {
    window.dispatchEvent(new CustomEvent("poetry:composer:prompt", {
      detail: { composer: `${this.idValue}-composer`, text, send: false }
    }))
  }

  // A command or a mention joins the draft at its end, then a space.
  #append(word) {
    const draft = this.#field()?.value ?? ""
    const joint = draft === "" || /\s$/.test(draft) ? "" : " "
    this.#prompt(`${draft}${joint}${word} `)
  }

  #later(work) {
    const timer = setTimeout(() => {
      this.timers.delete(timer)
      if (this.element.isConnected) work()
    }, AFTER_MENU)
    this.timers.add(timer)
  }

  #showSuggestions() {
    this.element.querySelectorAll("[data-astryx-template-ai-chat-landing-suggestions]").forEach((grid) => {
      const hidden = grid.dataset.astryxTemplateAiChatLandingSuggestions !== this.shownCategory
      if (grid.hidden !== hidden) grid.hidden = hidden
    })
  }

  #applyMode() {
    const label = this.modesValue[this.mode]
    if (!label) return

    if (this.element.dataset.mode !== this.mode) this.element.dataset.mode = this.mode
    if (this.hasModeLabelTarget && this.modeLabelTarget.textContent !== label) this.modeLabelTarget.textContent = label
    this.element.querySelectorAll("[data-astryx-template-ai-chat-landing-mode-icon]").forEach((glyph) => {
      const hidden = glyph.dataset.astryxTemplateAiChatLandingModeIcon !== this.mode
      if (glyph.hasAttribute("hidden") !== hidden) glyph.toggleAttribute("hidden", hidden)
    })
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-ai-chat-landing-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
