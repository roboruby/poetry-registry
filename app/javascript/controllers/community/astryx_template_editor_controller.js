// The page editor block's browser work. The server draws the page as it
// opens (its blocks on the canvas and in Layers, nothing selected, the
// Blocks tab) and one card and one Layers row of every block type in
// <template>s, and one form of fields per kind of block. This controller
// keeps the page's blocks and moves between them:
//
// - an Add Block row clones its type's card and row, at the end, selects
//   the new block and shows Properties;
// - a card or a Layers row selects its block (a second press clears it)
//   and shows Properties; Move up, Move down and Delete reorder and
//   remove it on the canvas and in Layers;
// - Properties shows the selected block's form with its values, and every
//   change rewrites that block's card at once;
// - the viewport control sets the canvas's width;
// - the title turns into a field on a press, and Enter or leaving it keeps
//   the new title, which the Publish toast names;
// - on a block 768px wide or less (the stylesheet's container query) the
//   tabs move into the Customize dialog while it is open, and a card's
//   press opens it on Properties;
// - Preview and Publish show their demo toasts, one of each at a time.
//
// Adapted from Astryx's template-editor (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DIALOG = "poetry--core--dialog"
const TOAST = "poetry--core--toast"
const COMMAND = "data-astryx-template-editor-command"
const CARD = "data-astryx-template-editor-card"
const LAYER = "data-astryx-template-editor-layer"
const TYPE = "data-astryx-template-editor-type"
const PROP = "data-astryx-template-editor-prop"
const TEXT = "data-astryx-template-editor-text"
const WHEN = "data-astryx-template-editor-when"
const UNLESS = "data-astryx-template-editor-unless"
const LOOK = "data-astryx-template-editor-look"
const PADDED = "astryx-component-card-padding-6"
const SELECTOR_VALUE = "data-community--astryx-component-selector-value-value"
const TAB = '[data-slot="astryx-component-tab-list-tab"]'
const ACTION = '[data-slot="astryx-component-item-action"]'
// The attributes that name another element by its id.
const ID_REFS = ["for", "aria-describedby", "aria-labelledby", "aria-controls", "aria-owns", "aria-activedescendant", "commandfor", "popovertarget"]

export default class extends Controller {
  static targets = [
    "canvas", "empty", "layers", "cardTemplate", "layerTemplate", "tabs", "pane", "form",
    "heading", "titleText", "titleField", "home", "editing", "dialog", "dialogBody"
  ]

  static values = {
    id: String,
    title: String,
    next: Number,
    blocks: Array,
    defaults: Object,
    labels: Object,
    forms: Object
  }

  #blocks = []
  #selected = null
  #tab = "blocks"
  #bound = null
  #next = 1
  #title = ""
  #titleBefore = ""
  #narrow = false
  #panel = null
  #observer = null
  #morphQueued = false
  #onClose = () => this.#closed()

  /** Reads the page's blocks, watches the block's width and the dialog's closing. */
  connect() {
    this.#load()
    this.#panel = this.hasDialogTarget ? this.dialogTarget.querySelector("dialog") : null
    this.#panel?.addEventListener("close", this.#onClose)
    this.#narrow = this.#isNarrow()
    this.#observer = new ResizeObserver(() => this.#resized())
    this.#observer.observe(this.element)
  }

