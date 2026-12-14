// Colour picker: the server renders every part from the value; this
// controller keeps them in step as a person changes it. A press on the
// area sets saturation and brightness, a press on a slider sets its
// channel, and the drag follows the pointer anywhere until it is
// released; the arrows move either by a step (Shift by ten), Page keys by
// ten and Home and End to the ends. A field is read on blur and Enter, its
// arrows step it, and Escape puts the value back. The format menu shows
// another format's fields. A swatch list is one tab stop whose arrows move
// through the swatches and whose Enter or Space picks. The copy button and
// Cmd+C or Ctrl+C on a control copy the value in the format on screen; the
// eye dropper samples the screen where the browser has one.
//
// Each change shows at once and dispatches change with { value }, written
// in the picker's format (null when empty); commit with { value } follows
// once the interaction ends, if the value moved. A value written by a
// script or a morph repaints with no event. A hidden input, when there is
// one, carries the value for a form, and a form reset restores the
// server's value. Elements naming the picker (data-reui-color-picker-for:
// its id) get the colour as --reui-color-picker-value and the text colour
// that reads on it as --reui-color-picker-foreground (written through the
// style object, never a style attribute), data-reui-color-picker-in-srgb,
// and the text of a data-reui-color-picker-text template ("%{value}").
//
// The popover's panel moves to the body while it is open, so its events
// are heard on the panel itself, found through its trigger's
// aria-controls; the format menu's change arrives at the root through
// Poetry's event bridge.
//
// Adapted from ReUI's color-picker (MIT, Copyright (c) 2025 Keenthemes
// Inc), https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import {
  EMPTY_COLOR, FORMAT_LABELS, channelRange, channelText, channelValueText, clamp, fixed, formatColor,
  getForegroundColor, isColorInSrgb, nameColor, parseColor, readChannel, readChannelText, snap, toCss, toSpace,
  trackStops, withChannel, wrapHue
} from "controllers/community/reui_color_picker/color"

const slot = (name) => `[data-slot="reui-color-picker-${name}"]`
const AREA = slot("area")
const SLIDER = slot("slider")
const SWATCH = slot("swatch")
const VALUE = slot("value")
const FIELDS = slot("fields")
const FIELDS_FORMAT = slot("fields-format")
const SWATCHES = slot("swatches")
const OPTION = slot("swatch-item")
const COPY = slot("copy")
const CLEAR = slot("clear")
const EYE_DROPPER = slot("eye-dropper")
const STATUS = slot("status")
const FIELD = slot("field")
const TRIGGER = "[data-reui-color-picker-trigger]"
const POPOVER_TRIGGER = "[data-reui-color-picker-popover-trigger]"
const TEXT_INPUT = "[data-reui-color-picker-text-input]"
const CHANNEL_INPUT = "[data-reui-color-picker-channel]"
const FORMAT_TRIGGER = "[data-reui-color-picker-format-trigger]"
const FOR = "data-reui-color-picker-for"
const TABBABLE = 'button:not(:disabled), [href], input:not(:disabled), select:not(:disabled), textarea:not(:disabled), [tabindex]:not([tabindex="-1"])'
// The controls Cmd+C or Ctrl+C copies from.
const COPIES_FROM = [AREA, SLIDER, SWATCHES, CHANNEL_INPUT, TEXT_INPUT, TRIGGER].join(", ")
const STEP_KEYS = { ArrowUp: 1, ArrowDown: -1, PageUp: 10, PageDown: -10 }
const SWATCH_KEYS = ["ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown", "Home", "End"]

/**
 * Where the pointer sits, 0 to 1 each way, over a travel `inset` pixels
 * shorter than the element: a slider's thumb stays inside its track.
 *
 * @returns {{ x: number, y: number }}
 */
const pointerRatio = (event, element, inset = 0) => {
  const rect = element.getBoundingClientRect()
  const ratio = (offset, size) => (size > inset ? clamp((offset - inset / 2) / (size - inset), 0, 1) : 0)
  return { x: ratio(event.clientX - rect.left, rect.width), y: ratio(event.clientY - rect.top, rect.height) }
}

/**
 * A key's move: a step, ten with Shift; Page keys ten; Home and End the ends.
 *
 * @returns {number | null}
 */
