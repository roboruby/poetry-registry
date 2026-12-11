// Mock browser window: the server draws every look from the data
// attributes on the root (data-variant, data-header-style, data-size,
// data-show-sidebar, data-sidebar-position) and the address in the url
// target. This changes them only when the page asks. A control anywhere
// on the page that names the window (data-cult-ui-mock-browser-window-for:
// its id) and an option (data-cult-ui-mock-browser-window-option: variant,
// header_style, size, show_sidebar, sidebar_position or url) sets that
// option as it changes: a Poetry select, a switch, a text field. A button
// with command "--configure" and commandfor: the window's id sets every
// option its value names (variant=safari&size=md), and the controls bound
// to those options move with it.
//
// Adapted from cult-ui's mock-browser-window (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FOR = "data-cult-ui-mock-browser-window-for"
const OPTION = "data-cult-ui-mock-browser-window-option"
// Each option a control may name, with the words it takes (any, for url).
const CHOICES = {
  variant: ["generic", "chrome", "safari"],
  header_style: ["minimal", "full"],
  size: ["sm", "md", "lg", "xl"],
  show_sidebar: ["true", "false"],
  sidebar_position: ["left", "right", "top", "bottom"],
  url: null
}
// The events a control may report a new setting with.
const CONTROL_EVENTS = ["input", "change", "poetry:select:change", "poetry:switch:change"]
// Poetry's select, and the value it takes from outside.
const SELECT = '[data-controller~="poetry--core--select"]'
const SELECT_VALUE = "data-poetry--core--select-value-value"
const TOGGLE = '[role="switch"], [role="checkbox"]'

/**
 * What a control's event says its setting is now: a switch's state, a
 * select's value, else the field's own.
 *
 * @param {Event} event
 * @returns {*}
 */
function reading(event) {
  const detail = event.detail
  if (typeof detail?.checked === "boolean") return detail.checked
  if (detail && typeof detail.value === "string") return detail.value
  const field = event.target
  if (field.type === "checkbox" || field.type === "radio") return field.checked
  return field.value
}

/**
 * A setting as the word the window keeps for an option, or null when the
 * option does not take it.
 *
 * @param {string} option
 * @param {*} setting
 * @returns {?string}
 */
function wordFor(option, setting) {
  if (!Object.hasOwn(CHOICES, option)) return null
  if (option === "url") return String(setting ?? "")
  if (option === "show_sidebar") return String(setting === true || setting === "true" || setting === "1")
  const word = String(setting ?? "").trim()
  return CHOICES[option].includes(word) ? word : null
}

export default class extends Controller {
  static targets = ["url"]

  connect() {
    const scope = scopeOf(this)
    for (const type of CONTROL_EVENTS) scope.listen(document, type, (event) => this.#tune(event))
  }

  disconnect() {
    teardown(this)
  }

  /**
   * A button's command (commandfor this element): --configure sets each
   * option its value names, as a query string, and moves the controls
   * bound to it.
   *
   * @param {Event} event
   * @returns {void}
   */
  command(event) {
    if (event.command !== "--configure") return
    for (const [option, setting] of new URLSearchParams(event.source?.value ?? "")) {
      const word = this.#set(option, setting)
      if (word !== null) this.#follow(option, word)
    }
  }

  /**
   * A control naming this window and one of its options changed: take
   * its setting.
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const id = this.element.id
    const control = id && event.target?.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    this.#set(control.getAttribute(OPTION), reading(event))
  }

  /**
   * Shows a setting: the address in the url target, any other option as
   * its data attribute on the root. Writes only what differs.
   *
   * @param {string} option
   * @param {*} setting
   * @returns {?string} the word set, or null when the option does not take it
   */
  #set(option, setting) {
    const word = wordFor(option, setting)
    if (word === null) return null
    if (option === "url") {
      if (this.hasUrlTarget && this.urlTarget.textContent !== word) this.urlTarget.textContent = word
      return word
    }
    const name = `data-${option.replaceAll("_", "-")}`
    if (this.element.getAttribute(name) !== word) this.element.setAttribute(name, word)
    return word
  }

  /**
   * Moves the controls bound to an option to a word a command set: a
   * select takes it as its value, a switch is pressed when it differs,
   * a field takes it as its text.
   *
   * @param {string} option
   * @param {string} word
   * @returns {void}
   */
  #follow(option, word) {
    const id = this.element.id
    if (!id) return
    const bound = `[${FOR}="${CSS.escape(id)}"][${OPTION}="${option}"]`
    for (const control of document.querySelectorAll(bound)) {
      const select = control.matches(SELECT) ? control : control.querySelector(SELECT)
      if (select) {
        if (select.getAttribute(SELECT_VALUE) !== word) select.setAttribute(SELECT_VALUE, word)
        continue
      }
      const toggle = control.matches(TOGGLE) ? control : control.querySelector(TOGGLE)
      if (toggle) {
        if ((toggle.getAttribute("aria-checked") === "true") !== (word === "true")) toggle.click()
        continue
      }
      if ("value" in control && control.value !== word) control.value = word
    }
  }
}
