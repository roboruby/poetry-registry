// The settings dialog's browser work, nothing the server owns. The server
// renders every panel once (all but the first hidden), both navigations
// (the side navigation and the narrow strip; the stylesheet shows one),
// every search result hidden, the shortcuts at their bindings, and in
// templates the webhook field in both forms, the key models a rebound
// shortcut copies and the demo toasts. This controller:
//
// - shows a panel when a navigation row, a strip button or a result is
//   chosen, marks it in both navigations, and empties the search;
// - filters the search catalog by title, description or panel name as
//   the query changes, in both result lists, with the search box as their
//   combobox: ArrowDown and ArrowUp move the highlight and wrap, Enter
//   opens the highlighted result's panel, Escape with a query empties it
//   first, and the pointer highlights the row it rests on;
// - records a new chord for a shortcut: the chord's button gives way to a
//   field that takes the next key with its modifiers (a modifier alone
//   waits, Escape or leaving the field cancels), and the keys, the reset
//   button, the switch's tooltip and Reset all follow the bindings;
// - swaps the webhook field's form as API access flips, sets the font
//   preview's face from the interface font, and stamps the demo toasts,
//   one of each kind at a time.
//
// A Turbo morph puts the server's markup back, so everything is written
// again after one.
//
// Adapted from Astryx's template-settings-dialog (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const MARK = "data-astryx-template-settings-dialog"
const TOAST = "poetry--core--toast"
const CHECKED = "poetry--core--checked"
const KBD_VALUES = "data-community--astryx-component-kbd"
// KeyboardEvent.key names the key models do not hold as they are.
const KEY_NAMES = { ArrowUp: "up", ArrowDown: "down", ArrowLeft: "left", ArrowRight: "right", "+": "plus", " ": "space" }
const KEY_ALIASES = { esc: "escape", return: "enter" }
const MODIFIERS = ["Control", "Meta", "Alt", "Shift"]

export default class extends Controller {
  static values = {
    id: String,
    panel: String,
    catalog: Array,
    shortcuts: Array,
    words: Object
  }

  connect() {
    this.shown = this.panelValue
    this.query = ""
    this.active = 0
    this.overrides = {}
    this.recording = null
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.recording = null
        this.#render()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.#render()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  // --- the controls ---------------------------------------------------------

  /** A press anywhere in the block: a navigation row, a result, a shortcut's buttons, a confirmation's action. */
  press(event) {
    const target = event.target instanceof Element ? event.target : null
    if (!target) return

    const pick = target.closest(`[${MARK}-link], [${MARK}-tab]`)
    if (pick) {
      this.#select(pick.getAttribute(`${MARK}-link`) ?? pick.getAttribute(`${MARK}-tab`))
      return
    }
    const result = target.closest(`[${MARK}-result]`)
    if (result) {
      this.#open(Number(result.getAttribute(`${MARK}-result`)))
      return
    }
    const chord = target.closest(`[${MARK}-chord]`)
    if (chord) {
      this.#record(chord.getAttribute(`${MARK}-chord`))
      return
    }
    const reset = target.closest(`[${MARK}-reset]`)
    if (reset) {
      const id = reset.getAttribute(`${MARK}-reset`)
      this.#chordButton(id)?.focus()
      delete this.overrides[id]
      this.#renderShortcuts()
      return
    }
    if (target.closest(`[${MARK}-reset-all]`)) {
      this.#resetAll()
      return
    }
    const action = target.closest("[data-slot='alert-dialog-action']")
    const key = action?.getAttribute(`${MARK}-toast`)
    if (key) this.#toast(key)
  }

  /** A demo button: its toast. */
  toast(event) {
    const key = event.currentTarget.getAttribute(`${MARK}-toast`)
    if (key) this.#toast(key)
  }

  /** A key in the search box or the shortcut recorder. */
  key(event) {
    if (!(event.target instanceof HTMLInputElement)) return

    const recorder = event.target.closest(`[${MARK}-recorder]`)
    if (recorder) {
      this.#capture(event, recorder.getAttribute(`${MARK}-recorder`))
      return
    }
    if (event.target.closest(`[${MARK}-search]`)) this.#searchKey(event)
  }

  /** Focus leaving the recorder cancels the recording. */
  left(event) {
    if (!this.recording || !(event.target instanceof Element)) return
    if (event.target.closest(`[${MARK}-recorder="${this.recording}"]`)) this.#stopRecording(false)
  }

  /** The pointer resting on a result highlights it. */
  hover(event) {
    const row = event.target instanceof Element ? event.target.closest(`[${MARK}-result]`) : null
    if (!row || !this.query) return

    const index = this.#visible().indexOf(Number(row.getAttribute(`${MARK}-result`)))
    if (index >= 0 && index !== this.active) {
      this.active = index
      this.#renderSearch()
    }
  }

  /** The search box's text changed: both boxes take it, and the results follow. */
  typed(event) {
    if (!(event.target instanceof Element) || !event.target.hasAttribute(`${MARK}-search`)) return

    const value = typeof event.detail?.value === "string" ? event.detail.value : ""
    if (value !== this.query) this.active = 0
    this.query = value
    this.#syncBoxes()
    this.#renderSearch()
  }

  /** A switch flipped: a shortcut's, or API access. */
  switched(event) {
    const button = event.target instanceof Element ? event.target : null
    if (!button) return

    const row = button.closest(`[${MARK}-shortcut]`)
    if (row) {
      const id = row.getAttribute(`${MARK}-shortcut`)
      if (button.getAttribute("aria-checked") === "true") delete this.overrides[id]
      else this.overrides[id] = false
      this.#renderShortcuts()
      return
    }
    if (button.id === `${this.idValue}-api-access`) this.#renderWebhook()
  }

  /** A selector chose: the interface font sets the preview's face. */
  chose(event) {
    const row = event.target instanceof Element ? event.target.closest(".astryx-template-settings-dialog-row") : null
    const preview = row?.querySelector(`[${MARK}-font]`)
    const value = event.detail?.value
    if (preview && typeof value === "string" && preview.getAttribute(`${MARK}-font`) !== value) preview.setAttribute(`${MARK}-font`, value)
  }

  // --- panels ----------------------------------------------------------------

  #select(panel) {
    if (!panel) return

    this.shown = panel
    this.query = ""
    this.active = 0
    this.#syncBoxes()
    this.#renderPanel()
    this.#renderSearch()
  }

