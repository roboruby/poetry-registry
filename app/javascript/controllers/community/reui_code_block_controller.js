// Code block: the server renders every line, its state, the folds and the
// selection; this controller only changes what a person does after load.
//
// - Copy writes the code (each line's text, or the button's data-value)
//   without [!code ...] comments, shows a check and the copied name for
//   the button's data-timeout, and dispatches copy with { value }; a
//   refused write marks the button data-copy-failed for two seconds and
//   dispatches copy-error with { error }. Download is a link; a click
//   dispatches download with { filename }.
// - The line under the pointer, or holding focus, is active (data-active),
//   which shows its line actions.
// - Fold toggles and "... N lines" markers fold and unfold their region;
//   a line is hidden while any folded region covers it, so an inner fold
//   keeps its state under an outer one. A person's fold dispatches
//   fold-change with { folded }.
// - On a selectable block a click toggles a line, Shift-click selects the
//   range from the last line clicked, and with the listbox focused the
//   arrows, Home and End move the active line, Shift with an arrow extends
//   the selection, Enter and Space toggle it and Escape leaves it. A
//   person's change dispatches selection-change with { lines }.
// - Commands from buttons (commandfor: the block's id): --fold-all,
//   --unfold-all (disabled while nothing is folded), --toggle-fold (value:
//   a region's start); --replay plays the code back as a stream, three
//   characters every 24ms, with the caret on the last line and the
//   region busy, then says so in the status; --reference (value: a line)
//   adds the selected lines, or that line, to the block's references,
//   clears the selection and dispatches reference with { lines,
//   references }; --unreference (value: a line) removes one; --highlight
//   (value: a line) marks that line or clears the mark; --replace (value:
//   another element's id) hides this block and shows that element, as a
//   server's re-render would.
// - An element naming the block (data-reui-code-block-for: its id) shows
//   its references: data-reference-count on it, each
//   [data-reui-code-block-reference="N"] inside shown while line N is
//   referenced, [data-reui-code-block-reference-count] holding the count
//   and [data-reui-code-block-requires-reference] disabled while there is
//   none. A --highlight button is aria-pressed while its line is marked.
//
// Selection and folds are values: a script or a morph that writes them
// repaints with no event.
//
// Adapted from ReUI's code-block (MIT, Copyright (c) 2025 Keenthemes Inc),
// https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const LINE = '[data-slot="reui-code-block-line"]'
const TEXT = '[data-slot="reui-code-block-line-text"]'
const CONTENT = '[data-slot="reui-code-block-line-content"]'
const ACTIONS = '[data-slot="reui-code-block-line-actions"]'
const TOGGLE = '[data-slot="reui-code-block-fold-toggle"]'
const MARKER = '[data-slot="reui-code-block-fold-marker"]'
const FOR = "data-reui-code-block-for"
const NOTATION = /\s*(?:\/\/|#|--|;|%|<!--|\/\*)\s*\[!code[^\]]*\]\s*(?:-->|\*\/)?\s*$/
const STREAM_STEP = 3
const STREAM_INTERVAL = 24

export default class extends Controller {
  static targets = [ "viewport", "pre", "status", "caret" ]
  static events = [ "copy", "copy-error", "download", "selection-change", "fold-change", "reference" ]

  static values = {
    // Selected lines, source numbered.
    selected: Array,
    // Folded regions, by their start line.
    folded: Array,
    // What the status says when a stream ends.
    complete: String
  }

  #booted = false
  #morphing = false
  #active = null
  #anchor = null
  #references = []
  #pinned = null
  #stream = null
  #stick = true
  #streamingBefore = false
  #copyTimers = new Map()

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    if (this.hasViewportTarget) scope.listen(this.viewportTarget, "scroll", () => this.#tracked(this.viewportTarget), { passive: true })
    this.#streamingBefore = this.element.hasAttribute("data-streaming")
    this.#booted = true
    this.#reflect()
  }

  disconnect() {
    this.#booted = false
    this.#stopStream(false)
    for (const timer of this.#copyTimers.values()) clearTimeout(timer)
    this.#copyTimers.clear()
    teardown(this)
  }

  // A script or a morph wrote the selection or the folds: show them.
  selectedValueChanged() {
    if (this.#booted) this.#reflect()
  }

  foldedValueChanged() {
    if (this.#booted) this.#reflect()
  }

  // The pointer over a line makes it active.
  hover(event) {
    if (!this.#tracksActive()) return
    const line = this.#lineOf(event.target)
    if (line) this.#activate(line)
  }

  // The pointer left the code.
  leave() {
    if (!this.#tracksActive()) return
    if (this.#active && this.#active.contains(document.activeElement)) return
    this.#activate(null)
  }

  // Focus inside a line (one of its actions) makes it active.
  enter(event) {
    if (!this.#tracksActive()) return
    const line = this.#lineOf(event.target)
    if (line) this.#activate(line)
  }

  // Shift-click selects a range: keep the browser from extending the text
  // selection across the block too.
  press(event) {
    if (event.shiftKey && this.#selectable() && this.#lineOf(event.target) && !this.#inControl(event.target)) {
      event.preventDefault()
    }
  }

  // A click: a fold toggle or marker folds, else a selectable line
  // toggles.
  pick(event) {
    const toggle = event.target.closest(TOGGLE)
    if (toggle && this.element.contains(toggle)) {
      this.#toggleFold(Number(toggle.dataset.start))
      return
    }
    const marker = event.target.closest(MARKER)
    if (marker && this.element.contains(marker)) {
      const start = Number(marker.dataset.start)
      this.#toggleFold(start)
      this.#lineAt(start)?.querySelector(TOGGLE)?.focus({ preventScroll: true })
      return
    }
    if (!this.#selectable() || this.#inControl(event.target)) return
    const line = this.#lineOf(event.target)
    if (!line) return
    this.#activate(line)
    this.#toggleLine(this.#sourceOf(line), event.shiftKey)
  }

  // Keys on the focused listbox.
  navigate(event) {
    if (!this.#selectable() || event.target !== this.preTarget) return
    const lines = this.#visibleLines()
    if (!lines.length) return
    if (event.key === "Escape") {
      this.#activate(null)
      return
    }
    if ((event.key === "Enter" || event.key === " ") && this.#active) {
      event.preventDefault()
      this.#toggleLine(this.#sourceOf(this.#active), event.shiftKey)
      return
    }
    const arrow = event.key === "ArrowDown" || event.key === "ArrowUp"
    if (!arrow && event.key !== "Home" && event.key !== "End") return
    event.preventDefault()
    let next
    if (event.key === "Home") next = lines[0]
    else if (event.key === "End") next = lines[lines.length - 1]
    else {
      const step = event.key === "ArrowDown" ? 1 : -1
      const index = lines.indexOf(this.#active)
      const to = index === -1 ? (step === 1 ? 0 : lines.length - 1) : Math.min(lines.length - 1, Math.max(0, index + step))
      next = lines[to]
    }
    this.#activate(next)
    next.scrollIntoView({ block: "nearest" })
    if (arrow && event.shiftKey) this.#toggleLine(this.#sourceOf(next), true)
  }

  // Copy: the button's value or the code, without notation comments.
  copy(event) {
    const button = event.currentTarget
    const given = button.getAttribute("data-value")
    const payload = this.#strip(given ?? this.#code())
    if (!payload || !navigator.clipboard?.writeText) return
    navigator.clipboard.writeText(payload).then(
      () => this.#copied(button, payload),
      (error) => this.#copyFailed(button, error)
    )
  }

  // Download is the link's own; say which file.
  download(event) {
    this.dispatch("download", { detail: { filename: event.currentTarget.getAttribute("download") } })
  }

  // A button's command, commandfor this block.
  command(event) {
    const value = event.source?.value ?? ""
    switch (event.command) {
      case "--fold-all":
        this.#commitFolded(this.#regions().map((region) => region.start))
        break
      case "--unfold-all":
        this.#commitFolded([])
        break
      case "--toggle-fold":
        this.#toggleFold(Number(value))
        break
      case "--replay":
        this.#replay()
        break
      case "--reference":
        this.#reference(Number(value))
        break
      case "--unreference":
        this.#unreference(Number(value))
        break
      case "--highlight":
        this.#pin(Number(value))
        break
      case "--replace":
        this.#replace(value)
        break
    }
  }

  // -- state -------------------------------------------------------------

  #toggleLine(line, extend) {
    if (extend && this.#anchor !== null) {
      const from = Math.min(this.#anchor, line)
      const to = Math.max(this.#anchor, line)
      this.#commitSelected(Array.from({ length: to - from + 1 }, (_, index) => from + index))
      return
    }
    this.#anchor = line
    const selected = this.selectedValue
    this.#commitSelected(selected.includes(line) ? selected.filter((value) => value !== line) : [ ...selected, line ])
  }

  #commitSelected(lines) {
    const next = [ ...new Set(lines) ].sort((a, b) => a - b)
    if (next.join() === this.selectedValue.join()) return
    this.selectedValue = next
    this.#reflect()
    this.dispatch("selection-change", { detail: { lines: next } })
  }

  #toggleFold(start) {
    if (!this.#regions().some((region) => region.start === start)) return
    const folded = this.foldedValue
    this.#commitFolded(folded.includes(start) ? folded.filter((value) => value !== start) : [ ...folded, start ])
  }

  #commitFolded(starts) {
    const known = new Set(this.#regions().map((region) => region.start))
    const next = [ ...new Set(starts) ].filter((start) => known.has(start)).sort((a, b) => a - b)
    if (next.join() === this.foldedValue.join()) return
    this.foldedValue = next
    this.#reflect()
    this.dispatch("fold-change", { detail: { folded: next } })
  }

  #reference(line) {
    const lines = this.selectedValue.length ? [ ...this.selectedValue ] : (line ? [ line ] : [])
    if (!lines.length) return
    this.#references = [ ...new Set([ ...this.#references, ...lines ]) ].sort((a, b) => a - b)
    if (this.selectedValue.length) {
      this.selectedValue = []
      this.dispatch("selection-change", { detail: { lines: [] } })
    }
    this.#reflect()
    this.dispatch("reference", { detail: { lines, references: [ ...this.#references ] } })
  }

  #unreference(line) {
    this.#references = this.#references.filter((value) => value !== line)
    if (this.#pinned === line) this.#pinned = null
    this.#reflect()
  }

  #pin(line) {
    this.#pinned = this.#pinned === line ? null : line
    this.#reflect()
  }

  #replace(id) {
    const other = id && document.getElementById(id)
    if (!other || other === this.element) return
    other.hidden = false
    this.element.hidden = true
    other.querySelector('[data-slot="reui-code-block-viewport"][tabindex], [data-slot="reui-code-block-pre"][tabindex]')
      ?.focus({ preventScroll: true })
  }

  // -- painting ------------------------------------------------------------

  // Every state the values and the instance hold, written where it changed.
  #reflect() {
    if (!this.hasPreTarget) return
    const selected = new Set(this.selectedValue)
    const hidden = this.#hiddenLines()
    const folded = new Set(this.foldedValue)
    for (const line of this.#lines()) {
      const source = this.#sourceOf(line)
      if (this.#selectable()) {
        this.#write(line, "data-selected", selected.has(source) ? "" : null)
        this.#write(line, "aria-selected", String(selected.has(source)))
      }
      const hide = hidden.has(source)
      if (line.hidden !== hide) line.hidden = hide
      const toggle = line.querySelector(TOGGLE)
      if (toggle) {
        const isFolded = folded.has(source)
        this.#write(line, "data-folded", isFolded ? "" : null)
        this.#write(toggle, "data-state", isFolded ? "folded" : "unfolded")
        this.#write(toggle, "aria-expanded", String(!isFolded))
        this.#write(toggle, "aria-label", isFolded ? toggle.dataset.labelUnfold : toggle.dataset.labelFold)
      }
      const pinnedHere = this.#pinned === source
      if (pinnedHere && !line.hasAttribute("data-highlighted")) {
        line.setAttribute("data-highlighted", "")
        line.setAttribute("data-reui-code-block-pinned", "")
      } else if (!pinnedHere && line.hasAttribute("data-reui-code-block-pinned")) {
        line.removeAttribute("data-highlighted")
        line.removeAttribute("data-reui-code-block-pinned")
      }
    }
    if (this.#active && (this.#active.hidden || !this.#active.isConnected)) this.#activate(null)
    this.#guard()
    this.#publish()
  }

  #activate(line) {
    if (this.#active === line) return
    if (this.#active) this.#active.removeAttribute("data-active")
    this.#active = line
    if (line) line.setAttribute("data-active", "")
    if (this.#selectable()) this.#write(this.preTarget, "aria-activedescendant", line?.id || null)
  }

  // Disables --unfold-all while nothing is folded.
  #guard() {
    const id = this.element.id
    if (!id) return
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"][command="--unfold-all"]`)) {
      const blocked = this.foldedValue.length === 0
      if (button.disabled !== blocked) button.disabled = blocked
    }
  }

  // The references, in every element that names this block.
  #publish() {
    const id = this.element.id
    if (!id) return
    const references = new Set(this.#references)
    for (const output of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"]`)) {
      this.#write(output, "data-reference-count", String(references.size))
      for (const chip of output.querySelectorAll("[data-reui-code-block-reference]")) {
        const shown = references.has(Number(chip.getAttribute("data-reui-code-block-reference")))
        if (chip.hidden === shown) chip.hidden = !shown
      }
      for (const count of output.querySelectorAll("[data-reui-code-block-reference-count]")) {
        if (count.textContent !== String(references.size)) count.textContent = String(references.size)
      }
      for (const control of output.querySelectorAll("[data-reui-code-block-requires-reference]")) {
        if (control.disabled !== (references.size === 0)) control.disabled = references.size === 0
      }
    }
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"][command="--highlight"]`)) {
      this.#write(button, "aria-pressed", String(Number(button.value) === this.#pinned))
    }
  }

  // -- copy ----------------------------------------------------------------

  #copied(button, payload) {
    clearTimeout(this.#copyTimers.get(button))
    button.setAttribute("data-copied", "")
    button.removeAttribute("data-copy-failed")
    this.#write(button, "aria-label", button.dataset.labelCopied || null)
    this.dispatch("copy", { detail: { value: payload } })
    const timeout = Number(button.dataset.timeout ?? 2000)
    if (timeout > 0) {
      this.#copyTimers.set(button, setTimeout(() => {
        button.removeAttribute("data-copied")
        this.#write(button, "aria-label", button.dataset.labelCopy || null)
        this.#copyTimers.delete(button)
      }, timeout))
    }
  }

  #copyFailed(button, error) {
    clearTimeout(this.#copyTimers.get(button))
    button.setAttribute("data-copy-failed", "")
    this.dispatch("copy-error", { detail: { error } })
    this.#copyTimers.set(button, setTimeout(() => {
      button.removeAttribute("data-copy-failed")
      this.#copyTimers.delete(button)
    }, 2000))
  }

  #code() {
    return this.#lines().map((line) => line.querySelector(TEXT)?.textContent ?? "").join("\n")
  }

  #strip(code) {
    return code.split("\n").map((line) => line.replace(NOTATION, "")).join("\n")
  }

  // -- stream replay -------------------------------------------------------

  #replay() {
    this.#stopStream(false)
    const pieces = this.#lines().map((line) => {
      const nodes = []
      const walker = document.createTreeWalker(line.querySelector(TEXT) ?? line, NodeFilter.SHOW_TEXT)
      while (walker.nextNode()) nodes.push({ node: walker.currentNode, data: walker.currentNode.data })
      return { line, nodes, length: nodes.reduce((sum, entry) => sum + entry.data.length, 0) }
    })
    if (!pieces.length) return
    const total = pieces.reduce((sum, piece) => sum + piece.length, 0) + pieces.length - 1
    this.#stream = { pieces, total, length: 0, timer: null }
    this.#stick = true
    this.element.setAttribute("data-streaming", "")
    if (this.hasViewportTarget) this.viewportTarget.setAttribute("aria-busy", "true")
    if (this.hasStatusTarget) this.statusTarget.textContent = ""
    this.#paint(0)
    this.#stream.timer = setInterval(() => {
      const stream = this.#stream
      if (!stream) return
      stream.length += STREAM_STEP
      if (stream.length >= stream.total) this.#stopStream(true)
      else this.#paint(stream.length)
    }, STREAM_INTERVAL)
  }

  // Shows the first length characters: lines past them wait, the line
  // they end in is cut, and the caret follows the last one shown.
  #paint(length) {
    const stream = this.#stream
    let offset = 0
    let last = null
    for (const piece of stream.pieces) {
      const shown = offset <= length
      this.#write(piece.line, "data-unstreamed", shown ? null : "")
      let left = shown ? length - offset : 0
      for (const entry of piece.nodes) {
        const take = Math.max(0, Math.min(left, entry.data.length))
        const text = entry.data.slice(0, take)
        if (entry.node.data !== text) entry.node.data = text
        left -= take
      }
      if (shown) last = piece.line
      offset += piece.length + 1
    }
    this.#placeCaret(last)
    this.#follow()
  }

  // Ends a replay; finished, every line is whole again and the status
  // says the code is complete.
  #stopStream(finished) {
    const stream = this.#stream
    if (!stream) return
    clearInterval(stream.timer)
    this.#stream = null
    for (const piece of stream.pieces) {
      piece.line.removeAttribute("data-unstreamed")
      for (const entry of piece.nodes) if (entry.node.data !== entry.data) entry.node.data = entry.data
    }
    this.#placeCaret(stream.pieces[stream.pieces.length - 1].line)
    this.element.removeAttribute("data-streaming")
    if (this.hasViewportTarget) this.viewportTarget.removeAttribute("aria-busy")
    if (finished && this.#booted) {
      this.#follow()
      this.#announce()
    }
  }

  #announce() {
    if (!this.hasStatusTarget) return
    const count = this.#lines().length
    this.statusTarget.textContent = (this.completeValue || `Code generation complete, ${count} lines.`).replace("%{count}", count)
  }

  #placeCaret(line) {
    if (!this.hasCaretTarget || !line) return
    const content = line.querySelector(CONTENT)
    if (content && this.caretTarget.parentElement !== content) content.append(this.caretTarget)
  }

  // Keeps the newest line in view while the reader stays at the bottom.
  #follow() {
    const scroller = this.#scroller()
    if (!scroller || !this.#stick) return
    scroller.scrollTop = scroller.scrollHeight
  }

  // The element that scrolls the code: the viewport, else the nearest
  // scrolling ancestor below the page.
  #scroller() {
    if (!this.hasViewportTarget) return null
    const viewport = this.viewportTarget
    if (viewport.scrollHeight > viewport.clientHeight + 1) return viewport
    let node = viewport.parentElement
    while (node && node !== document.body && node !== document.documentElement) {
      const overflow = getComputedStyle(node).overflowY
      if ((overflow === "auto" || overflow === "scroll") && node.scrollHeight > node.clientHeight + 1) {
        if (!node.dataset.reuiCodeBlockFollowed) {
          node.dataset.reuiCodeBlockFollowed = ""
          scopeOf(this).listen(node, "scroll", () => this.#tracked(node), { passive: true })
        }
        return node
      }
      node = node.parentElement
    }
    return null
  }

  #tracked(scroller) {
    this.#stick = scroller.scrollHeight - scroller.scrollTop - scroller.clientHeight < 24
  }

  // -- reading -------------------------------------------------------------

  #lines() {
    if (!this.hasPreTarget) return []
    return Array.from(this.preTarget.querySelectorAll(LINE))
  }

  #visibleLines() {
    return this.#lines().filter((line) => !line.hidden && !line.hasAttribute("data-unstreamed"))
  }

  #lineOf(node) {
    const line = node?.closest?.(LINE)
    return line && this.hasPreTarget && this.preTarget.contains(line) ? line : null
  }

  #lineAt(source) {
    return this.#lines().find((line) => this.#sourceOf(line) === source) ?? null
  }

  // A line's source number: its displayed number less the block's first.
  #sourceOf(line) {
    const first = this.#lines()[0]
    return Number(line.dataset.codeLine) - Number(first?.dataset.codeLine ?? 1) + 1
  }

  #regions() {
    return Array.from(this.element.querySelectorAll(TOGGLE))
      .filter((toggle) => this.#lineOf(toggle))
      .map((toggle) => ({ start: Number(toggle.dataset.start), end: Number(toggle.dataset.end) }))
  }

  #hiddenLines() {
    const hidden = new Set()
    const regions = new Map(this.#regions().map((region) => [ region.start, region ]))
    for (const start of this.foldedValue) {
      const region = regions.get(start)
      if (!region) continue
      for (let line = region.start + 1; line <= region.end; line++) hidden.add(line)
    }
    return hidden
  }

  #selectable() {
    return this.hasPreTarget && this.preTarget.hasAttribute("data-selectable")
  }

  #tracksActive() {
    return this.#selectable() || (this.hasPreTarget && this.preTarget.querySelector(ACTIONS) !== null)
  }

  #inControl(node) {
    return Boolean(node.closest?.(`${ACTIONS}, ${TOGGLE}, ${MARKER}`))
  }

  // A morph puts the server's attributes back: once it is done, show the
  // values and the instance's state again, and say so when the server
  // ended a stream.
  #morphed(event) {
    if (event.target !== this.element || this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.#booted) return
      this.#active = this.#lines().find((line) => line.hasAttribute("data-active")) ?? null
      this.#reflect()
      const streaming = this.element.hasAttribute("data-streaming")
      if (this.#streamingBefore && !streaming && !this.#stream) this.#announce()
      this.#streamingBefore = streaming
      this.#follow()
    })
  }

  // Sets an attribute only when it differs; null removes it.
  #write(element, name, text) {
    if (text === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== text) {
      element.setAttribute(name, text)
    }
  }
}
