// Glass search: a search field of liquid glass that looks in several layers at once and opens
// into its results. The element is the field's wrapper; Poetry's command controller rides beside
// this one on it and owns the list's keyboard: the highlight, the arrow keys, Enter, pointer
// highlight, aria-activedescendant and the announced count (it runs with filter off, so it
// hides nothing and this controller lists, ranks and limits the rows). The field targets glass
// (the core's controller draws it); its first child is the canvas.
//
// Typing looks in every layer and ranks what it finds: the start of the label first, then the
// start of a word, then anywhere, then a keyword, without case or accents. The best match
// completes the text (Tab, or the right arrow at the end of it, takes it), its icon sits at the
// field's end, the layers that answered line up as chips, and the field grows down into the
// rows on a spring with some weight; emptied, the glass shuts over them from below, the rows
// staying in it as a picture until it has. A layer given a url answers later: it is fetched
// with the text as q (the last fetch aborted), and what it sends joins the list when it lands.
// A chip, or a droplet, looks in that layer alone (it shows in the field; Backspace in the
// empty field, or Escape, lets it go). Escape empties the field. Enter or a press on a row
// dispatches community--liquid-glass-search:action and empties the field.
//
// Left empty under focus or the pointer for layers-after ms, the field lets its layers out:
// up to four bud off its end as droplets (the core's glass draws them from the field's
// data-liquid-glass-drop children), as many as leave it 120 px to type in, and its text's room
// follows them. Typing melts them back in first, and the field opens a moment later. A
// placeholder too long for the field's room flows through it, as a marquee does.
//
// Under reduced motion (Poetry's data-motion on <html>, else the visitor's setting) the field
// takes its new height at once. Without WebGL2 the field keeps its frosted look, and its
// droplets are round buttons at its end, shown or not.
//
// Adapted from glass-search.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah
// Gürşen), https://github.com/bilalgursen/liquid-glass: GlassSearch's ranking, completion,
// layers, droplets and the field's height spring.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ENGINE = "controllers/community/liquid_glass_liquid_glass/engine"
const COMMAND = "poetry--core--command"
const DROPLET = "data-community--liquid-glass-liquid-glass-droplet-value"

/** The field is 48 px tall and so are its droplets. The glass draws four droplets at most. */
const HEIGHT = 48
const DROPLETS = 4

/**
 * The field's own timing and measures, the original's SEARCH. The gap between droplets and
 * between the field and the first one; the field keeps at least bodyMin px of itself with its
 * droplets out; its height rides a spring with some weight, opening and closing; typed in
 * while its droplets are out it opens meltMs later; a placeholder too long for the field flows
 * at flowSpeed px a second with its two copies flowGap px apart. The text's room follows the
 * droplets in the item's stylesheet.
 */
const SEARCH = {
  gap: 8,
  bodyMin: 120,
  opening: { mass: 7, stiffness: 586, damping: 132 },
  closing: { mass: 4, stiffness: 307, damping: 132 },
  meltMs: 91,
  flowSpeed: 44,
  flowGap: 40
}

/** The quick tempo, the original's SEARCH_QUICK: within 2% of its results by 250 ms, shut by 200. */
const SEARCH_QUICK = {
  opening: { mass: 1, stiffness: 545, damping: 47 },
  closing: { mass: 1, stiffness: 841, damping: 58 }
}

/** Reduced motion: Poetry's data-motion on <html> decides ("reduce" or "full"), else the visitor's setting. */
function reduced() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches
}

/**
 * Letters compared without case or accents (ç = c, İ = i), so "sik" finds "Şikâyet".
 * @param {string} text
 * @returns {string}
 */
const fold = (text) =>
  String(text ?? "")
    .normalize("NFKD")
    .replace(/[̀-ͯ]/g, "")
    .replace(/ı/g, "i")
    .toLowerCase()

/**
 * How well a result answers what was typed: 0 = not at all. The start of the label counts most,
 * then the start of a word, then anywhere, then a keyword.
 * @param {{ label: string, keywords: string[] }} item
 * @param {string} typed - folded
 * @returns {number}
 */
function rank(item, typed) {
  if (!typed) return 1
  const text = fold(item.label)
  if (text.startsWith(typed)) return 5
  if (text.split(/[\s\-_./]+/).some((word) => word.startsWith(typed))) return 4
  if (text.includes(typed)) return 3
  if (item.keywords.some((word) => fold(word).includes(typed))) return 2
  return 0
}

