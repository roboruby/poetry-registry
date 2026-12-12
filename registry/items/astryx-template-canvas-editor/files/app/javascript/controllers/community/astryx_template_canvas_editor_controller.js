// The canvas editor block's browser work, nothing the server owns. The
// server renders every document tab, every layer's inspector and the
// artboard at rest; this controller only moves between them:
//
// - a layer row selects its layer: the row's selected state, that
//   layer's inspector, the panel's name and the menu's "Delete" and
//   "Lock" rows follow it;
// - the zoom (the tool bar's selector and the menu's Zoom rows, one
//   value) rescales the artboard, and when the canvas is too narrow for
//   the zoom it opens at, the largest step that fits is taken once, as
//   the original measures the canvas when it attaches;
// - document tabs switch, close (the neighbour takes over) and are added;
// - Layers and Library switch the rail's list; a row's lock toggles;
// - the View rows show and hide the rail, the inspector and the tools,
//   and Appearance sets the dark scheme on the block;
// - the inspector's text fields restyle the text layer they belong to,
//   and the filter fields the photo; Clear empties a style slot;
// - the demo buttons show their toasts, one of each at a time.
//
// Adapted from Astryx's template-canvas-editor (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const SCOPE = "astryx-template-canvas-editor"
const FRAME_WIDTH = 1080
const TOAST = "poetry--core--toast"
const NUMBER = "community--astryx-component-number-input"
const SELECTOR_VALUE = "data-community--astryx-component-selector-value-value"
const PROP = "data-astryx-template-canvas-editor-prop"
const FILTER = "data-astryx-template-canvas-editor-filter"
const HEX = /^#?[\da-f]{6}$/i
const FILTER_CSS = [
  ["blur", "blur", 0, "px"], ["brightness", "brightness", 100, "%"], ["contrast", "contrast", 100, "%"],
  ["grayscale", "grayscale", 0, "%"], ["hue", "hue-rotate", 0, "deg"], ["invert", "invert", 0, "%"],
  ["opacity", "opacity", 100, "%"], ["saturate", "saturate", 100, "%"], ["sepia", "sepia", 0, "%"]
]
const CHROME = ["rail", "inspector", "tools"]
const SLOTS = ["color", "border", "shadow", "fill", "text_shadow"]

export default class extends Controller {
  static targets = ["tabs", "tabTemplate", "layers", "library", "canvas", "zoom", "inspector", "properties"]
  static values = {
    id: String,
    zoom: String,
    zooms: Array,
    selected: String,
    names: Object,
    filters: Object
  }

  connect() {
    this.untitled = 1
    this.filterState = { ...this.filtersValue }
    this.#fitZoom()
    // A popover's colour field reports from body while its panel is open.
    this.onPopoverField = (event) => {
      if (this.element.contains(event.target)) return
      const field = event.target.closest?.("[data-astryx-template-canvas-editor-hex]")
      if (field && field.id.startsWith(`${this.idValue}-`)) this.typed(event)
    }
    document.addEventListener("community--astryx-component-text-input:change", this.onPopoverField)
  }

  disconnect() {
    document.removeEventListener("community--astryx-component-text-input:change", this.onPopoverField)
  }

  // --- the layers -----------------------------------------------------------

  /** A layer row was pressed: its layer is selected. */
  selectLayer(event) {
    const layer = event.detail?.id
    if (!layer || !(layer in this.namesValue)) return

    this.selectedValue = layer
    const tree = event.target.closest('[role="tree"]')
    tree?.querySelectorAll('[role="treeitem"]').forEach((item) => {
      const on = item.dataset.treeId === layer
      this.#mark(item, "aria-selected", on)
      const row = item.querySelector('[data-slot="astryx-component-tree-list-row"]')
      if (row && row.closest('[role="treeitem"]') === item) this.#mark(row, "data-selected", on)
    })
  }

  /** The selected layer shows its inspector, and the menu names it. */
  selectedValueChanged(layer) {
    const name = this.namesValue[layer]
    if (!name) return

    this.propertiesTargets.forEach((panel) => {
      const hidden = panel.dataset.astryxTemplateCanvasEditorLayer !== layer
      if (panel.hidden !== hidden) panel.hidden = hidden
    })
    if (this.hasInspectorTarget) this.#write(this.inspectorTarget, "aria-label", `${name} properties`)
    for (const key of ["delete-name", "lock-name"]) {
      const span = document.getElementById(`${this.idValue}-${key}`)
      if (span && span.textContent !== name) span.textContent = name
    }
    this.#showLock(layer)
  }

