// File Input: one line for files chosen with the picker or, in a dropzone,
// dropped onto it. This controller keeps what the original's FileInput
// keeps on top of the server's markup:
//
// - a press anywhere on the box, and Enter or Space on its hidden button,
//   opens the picker; a disabled or busy box opens nothing, and a press on
//   the label is held back while it is busy;
// - a choice is checked against the accepted types, the size and the
//   count: the files that pass stay in the native input (a dropped file
//   lands there too, so a form post carries it), the box shows their
//   names joined by ", ", and every rejection is said at once as the
//   field's error status;
// - a dropzone takes the accent and says "Drop files here" while files
//   are dragged over it;
// - the clear button empties the input and gives focus back to the button;
// - with the field's live status, a status a host's script sets (the
//   field's status and message values) wins over a rejection, as the
//   original's status prop does: any status the host writes shows in its
//   place, and the rejection shows again when the host clears it.
//
// - the root's placeholder value is the prompt's words: a host's script
//   writes it and the prompt shows it while no file is chosen, and again
//   after a clear.
//
// Each choice and clear dispatches
// community--astryx-component-file-input:change with { files, names }.
// A choice is announced politely and a rejection assertively.
//
// Adapted from Astryx's FileInput (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx:
// packages/core/src/FileInput/FileInput.tsx at v0.7.22, its validateFiles
// and handlers. The original's onChange is the change event.
import { Controller } from "@hotwired/stimulus"
import { acceptMatcher } from "@poetry/controllers/behaviors/file_drop"
import { acquire, announce, release } from "@poetry/controllers/helpers/announce"

const STATUS_CONTENT = '[data-slot="astryx-component-field-status-content"]'
const FIELD = '[data-slot="field"]'
const FIELD_STATUS = "data-community--astryx-component-field-status-value"
const FIELD_MESSAGE = "data-community--astryx-component-field-message-value"
const STATUSES = ["error", "warning", "success"]
// A press on one of these inside the box is its own, not the box's.
const CONTROLS = 'button, a, input, select, textarea, [role="button"]'
const TOKENS = /\{(name|names|count)\}/g

/** The chosen files of a File Input, checked and shown on one line. */
export default class extends Controller {
  static targets = ["box", "trigger", "input", "names", "prompt"]
  static values = { rules: Object, messages: Object, live: Boolean, placeholder: String }
  static events = ["change"]

  // The files the input holds, as the box shows them.
  #files = []
  // The last choice's rejections in one sentence, or null.
  #error = null
  // A change this controller dispatched on the input.
  #mirroring = false
#restoring = false
// The ids that describe the button, less the status box and the rejection.
#base = []
#watch = null

connect() {
  acquire()
  this.#files = Array.from(this.inputTarget.files ?? [])
  const field = this.#field()
  if (field) {
    const own = [`${this.inputTarget.id}-status`, `${this.inputTarget.id}-rejection`]
    this.#base = this.#ids().filter((token) => !own.includes(token))
    this.#watch = new MutationObserver(() => this.#showRejection())
    this.#watch.observe(field, { attributes: true, attributeFilter: [FIELD_STATUS, FIELD_MESSAGE] })
  }
  this.#render()
}

disconnect() {
  this.#watch?.disconnect()
  this.#watch = null
  release()
}

  /** The prompt shows the placeholder value, whenever it is written. */
  placeholderValueChanged() {
    if (this.hasPromptTarget && this.placeholderValue && this.promptTarget.textContent !== this.placeholderValue) {
      this.promptTarget.textContent = this.placeholderValue
    }
  }

  /**
   * A press on the box opens the picker, unless it lands on a control
   * inside it or ends a text selection there.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    if (event.target.closest(CONTROLS) || this.#selecting()) return

    this.#open()
  }

  /** The hidden button's click: Enter, Space, or a screen reader's press. */
  open() {
    this.#open()
  }

