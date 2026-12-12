// Field: the status a host's script sets in the browser. Rendered with
// live_status: true, the field carries this controller, and a host shows
// or clears the field's status by writing two values on its root:
//
//   data-community--astryx-component-field-status-value   error, warning, success, or "" for none
//   data-community--astryx-component-field-message-value  the message, "" for none
//
// Every part a status changes follows together:
//
// - the field's data-invalid, true for an error;
// - data-status on each control's edge (its edge targets);
// - the control's status glyph, stamped from the control's own template
//   for that status (a part the glyph stands in for, the selector's
//   chevron, hides while one shows);
// - the message box, stamped from the field's template for that status in
//   the field's variant, its words written in; an error with no message
//   stamps the control's hidden fallback words where it has them;
// - aria-invalid on the control for an error, false on a required radio
//   otherwise, and the message's id in the control's aria-describedby,
//   after the description's.
//
// A new message is announced, an error assertively, as the original's
// field announces a status that appears. Nothing is written while the
// page already shows what the values say, and the browser builds no
// markup: every part is the server's own, from a template. A morph puts
// the server's status and values back together.
//
// Adapted from Astryx's Field (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/Field/Field.tsx
// and FieldStatus/useFieldStatusAnnouncement.ts at v0.7.22. The original
// takes its status as a prop; this is that prop for a page rendered on the
// server.
import { Controller } from "@hotwired/stimulus"
import { acquire, announce, release } from "@poetry/controllers/helpers/announce"

const STATUSES = ["error", "warning", "success"]
const STATUS_CONTENT = '[data-slot="astryx-component-field-status-content"]'
const DESCRIPTION = '[data-slot="astryx-component-field-description"]'
const MESSAGE = "[data-astryx-component-field-message]"

export default class extends Controller {
  static targets = ["control", "invalid", "edge", "glyph", "glyphTemplate", "rest", "statusTemplate"]
  static values = { status: String, message: String }

  #booted = false
  #queued = false
  #shown = ""

  /** The server drew the status the values name: that is what shows. */
  connect() {
    acquire()
    this.#shown = this.#key()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    release()
  }

  /** A host wrote the status. */
  statusValueChanged() {
    this.#queue()
  }

  /** A host wrote the message. */
  messageValueChanged() {
    this.#queue()
  }

  /**
   * A morph puts the server's markup and values back together: what the
   * values say is what shows again.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target === this.element) this.#shown = this.#key()
  }

  // Both values written in one go show once, after the second.
  #queue() {
    if (!this.#booted || this.#queued) return

    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      if (this.#booted) this.#show()
    })
  }

  // The status and message the values name, a message only with a status.
  #wanted() {
    const type = STATUSES.includes(this.statusValue) ? this.statusValue : ""
    return { type, text: type ? this.messageValue.trim() : "" }
  }

  #key() {
    const { type, text } = this.#wanted()
    return `${type}\n${text}`
  }

  #show() {
    const key = this.#key()
    if (key === this.#shown) return

    this.#shown = key
    const { type, text } = this.#wanted()
    this.#write(this.element, "data-invalid", String(type === "error"))
    for (const edge of this.edgeTargets) this.#write(edge, "data-status", type || null)
    this.#glyphs(type, text)
    const box = this.#message(type, text)
    this.#describe(type, box)
    if (text) announce(text, type === "error" ? "assertive" : "polite")
  }

  // Takes the shown glyphs away and stamps each control's glyph for the
  // status: the one for a status with no message where the control has
  // one (the tooltip variant's plain glyph), else its own. A part the
  // glyph stands in for hides beside it.
  #glyphs(type, text) {
    for (const glyph of this.glyphTargets) glyph.remove()

    const seats = new Map()
    for (const template of this.glyphTemplateTargets) {
      if (!type || template.dataset.status !== type) continue
      seats.set(template.parentElement, [...(seats.get(template.parentElement) ?? []), template])
    }
    for (const templates of seats.values()) {
      const plain = text ? null : templates.find((each) => each.hasAttribute("data-plain"))
      const template = plain ?? templates.find((each) => !each.hasAttribute("data-plain"))
      if (!template) continue
      const glyph = document.importNode(template.content, true)
      for (const words of glyph.querySelectorAll(MESSAGE)) words.textContent = text
      template.before(glyph)
    }
    for (const rest of this.restTargets) {
      const hidden = seats.has(rest.parentElement)
      if (rest.hidden !== hidden) rest.hidden = hidden
    }
  }

  // Takes the shown message box away and stamps the one for the status,
  // its words written in; an error with no message stamps the control's
  // fallback words where it has them. Answers the box shown, or null.
  #message(type, text) {
    const id = this.#messageId()
    const shown = id ? document.getElementById(id) : null
    if (shown && this.element.contains(shown)) shown.remove()
    if (!type) return null

    const kind = text ? type : type === "error" ? "fallback" : null
    const template = this.statusTemplateTargets.find((each) => each.dataset.status === kind)
    const model = template?.content.firstElementChild
    if (!model) return null

    const box = document.importNode(model, true)
    if (text) (box.querySelector(`${STATUS_CONTENT} > span:last-child`) ?? box).textContent = text
    template.before(box)
    return box
  }

  // aria-invalid on the controls for an error (a required radio keeps
  // false otherwise), and the box's id in their aria-describedby, right
  // after the description's, where the server puts it.
  #describe(type, box) {
    const id = this.#messageId()
    const description = this.element.querySelector(`:scope > ${DESCRIPTION}`)?.id
    for (const control of this.controlTargets) {
      this.#write(control, "aria-invalid", type === "error" ? "true" : null)
      const ids = (control.getAttribute("aria-describedby") ?? "").split(/\s+/).filter((each) => each && each !== id)
      if (box) ids.splice(description && ids.includes(description) ? ids.indexOf(description) + 1 : 0, 0, id)
      this.#write(control, "aria-describedby", ids.join(" ") || null)
    }
    for (const radio of this.invalidTargets) this.#write(radio, "aria-invalid", String(type === "error"))
  }

  // The message box's id, the field's "<id>-status", read from its templates.
  #messageId() {
    return this.statusTemplateTargets.map((template) => template.content.firstElementChild?.id).find(Boolean) ?? null
  }

  #write(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }
}