  /** A row's lock: the layer locks or unlocks. */
  toggleLock(event) {
    const button = event.currentTarget
    this.#setLock(button.dataset.astryxTemplateCanvasEditorLayer, !button.hasAttribute("data-locked"))
  }

  // --- the menus ------------------------------------------------------------

  /** A checkbox or radio row of the block's menus changed. */
  menuChange(event) {
    const { kind, value, checked } = event.detail ?? {}
    if (kind === "checkbox" && CHROME.includes(value)) {
      this.#write(this.element, `data-${value}`, checked ? "shown" : "hidden")
    } else if (kind === "checkbox" && value === "lock") {
      this.#setLock(this.selectedValue, checked)
    } else if (kind === "radio" && this.zoomsValue.includes(value)) {
      this.#setZoom(value)
    } else if (kind === "radio" && ["light", "dark", "system"].includes(value)) {
      this.#write(this.element, "data-appearance", value)
      this.element.classList.toggle("dark", value === "dark")
    }
  }

  // --- the zoom -------------------------------------------------------------

  /** A selector of the block chose: the zoom, or an inspector field. */
  selected(event) {
    if (this.hasZoomTarget && this.zoomTarget.contains(event.target)) this.#setZoom(event.detail?.value)
  }

  zoomValueChanged(value) {
    const scale = Number(value)
    if (!(scale > 0)) return

    if (this.element.style.getPropertyValue(`--${SCOPE}-scale`) !== String(scale)) this.element.style.setProperty(`--${SCOPE}-scale`, String(scale))
    // The menu's radio rows and the tool bar's selector hold the same value.
    const radios = document.getElementById(`${this.idValue}-zoom-radios`)
    radios?.querySelectorAll('[role="menuitemradio"]').forEach((radio) => {
      const on = radio.dataset.value === value
      if (radio.getAttribute("aria-checked") !== String(on)) {
        radio.setAttribute("aria-checked", String(on))
        radio.toggleAttribute("data-checked", on)
        radio.toggleAttribute("data-unchecked", !on)
      }
    })
    if (radios && radios.getAttribute("data-value") !== value) radios.setAttribute("data-value", value)
    // The tool bar's selector takes the zoom as its value from outside: its
    // trigger and chosen row follow with the list shut, and it dispatches
    // nothing back.
    if (this.hasZoomTarget) this.#write(this.zoomTarget, SELECTOR_VALUE, value)
  }