  /**
   * The native input's own click, a press on the label's included: held
   * back while the box takes no choice.
   *
   * @param {MouseEvent} event
   */
  guard(event) {
    if (this.#inert()) event.preventDefault()
  }

  /** The picker's choice. */
  picked() {
    if (this.#mirroring) return

    this.#take(Array.from(this.inputTarget.files ?? []))
  }

  /** @param {DragEvent} event */
  dragEnter(event) {
    this.#dragging(event)
  }

  /** @param {DragEvent} event */
  dragOver(event) {
    this.#dragging(event)
  }

  /**
   * Leaving the dropzone ends the drag look; moving over its own glyph and
   * words does not.
   *
   * @param {DragEvent} event
   */
  dragLeave(event) {
    event.preventDefault()
    if (event.relatedTarget instanceof Node && this.boxTarget.contains(event.relatedTarget)) return

    this.#drag(false)
  }

  /**
   * Dropped files are checked as a choice.
   *
   * @param {DragEvent} event
   */
  drop(event) {
    event.preventDefault()
    this.#drag(false)
    if (this.#inert()) return

    const files = Array.from(event.dataTransfer?.files ?? [])

    if (files.length > 0) this.#take(files)
  }

  /**
   * A press on the clear button leaves focus where it is.
   *
   * @param {MouseEvent} event
   */
  hold(event) {
    event.preventDefault()
  }

  /**
   * The clear button: no files, no rejection, and focus back on the
   * box's button before the clear button hides.
   *
   * @param {MouseEvent} event
   */
  clear(event) {
    this.triggerTarget.focus({ preventScroll: event.detail !== 0 })
    this.#error = null
    this.#files = []
    this.#mirror([])
    this.#render()
    this.#report()
  }

  /** A morph put the server's markup back: the files and their names go back on, once per morph. */
  morphed() {
    if (this.#restoring) return

    this.#restoring = true
    queueMicrotask(() => {
      this.#restoring = false
      this.#mirror(this.#files, { quiet: true })
      this.#render()
    })
  }

  /**
   * A drag over the dropzone: the accent while it takes files, the
   * no-drop cursor while it is disabled or busy.
   *
   * @param {DragEvent} event
   */
  #dragging(event) {
    event.preventDefault()
    if (this.#inert()) {
      if (event.dataTransfer) event.dataTransfer.dropEffect = "none"
      return
    }
    this.#drag(true)
  }

  /** @param {boolean} on */
  #drag(on) {
    if (this.element.hasAttribute("data-dragging") !== on) this.element.toggleAttribute("data-dragging", on)
  }

  /** Opens the browser's picker, unless the box takes no choice. */
  #open() {
    if (this.#inert()) return

    this.inputTarget.click()
  }

  /** Whether the box takes no choice: disabled or busy. */
  #inert() {
    return this.element.hasAttribute("data-disabled") || this.element.hasAttribute("data-loading")
  }

  /** Whether a press ends a text selection inside the box. */
  #selecting() {
    const selection = window.getSelection?.()

    return Boolean(selection && !selection.isCollapsed && this.boxTarget.contains(selection.anchorNode))
  }

  /**
   * Checks a choice, keeps what passes in the input, shows it, says it,
   * and reports it.
   *
   * @param {File[]} chosen
   */
  #take(chosen) {
    if (this.#inert()) return

    const { valid, errors } = this.#check(chosen)
    const kept = this.rulesValue.multiple ? valid : valid.slice(0, 1)
    const words = this.messagesValue

    this.#error = errors.length > 0 ? this.#list(errors) : null
    this.#files = kept
    this.#mirror(kept)
    this.#render()
    if (this.#error) announce(this.#error, "assertive")
    else if (kept.length === 1) announce(this.#fill(words.one, { name: kept[0].name }))
    else if (kept.length > 1) announce(this.#fill(words.many, { count: String(kept.length) }))
    this.#report()
  }

  /**
   * The original's checks, in its order: the type of every file, then the
   * size of those left, then the count; each rejected file is named.
   *
   * @param {File[]} files
   * @returns {{ valid: File[], errors: string[] }}
   */
  #check(files) {
    const { accept, maxSize, maxFiles, multiple } = this.rulesValue
    const words = this.messagesValue
    const errors = []
    let valid = files

    if (accept) {
      const matches = acceptMatcher(accept)

      valid = valid.filter((file) => {
        const passes = matches(file.type, file.name)

        if (!passes) errors.push(this.#fill(words.type, { name: file.name }))
        return passes
      })
    }
    if (maxSize != null) {
      valid = valid.filter((file) => {
        const passes = file.size <= maxSize

        if (!passes) errors.push(this.#fill(words.size, { name: file.name }))
        return passes
      })
    }
    if (multiple && maxFiles != null && valid.length > maxFiles) {
      errors.push(words.count)
      valid = valid.slice(0, maxFiles)
    }

    return { valid, errors }
  }

  /**
   * The rejections as one list in the page's language ("a, b, c" in
   * English).
   *
   * @param {string[]} items
   */
  #list(items) {
    const language = this.element.closest("[lang]")?.lang || "en"

    try {
      return new Intl.ListFormat(language, { type: "conjunction", style: "narrow" }).format(items)
    } catch {
      return items.join(", ")
    }
  }

  /**
   * Writes what only the browser knows into a message: {name}, {names},
   * {count}. One pass, so a file's name is never read as a token.
   *
   * @param {string} template
   * @param {Object<string, string>} tokens
   */
  #fill(template, tokens) {
    return String(template ?? "").replace(TOKENS, (match, token) => (token in tokens ? tokens[token] : match))
  }

  /**
   * Puts `files` in the native input where it holds others, and tells the
   * input's listeners with a change event (not a morph's restore).
   *
   * @param {File[]} files
   * @param {{ quiet?: boolean }} [options]
   */
  #mirror(files, { quiet = false } = {}) {
    const input = this.inputTarget
    const held = Array.from(input.files ?? [])
    const same = (a, b) => a.name === b.name && a.size === b.size && a.lastModified === b.lastModified

    if (held.length === files.length && held.every((file, index) => same(file, files[index]))) return

    try {
      const transfer = new DataTransfer()

      for (const file of files) transfer.items.add(file)
      input.files = transfer.files
    } catch {
      // No constructible DataTransfer: an empty choice still empties.
      if (files.length === 0) input.value = ""
    }
    if (quiet) return

    this.#mirroring = true
    try {
      input.dispatchEvent(new Event("change", { bubbles: true }))
    } finally {
      this.#mirroring = false
    }
  }

  /** Shows the files and the rejection, writing only what changed. */
  #render() {
    const names = this.#files.map((file) => file.name).join(", ")
    const chosen = this.#files.length > 0
    const words = this.messagesValue

    this.#flag(this.element, "data-has-files", chosen)
    if (this.namesTarget.textContent !== names) this.namesTarget.textContent = names
    this.#set(this.triggerTarget, "aria-label", chosen ? this.#fill(words.named, { names }) : words.label)
    this.#showRejection()
  }

/**
 * The rejection in the field's own status box, which the button is then
 * described by. A host's status wins over it: while the host has any
 * status the rejection is not shown, and the button is invalid for the
 * status on show.
 */
#showRejection() {
  const id = this.inputTarget.id
  const box = document.getElementById(`${id}-rejection`)
  const host = this.#host()
  const rejected = this.#error !== null && box !== null && !host.type
  const trigger = this.triggerTarget

