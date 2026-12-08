// Draws a Mermaid diagram in the browser. The server renders a skeleton,
// which the item's CSS shows while the root's data-state is pending, and
// the source in the fallback panel, which it shows once the state is error
// (or in a browser without scripts). This controller loads the library (one
// dynamic import per library address), renders the SVG in the theme's colours,
// moves the SVG's <style> into a constructed stylesheet scoped to diagrams
// and its style="" attributes into the CSSOM (so a Content Security Policy
// without 'unsafe-inline' still draws it), and swaps it in. Source that does
// not parse, a flowchart cut off mid-edge, or a library that will not load
// leaves the source with "diagram could not be rendered".
//
// The maximize button opens a full-screen modal dialog: drag pans, the wheel
// and the toolbar zoom between 0.5 and 4, Escape or Close shuts it and
// focus returns to the button. A Turbo morph puts the server's fallback
// back, so the diagram is drawn again on turbo:morph-element, and again
// whenever the code value changes.
//
// Adapted from assistant-ui's elements-mermaid-diagram (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const MIN_SCALE = 0.5
const MAX_SCALE = 4
const SCOPE = "[data-assistant-ui-elements-mermaid-diagram-svg]"
const COLORS = {
  bg: "var(--background)",
  fg: "var(--foreground)",
  muted: "var(--muted-foreground)",
  border: "var(--border)",
  accent: "var(--foreground)",
  transparent: true
}