  #setZoom(value) {
    if (value && this.zoomsValue.includes(value) && value !== this.zoomValue) this.zoomValue = value
  }

  // When the zoom the block opens at is wider than the canvas, the
  // largest step whose artboard fits is taken, once.
  #fitZoom() {
    if (!this.hasCanvasTarget) return

    const canvas = this.canvasTarget
    if (canvas.clientWidth <= 0) return

    const style = getComputedStyle(canvas)
    const room = canvas.clientWidth - parseFloat(style.paddingInlineStart) - parseFloat(style.paddingInlineEnd)
    if (FRAME_WIDTH * Number(this.zoomValue) <= room) return

    const fitting = this.zoomsValue.filter((value) => FRAME_WIDTH * Number(value) <= room)
    this.zoomValue = fitting.at(-1) ?? this.zoomsValue[0]
  }

  // --- the documents --------------------------------------------------------

  /** A tab's button: its document opens. */
  selectTab(event) {
    const tab = event.currentTarget.closest(`.${SCOPE}-tab`)
    if (tab) this.#activate(tab)
  }

  /** A tab's close: it goes, and the neighbour takes over if it was open. */
  closeTab(event) {
    const tab = event.currentTarget.closest(`.${SCOPE}-tab`)
    if (!tab) return

    const tabs = this.#tabs()
    const index = tabs.indexOf(tab)
    const wasActive = tab.hasAttribute("data-selected")
    const rule = tab.previousElementSibling?.matches(`.${SCOPE}-tab-rule`)
      ? tab.previousElementSibling
      : tab.nextElementSibling?.matches(`.${SCOPE}-tab-rule`) ? tab.nextElementSibling : null
    rule?.remove()
    tab.remove()
    if (!wasActive) return

    const rest = this.#tabs()
    const neighbour = rest[index] ?? rest[index - 1]
    if (neighbour) {
      this.#activate(neighbour)
      neighbour.querySelector("button")?.focus()
    }
  }

  /** The plus button: an untitled document opens at the end of the strip. */
  addTab() {
    if (!this.hasTabTemplateTarget || !this.hasTabsTarget) return

    this.untitled += 1
    const name = `Untitled ${this.untitled}`
    const copy = this.tabTemplateTarget.content.cloneNode(true)
    const tab = copy.querySelector(`.${SCOPE}-tab`)
    if (!tab) return

    tab.dataset.astryxTemplateCanvasEditorDocument = `untitled-${this.untitled}`
    const label = tab.querySelector('[data-slot="astryx-component-item-label"]') ?? tab.querySelector('[data-slot="item-title"]')
    if (label) label.textContent = name
    const close = tab.querySelector(`.${SCOPE}-tab-close`)
    if (close) close.setAttribute("aria-label", `Close ${name}`)
    copy.querySelectorAll("[id]").forEach((node) => { node.id = `${node.id}-${this.untitled}` })
    // The first tab of an empty strip has no rule before it.
    if (this.#tabs().length === 0) copy.querySelector(`.${SCOPE}-tab-rule`)?.remove()
    this.tabsTarget.append(copy)
    this.#activate(tab)
    tab.scrollIntoView({ block: "nearest", inline: "nearest" })
  }

  #tabs() {
    return this.hasTabsTarget ? [...this.tabsTarget.querySelectorAll(`.${SCOPE}-tab`)] : []
  }

  #activate(tab) {
    for (const each of this.#tabs()) {
      const on = each === tab
      this.#mark(each, "data-selected", on)
      const button = each.querySelector('button[data-slot="astryx-component-item-action"], [data-slot="astryx-component-item-action"]') ??
        each.querySelector("button:not(.astryx-template-canvas-editor-tab-close)")
      if (button) {
        if (on) this.#write(button, "aria-current", "true")
        else if (button.hasAttribute("aria-current")) button.removeAttribute("aria-current")
      }
    }
  }

  // --- the rail -------------------------------------------------------------

  /** A segmented control of the block: Layers and Library, or a text field. */
  toggled(event) {
    const control = event.target.closest?.("[data-astryx-template-canvas-editor-panel]")
    const value = event.detail?.value
    if (control) {
      if (!value) return
      if (this.hasLayersTarget && this.layersTarget.hidden !== (value !== "layers")) this.layersTarget.hidden = value !== "layers"
      if (this.hasLibraryTarget && this.libraryTarget.hidden !== (value !== "library")) this.libraryTarget.hidden = value !== "library"
      return
    }
    const field = event.target.closest?.(`[${PROP}]`)
    if (field && value) this.#restyle(field, field.getAttribute(PROP), value)
  }

  // --- the inspector --------------------------------------------------------

  /** A number field committed: a text layer's size, line, spacing or stroke, or a filter. */
  numbered(event) {
    const filter = event.target.closest?.(`[${FILTER}]`)
    if (filter) {
      this.#filter(filter.getAttribute(FILTER), event.detail?.value ?? 0, filter)
      return
    }
    const field = event.target.closest?.(`[${PROP}]`)
    if (field) this.#restyle(field, field.getAttribute(PROP), event.detail?.value)
  }

  /** A text field or the content area changed. */
  typed(event) {
    const field = event.target.closest?.(`[${PROP}]`)
    if (!field) return
    const key = field.getAttribute(PROP)
    const value = event.detail?.value ?? event.target.value
    if (key === "content" && event.type === "input") {
      this.#restyle(field, key, value)
    } else if (event.type !== "input" && SLOTS.includes(key)) {
      this.#paintSlot(this.#layerOf(field), key, value)
    }
  }

  /** A filter's rail moved: its number and the photo follow. */
  slid(event) {
    const filter = event.target.closest?.(`[${FILTER}]`)
    const value = event.detail?.value?.[0]
    if (filter && value !== undefined) this.#filter(filter.getAttribute(FILTER), value, filter)
  }

  /** The rotate buttons turn the layer by a quarter. */
  rotate(event) {
    const panel = event.currentTarget.closest('[data-astryx-template-canvas-editor-layer]')
    const field = panel?.querySelector(`[${PROP}="rotation"]`)
    if (!field) return
    const current = Number(field.querySelector("input[role='spinbutton']")?.value) || 0
    const turn = Number(event.currentTarget.dataset.astryxTemplateCanvasEditorTurn) || 0
    field.setAttribute(`data-${NUMBER}-number-value`, String((current + turn) % 360))
  }

  /** Clear: the slot empties and its clear goes quiet. */
  clear(event) {
    const button = event.currentTarget
    const key = button.dataset.astryxTemplateCanvasEditorClears
    const panel = button.closest('[data-astryx-template-canvas-editor-layer]')
    if (!panel || !key) return

    if (key === "stroke") {
      const field = panel.querySelector(`[${PROP}="stroke"]`)
      field?.setAttribute(`data-${NUMBER}-number-value`, "0")
      return
    }
    this.#paintSlot(panel.dataset.astryxTemplateCanvasEditorLayer, key, "")
  }

  /** The thumbnail opens the file picker. */
  pickImage(event) {
    event.target.closest('[data-astryx-template-canvas-editor-layer]')?.querySelector('input[type="file"]')?.click()
  }

  /** A chosen file names itself in the source field; nothing is uploaded. */
  replaceImage(event) {
    const file = event.target.files?.[0]
    if (!file) return
    const panel = event.target.closest('[data-astryx-template-canvas-editor-layer]')
    const source = panel?.querySelector('input[type="text"][readonly]')
    if (source) source.value = file.name
  }