  #renderPanel() {
    this.element.querySelectorAll(`[${MARK}-panel]`).forEach((page) => {
      const hidden = page.getAttribute(`${MARK}-panel`) !== this.shown
      if (page.hidden !== hidden) page.hidden = hidden
    })
    this.element.querySelectorAll(`[${MARK}-link]`).forEach((row) => {
      const on = row.getAttribute(`${MARK}-link`) === this.shown
      toggleAttribute(row, "data-selected", on ? "" : null)
      toggleAttribute(row, "aria-current", on ? "page" : null)
    })
    this.element.querySelectorAll(`[${MARK}-tab]`).forEach((button) => {
      const variant = button.getAttribute(`${MARK}-tab`) === this.shown ? "secondary" : "ghost"
      if (button.dataset.variant === variant) return

      button.classList.remove(`cn-button-variant-${button.dataset.variant}`)
      button.classList.add(`cn-button-variant-${variant}`)
      button.dataset.variant = variant
    })
  }

  // --- search ----------------------------------------------------------------

  #searchKey(event) {
    if (event.key === "Escape" && this.query) {
      // The first Escape empties the box; only the next reaches a dialog.
      event.preventDefault()
      event.stopPropagation()
      this.query = ""
      this.active = 0
      this.#syncBoxes()
      this.#renderSearch()
      return
    }
    const found = this.#visible()
    if (!this.query.trim() || found.length === 0) return

    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault()
      const step = event.key === "ArrowDown" ? 1 : -1
      this.active = (this.active + step + found.length) % found.length
      this.#renderSearch()
    } else if (event.key === "Enter") {
      event.preventDefault()
      const index = found[this.active]
      if (index !== undefined) this.#open(index)
    }
  }

  #open(index) {
    const setting = this.catalogValue[index]
    if (setting) this.#select(setting.panel)
  }

  // The catalog indexes the query finds, in the catalog's order.
  #visible() {
    const query = this.query.trim().toLowerCase()
    if (!query) return []

    return this.catalogValue.flatMap((setting, index) =>
      [setting.title, setting.description, setting.panel_label].some((text) => String(text).toLowerCase().includes(query)) ? [index] : []
    )
  }

  #renderSearch() {
    const found = this.#visible()
    const searching = this.query.trim() !== ""
    if (this.active >= found.length) this.active = 0
    toggleAttribute(this.element, `${MARK}-searching`, searching ? "" : null)
    toggleAttribute(this.element, `${MARK}-results`, searching ? (found.length ? "some" : "none") : null)

    this.element.querySelectorAll(`[${MARK}-listbox]`).forEach((list) => {
      list.querySelectorAll(`[${MARK}-result]`).forEach((row) => {
        const index = Number(row.getAttribute(`${MARK}-result`))
        const at = found.indexOf(index)
        if (row.hidden !== (at < 0)) row.hidden = at < 0
        const on = at >= 0 && at === this.active
        toggleAttribute(row, "aria-selected", at >= 0 ? String(on) : null)
        toggleAttribute(row, "data-selected", on ? "true" : null)
      })
    })
    this.#searchBoxes().forEach((input) => {
      const list = this.#listFor(input)
      const row = found.length ? list?.querySelector(`[${MARK}-result="${found[this.active]}"]`) : null
      toggleAttribute(input, "aria-expanded", String(searching && found.length > 0))
      toggleAttribute(input, "aria-activedescendant", row?.id || null)
    })
  }

  // The two boxes hold one query; each is the combobox of its own list.
  #syncBoxes() {
    this.#searchBoxes().forEach((input) => {
      if (!input.hasAttribute("role")) {
        input.setAttribute("role", "combobox")
        input.setAttribute("aria-autocomplete", "list")
      }
      const list = this.#listFor(input)
      if (list && input.getAttribute("aria-controls") !== list.id) input.setAttribute("aria-controls", list.id)
      if (input.value !== this.query) {
        input.value = this.query
        // The box's own controller shows its clear button from this.
        input.dispatchEvent(new Event("input", { bubbles: true }))
      }
    })
  }

  #searchBoxes() {
    return Array.from(this.element.querySelectorAll(`[${MARK}-search] input`))
  }

  #listFor(input) {
    const shell = input.closest(".astryx-template-settings-dialog-narrow, [data-slot='astryx-component-side-nav']")
    return shell?.querySelector(`[${MARK}-listbox]`) ?? null
  }

  // --- shortcuts -------------------------------------------------------------

  #record(id) {
    const shortcut = this.#shortcut(id)
    if (!shortcut || this.overrides[id] === false) return

    const chord = this.#chordButton(id)
    const recorder = this.element.querySelector(`[${MARK}-recorder="${id}"]`)
    const input = recorder?.querySelector("input")
    if (!chord || !input) return

    if (this.recording && this.recording !== id) this.#stopRecording(false)
    this.recording = id
    recorder.hidden = false
    input.value = ""
    // Focus moves first, so hiding the button never drops it to the page.
    input.focus()
    chord.closest("[data-slot='tooltip']").hidden = true
  }

  #capture(event, id) {
    event.preventDefault()
    event.stopPropagation()
    if (event.key === "Escape") {
      this.#stopRecording(true)
      return
    }
    // A modifier alone is not a chord: wait for the key it modifies.
    if (MODIFIERS.includes(event.key) || event.isComposing) return

    this.overrides[id] = { mod: event.metaKey || event.ctrlKey, shift: event.shiftKey, alt: event.altKey, key: event.key }
    this.#stopRecording(true)
    this.#renderShortcuts()
  }

  #stopRecording(refocus) {
    const id = this.recording
    this.recording = null
    if (!id) return

    const chord = this.#chordButton(id)
    const recorder = this.element.querySelector(`[${MARK}-recorder="${id}"]`)
    const holder = chord?.closest("[data-slot='tooltip']")
    if (holder) holder.hidden = false
    if (refocus) chord?.focus()
    if (recorder) recorder.hidden = true
  }

  #resetAll() {
    this.overrides = {}
    this.#chordButton(this.shortcutsValue[0]?.id)?.focus()
    this.#renderShortcuts()
  }

  #renderShortcuts() {
    const words = this.wordsValue
    this.shortcutsValue.forEach((shortcut) => {
      const override = this.overrides[shortcut.id]
      const enabled = override !== false
      const chord = enabled && override ? override : shortcut.binding
      const button = this.#chordButton(shortcut.id)
      if (!button) return

      toggleAttribute(button, "aria-label", enabled ? chordLabel(chord, words) : words.no_shortcut)
      toggleAttribute(button, "aria-disabled", enabled ? null : "true")
      this.#showKeys(shortcut, enabled ? chord : null)
      this.#tip(`${this.idValue}-shortcut-${shortcut.id}-chord`, enabled ? words.change : words.switch_on)
      this.#tip(`${this.idValue}-shortcut-${shortcut.id}-toggle`, enabled ? words.disable : words.enable)

      const reset = this.element.querySelector(`[${MARK}-reset="${shortcut.id}"]`)
      if (reset) reset.hidden = !(override && typeof override === "object")
      const toggle = this.element.querySelector(`[${MARK}-shortcut="${shortcut.id}"] [role='switch']`)
      if (toggle && (toggle.getAttribute("aria-checked") === "true") !== enabled) {
        this.application.getControllerForElementAndIdentifier(toggle, CHECKED)?.set(enabled)
      }
    })
    const all = this.element.querySelector(`[${MARK}-reset-all-row]`)
    if (all) all.hidden = Object.keys(this.overrides).length === 0
  }

  // The chord's keys in the button, copied from the model with its
  // modifiers and the key written in; "No shortcut" while it is off.
  #showKeys(shortcut, chord) {
    const holder = this.element.querySelector(`[${MARK}-keys="${shortcut.id}"]`)
    if (!holder) return

    const want = chord ? chordKeys(chord) : ""
    const have = holder.getAttribute(`${MARK}-shown`) ?? chordKeys(shortcut.binding)
    if (want === have) return

    holder.setAttribute(`${MARK}-shown`, want)
    if (!chord) {
      holder.textContent = this.wordsValue.no_shortcut
      return
    }
    const keys = this.#kbd(chord)
    if (keys) holder.replaceChildren(keys)
  }

  #kbd(chord) {
    const models = document.getElementById(`${this.idValue}-kbd-models`)?.content
    const combo = [chord.mod && "mod", chord.shift && "shift", chord.alt && "alt", "x"].filter(Boolean).join("+")
    const model = models?.querySelector(`[${MARK}-kbd-model="${combo}"] [data-slot='astryx-component-kbd']`)
    if (!model) return null

    const name = (KEY_NAMES[chord.key] ?? String(chord.key)).toLowerCase()
    const key = KEY_ALIASES[name] ?? name
    const named = models.querySelector(`[${MARK}-kbd-key="${CSS.escape(key)}"] [data-slot='astryx-component-kbd']`)
    const shown = named ? named.querySelector("[data-slot='kbd']")?.textContent ?? key.toUpperCase() : key.toUpperCase()
    const spoken = named ? named.getAttribute("aria-label") ?? shown : key.toUpperCase()

    const keys = model.cloneNode(true)
    const last = Array.from(keys.querySelectorAll("[data-slot='kbd']")).pop()
    if (last) last.textContent = shown
    keys.setAttribute("aria-label", replaceLast(keys.getAttribute("aria-label"), spoken))
    const apple = keys.getAttribute(`${KBD_VALUES}-apple-keys-value`)
    if (apple) {
      const list = JSON.parse(apple)
      list[list.length - 1] = shown
      keys.setAttribute(`${KBD_VALUES}-apple-keys-value`, JSON.stringify(list))
      keys.setAttribute(`${KBD_VALUES}-apple-label-value`, replaceLast(keys.getAttribute(`${KBD_VALUES}-apple-label-value`), spoken))
    }
    return keys
  }

  // A tooltip's words, wherever its bubble sits (an open one is moved to body).
  #tip(id, words) {
    const span = document.getElementById(`${id}-content`)?.querySelector(`[${MARK}-chord-tip], [${MARK}-toggle-tip]`)
    if (span && span.textContent !== words) span.textContent = words
  }

  #shortcut(id) {
    return this.shortcutsValue.find((shortcut) => shortcut.id === id)
  }

  #chordButton(id) {
    return id ? this.element.querySelector(`[${MARK}-chord="${id}"]`) : null
  }

  // --- the rest --------------------------------------------------------------

  // The webhook field takes the form that matches API access.
  #renderWebhook() {
    const toggle = document.getElementById(`${this.idValue}-api-access`)
    const holder = this.element.querySelector(`[${MARK}-webhook]`)
    const field = holder?.querySelector("input")
    if (!toggle || !holder || !field) return

    const on = toggle.getAttribute("aria-checked") === "true"
    const enabled = field.getAttribute("aria-disabled") !== "true"
    if (enabled === on) return

    const template = document.getElementById(`${this.idValue}-webhook-${on ? "on" : "off"}`)
    if (!template) return

    const fresh = template.content.cloneNode(true)
    const input = fresh.querySelector("input")
    if (input) input.setAttribute("value", field.value)
    holder.replaceChildren(fresh)
  }

  #render() {
    this.#syncBoxes()
    this.#renderPanel()
    this.#renderSearch()
    this.#renderShortcuts()
    this.#renderWebhook()
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-settings-dialog-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}

/** Writes an attribute only when it changes; null removes it. */
function toggleAttribute(element, name, value) {
  if (value === null) {
    if (element.hasAttribute(name)) element.removeAttribute(name)
  } else if (element.getAttribute(name) !== value) {
    element.setAttribute(name, value)
  }
}

/** A chord as the keys string the key models read: "mod+shift+b". */
function chordKeys(chord) {
  const key = KEY_NAMES[chord.key] ?? String(chord.key)
  return [chord.mod && "mod", chord.shift && "shift", chord.alt && "alt", key === "+" ? "plus" : key].filter(Boolean).join("+")
}

/** A chord in words, the button's name: "Mod + Shift + B". */
function chordLabel(chord, words) {
  const parts = [chord.mod && words.mod, chord.shift && words.shift, chord.alt && words.alt].filter(Boolean)
  parts.push(chord.key === " " ? words.space : String(chord.key).toUpperCase())
  return parts.join(words.joiner)
}

/** The spoken name with its last key, the model's placeholder X, replaced. */
function replaceLast(label, spoken) {
  return String(label ?? "").replace(/X$/, spoken)
}
