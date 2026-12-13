// The settings page's browser work, nothing the server owns. The server
// renders every section once (all but the first hidden), every row that
// edits in place in both forms (the open one hidden), the navigation once
// and the demo toasts in templates. A container query on the block shows
// the navigation as a side panel wider than 768px, and at 768px and less
// either the list alone or the chosen section alone, read from the root's
// data-astryx-template-settings-sidebar-view. This controller:
//
// - shows a section when its navigation row is chosen, marks that row
//   (aria-current="page" and the selected fill) while the block is wide,
//   and on a narrow block drills into the section, its back button
//   focused; Back returns to the list, focus on the section's row;
// - gives the sections' subheadings aria-level 2 while narrow, where the
//   section's title beside the back button is the page's heading;
// - opens one row at a time: Edit shows its field with Save and Cancel and
//   focuses the field; Save or Cancel closes it and focuses Edit. The
//   value follows the field as it changes, so both keep what was typed;
// - stamps the demo toasts, one of each kind at a time.
//
// A Turbo morph puts the server's markup back, so everything is written
// again after one.
//
// Adapted from Astryx's template-settings-sidebar (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const MARK = "data-astryx-template-settings-sidebar"
const TOAST = "poetry--core--toast"
// The original's media query, (max-width: 768px), read on the block.
const NARROW = 768

export default class extends Controller {
  static values = {
    id: String,
    section: String
  }

  connect() {
    this.section = this.sectionValue
    this.view = this.element.getAttribute(`${MARK}-view`) || "nav"
    this.openRow = null
    this.narrow = this.element.getBoundingClientRect().width <= NARROW
    this.observer = new ResizeObserver((entries) => {
      const narrow = entries[entries.length - 1].contentRect.width <= NARROW
      if (narrow === this.narrow) return
      this.narrow = narrow
      this.#render()
    })
    this.observer.observe(this.element)
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#render()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.#render()
  }

  disconnect() {
    this.observer?.disconnect()
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  // --- the controls ---------------------------------------------------------

  /** A press anywhere in the block: a navigation row, Back, Edit, Save or Cancel. */
  press(event) {
    const target = event.target instanceof Element ? event.target : null
    if (!target) return

    const nav = target.closest(`[${MARK}-nav]`)
    if (nav) {
      this.#select(nav.getAttribute(`${MARK}-nav`))
      return
    }
    const toast = target.closest(`[${MARK}-toast]`)
    if (toast) {
      this.#toast(toast.getAttribute(`${MARK}-toast`))
      return
    }
    if (target.closest(`[${MARK}-back]`)) {
      this.#back()
      return
    }
    const edit = target.closest(`[${MARK}-edit]`)
    if (edit) {
      this.#edit(edit.getAttribute(`${MARK}-edit`))
      return
    }
    if (target.closest(`[${MARK}-done]`)) this.#close()
  }

  /** A field's text changed: its row's value follows. */
  typed(event) {
    this.#write(event.target, event.detail?.value ?? "")
  }

  /** A selector's choice changed: its row's value is the option's label. */
  chose(event) {
    this.#write(event.target, event.detail?.label ?? "")
  }

  // --- what they do ---------------------------------------------------------

  #select(section) {
    this.section = section
    this.view = "detail"
    this.#render()
    if (!this.narrow) return

    const content = this.element.querySelector("[data-slot='astryx-component-layout-content']")
    if (content) content.scrollTop = 0
    this.#shown()?.querySelector(`[${MARK}-back]`)?.focus()
  }

  #back() {
    this.view = "nav"
    this.#render()
    this.element.querySelector(`[${MARK}-nav="${this.section}"]`)?.focus()
  }

  #edit(key) {
    this.openRow = key
    this.#render()
    const opened = this.#row(key)?.querySelector(`[${MARK}-open]`)
    opened?.querySelector("input:not([type='hidden']), [role='combobox']")?.focus()
  }

  #close() {
    const key = this.openRow
    this.openRow = null
    this.#render()
    if (key) this.#row(key)?.querySelector(`[${MARK}-edit]`)?.focus()
  }

  #write(source, text) {
    const row = source instanceof Element ? source.closest(`[${MARK}-row]`) : null
    const value = row?.querySelector(`[${MARK}-value]`)
    if (!value) return

    const shown = text || row.getAttribute(`${MARK}-empty`) || ""
    if (value.textContent !== shown) value.textContent = shown
  }

  // --- writing the state ----------------------------------------------------

  #render() {
    setAttribute(this.element, `${MARK}-view`, this.view)
    this.element.querySelectorAll(`[${MARK}-section]`).forEach((section) => {
      setAttribute(section, "hidden", section.getAttribute(`${MARK}-section`) === this.section ? null : "")
    })
    this.element.querySelectorAll(`[${MARK}-nav]`).forEach((button) => {
      const selected = !this.narrow && button.getAttribute(`${MARK}-nav`) === this.section
      setAttribute(button, "aria-current", selected ? "page" : null)
      const row = button.closest("[data-slot='astryx-component-item']")
      if (row) setAttribute(row, "data-selected", selected ? "true" : null)
    })
    this.element.querySelectorAll(`[${MARK}-subheading]`).forEach((heading) => {
      setAttribute(heading, "aria-level", this.narrow ? "2" : null)
    })
    this.element.querySelectorAll(`[${MARK}-row]`).forEach((row) => {
      const open = row.getAttribute(`${MARK}-row`) === this.openRow
      const closed = row.querySelector(`[${MARK}-closed]`)
      const opened = row.querySelector(`[${MARK}-open]`)
      if (closed) setAttribute(closed, "hidden", open ? "" : null)
      if (opened) setAttribute(opened, "hidden", open ? null : "")
    })
  }

  #shown() {
    return this.element.querySelector(`[${MARK}-section="${this.section}"]`)
  }

  #row(key) {
    return this.element.querySelector(`[${MARK}-row="${key}"]`)
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${MARK}-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}

/** Writes an attribute only when it changes; null removes it. */
function setAttribute(element, name, value) {
  if (value === null) {
    if (element.hasAttribute(name)) element.removeAttribute(name)
  } else if (element.getAttribute(name) !== value) {
    element.setAttribute(name, value)
  }
}