// --- the buttons in tooltips ----------------------------------------------

/**
 * click on the block: a button in a tooltip names its command in a data
 * attribute, since a data-action there would replace the tooltip's own.
 */
command(event) {
  const button = event.target.closest?.("[data-astryx-template-canvas-editor-command]")
  if (!button || !this.element.contains(button) || button.disabled || button.getAttribute("aria-disabled") === "true") return

  const press = { currentTarget: button, target: button }
  switch (button.dataset.astryxTemplateCanvasEditorCommand) {
    case "toast": this.toast(press); break
    case "rotate": this.rotate(press); break
    case "clear": this.clear(press); break
    case "addTab": this.addTab(); break
  }
}

  // --- the demo actions -----------------------------------------------------

  /** A demo button: its toast. */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplateCanvasEditorToast
    if (key) this.#toast(key)
  }

  // --- internals ------------------------------------------------------------

  // A text layer's field: the artboard's copy of that layer follows.
  #restyle(field, key, value) {
    const layer = field.closest('[data-astryx-template-canvas-editor-layer]')?.dataset.astryxTemplateCanvasEditorLayer
    const node = layer && document.getElementById(`${this.idValue}-layer-${layer}`)
    if (!node) return

    const number = Number(value) || 0
    switch (key) {
      case "size": this.#property(node, "size", `${number}px`); break
      case "line": this.#property(node, "line", `${number}%`); break
      case "tracking": this.#property(node, "tracking", `${number / 100}em`); break
      case "stroke": {
        this.#property(node, "stroke", `${number}px`)
        const clear = field.closest('[data-astryx-template-canvas-editor-layer]')?.querySelector('[data-astryx-template-canvas-editor-clears="stroke"]')
        if (clear && clear.disabled !== !number) clear.disabled = !number
        break
      }
      case "content": if (node.textContent !== value) node.textContent = value; break
      case "align_x": this.#write(node, "data-align", value); break
      case "align_y": {
        // Both text layers share one column, and the headline speaks for it.
        const column = document.getElementById(`${this.idValue}-text-layers`)
        if (layer === "headline" && column) this.#write(column, "data-align-y", value)
        break
      }
      case "italic": this.#write(node, "data-slant", value); break
      case "decoration": this.#write(node, "data-decoration", value); break
      case "transform": this.#write(node, "data-case", value); break
    }
  }

  // A colour slot: its two fields, its swatch and its clear agree, and a
  // text colour repaints its layer.
  #paintSlot(layer, key, value) {
    const panel = this.#panel(layer)
    if (!panel) return
    const base = `${this.idValue}-${layer}-${key.replaceAll("_", "-")}`
    const text = String(value ?? "").trim()
    const color = HEX.test(text) ? (text.startsWith("#") ? text : `#${text}`) : null
  
    for (const input of [document.getElementById(base), document.getElementById(`${base}-hex`)]) {
      if (input && input !== document.activeElement && input.value !== text) input.value = text
    }
    const swatch = this.element.querySelector(`[data-astryx-template-canvas-editor-swatch="${CSS.escape(base)}"]`)
    if (swatch && (color || text === "")) {
      this.#flag(swatch, "data-filled", Boolean(color))
      if (color) swatch.style.setProperty(`--${SCOPE}-swatch`, color)
      this.#write(swatch, "aria-label", `${swatch.dataset.astryxTemplateCanvasEditorName}, ${color ?? "not set"}`)
    }
    const clear = panel.querySelector(`[data-astryx-template-canvas-editor-clears="${key}"]`)
    if (clear && clear.disabled !== (text === "")) clear.disabled = text === ""
    if (key === "color" && color) {
      const node = document.getElementById(`${this.idValue}-layer-${layer}`)
      if (node) this.#property(node, "color", color)
    }
  }
  
  #panel(layer) {
    return this.propertiesTargets.find((panel) => panel.dataset.astryxTemplateCanvasEditorLayer === layer)
  }
  
  // The layer a field edits: its inspector's, or the one a popover's
  // field names (Poetry moves an open popover's panel to body).
  #layerOf(node) {
    return node.closest?.("[data-astryx-template-canvas-editor-for]")?.dataset.astryxTemplateCanvasEditorFor ??
      node.closest?.("[data-astryx-template-canvas-editor-layer]")?.dataset.astryxTemplateCanvasEditorLayer
  }
  
  // A filter's value: its rail and its number agree, and the photo's
  // filter lists only the ones off their neutral point.
  #filter(key, value, source) {
    const number = Number(value) || 0
    this.filterState[key] = number
    const panel = source.closest('[data-astryx-template-canvas-editor-layer]')
    panel?.querySelectorAll(`[${FILTER}="${key}"]`).forEach((field) => {
      if (field === source) return
      if (field.matches(`[data-controller~="${NUMBER}"]`)) {
        if (Number(field.getAttribute(`data-${NUMBER}-number-value`)) !== number) field.setAttribute(`data-${NUMBER}-number-value`, String(number))
      } else {
        const slider = field.matches('[data-controller~="poetry--core--slider"]') ? field : field.querySelector('[data-controller~="poetry--core--slider"]')
        const current = slider?.getAttribute("data-poetry--core--slider-value-value")
        if (slider && current !== JSON.stringify([number])) slider.setAttribute("data-poetry--core--slider-value-value", JSON.stringify([number]))
      }
    })
    const css = FILTER_CSS.filter(([name, , neutral]) => (this.filterState[name] ?? neutral) !== neutral)
      .map(([name, fn, , unit]) => `${fn}(${this.filterState[name]}${unit})`).join(" ")
    const photo = document.getElementById(`${this.idValue}-layer-photo`)
    if (photo && photo.style.filter !== (css || "")) photo.style.filter = css
  }

  #setLock(layer, locked) {
    const name = this.namesValue[layer]
    if (!name) return
    const button = this.element.querySelector(`.${SCOPE}-lock[data-astryx-template-canvas-editor-layer="${CSS.escape(layer)}"]`)
    if (button) {
      this.#flag(button, "data-locked", locked)
      this.#write(button, "aria-label", `${locked ? "Unlock" : "Lock"} ${name}`)
    }
    if (layer === this.selectedValue) this.#showLock(layer)
  }

  // The menu's lock row tells the selected layer's lock.
  #showLock(layer) {
    const row = document.getElementById(`${this.idValue}-lock-row`)
    const button = this.element.querySelector(`.${SCOPE}-lock[data-astryx-template-canvas-editor-layer="${CSS.escape(layer)}"]`)
    if (!row || !button) return
    const locked = button.hasAttribute("data-locked")
    if (row.getAttribute("aria-checked") !== String(locked)) {
      row.setAttribute("aria-checked", String(locked))
      row.toggleAttribute("data-checked", locked)
      row.toggleAttribute("data-unchecked", !locked)
    }
  }

  #property(node, name, value) {
    if (node.style.getPropertyValue(`--${SCOPE}-${name}`) !== value) node.style.setProperty(`--${SCOPE}-${name}`, value)
  }

  // A state the server writes as "true" and leaves out otherwise.
  #mark(node, name, on) {
    if (on) this.#write(node, name, "true")
    else if (node.hasAttribute(name)) node.removeAttribute(name)
  }

  #flag(node, name, on) {
    if (node.hasAttribute(name) !== on) node.toggleAttribute(name, on)
  }

  #write(node, name, value) {
    if (node.getAttribute(name) !== value) node.setAttribute(name, value)
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-canvas-editor-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", {
      detail: { template: `${this.idValue}-toast-${key.replaceAll("_", "-")}`, toaster: null }
    }))
  }
}