const keyDelta = (event, step) => {
  const size = event.shiftKey ? step * 10 : step
  switch (event.key) {
    case "ArrowUp":
    case "ArrowRight":
      return size
    case "ArrowDown":
    case "ArrowLeft":
      return -size
    case "PageUp":
      return step * 10
    case "PageDown":
      return -step * 10
    case "Home":
      return -Infinity
    case "End":
      return Infinity
  }
  return null
}

/**
 * The previous or next swatch in order, mirrored right to left; Home and
 * End the ends.
 *
 * @returns {Element | undefined}
 */
const neighbor = (options, current, key, rtl) => {
  if (key === "Home") return options[0]
  if (key === "End") return options[options.length - 1]
  if (!current) return options[0]
  const forward = key === "ArrowDown" || key === (rtl ? "ArrowLeft" : "ArrowRight")
  return options[options.indexOf(current) + (forward ? 1 : -1)]
}

export default class extends Controller {
  static events = ["change", "commit"]

  static values = {
    // The value, any CSS colour; empty when there is none.
    value: String,
    // How a change is written: hex, rgb, hsl, hsb or oklch.
    format: { type: String, default: "hex" },
    // Whether the value may carry alpha.
    alpha: Boolean,
    // The labels a change rewrites: saturation, brightness, copy, copied, format.
    labels: Object
  }

  #booted = false
  #raw = ""
  #color = null
  #initial = ""
  #interaction = null
  #drag = null
  #edits = new Map()
  #contents = new Set()
  #clipboard = null
  #copiedFormat = null