/** The glass search field: its layers, rows, completion, droplets and height. */
export default class extends Controller {
  static targets = [
    "field", "clip", "room", "input", "placeholder", "sizer", "still", "flow", "completion", "typed",
    "rest", "origin", "best", "chosen", "body", "separator", "chips", "chip", "list", "empty", "leaving",
    "drop", "layerTemplate", "itemTemplate"
  ]

  static values = {
    // How long the empty field waits, under focus or the pointer, before its layers bud off (ms).
    layersAfter: { type: Number, default: 2000 },
    // The most rows listed at once.
    limit: { type: Number, default: 50 },
    // The layer looked in alone at first (its value); empty: every layer.
    layer: String,
    // quick or default; empty: the page's (html data-liquid-glass-tempo).
    tempo: String
  }

  #layers = []
  #items = []
  #query = ""
  #chosen = null
  #remote = new Map()
  #waiting = 0
  #asking = null
  #rows = []
  #open = false
  #leaving = false
  #shown = { rows: [], chips: [] }
  #listed = null
  #keep = null
  #serial = 0
  #focused = false
  #hovered = false
  #rested = false
  #restTimer = 0
  #apart = false
  #melting = false
  #meltTimer = 0
  #count = -1
  #width = 0
  #bodyHeight = 0
  #spring = { x: HEIGHT, v: 0 }
  #goal = null
  #goalOpen = null
  #stopDrive = null
  #helpers = null
  #connected = false
  #booted = false
  #stale = false