  /** Stops watching. */
  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
    this.#panel?.removeEventListener("close", this.#onClose)
  }

  // --- the controls -----------------------------------------------------------

  /**
   * click on the block: a control names its command in a data attribute
   * (so a copied card or Layers row needs no wiring of its own);
   * a press anywhere else on a card selects its block.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const target = event.target instanceof Element ? event.target : null
    if (!target) return

    const button = target.closest(`[${COMMAND}]`)
    if (button && this.element.contains(button)) {
      if (button.disabled || button.getAttribute("aria-disabled") === "true") return
      this.#command(button)
      return
    }
    const card = target.closest(`[${CARD}]`)
    if (card && this.hasCanvasTarget && this.canvasTarget.contains(card)) this.#choose(card.getAttribute(CARD))
  }

  /**
   * A field changed: the title's field renames the page, a Properties
   * field the selected block, whose card follows at once.
   *
   * @param {CustomEvent} event
   */
  typed(event) {
    const value = String(event.detail?.value ?? "")
    if (this.hasTitleFieldTarget && this.titleFieldTarget.contains(event.target)) {
      this.#title = value
      this.#writeTitle()
      return
    }
    const field = event.target.closest?.(`[${PROP}]`)
    const block = this.#selectedBlock()
    if (!field || !block) return

    const key = field.getAttribute(PROP)
    if (block.props[key] === value) return
    block.props[key] = value
    this.#paint(block)
  }

  /**
   * Enter in a text field: in the title's, the new title is kept and focus
   * returns to it.
   *
   * @param {CustomEvent} event
   */
  entered(event) {
    if (this.hasTitleFieldTarget && this.titleFieldTarget.contains(event.target)) this.#keepTitle(true)
  }

  /**
   * keydown: Enter in the title's field goes no further, so the title it
   * hands focus back to is not pressed by the same key.
   *
   * @param {KeyboardEvent} event
   */
  key(event) {
    if (event.key === "Enter" && this.hasTitleFieldTarget && this.titleFieldTarget.contains(event.target)) event.preventDefault()
  }

  /**
   * focusout: leaving the title's field keeps the new title.
   *
   * @param {FocusEvent} event
   */
  left(event) {
    if (!this.hasTitleFieldTarget || !this.titleFieldTarget.contains(event.target)) return
    if (event.relatedTarget instanceof Node && this.titleFieldTarget.contains(event.relatedTarget)) return
    this.#keepTitle(false)
  }

  /**
   * The tab list's change: Blocks or Properties.
   *
   * @param {CustomEvent} event
   */
  switched(event) {
    if (!this.hasTabsTarget || !this.tabsTarget.contains(event.target)) return
    const value = event.detail?.value
    if (value !== "blocks" && value !== "properties") return

    this.#tab = value
    this.#renderPanes()
  }

  /**
   * The viewport control's change: the canvas takes that width.
   *
   * @param {CustomEvent} event
   */
  viewport(event) {
    const control = event.target.closest?.('[data-slot="astryx-component-segmented-control"]')
    const value = event.detail?.value
    if (!control || control.id !== `${this.idValue}-viewport` || !value || !this.hasCanvasTarget) return

    this.#write(this.canvasTarget, "data-viewport", value)
  }

  /**
   * turbo:morph-element on the block: the server's markup is back, so the
   * page starts again from the server's blocks.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target !== this.element || this.#morphQueued) return
    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      if (this.#panel?.open) this.#dialog()?.close()
      this.#putHome()
      this.#load()
    })
  }

  // --- internals ----------------------------------------------------------------

  /** The page as the server drew it: its blocks, nothing selected, the Blocks tab. */
  #load() {
    this.#blocks = structuredClone(this.blocksValue)
    this.#selected = null
    this.#bound = null
    this.#tab = "blocks"
    this.#next = this.nextValue || this.#blocks.length + 1
    this.#title = this.titleValue
    this.#render()
  }

  /** What a pressed control asks for. */
  #command(button) {
    const id = button.closest(`[${LAYER}]`)?.getAttribute(LAYER)
    switch (button.getAttribute(COMMAND)) {
      case "select": if (id) this.#choose(id); break
      case "up": if (id) this.#move(id, -1); break
      case "down": if (id) this.#move(id, 1); break
      case "delete": if (id) this.#remove(id, button); break
      case "add": this.#add(button.dataset.astryxTemplateEditorAdd); break
      case "rename": this.#rename(); break
      case "customize": this.#openDialog(); break
      case "publish": this.#toast("publish"); break
      case "preview": this.#toast("preview"); break
    }
  }

  /** A block chosen on the canvas or in Layers: selected, or cleared when it already was. */
  #choose(id) {
    if (!this.#blocks.some((block) => block.id === id)) return

    this.#selected = this.#selected === id ? null : id
    this.#showTab("properties")
    this.#render()
    // On a narrow block a press on the canvas opens its properties.
    if (this.#narrow) this.#openDialog()
  }

  /** A new block of the type, last on the page, selected. */
  #add(type) {
    if (!type || !(type in this.labelsValue)) return

    const block = { id: String(this.#next++), type, label: this.labelsValue[type], props: structuredClone(this.defaultsValue[type] ?? {}) }
    if (!this.#mount(block)) return
    this.#blocks.push(block)
    this.#selected = block.id
    this.#showTab("properties")
    this.#render()
  }

  // Clones the type's card and Layers row, with ids of their own.
  #mount(block) {
    const cardTemplate = this.cardTemplateTargets.find((template) => template.getAttribute(TYPE) === block.type)
    const card = cardTemplate?.content.querySelector(`[${CARD}]`)?.cloneNode(true)
    const row = this.hasLayerTemplateTarget ? this.layerTemplateTarget.content.querySelector(`[${TYPE}="${CSS.escape(block.type)}"]`)?.cloneNode(true) : null
    if (!card || !row || !this.hasLayersTarget || !this.hasEmptyTarget) return false

    card.setAttribute(CARD, block.id)
    row.setAttribute(LAYER, block.id)
    this.#reid(card, `${this.idValue}-b${block.id}-`)
    this.#reid(row, `${this.idValue}-l${block.id}-`)
    this.emptyTarget.before(card)
    this.layersTarget.append(row)
    return true
  }

  /**
   * Swaps the block with its neighbour. The neighbour's card and row are
   * the ones moved, so the pressed button keeps focus.
   */
  #move(id, step) {
    const index = this.#blocks.findIndex((block) => block.id === id)
    const target = index + step
    if (index < 0 || target < 0 || target >= this.#blocks.length) return

    const other = this.#blocks[target].id;
    [this.#blocks[index], this.#blocks[target]] = [this.#blocks[target], this.#blocks[index]]
    for (const [node, neighbour] of [[this.#row(id), this.#row(other)], [this.#card(id), this.#card(other)]]) {
      if (!node || !neighbour) continue
      if (step < 0) node.after(neighbour)
      else node.before(neighbour)
    }
  }

  /** The block goes from the canvas and Layers; its selection goes with it. */
  #remove(id, button) {
    const index = this.#blocks.findIndex((block) => block.id === id)
    if (index < 0) return

    const hadFocus = button.contains(document.activeElement)
    this.#blocks.splice(index, 1)
    this.#row(id)?.remove()
    this.#card(id)?.remove()
    if (this.#selected === id) this.#selected = null
    this.#render()
    // Focus moves to the row that took its place, or the one before it.
    const heir = this.#blocks[index] ?? this.#blocks[index - 1]
    if (hadFocus && heir) this.#row(heir.id)?.querySelector(ACTION)?.focus()
  }

  // Every id inside a copy takes the prefix, and so does every reference
  // to one of them, so two copies of a template never share an id.
  #reid(root, prefix) {
    const ids = new Map()
    for (const node of [root, ...root.querySelectorAll("[id]")]) {
      if (!node.id) continue
      const fresh = `${prefix}${node.id}`
      ids.set(node.id, fresh)
      node.id = fresh
    }
    if (ids.size === 0) return

    for (const node of [root, ...root.querySelectorAll("*")]) {
      for (const name of ID_REFS) {
        const value = node.getAttribute(name)
        if (!value) continue
        const next = value.split(/\s+/).map((token) => ids.get(token) ?? token).join(" ")
        if (next !== value) node.setAttribute(name, next)
      }
    }
  }

  // --- drawing ----------------------------------------------------------------

  #render() {
    for (const block of this.#blocks) {
      const on = block.id === this.#selected
      const card = this.#card(block.id)
      if (card) this.#mark(card, "data-selected", on)
      const row = this.#row(block.id)
      if (row) {
        this.#mark(row, "data-selected", on)
        const action = row.querySelector(ACTION)
        if (action) this.#mark(action, "aria-current", on)
      }
    }
    if (this.hasEmptyTarget) this.#hide(this.emptyTarget, this.#blocks.length > 0)
    this.#renderPanes()
    this.#renderForm()
  }

  #renderPanes() {
    this.paneTargets.forEach((pane) => this.#hide(pane, pane.dataset.astryxTemplateEditorTab !== this.#tab))
  }

  // Properties: the selected block's form, holding its values, or the
  // words for no selection or a type with nothing to set.
  #renderForm() {
    const block = this.#selectedBlock()
    const kind = block ? (this.formsValue[block.type] ?? "none") : "unselected"
    let shown = null
    this.formTargets.forEach((form) => {
      const on = form.dataset.astryxTemplateEditorForm === kind
      if (on) shown = form
      this.#hide(form, !on)
    })
    if (!block) {
      this.#bound = null
      return
    }
    if (this.#bound === block.id || !shown) return

    this.#bound = block.id
    shown.querySelectorAll(`[${PROP}]`).forEach((field) => {
      const value = String(block.props[field.getAttribute(PROP)] ?? "")
      const selector = field.matches(`[${SELECTOR_VALUE}]`) ? field : field.querySelector(`[${SELECTOR_VALUE}]`)
      if (selector) {
        this.#write(selector, SELECTOR_VALUE, value)
        return
      }
      const input = field.querySelector("textarea, input:not([type='hidden'])")
      if (input && input.value !== value) input.value = value
    })
  }

  // A block's card from its properties, as the original's preview draws
  // each type: its words (or the original's stand-in for an empty one),
  // the parts an empty property leaves out, and the button's look.
  #paint(block) {
    const card = this.#card(block.id)
    if (!card) return

    const props = block.props
    card.querySelectorAll(`[${TEXT}]`).forEach((node) => {
      const words = String(props[node.getAttribute(TEXT)] ?? "") || node.dataset.astryxTemplateEditorFallback || ""
      if (node.textContent !== words) node.textContent = words
    })
    card.querySelectorAll(`[${WHEN}]`).forEach((node) => this.#hide(node, !props[node.getAttribute(WHEN)]))
    card.querySelectorAll(`[${UNLESS}]`).forEach((node) => this.#hide(node, Boolean(props[node.getAttribute(UNLESS)])))
    const look = `${props.variant || "primary"}-${props.size || "md"}`
    card.querySelectorAll(`[${LOOK}]`).forEach((node) => this.#hide(node, node.getAttribute(LOOK) !== look))
    if (block.type === "text" && card.classList.contains(PADDED) !== Boolean(props.heading)) card.classList.toggle(PADDED, Boolean(props.heading))
  }

  // --- the tabs and the dialog ------------------------------------------------

  // The tab list moves its own selection: a press on the tab does it, and
  // its change shows the pane.
  #showTab(value) {
    this.#tab = value
    const tab = this.hasTabsTarget ? this.tabsTarget.querySelector(`${TAB}[data-value="${value}"]`) : null
    if (tab && !tab.hasAttribute("data-selected")) tab.click()
    this.#renderPanes()
  }

  /** The tabs move into the Customize dialog, which opens with focus on its close button. */
  #openDialog() {
    const dialog = this.#dialog()
    if (!dialog || !this.#panel || !this.hasEditingTarget || !this.hasDialogBodyTarget) return

    if (this.editingTarget.parentElement !== this.dialogBodyTarget) this.dialogBodyTarget.append(this.editingTarget)
    if (this.#panel.open) return
    dialog.open()
    this.#panel.querySelector('[data-slot="dialog-close"]')?.focus()
  }

  /** The dialog closed: the tabs go back to the panel. */
  #closed() {
    this.#putHome()
  }

  #putHome() {
    if (!this.hasEditingTarget || !this.hasHomeTarget) return
    if (this.editingTarget.parentElement !== this.homeTarget) this.homeTarget.append(this.editingTarget)
  }

  /** The panel is a header on a narrow block (the stylesheet's container query). */
  #isNarrow() {
    return this.hasHomeTarget && getComputedStyle(this.homeTarget).display === "none"
  }

  /** The block's width crossed 768px: widening closes the dialog. */
  #resized() {
    const narrow = this.#isNarrow()
    if (narrow === this.#narrow) return

    this.#narrow = narrow
    if (!narrow && this.#panel?.open) this.#dialog()?.close()
  }

  #dialog() {
    return this.hasDialogTarget ? this.application.getControllerForElementAndIdentifier(this.dialogTarget, DIALOG) : null
  }

  // --- the title ------------------------------------------------------------------

  /** The title becomes its field, focused. */
  #rename() {
    if (!this.hasTitleFieldTarget || !this.hasHeadingTarget) return
    const input = this.titleFieldTarget.querySelector("input")
    if (!input) return

    this.#titleBefore = this.#title
    if (input.value !== this.#title) input.value = this.#title
    this.#hide(this.headingTarget, true)
    this.#hide(this.titleFieldTarget, false)
    input.focus()
  }

  /** The field becomes the title again, keeping what was typed (an empty title keeps the one before). */
  #keepTitle(refocus) {
    if (!this.hasTitleFieldTarget || !this.hasHeadingTarget || this.titleFieldTarget.hidden) return

    if (!this.#title.trim()) this.#title = this.#titleBefore
    this.#writeTitle()
    this.#hide(this.titleFieldTarget, true)
    this.#hide(this.headingTarget, false)
    if (refocus) this.headingTarget.querySelector(`[${COMMAND}="rename"]`)?.focus()
  }

  #writeTitle() {
    if (this.hasTitleTextTarget && this.titleTextTarget.textContent !== this.#title) this.titleTextTarget.textContent = this.#title
  }

  // --- helpers ----------------------------------------------------------------

  #selectedBlock() {
    return this.#blocks.find((block) => block.id === this.#selected) ?? null
  }

  #card(id) {
    return this.hasCanvasTarget ? this.canvasTarget.querySelector(`[${CARD}="${CSS.escape(id)}"]`) : null
  }

  #row(id) {
    return this.hasLayersTarget ? this.layersTarget.querySelector(`[${LAYER}="${CSS.escape(id)}"]`) : null
  }

  // A state the server writes as "true" and leaves out otherwise.
  #mark(node, name, on) {
    if (on) this.#write(node, name, "true")
    else if (node.hasAttribute(name)) node.removeAttribute(name)
  }

  #hide(node, hidden) {
    if (node.hidden !== hidden) node.hidden = hidden
  }

  #write(node, name, value) {
    if (node.getAttribute(name) !== value) node.setAttribute(name, value)
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does. Publish names the page's title.
  #toast(key) {
    const template = document.getElementById(`${this.idValue}-toast-${key}`)
    if (!template) return
    template.content.querySelectorAll("[data-astryx-template-editor-toast-title]").forEach((node) => {
      if (node.textContent !== this.#title) node.textContent = this.#title
    })
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-editor-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }
}