const DANGLING_LINK = /(?:--|==|-\.|~~)[-.=~]*[>ox]?\s*(?:\|[^|]*\|)?$/
const CSS_IMPORT = /@import\s*(?:url\(\s*(?:"[^"]*"|'[^']*'|[^)]*)\s*\)|"[^"]*"|'[^']*')[^;]*(?:;|$)/g
const SVG_STYLE = /<style\b[^>]*>([\s\S]*?)<\/style>/

const mermaidLibraries = new Map()

// One import per address; a failure is forgotten so the next diagram retries.
function loadMermaid(address) {
  if (!mermaidLibraries.has(address)) {
    const promise = import(/* @vite-ignore */ address)
      .then((module) => {
        const render = module.renderMermaidSVG || module.default?.renderMermaidSVG
        if (typeof render !== "function") throw new Error("beautiful-mermaid has no renderMermaidSVG")
        return render
      })
      .catch((error) => {
        mermaidLibraries.delete(address)
        throw error
      })
    mermaidLibraries.set(address, promise)
  }
  return mermaidLibraries.get(address)
}

// An empty SVG, or a flowchart whose last edge has no target yet.
function isIncompleteDiagram(code, svg) {
  if (/^<svg\b[^>]*\swidth="0"/.test(svg)) return true
  const lines = code.split("\n").map((line) => line.trim()).filter((line) => line && !line.startsWith("%%"))
  return /^(?:graph|flowchart)\b/i.test(lines[0] ?? "") && lines.slice(1).some((line) => DANGLING_LINK.test(line))
}

// The SVG's markup without <style> blocks or style="" (kept as data
// attributes), and the CSS those blocks held, @imports dropped.
function splitSvgStyles(svg) {
  let css = ""
  let markup = svg
  // Removing one <style> can splice the text around it into another, so
  // each pass takes the first block and rescans.
  for (let match = SVG_STYLE.exec(markup); match; match = SVG_STYLE.exec(markup)) {
    css += match[1]
    markup = markup.slice(0, match.index) + markup.slice(match.index + match[0].length)
  }
  return {
    markup: markup.replace(/(<[^>]*?)\sstyle="([^"]*)"/g, '$1 data-aui-style="$2"'),
    css: css.replace(CSS_IMPORT, "").trim()
  }
}

// One constructed sheet per root and CSS text, counted, its rules scoped to
// diagrams; the returned function releases this diagram's hold on it.
const adoptedStyles = new WeakMap()

function adoptStyles(root, css) {
  const sheets = adoptedStyles.get(root) ?? new Map()
  adoptedStyles.set(root, sheets)
  let entry = sheets.get(css)
  if (!entry) {
    const sheet = new CSSStyleSheet()
    sheet.replaceSync(css)
    for (const rule of sheet.cssRules) {
      if (rule instanceof CSSStyleRule) rule.selectorText = `:where(${SCOPE}) :is(${rule.selectorText})`
    }
    root.adoptedStyleSheets = [...root.adoptedStyleSheets, sheet]
    entry = { sheet, count: 0 }
    sheets.set(css, entry)
  }
  entry.count++
  let released = false
  return () => {
    if (released) return
    released = true
    if (--entry.count > 0) return
    root.adoptedStyleSheets = root.adoptedStyleSheets.filter((s) => s !== entry.sheet)
    sheets.delete(css)
  }
}

function supportsAdoptedStyles() {
  return typeof CSSStyleSheet === "function" && "replaceSync" in CSSStyleSheet.prototype && "adoptedStyleSheets" in document
}

// The zoomed copy's ids, and every reference to them, get a suffix so the
// two copies of one diagram never share an id.
function zoomCopy(svg) {
  return svg
    .replace(/id="([^"]+)"/g, 'id="$1-zoom"')
    .replace(/url\(#([^)]+)\)/g, "url(#$1-zoom)")
    .replace(/(href|xlink:href)="#([^"]+)"/g, '$1="#$2-zoom"')
}

export default class extends Controller {
  static targets = ["fallback", "message", "diagram", "trigger", "overlay", "viewport", "zoomContent", "close"]
  static values = { code: String, streaming: Boolean, library: String }

  connect() {
    this.releases = []
    this.view = { x: 0, y: 0, scale: 1 }
    this.renderToken = 0

    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#draw()
      })
    }
    // An open overlay survives a morph; everything else is drawn again.
    this.keepOverlay = (event) => {
      if (this.hasOverlayTarget && this.overlayTarget.open && (event.target === this.overlayTarget || this.overlayTarget.contains(event.target))) {
        event.preventDefault()
      }
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.element.addEventListener("turbo:before-morph-element", this.keepOverlay)

    this.#bindViewport()
    this.#draw()
  }

  disconnect() {
    this.renderToken++
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.element.removeEventListener("turbo:before-morph-element", this.keepOverlay)
    this.#unbindViewport()
    this.#releaseStyles()
    if (this.hasOverlayTarget && this.overlayTarget.open) this.#shut(false)
  }

  codeValueChanged(code, previous) {
    if (previous !== undefined && code !== previous && this.releases) this.#draw()
  }

  streamingValueChanged(streaming, previous) {
    if (previous !== undefined && streaming !== previous && this.releases) this.#draw()
  }

  open() {
    if (!this.hasOverlayTarget || !this.svg) return
    this.#setView({ x: 0, y: 0, scale: 1 })
    this.bodyOverflow = document.body.style.overflow
    document.body.style.overflow = "hidden"
    this.overlayTarget.showModal()
    if (this.hasCloseTarget) this.closeTarget.focus()
  }

  close() {
    this.#shut(true)
  }

  // Escape: the dialog's own cancel, closed the same way as the button.
  cancel(event) {
    event.preventDefault()
    this.#shut(true)
  }

  zoomIn() {
    this.#zoomBy(1.25)
  }

  zoomOut() {
    this.#zoomBy(0.8)
  }

  reset() {
    this.#setView({ x: 0, y: 0, scale: 1 })
  }

  async #draw() {
    const token = ++this.renderToken
    this.#releaseStyles()
    if (this.streamingValue || !this.hasFallbackTarget) return

    const code = this.codeValue
    let svg
    try {
      const render = await loadMermaid(this.libraryValue)
      if (token !== this.renderToken) return
      svg = render(code, COLORS)
      if (isIncompleteDiagram(code, svg)) throw new Error("Incomplete mermaid diagram")
    } catch (error) {
      if (token !== this.renderToken) return
      this.#fail(error)
      return
    }
    this.#show(svg)
  }

  #show(svg) {
    this.svg = svg
    this.#mountSvg(this.diagramTarget, svg)
    if (this.hasZoomContentTarget) this.#mountSvg(this.zoomContentTarget, zoomCopy(svg))
    this.diagramTarget.hidden = false
    this.fallbackTarget.hidden = true
    if (this.hasTriggerTarget) this.triggerTarget.hidden = false
    this.element.dataset.state = "rendered"
  }

  #fail(error) {
    this.svg = null
    this.diagramTarget.hidden = true
    this.diagramTarget.replaceChildren()
    if (this.hasZoomContentTarget) this.zoomContentTarget.replaceChildren()
    if (this.hasTriggerTarget) this.triggerTarget.hidden = true
    this.fallbackTarget.hidden = false
    if (this.hasMessageTarget) this.messageTarget.hidden = false
    this.element.dataset.state = "error"
    this.dispatch("error", { detail: { error } })
  }

  // Without constructable stylesheets the SVG goes in as it came, its own
  // <style> included.
  #mountSvg(container, svg) {
    container.setAttribute("data-assistant-ui-elements-mermaid-diagram-svg", "")
    if (!supportsAdoptedStyles()) {
      container.innerHTML = svg
      return
    }
    const { markup, css } = splitSvgStyles(svg)
    container.innerHTML = markup
    for (const el of container.querySelectorAll("[data-aui-style]")) {
      for (const declaration of (el.dataset.auiStyle ?? "").split(";")) {
        const colon = declaration.indexOf(":")
        if (colon <= 0) continue
        el.style.setProperty(declaration.slice(0, colon).trim(), declaration.slice(colon + 1).trim())
      }
    }
    if (!css) return
    const root = container.getRootNode()
    const styleRoot = root instanceof ShadowRoot ? root : container.ownerDocument
    if (!("adoptedStyleSheets" in styleRoot)) return
    this.releases.push(adoptStyles(styleRoot, css))
  }

  #releaseStyles() {
    for (const release of this.releases ?? []) release()
    this.releases = []
  }

  #shut(returnFocus) {
    if (!this.hasOverlayTarget) return
    if (this.overlayTarget.open) this.overlayTarget.close()
    document.body.style.overflow = this.bodyOverflow ?? ""
    this.drag = null
    this.#setView({ x: 0, y: 0, scale: 1 })
    if (returnFocus && this.hasTriggerTarget) this.triggerTarget.focus()
  }

  #setView(view) {
    this.view = view
    if (!this.hasZoomContentTarget) return
    this.zoomContentTarget.style.transform = `translate(${view.x}px, ${view.y}px) scale(${view.scale})`
  }

  // Zooms about a point in the viewport (its centre by default), so that
  // point stays put.
  #zoomBy(factor, cx, cy) {
    const t = this.view
    const scale = Math.min(MAX_SCALE, Math.max(MIN_SCALE, t.scale * factor))
    const ratio = scale / t.scale
    if (cx === undefined || cy === undefined) {
      cx = (this.hasViewportTarget ? this.viewportTarget.clientWidth : 0) / 2
      cy = (this.hasViewportTarget ? this.viewportTarget.clientHeight : 0) / 2
    }
    this.#setView({ scale, x: cx - (cx - t.x) * ratio, y: cy - (cy - t.y) * ratio })
  }

  #bindViewport() {
    if (!this.hasViewportTarget) return
    const viewport = (this.boundViewport = this.viewportTarget)
    this.onWheel = (event) => {
      const rect = viewport.getBoundingClientRect()
      this.#zoomBy(Math.exp(-event.deltaY * 0.0015), event.clientX - rect.left, event.clientY - rect.top)
    }
    this.onPointerDown = (event) => {
      if (event.button !== 0) return
      try {
        viewport.setPointerCapture(event.pointerId)
      } catch {
        // A pointer that is already gone cannot be captured; the drag still works while it stays over the viewport.
      }
      this.drag = { id: event.pointerId, startX: event.clientX, startY: event.clientY, originX: this.view.x, originY: this.view.y }
    }
    this.onPointerMove = (event) => {
      const d = this.drag
      if (!d || d.id !== event.pointerId) return
      this.#setView({ ...this.view, x: d.originX + event.clientX - d.startX, y: d.originY + event.clientY - d.startY })
    }
    this.onPointerUp = (event) => {
      if (!this.drag || this.drag.id !== event.pointerId) return
      this.drag = null
      if (viewport.hasPointerCapture?.(event.pointerId)) viewport.releasePointerCapture(event.pointerId)
    }
    viewport.addEventListener("wheel", this.onWheel, { passive: true })
    viewport.addEventListener("pointerdown", this.onPointerDown)
    viewport.addEventListener("pointermove", this.onPointerMove)
    viewport.addEventListener("pointerup", this.onPointerUp)
    viewport.addEventListener("pointercancel", this.onPointerUp)
  }

  #unbindViewport() {
    const viewport = this.boundViewport
    if (!viewport) return
    viewport.removeEventListener("wheel", this.onWheel)
    viewport.removeEventListener("pointerdown", this.onPointerDown)
    viewport.removeEventListener("pointermove", this.onPointerMove)
    viewport.removeEventListener("pointerup", this.onPointerUp)
    viewport.removeEventListener("pointercancel", this.onPointerUp)
    this.boundViewport = null
  }
}