  connect() {
    const scope = scopeOf(this)
    this.#raw = this.valueValue
    this.#initial = this.valueValue
    this.#color = this.#read(this.valueValue)
    this.#listen(this.element)
    this.#bindContents()
    scope.listen(window, "keydown", (event) => this.#escape(event), { capture: true })
    const form = this.element.querySelector(FIELD)?.form
    if (form) scope.listen(form, "reset", (event) => this.#reset(event))
    this.#clipboard = useClipboard(this, { resetAfter: 1500, onChange: (copied) => this.#showCopied(copied) })
    this.#booted = true
    this.#paint()
  }

  disconnect() {
    this.#booted = false
    this.#drag = null
    this.#interaction = null
    this.#edits.clear()
    this.#contents.clear()
    teardown(this)
  }

  /** A script or a morph wrote the value: show it, and say nothing. */
  valueValueChanged(value) {
    if (!this.#booted || value === this.#raw) return
    this.#raw = value
    this.#color = this.#read(value)
    this.#paint()
  }

  /** The format or alpha changed from outside: show the value again. */
  formatValueChanged() {
    if (this.#booted) this.#paint()
  }

  /** The alpha flag changed from outside: show the value again. */
  alphaValueChanged() {
    if (!this.#booted) return
    this.#color = this.#read(this.#raw)
    this.#paint()
  }

  /**
   * The format menu picked a format: its fields show that format. The
   * change arrives through Poetry's event bridge: from the menu's home (the
   * target) when the menu sits in the root, and from the popover's home,
   * with the menu's home as portalTarget, when it sits in the popover.
   */
  pickFormat(event) {
    const fields = [event.portalTarget, event.target].map((node) => node?.closest?.(FIELDS)).find(Boolean)
    const format = event.detail?.value
    if (!fields || !FORMAT_LABELS[format]) return
    this.#showFormat(fields, format)
  }

  /** A popover opened: hear its panel, and show the value in it. */
  opened() {
    this.#bindContents()
    this.#paint()
  }

  /** A morph put the server's attributes back: show the value again. */
  morphed(event) {
    if (event.target !== this.element) return
    this.#bindContents()
    if (this.valueValue !== this.#raw) {
      this.#raw = this.valueValue
      this.#color = this.#read(this.valueValue)
    }
    this.#paint()
  }

  // --- listening, on the root and on each popover's panel ---

  /** @param {Element} target - the root or a popover's panel */
  #listen(target) {
    const scope = scopeOf(this)
    const hear = (type, handler, options) =>
      scope.listen(target, type, (event) => {
        if (target === this.element && this.#inContent(event.target)) return
        handler(event)
      }, options)
    hear("pointerdown", (event) => this.#pointerDown(event))
    hear("pointermove", (event) => this.#pointerMove(event))
    hear("pointerup", (event) => this.#pointerEnd(event))
    hear("pointercancel", (event) => this.#pointerEnd(event))
    hear("keydown", (event) => this.#keydown(event))
    hear("input", (event) => this.#typed(event))
    hear("focusout", (event) => this.#left(event))
    hear("focusin", (event) => this.#entered(event))
    hear("click", (event) => this.#clicked(event))
  }

  /** Each popover's panel, found through its trigger's aria-controls. */
  #bindContents() {
    for (const trigger of this.element.querySelectorAll(POPOVER_TRIGGER)) {
      const id = trigger.getAttribute("aria-controls")
      const content = id ? document.getElementById(id) : null
      if (!content || this.#contents.has(content)) continue
      this.#contents.add(content)
      this.#listen(content)
      scopeOf(this).listen(content, "keydown", (event) => this.#cycleTab(event, content))
    }
  }

  /** @returns {boolean} whether a node sits in one of the popovers' panels */
  #inContent(node) {
    for (const content of this.#contents) if (content.contains(node)) return true
    return false
  }

  /** @returns {Element[]} the parts matching a selector, in the root and the panels */
  #parts(selector) {
    const found = new Set(this.element.querySelectorAll(selector))
    for (const content of this.#contents) for (const element of content.querySelectorAll(selector)) found.add(element)
    return [...found]
  }

  // --- the value ---

  /** @returns {object | null} a value's colour, opaque unless alpha */
  #read(text) {
    const parsed = parseColor(text)
    return parsed && !this.alphaValue ? { ...parsed, alpha: 1 } : parsed
  }

  /** @returns {object} the colour the controls show: white while empty */
  #display() {
    return this.#color ?? EMPTY_COLOR
  }

  /** @returns {boolean} whether a person may change the value */
  #editable() {
    return !this.element.hasAttribute("data-disabled") && !this.element.hasAttribute("data-read-only")
  }

  /** @returns {string} a value written as this picker writes it */
  #canonical(text) {
    const parsed = this.#read(text)
    return parsed ? formatColor(parsed, this.formatValue) : ""
  }

  /**
   * A person's change, mid-interaction: write it, show it, and say so when
   * the written value changed.
   */
  #emit(next) {
    if (!this.#editable()) return
    const color = next && !this.alphaValue ? { ...next, alpha: 1 } : next
    const written = color ? formatColor(color, this.formatValue) : ""
    const previous = this.#raw
    const same = written === previous || written === this.#canonical(previous)
    this.#raw = same ? previous : written
    this.#color = color
    if (this.valueValue !== this.#raw) this.valueValue = this.#raw
    this.#paint()
    if (!same) this.dispatch("change", { detail: { value: written || null } })
  }

  /** The start of an interaction: the value it started from. */
  #start() {
    this.#interaction = { from: this.#raw }
  }

  /** The end of an interaction: commit when the value moved. */
  #end() {
    const started = this.#interaction
    this.#interaction = null
    if (started && started.from !== this.#raw) this.dispatch("commit", { detail: { value: this.#raw || null } })
  }

  /** A whole interaction in one: change and commit. */
  #change(next) {
    this.#start()
    this.#emit(next)
    this.#end()
  }

  /** A form reset: the server's value again, once the reset is not cancelled. */
  #reset(event) {
    setTimeout(() => {
      if (!event.defaultPrevented && this.#booted) this.#change(this.#read(this.#initial))
    })
  }

  // --- the area and the sliders ---

  #pointerDown(event) {
    const control = event.target.closest?.(`${AREA}, ${SLIDER}`)
    if (!control || event.button !== 0 || !this.#editable()) return
    this.#drag = { pointerId: event.pointerId, control }
    try {
      control.setPointerCapture?.(event.pointerId)
    } catch {
      // The pointer is already gone: the drag ends with the next event.
    }
    control.setAttribute("data-dragging", "")
    this.#start()
    this.#dragTo(event)
  }

  #pointerMove(event) {
    if (this.#drag?.pointerId === event.pointerId) this.#dragTo(event)
  }

  #pointerEnd(event) {
    if (this.#drag?.pointerId !== event.pointerId) return
    this.#drag.control.removeAttribute("data-dragging")
    this.#drag = null
    this.#end()
  }

  #dragTo(event) {
    const { control } = this.#drag
    if (control.matches(AREA)) {
      const { x, y } = pointerRatio(event, control)
      this.#setArea(x * 100, (1 - y) * 100)
      return
    }
    const thumb = control.querySelector(`${slot("slider-thumb")} > div`)
    const { x } = pointerRatio(event, control, thumb?.offsetWidth ?? 16)
    const { channel, space } = control.dataset
    this.#setSlider(control, x * channelRange(space, channel).max)
  }

  #setArea(saturation, brightness) {
    const current = this.#display()
    const [hue] = toSpace(current, "hsv")
    this.#emit({ space: "hsv", channels: [hue, clamp(saturation, 0, 100), clamp(brightness, 0, 100)], alpha: current.alpha })
  }

  #setSlider(control, next) {
    const { channel, space } = control.dataset
    const { max, step } = channelRange(space, channel)
    const precision = channel === "chroma" ? 0.001 : step
    this.#emit(withChannel(this.#display(), space, channel, clamp(snap(next, precision), 0, max)))
  }

  #areaKey(event) {
    const delta = keyDelta(event, 1)
    if (delta === null || !this.#editable()) return
    event.preventDefault()
    const vertical = event.key === "ArrowUp" || event.key === "ArrowDown" || event.key.startsWith("Page")
    const [, saturation, brightness] = toSpace(this.#display(), "hsv")
    this.#start()
    // Only the channel that moves is rounded to the step.
    if (vertical) this.#setArea(saturation, Math.round(brightness) + delta)
    else this.#setArea(Math.round(saturation) + delta, brightness)
    this.#end()
  }

  #sliderKey(event) {
    const control = event.target
    const { channel, space } = control.dataset
    const { step } = channelRange(space, channel)
    const delta = keyDelta(event, step)
    if (delta === null || !this.#editable()) return
    event.preventDefault()
    this.#start()
    this.#setSlider(control, snap(readChannel(this.#display(), space, channel), step) + delta)
    this.#end()
  }

  // --- keys ---

  #keydown(event) {
    if (event.defaultPrevented || this.#copyShortcut(event)) return
    const target = event.target
    if (!(target instanceof Element)) return
    if (target.matches(AREA)) this.#areaKey(event)
    else if (target.matches(SLIDER)) this.#sliderKey(event)
    else if (target.matches(SWATCHES)) this.#swatchesKey(event)
    else if (target.matches(CHANNEL_INPUT)) this.#channelKey(event)
    else if (target.matches(TEXT_INPUT)) this.#textKey(event)
  }

  /**
   * Cmd+C or Ctrl+C on a control with nothing selected copies the value in
   * the format on screen; a selection in a field keeps the browser's copy.
   *
   * @returns {boolean} whether it copied
   */
  #copyShortcut(event) {
    if (!(event.metaKey || event.ctrlKey) || event.altKey || event.shiftKey || event.key.toLowerCase() !== "c") return false
    if (!this.#color || !event.target.closest?.(COPIES_FROM)) return false
    const target = event.target
    const selected = target instanceof HTMLInputElement
      ? target.selectionStart !== target.selectionEnd
      : !!document.getSelection()?.toString()
    if (selected) return false
    event.preventDefault()
    this.#copy(null)
    return true
  }

  /** While a field holds an edit, Escape puts the value back and stops there. */
  #escape(event) {
    if (event.key !== "Escape" || event.isComposing || !this.#edits.has(event.target)) return
    event.preventDefault()
    event.stopImmediatePropagation()
    this.#edits.delete(event.target)
    this.#paint()
  }

  // --- fields ---

  #typed(event) {
    const field = event.target
    if (field.matches?.(`${CHANNEL_INPUT}, ${TEXT_INPUT}`)) this.#edits.set(field, field.value)
  }

  #left(event) {
    if (this.#edits.has(event.target)) this.#readField(event.target)
  }

  /** A field's typed text, read: a colour, a channel, or nothing. */
  #readField(field) {
    const text = this.#edits.get(field)
    this.#edits.delete(field)
    if (text === undefined) return
    if (field.matches(TEXT_INPUT)) {
      if (text !== (this.#text() ?? "")) {
        if (!text.trim()) this.#change(null)
        else {
          const typed = parseColor(text)
          if (typed) this.#change(typed)
        }
      }
    } else {
      const { reuiColorPickerChannel: channel, reuiColorPickerSpace: space } = field.dataset
      if (text !== channelText(this.#display(), space, channel)) {
        const next = readChannelText(text, this.#display(), space, channel)
        if (next) this.#change(next)
      }
    }
    this.#paint()
  }

  #channelKey(event) {
    const field = event.target
    if (event.key === "Enter") {
      this.#readField(field)
      return
    }
    const step = STEP_KEYS[event.key]
    const { reuiColorPickerChannel: channel, reuiColorPickerSpace: space } = field.dataset
    if (!step || channel === "hex" || !this.#editable()) return
    event.preventDefault()
    const from = readChannelText(this.#edits.get(field) ?? field.value, this.#display(), space, channel)
    if (!from) return
    const unit = channel === "alpha" ? 0.01 : channel === "chroma" ? 0.001 : 1
    const delta = step * unit * (event.shiftKey ? 10 : 1)
    const { max } = channelRange(space, channel)
    const next = snap(readChannel(from, space, channel) + delta, unit)
    this.#edits.delete(field)
    this.#change(withChannel(from, space, channel, channel === "hue" ? wrapHue(next) : clamp(next, 0, max)))
  }

  #textKey(event) {
    const field = event.target
    if (event.key === "Enter") {
      this.#readField(field)
    } else if (event.altKey && event.key === "ArrowDown") {
      event.preventDefault()
      this.#readField(field)
      const trigger = field.closest(slot("input"))?.querySelector(POPOVER_TRIGGER)
      if (trigger && trigger.getAttribute("aria-expanded") !== "true") trigger.click()
    }
  }

  /** The format a fields part shows: its fields, its menu's name. */
  #showFormat(fields, format) {
    this.#write(fields, "data-format", format)
    for (const set of fields.querySelectorAll(FIELDS_FORMAT)) {
      const hidden = set.dataset.format !== format
      if (set.hidden !== hidden) set.hidden = hidden
    }
    const trigger = fields.querySelector(FORMAT_TRIGGER)
    if (trigger) {
      this.#write(trigger, "aria-label", `${this.labelsValue.format ?? "Color format"}, ${FORMAT_LABELS[format]}`)
      const name = trigger.querySelector("[data-reui-color-picker-format-label]")
      if (name) this.#setText(name, FORMAT_LABELS[format])
    }
    this.#paint()
  }

  /** @returns {string} the format on screen: the shown fields', else the picker's */
  #shownFormat() {
    const fields = this.#parts(FIELDS).find((element) => !element.closest("[hidden]"))
    return fields?.dataset.format ?? this.formatValue
  }

  // --- swatches ---

  #entered(event) {
    const list = event.target
    if (!list.matches?.(SWATCHES)) return
    const active = list.querySelector(`${OPTION}[data-active]`)
    if (!active) this.#activate(list, list.querySelector(`${OPTION}[aria-selected="true"]:not([aria-disabled="true"])`))
  }

  /** The swatch the keyboard is on. */
  #activate(list, option) {
    for (const each of list.querySelectorAll(OPTION)) {
      if (each.hasAttribute("data-active") !== (each === option)) each.toggleAttribute("data-active", each === option)
    }
    this.#write(list, "aria-activedescendant", option?.id ?? null)
    if (list.hasAttribute("data-empty") !== !option) list.toggleAttribute("data-empty", !option)
    option?.scrollIntoView?.({ block: "nearest" })
  }

  #swatchesKey(event) {
    const list = event.target
    if (list.getAttribute("aria-disabled") === "true") return
    const options = [...list.querySelectorAll(`${OPTION}:not([aria-disabled="true"])`)]
    const current = options.find((option) => option.hasAttribute("data-active"))
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault()
      if (current) this.#pick(current)
      return
    }
    if (!SWATCH_KEYS.includes(event.key)) return
    event.preventDefault()
    const rtl = getComputedStyle(list).direction === "rtl"
    this.#activate(list, neighbor(options, current, event.key, rtl) ?? current)
  }

  /** A swatch picked: the keyboard's from now on, and the value. */
  #pick(option) {
    if (option.getAttribute("aria-disabled") === "true" || !this.#editable()) return
    const list = option.closest(SWATCHES)
    if (list) this.#activate(list, option)
    const color = parseColor(option.dataset.value)
    if (color) this.#change(color)
  }

  // --- buttons ---

  #clicked(event) {
    const target = event.target
    if (!(target instanceof Element)) return
    const option = target.closest(OPTION)
    if (option) return this.#pick(option)
    const copy = target.closest(COPY)
    if (copy && !copy.disabled) return this.#copy(copy.dataset.format || null)
    const clear = target.closest(CLEAR)
    if (clear && !clear.disabled) return this.#change(null)
    const dropper = target.closest(EYE_DROPPER)
    if (dropper && !dropper.disabled) this.#sample()
  }

  /** Copies the value, in a format or the one on screen. */
  #copy(format) {
    if (!this.#color) return
    const target = format || this.#shownFormat()
    this.#copiedFormat = target
    this.#clipboard?.copy(formatColor(this.#color, target))
  }

  /** The copy buttons for the copied format show the check for a moment. */
  #showCopied(copied) {
    const shown = this.#shownFormat()
    for (const button of this.#parts(COPY)) {
      const on = copied && (button.dataset.format || shown) === this.#copiedFormat
      if (button.hasAttribute("data-copied") !== on) button.toggleAttribute("data-copied", on)
      this.#write(button, "aria-label", on ? this.labelsValue.copied ?? "Copied" : this.labelsValue.copy ?? "Copy color")
    }
    const status = this.element.querySelector(STATUS)
    if (status) this.#setText(status, copied ? this.labelsValue.copied ?? "Copied" : "")
  }

  /** Samples a colour from the screen, keeping the opacity. */
  async #sample() {
    if (!window.EyeDropper) return
    try {
      const { sRGBHex } = await new window.EyeDropper().open()
      const picked = parseColor(sRGBHex)
      if (picked) this.#change({ ...picked, alpha: this.#display().alpha })
    } catch {
      // Escape cancels the sampler.
    }
  }