  this.#flag(this.element, "data-rejected", rejected)
  if (box) {
    if (rejected) {
      const text = box.querySelector(`${STATUS_CONTENT} > span:last-child`) ?? box

      if (text.textContent !== this.#error) text.textContent = this.#error
    }
    if (box.hidden === rejected) box.hidden = !rejected
  }
  this.#set(trigger, "aria-describedby", this.#described(box, host, rejected).join(" ") || null)
  this.#set(trigger, "aria-invalid", rejected || host.error ? "true" : null)
}

/**
 * The host's status: the field's values while its seam is live, else the
 * server's. type is its kind or "", error for an error, box while its
 * message shows.
 *
 * @returns {{ type: string, error: boolean, box: boolean | null }}
 */
#host() {
  const field = this.#field()

  if (!field) {
    const type = this.element.dataset.status ?? ""
    return { type, error: type === "error", box: null }
  }
  const written = field.getAttribute(FIELD_STATUS) ?? ""
  const type = STATUSES.includes(written) ? written : ""
  const text = type ? (field.getAttribute(FIELD_MESSAGE) ?? "").trim() : ""

  return { type, error: type === "error", box: text !== "" }
}

/** The field round the box, while its status seam is live. */
#field() {
  return this.liveValue ? this.element.closest(FIELD) : null
}

/**
 * The ids that describe the button: the server's, with the host's
 * message after the description while it shows (with the live seam), or
 * the rejection's status in its place.
 *
 * @param {Element | null} box
 * @param {{ box: boolean | null }} host
 * @param {boolean} rejected
 * @returns {string[]}
 */
#described(box, host, rejected) {
  const id = this.inputTarget.id
  const status = `${id}-status`
  let ids = this.liveValue ? [...this.#base] : this.#ids().filter((token) => token !== box?.id)
  const description = ids.indexOf(`${id}-desc`)

  if (host.box) ids.splice(description + 1, 0, status)
  if (rejected && box) ids.splice(description + 1, 0, box.id)
  return ids
}

#ids() {
  return (this.triggerTarget.getAttribute("aria-describedby") || "").split(/\s+/).filter(Boolean)
}

  /** Dispatches the choice: the files and their names. */
  #report() {
    const files = this.#files.slice()

    this.dispatch("change", { detail: { files, names: files.map((file) => file.name) } })
  }

  /**
   * @param {Element} element
   * @param {string} name
   * @param {boolean} on
   */
  #flag(element, name, on) {
    if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }

  /**
   * @param {Element} element
   * @param {string} name
   * @param {string | null} value - null removes the attribute
   */
  #set(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }
}