  connect() {
    const scope = scopeOf(this)
    this.#connected = true
    this.#read()
    this.#query = this.inputTarget.value
    this.#chosen = this.#layers.some((layer) => layer.value === this.layerValue) ? this.layerValue : null
    this.element.dataset.tempo = this.#tempo()
    const field = this.fieldTarget
    this.#width = field.offsetWidth
    this.#bodyHeight = this.bodyTarget.offsetHeight
    // The field's own height (a server-rendered open field is as tall as its content).
    this.#spring = { x: field.offsetHeight || HEIGHT, v: 0 }
    const sizes = new ResizeObserver(() => this.#measure())
    sizes.observe(this.bodyTarget)
    sizes.observe(field)
    scope.defer(() => sizes.disconnect())
    if (this.hasSizerTarget) {
      const flow = new ResizeObserver(() => this.#measureFlow())
      flow.observe(this.roomTarget)
      flow.observe(this.sizerTarget)
      scope.defer(() => flow.disconnect())
    }
    scope.defer(() => this.#stop())
    // The spring's helpers come from the engine (the core loads it anyway where glass draws).
    import(ENGINE)
      .then((engine) => {
        if (this.#connected) this.#helpers = engine
      })
      .catch(() => {})
    if (this.#query !== "" || this.#chosen) this.#ask()
    this.#render()
    this.#booted = true
  }

  disconnect() {
    this.#connected = false
    this.#booted = false
    teardown(this)
  }

  /** The input changed: the text is looked for in every layer (or the chosen one). */
  typed() {
    this.#query = this.inputTarget.value
    this.dispatch("query", { detail: { query: this.#query } })
    this.#ask()
    this.#render({ typing: true })
  }

  /**
   * The field's own keys, before the list's: Tab or → at the end takes the completion,
   * Backspace in the empty field lets the chosen layer go, Escape empties the field, then lets
   * the layer go.
   * @param {KeyboardEvent} event
   */
  key(event) {
    if (event.isComposing || event.keyCode === 229) return
    const input = this.inputTarget
    const query = this.#query
    const atEnd = input.selectionStart === query.length && input.selectionEnd === query.length
    const top = this.#rows[0]
    if (this.#completion() && top && ((event.key === "Tab" && !event.shiftKey) || (event.key === "ArrowRight" && atEnd))) {
      event.preventDefault()
      this.#type(top.item.label)
    } else if (event.key === "Backspace" && !query && this.#chosen) {
      event.preventDefault()
      this.#pick(null)
    } else if (event.key === "Escape" && (query || this.#chosen)) {
      event.preventDefault()
      if (query) this.#type("")
      else this.#pick(null)
    }
  }

  /**
   * A droplet or a chip: the field looks in its layer alone.
   * @param {Event} event
   */
  pick(event) {
    const value = event.currentTarget.dataset.layer
    if (value) this.#pick(value)
  }

  /** The chosen layer's chip in the field: the field looks in every layer again. */
  release() {
    this.#pick(null)
  }

  /**
   * Poetry's command chose a row (Enter on the highlighted one, or a press): the action is told
   * and the field empties.
   * @param {CustomEvent} event
   */
  chose(event) {
    const row = this.#rows.find((candidate) => candidate.key === event.detail?.value)
    if (!row) return
    const { item, layer } = row
    this.dispatch("action", {
      detail: { value: item.value, label: item.label, description: item.description, layer: layer.value, layerLabel: layer.label }
    })
    if (this.#query) this.#type("")
  }

  /**
   * Poetry's command ran its pass (it highlights its own best): the best row by this field's
   * ranking keeps the highlight.
   * @param {Event} event
   */
  filtered(event) {
    if (event.target === this.element) this.#seat()
  }

  /**
   * A press on the field's own glass (not on a button, the input or a row) goes to the text.
   * @param {PointerEvent} event
   */
  press(event) {
    if (event.target instanceof Element && event.target.closest('button, input, [role="option"]')) return
    event.preventDefault()
    this.inputTarget.focus()
  }

  /** Focus came into the field. */
  focused() {
    if (this.#focused) return
    this.#focused = true
    this.#syncDroplets()
  }

  /**
   * Focus left the field (not for a part of it).
   * @param {FocusEvent} event
   */
  blurred(event) {
    if (this.element.contains(event.relatedTarget)) return
    this.#focused = false
    this.#syncDroplets()
  }

  /**
   * A mouse came over the field.
   * @param {PointerEvent} event
   */
  entered(event) {
    if (event.pointerType !== "mouse") return
    this.#hovered = true
    this.#syncDroplets()
  }

  /** The pointer left the field. */
  left() {
    this.#hovered = false
    this.#syncDroplets()
  }

  /**
   * A Turbo morph put the server's markup back: everything this controller wrote is written again.
   * @param {Event} event
   */
  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => {
      if (!this.#connected) return
      this.#read()
      this.#listed = null
      this.#count = -1
      this.#goal = null
      this.#stale = true
      this.#syncDroplets()
      this.#render()
    })
  }

  /** The layers and their known items, read from the templates the server rendered. */
  #read() {
    this.#layers = this.layerTemplateTargets.map((template) => ({
      value: template.dataset.layer,
      label: template.dataset.label,
      url: template.dataset.url || "",
      template
    }))
    const byValue = new Map(this.#layers.map((layer) => [layer.value, layer]))
    this.#items = this.itemTemplateTargets.flatMap((template, index) => {
      const layer = byValue.get(template.dataset.layer)
      if (!layer) return []
      const item = {
        value: template.dataset.value,
        label: template.dataset.label,
        description: template.dataset.description || "",
        keywords: (template.dataset.words || "").split("\n").filter(Boolean),
        disabled: template.hasAttribute("data-disabled")
      }
      return [{ layer, item, template, id: `s${index}` }]
    })
  }

  /**
   * The field's text, as if typed (the completion taken, Escape, an action done).
   * @param {string} next
   */
  #type(next) {
    const input = this.inputTarget
    input.value = next
    input.setSelectionRange?.(next.length, next.length)
    input.dispatchEvent(new Event("input", { bubbles: true }))
  }

  /**
   * One layer alone, or every layer (null); the text keeps the focus.
   * @param {string | null} next
   */
  #pick(next) {
    this.#chosen = next
    this.dispatch("layer", { detail: { layer: next } })
    this.inputTarget.focus()
    this.#ask()
    this.#render({ typing: true })
    this.#recount()
  }

  /** Poetry's command counts the open list's rows again (its pass, run as a keystroke runs it). */
  #recount() {
    if (this.#open) this.#command()?.filterInput?.()
  }

  /** The layers with a url are asked for what was typed; the last asking is aborted. */
  #ask() {
    this.#asking?.abort()
    this.#asking = null
    this.#waiting = 0
    const active = this.#query !== "" || this.#chosen !== null
    if (!active) {
      this.#remote.clear()
      return
    }
    const asked = this.#layers.filter((layer) => layer.url && (!this.#chosen || layer.value === this.#chosen))
    if (!asked.length) return
    const asking = new AbortController()
    this.#asking = asking
    this.#waiting = asked.length
    const query = this.#query
    for (const layer of asked) {
      const address = new URL(layer.url, document.baseURI)
      address.searchParams.set("q", query)
      fetch(address, { signal: asking.signal, headers: { Accept: "application/json" } })
        .then((response) => (response.ok ? response.json() : Promise.reject(new Error(String(response.status)))))
        .then((answer) => {
          if (asking.signal.aborted) return
          this.#remote.set(layer.value, this.#remoteItems(layer, answer))
        })
        .catch(() => {})
        .finally(() => {
          if (asking.signal.aborted || !this.#connected) return
          this.#waiting = Math.max(0, this.#waiting - 1)
          this.#render()
        })
    }
  }

  /**
   * A layer's answer as items: an array of { value, label, description, keywords, disabled }.
   * @param {Object} layer
   * @param {unknown} answer
   * @returns {Array<Object>}
   */
  #remoteItems(layer, answer) {
    const list = Array.isArray(answer) ? answer : []
    return list
      .filter((entry) => entry && entry.value !== undefined && entry.label !== undefined)
      .map((entry) => ({
        layer,
        id: `r${++this.#serial}`,
        item: {
          value: String(entry.value),
          label: String(entry.label),
          description: entry.description ? String(entry.description) : "",
          keywords: Array.isArray(entry.keywords) ? entry.keywords.map(String) : [],
          disabled: entry.disabled === true
        }
      }))
  }

  /**
   * Ranks what every layer (or the chosen one) holds against the text: the best first, equals
   * in the layers' order, at most `limit`. Every layer that answered is named, also one whose
   * rows the limit left out.
   * @returns {{ rows: Array<Object>, answered: Set<string> }}
   */
  #search() {
    const typed = fold(this.#query.trim())
    const seen = new Set()
    const found = []
    for (const layer of this.#layers) {
      if (this.#chosen && layer.value !== this.#chosen) continue
      const own = this.#items.filter((entry) => entry.layer === layer).map((entry) => ({ ...entry, score: rank(entry.item, typed) }))
      // A layer that searched for itself has matched already: its results are only ranked.
      const sent = (this.#remote.get(layer.value) ?? []).map((entry) => ({ ...entry, score: Math.max(1, rank(entry.item, typed)) }))
      for (const entry of [...own, ...sent]) {
        const key = `${layer.value}:${entry.item.value}`
        if (entry.score <= 0 || seen.has(key)) continue
        seen.add(key)
        found.push({ ...entry, key })
      }
    }
    const rows = found.sort((a, b) => b.score - a.score).slice(0, Math.max(1, this.limitValue))
    return { rows, answered: new Set(found.map((row) => row.layer.value)) }
  }

  /** The best match's rest, when it begins with what was typed. */
  #completion() {
    const top = this.#rows[0]
    const query = this.#query
    if (!top || !query || query.length >= 32 || top.item.label.length <= query.length) return ""
    return fold(top.item.label.slice(0, query.length)) === fold(query) ? top.item.label.slice(query.length) : ""
  }

  /**
   * Everything the field shows, from its state: the rows, the completion, the chips, the chosen
   * layer, whether it is open, and the height it is heading for.
   * @param {{ typing?: boolean }} [options]
   */
  #render({ typing = false } = {}) {
    const active = this.#query !== "" || this.#chosen !== null
    const { rows, answered } = active ? this.#search() : { rows: [], answered: new Set() }
    this.#rows = rows
    const loading = this.#waiting > 0
    const open = active && (rows.length > 0 || !loading)
    const chips = this.#chosen ? [] : this.#layers.filter((layer) => answered.has(layer.value))
    if (open !== this.#open) {
      if (!open && this.#booted) this.#leave()
      if (open) this.#endLeaving()
      this.#open = open
    }
    if (open) this.#shown = { rows, chips }
    const shown = open ? { rows, chips } : this.#shown
    const root = this.element
    const state = open ? "open" : "closed"
    if (root.dataset.state !== state) root.dataset.state = state
    if (this.fieldTarget.dataset.state !== state) this.fieldTarget.dataset.state = state
    root.toggleAttribute("data-chosen", this.#chosen !== null)
    this.inputTarget.setAttribute("aria-expanded", String(open))
    for (const chip of this.chosenTargets) chip.hidden = chip.dataset.layer !== this.#chosen
    // The list: built again only when what it lists changed.
    this.#list(open ? rows : [], typing)
    this.listTarget.hidden = !open
    this.listTarget.toggleAttribute("data-filled", open && rows.length > 0)
    if (loading) this.listTarget.setAttribute("aria-busy", "true")
    else this.listTarget.removeAttribute("aria-busy")
    this.emptyTarget.hidden = !(open && !loading && rows.length === 0)
    this.separatorTarget.hidden = !(open || this.#leaving)
    const named = new Set(shown.chips.map((layer) => layer.value))
    this.chipsTarget.hidden = !((open || this.#leaving) && shown.chips.length > 1)
    for (const chip of this.chipTargets) {
      chip.hidden = !named.has(chip.dataset.layer)
      chip.tabIndex = open ? 0 : -1
    }
    // The completion: the best match's rest over the text, and its layer.
    const completion = this.#completion()
    if (this.hasCompletionTarget) {
      this.completionTarget.hidden = !completion
      if (completion) {
        this.typedTarget.textContent = this.#query
        this.restTarget.textContent = completion
        this.originTarget.textContent = ` — ${rows[0].layer.label}`
      }
    }
    this.#syncDroplets()
    this.#best()
    this.#drive()
  }

  /**
   * Builds the rows the list shows, when they are not the ones it shows already, and keeps the
   * highlight: on the best row after typing, else on the row it was on while that row is still
   * listed.
   * @param {Array<Object>} rows
   * @param {boolean} typing
   */
  #list(rows, typing) {
    const signature = `${this.#chosen ?? ""}|${rows.map((row) => row.key).join("\n")}`
    if (signature === this.#listed) {
      if (typing) this.#keep = rows[0]?.key ?? null
      return
    }
    this.#listed = signature
    const was = this.listTarget.querySelector("[data-highlighted]")?.dataset.value
    this.listTarget.replaceChildren(this.emptyTarget, ...rows.map((row) => this.#rowElement(row)))
    this.#keep = !typing && rows.some((row) => row.key === was) ? was : (rows[0]?.key ?? null)
    queueMicrotask(() => this.#seat())
  }

  /**
   * One row: the item's own (server-rendered) row, or its layer's blank row filled in.
   * @param {Object} row
   * @returns {HTMLElement}
   */
  #rowElement(row) {
    const source = row.template ?? row.layer.template
    const element = source.content.firstElementChild.cloneNode(true)
    element.id = `${this.listTarget.id}-${row.id}`
    element.dataset.value = row.key
    if (!row.template) {
      const { item } = row
      element.dataset.filterValue = item.label
      if (item.keywords.length) element.dataset.keywords = item.keywords.join(" ")
      if (item.disabled) {
        element.setAttribute("aria-disabled", "true")
        element.setAttribute("data-disabled", "")
      }
      element.querySelector('[data-slot="command-item-text"]').textContent = item.label
      const description = element.querySelector('[data-slot="liquid-glass-search-description"]')
      description.textContent = item.description
      description.hidden = !item.description
    }
    return element
  }

  /** The row this field ranks best (or the one kept) holds the highlight. */
  #seat() {
    if (!this.#keep || !this.#open) return
    const row = [...this.listTarget.children].find((element) => element.dataset.value === this.#keep)
    if (!row || row.hasAttribute("data-highlighted")) return
    this.#command()?.highlightItem(row, { scroll: false })
  }

  /** @returns {Object | null} Poetry's command controller on this element. */
  #command() {
    return this.application.getControllerForElementAndIdentifier(this.element, COMMAND)
  }

  /** The best match's icon at the field's end, once the field has its droplets back. */
  #best() {
    const top = this.#rows[0]
    const want = this.#open && top && !this.#melting ? top.key : ""
    const best = this.bestTarget
    if (best.dataset.key === want) return
    best.dataset.key = want
    const icon = want ? this.listTarget.querySelector('[data-slot="liquid-glass-search-icon"]') : null
    best.replaceChildren(...(icon ? [...icon.cloneNode(true).childNodes] : []))
    best.hidden = !want
  }

  /** Closing: the rows stay in the glass as a picture, out of the keyboard's and the reader's way, until it has shut over them. */
  #leave() {
    this.#leaving = true
    this.element.setAttribute("data-leaving", "")
    const picture = [...this.listTarget.querySelectorAll('[data-slot="command-item"]')].map((row, index) => {
      const copy = row.cloneNode(true)
      for (const name of ["id", "role", "data-action", "data-poetry-collection-item", "aria-disabled", "data-value"]) copy.removeAttribute(name)
      copy.dataset.slot = "liquid-glass-search-picture"
      copy.toggleAttribute("data-highlighted", index === 0)
      return copy
    })
    this.leavingTarget.replaceChildren(...picture)
    this.leavingTarget.hidden = picture.length === 0
  }

  /** The glass has shut (or opened again): the picture goes. */
  #endLeaving() {
    if (!this.#leaving) return
    this.#leaving = false
    this.element.removeAttribute("data-leaving")
    this.leavingTarget.replaceChildren()
    this.leavingTarget.hidden = true
    if (!this.#open) {
      this.separatorTarget.hidden = true
      this.chipsTarget.hidden = true
    }
  }

  /**
   * The droplets: as many as fit, out once the empty field has been waited on under focus or
   * the pointer, back in as soon as it is typed in (the field opens a moment later).
   */
  #syncDroplets() {
    const fit = Math.min(DROPLETS, Math.floor((this.#width - SEARCH.bodyMin) / (HEIGHT + SEARCH.gap)))
    const count = this.#layers.length > 1 && fit > 1 ? Math.min(fit, this.dropTargets.length) : 0
    if (count !== this.#count) {
      this.#count = count
      this.dropTargets.forEach((drop, index) => {
        const shown = index < count
        drop.hidden = !shown
        drop.toggleAttribute("data-liquid-glass-drop", shown)
        if (shown) drop.style.right = `${(count - 1 - index) * (HEIGHT + SEARCH.gap)}px`
      })
      this.element.dataset.drops = String(count)
      this.fieldTarget.dispatchEvent(new Event("liquid-glass-measure"))
    }
    const active = this.#query !== "" || this.#chosen !== null
    const waitable = (this.#focused || this.#hovered) && !active && count > 0
    if (!waitable) {
      clearTimeout(this.#restTimer)
      this.#restTimer = 0
      this.#rested = false
    } else if (!this.#rested && !this.#restTimer) {
      this.#restTimer = setTimeout(() => {
        this.#restTimer = 0
        this.#rested = true
        this.#syncDroplets()
      }, Math.max(0, this.layersAfterValue))
    }
    const apart = waitable && this.#rested
    if (apart === this.#apart && !this.#stale) return
    if (this.#apart && !apart) this.#melt()
    this.#stale = false
    this.#apart = apart
    this.element.toggleAttribute("data-apart", apart)
    const state = apart ? "apart" : "merged"
    if (this.fieldTarget.getAttribute(DROPLET) !== state) this.fieldTarget.setAttribute(DROPLET, state)
    for (const drop of this.dropTargets) {
      // The droplet may hold the focus as it melts in: the text takes it first.
      if (!apart && document.activeElement === drop) this.inputTarget.focus()
      drop.tabIndex = apart ? 0 : -1
      if (apart) drop.removeAttribute("aria-hidden")
      else drop.setAttribute("aria-hidden", "true")
    }
  }

  /** The droplets on their way back in: the field waits for them before it opens. */
  #melt() {
    this.#melting = true
    clearTimeout(this.#meltTimer)
    this.#meltTimer = setTimeout(() => {
      this.#melting = false
      if (!this.#connected) return
      this.#best()
      this.#drive()
    }, SEARCH.meltMs)
  }

  /** The results' height and the field's width, as they change. */
  #measure() {
    const width = this.fieldTarget.offsetWidth
    const height = this.bodyTarget.offsetHeight
    if (width !== this.#width) {
      this.#width = width
      this.#syncDroplets()
    }
    if (height !== this.#bodyHeight) {
      this.#bodyHeight = height
      this.#drive()
    }
  }

  /** A placeholder that does not fit the text's room flows through it without end. */
  #measureFlow() {
    const box = this.roomTarget
    const text = this.sizerTarget
    const flow = text.offsetWidth > box.clientWidth + 0.5 ? text.offsetWidth : 0
    const marquee = this.flowTarget
    if ((marquee.dataset.width ?? "0") === String(flow)) return
    marquee.dataset.width = String(flow)
    this.placeholderTarget.toggleAttribute("data-flow", flow > 0)
    this.stillTarget.hidden = flow > 0
    marquee.hidden = !flow
    if (flow) marquee.style.setProperty("--liquid-glass-marquee-duration", `${((flow + SEARCH.flowGap) / SEARCH.flowSpeed).toFixed(2)}s`)
  }

  /** The tempo: the field's own, else the page's. */
  #tempo() {
    if (this.tempoValue === "quick" || this.tempoValue === "default") return this.tempoValue
    return document.documentElement.dataset.liquidGlassTempo === "quick" ? "quick" : "default"
  }

  /**
   * The field's height rides a spring: it grows into its results once the droplets are back
   * in, and shuts over them. Written straight to the field, frame by frame, on the engine's
   * frame (before the glass draws); the glass follows. Open and at rest, a new count of rows
   * gives the field its new height at once. Once shut, the picture of the rows goes.
   */
  #drive() {
    const open = this.#open
    // The rows just written are measured now, not a frame later.
    if (open) this.#bodyHeight = this.bodyTarget.offsetHeight
    const goal = HEIGHT + (open && !this.#melting ? this.#bodyHeight : 0)
    if (goal === this.#goal && open === this.#goalOpen) return
    this.#goal = goal
    this.#goalOpen = open
    this.#stopDrive?.()
    this.#stopDrive = null
    const field = this.fieldTarget
    const clip = this.clipTarget
    const spring = this.#spring
    const land = () => {
      spring.x = goal
      spring.v = 0
      field.style.height = clip.style.height = `${goal}px`
      field.dispatchEvent(new Event("liquid-glass-measure"))
      if (!open) this.#endLeaving()
    }
    const helpers = this.#helpers
    if (!this.#booted || !helpers || reduced()) return land()
    // Already open and at rest, or open and the results are gone: the new height at once.
    const growing = Math.abs(spring.v) > 0.5
    if (open && !growing && spring.x > HEIGHT + 0.5) return land()
    const time = this.#tempo() === "quick" ? SEARCH_QUICK : SEARCH
    const advance = (dt) => {
      const { mass, stiffness, damping } = open ? time.opening : time.closing
      const m = Math.max(0.05, mass)
      const k = Math.max(1, stiffness)
      const moving = helpers.stepSpring(spring, goal, { omega: Math.sqrt(k / m), zeta: Math.max(0.05, damping) / (2 * Math.sqrt(k * m)) }, Math.min(dt, 1 / 30))
      // What cuts the rows stays a frame behind the field, so they never show past the glass.
      clip.style.height = field.style.height
      // A swing past the shut field is held just short of it: the field never thins to a line.
      field.style.height = `${Math.max(HEIGHT * 0.85, spring.x).toFixed(2)}px`
      field.dispatchEvent(new Event("liquid-glass-measure"))
      if (!moving) land()
      return moving
    }
    let done = false
    const engine = typeof WebGL2RenderingContext === "undefined" ? null : helpers.getGlassEngine()
    if (engine) {
      const release = engine.drive((dt) => !done && advance(dt))
      this.#stopDrive = () => {
        done = true
        release()
      }
      return
    }
    // Without the engine (no WebGL2: a plain field), on frames of its own.
    let frame = 0
    let last = 0
    const tick = (now) => {
      const dt = last ? (now - last) / 1000 : 1 / 60
      last = now
      if (advance(dt)) frame = requestAnimationFrame(tick)
    }
    frame = requestAnimationFrame(tick)
    this.#stopDrive = () => cancelAnimationFrame(frame)
  }

  /** Disconnect: the timers, the asking and the spring stop. */
  #stop() {
    clearTimeout(this.#restTimer)
    clearTimeout(this.#meltTimer)
    this.#restTimer = 0
    this.#asking?.abort()
    this.#stopDrive?.()
    this.#stopDrive = null
  }
}