  /** Tab and Shift+Tab cycle inside an open popover's panel. */
  #cycleTab(event, content) {
    if (event.defaultPrevented || event.key !== "Tab" || event.altKey || event.ctrlKey || event.metaKey) return
    const items = [...content.querySelectorAll(TABBABLE)].filter((item) => item.checkVisibility?.() ?? true)
    const active = document.activeElement
    if (!event.shiftKey && active === items.at(-1)) {
      event.preventDefault()
      items[0]?.focus()
    } else if (event.shiftKey && active === items[0]) {
      event.preventDefault()
      items.at(-1)?.focus()
    }
  }

  // --- painting, writing only what differs ---

  /** @returns {string | null} the value as shown: hex in capitals */
  #text() {
    if (!this.#color) return null
    const written = formatColor(this.#color, this.formatValue)
    return this.formatValue === "hex" ? written.toUpperCase() : written
  }

  #paint() {
    const color = this.#color
    const display = this.#display()
    const text = this.#text()
    if (this.element.hasAttribute("data-empty") !== !color) this.element.toggleAttribute("data-empty", !color)
    for (const field of this.element.querySelectorAll(FIELD)) {
      const written = color ? formatColor(color, this.formatValue) : ""
      if (field.value !== written) field.value = written
    }
    for (const chip of this.#parts(SWATCH)) if (!chip.hasAttribute("data-reui-color-picker-fixed")) this.#paintChip(chip, color)
    for (const value of this.#parts(VALUE)) {
      this.#setText(value, text ?? value.getAttribute("data-reui-color-picker-placeholder") ?? "")
      if (value.hasAttribute("data-placeholder") !== !color) value.toggleAttribute("data-placeholder", !color)
    }
    for (const trigger of this.#parts(TRIGGER)) {
      if (trigger.hasAttribute("data-placeholder") !== !color) trigger.toggleAttribute("data-placeholder", !color)
    }
    for (const input of this.#parts(TEXT_INPUT)) if (!this.#edits.has(input) && input.value !== (text ?? "")) input.value = text ?? ""
    for (const area of this.#parts(AREA)) this.#paintArea(area, display)
    for (const slider of this.#parts(SLIDER)) this.#paintSlider(slider, display)
    for (const input of this.#parts(CHANNEL_INPUT)) this.#paintChannel(input, display)
    this.#paintFormats(display)
    for (const option of this.#parts(OPTION)) {
      const selected = !!color && option.dataset.hex === formatColor(color, "hex")
      this.#write(option, "aria-selected", String(selected))
      if (option.hasAttribute("data-selected") !== selected) option.toggleAttribute("data-selected", selected)
    }
    const disabled = this.element.hasAttribute("data-disabled")
    for (const copy of this.#parts(COPY)) if (copy.disabled !== (disabled || !color)) copy.disabled = disabled || !color
    for (const dropper of this.#parts(EYE_DROPPER)) {
      const hidden = !("EyeDropper" in window)
      if (dropper.hidden !== hidden) dropper.hidden = hidden
    }
    this.#publish()
  }

  #paintChip(chip, color) {
    if (chip.hasAttribute("data-empty") !== !color) chip.toggleAttribute("data-empty", !color)
    const rect = chip.querySelector("rect")
    if (rect) this.#write(rect, "fill", color ? toCss(color) : "none")
  }

  #paintArea(area, display) {
    const [hue, saturation, brightness] = toSpace(display, "hsv")
    const rect = area.querySelector(`${slot("area-hue")} rect`)
    if (rect) this.#write(rect, "fill", `hsl(${fixed(hue, 3)} 100% 50%)`)
    const thumb = area.querySelector(slot("area-thumb"))
    if (thumb) {
      this.#write(thumb, "x", `${fixed(saturation, 3)}%`)
      this.#write(thumb, "y", `${fixed(100 - brightness, 3)}%`)
    }
    const labels = this.labelsValue
    this.#write(area, "aria-valuenow", String(Math.round(saturation)))
    this.#write(area, "aria-valuetext", `${labels.saturation ?? "Saturation"} ${Math.round(saturation)}%, ` +
      `${labels.brightness ?? "Brightness"} ${Math.round(brightness)}%, ${nameColor(display)}`)
  }

  #paintSlider(slider, display) {
    const { channel, space } = slider.dataset
    const { max } = channelRange(space, channel)
    const value = readChannel(display, space, channel)
    const stops = trackStops(display, space, channel)
    slider.querySelectorAll("stop").forEach((stop, index) => {
      if (stops[index]) this.#write(stop, "stop-color", stops[index])
    })
    const thumb = slider.querySelector(slot("slider-thumb"))
    if (thumb) this.#write(thumb, "x", `${fixed((clamp(value, 0, max) / max) * 100, 3)}%`)
    const scale = channel === "alpha" ? 100 : 1
    this.#write(slider, "aria-valuenow", fixed(value * scale, 3))
    this.#write(slider, "aria-valuetext", channelValueText(display, space, channel))
  }

  #paintChannel(input, display) {
    if (this.#edits.has(input)) return
    const { reuiColorPickerChannel: channel, reuiColorPickerSpace: space } = input.dataset
    const text = channelText(display, space, channel)
    if (input.value !== text) input.value = text
    if (channel === "hex") return
    this.#write(input, "aria-valuenow", channel === "alpha" ? String(Math.round(display.alpha * 100)) : text)
    this.#write(input, "aria-valuetext", text)
  }

  /** Each format menu's rows show the colour written in their format. */
  #paintFormats(display) {
    for (const trigger of this.#parts(FORMAT_TRIGGER)) {
      const id = trigger.getAttribute("aria-controls")
      const menu = id ? document.getElementById(id) : null
      for (const row of menu?.querySelectorAll("[data-reui-color-picker-format-text]") ?? []) {
        this.#setText(row, formatColor(display, row.getAttribute("data-reui-color-picker-format-text")).replace(/^\w+\(|\)$/g, ""))
      }
    }
  }

  /** The elements naming this picker follow its colour. */
  #publish() {
    const id = this.element.id
    if (!id) return
    const color = this.#color
    const foreground = color ? getForegroundColor(color) : null
    for (const element of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"]`)) {
      this.#setProperty(element, "--reui-color-picker-value", color ? toCss(color) : "transparent")
      this.#setProperty(element, "--reui-color-picker-foreground", foreground ?? "currentColor")
      this.#write(element, "data-reui-color-picker-in-srgb", String(!color || isColorInSrgb(color)))
      const template = element.getAttribute("data-reui-color-picker-text")
      if (template === null) continue
      const written = template.replaceAll("%{value}", this.#raw || "none")
      if (element instanceof HTMLInputElement || element instanceof HTMLTextAreaElement) {
        if (element.value !== written) element.value = written
      } else {
        this.#setText(element, written)
      }
    }
  }

  #setProperty(element, name, value) {
    if (element.style.getPropertyValue(name) !== value) element.style.setProperty(name, value)
  }

  /** Sets an attribute only when it differs; null removes it. */
  #write(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  #setText(element, text) {
    if (element.textContent !== text) element.textContent = text
  }
}
