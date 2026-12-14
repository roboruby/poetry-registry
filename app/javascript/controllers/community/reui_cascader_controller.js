// Cascader: a picker over a tree. The server renders every row, depth
// first, with its value, parent, depth and state; this controller decides
// which rows show and writes what a person's keys and presses change.
//
// The panel travels with Poetry's popover (it is moved to the page's end
// while open), so the controller sits on the root, finds the panel by its
// id (the panel value) and listens on the panel itself. The search field
// keeps focus while the panel is open; the active row is its
// aria-activedescendant and wears data-highlighted.
//
// Drill mode shows one level: the children of the path's last value. A
// branch nobody may choose opens its level on a press, Enter or Right;
// Left at the start of the field, Backspace on an empty field, the back
// button and the trail go up. Tree mode shows the rows whose ancestors are
// all expanded; Right expands a branch (then steps into it), Left collapses
// it (then steps to its parent). Typing searches the level on screen
// (search scope "level"), below it too ("deep") or the whole tree
// ("global"); a deep hit shows its ancestors and opening it opens its own
// trail. In a tree a query shows every hit with its ancestors.
//
// A choice: a single one replaces the value and closes the popover; with
// multiple, a press toggles the row, max refuses one more, and cascade
// carries a choice through the known subtree and settles the ancestors
// (a branch is chosen when every choosable child is, partly chosen when
// some below it are). A person's choice dispatches change with
// { value, path, reason, node }; a level opened or left dispatches
// navigate with { path, reason }; a branch expanded or collapsed dispatches
// expand with { expanded, value, open }. A value written by a script or a
// morph repaints with no event. A button's command "--clear" (commandfor:
// the root's id) empties the choice.
//
// With a url, a branch marked unloaded is fetched before it opens (its
// chevron turns into a spinner, the rows stay), and the answer's rows
// (reui_cascader(level:) in a template) go in after it; a Load more row
// asks for the next page; a failed load shows a retry in the same place.
//
// Adapted from ReUI's cascader (MIT, Copyright (c) 2025 Keenthemes Inc),
// https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ROW = '[data-slot="reui-cascader-item"]'
const SLOT = (name) => `[data-slot="reui-cascader-${name}"]`
const OPEN_VALUE = "data-poetry--core--popover-open-value"
const MOUNT_FOCUS = "poetry--core--focus-scope:mount-auto-focus"
const FOOTER = "[data-reui-cascader-footer]"
const TABBABLE = 'a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])'
const DEEP_LIMIT = 200
const COUNT_DELAY = 150

export default class extends Controller {
  static targets = [ "display", "fields" ]
  static events = [ "change", "navigate", "expand" ]

  static values = {
    // The chosen values (one at most without multiple).
    value: Array,
    // The level on screen in drill mode: the values from the top down.
    path: Array,
    // The open branches in tree mode.
    expanded: Array,
    mode: { type: String, default: "drill" },
    multiple: Boolean,
    cascade: Boolean,
    // The most values a person may choose with multiple; 0 for no limit.
    max: Number,
    searchScope: { type: String, default: "level" },
    closeOnSelect: { type: Boolean, default: true },
    revealSelected: { type: Boolean, default: true },
    inline: Boolean,
    // Where a level is loaded from.
    url: String,
    // The panel's id.
    panel: String,
    // The form parameter the value submits as.
    name: String,
    // The words the controller writes.
    labels: Object
  }

  #booted = false
  #wired = null
  #highlighted = null
  #loads = new Map()
  #pending = null
  #countTimer = null
  #ids = 0
  #morphing = false

  connect() {
    this.#wire()
    this.#booted = true
    this.#render()
    this.#paint()
    if (this.inlineValue) this.#ensureTop()
  }

  disconnect() {
    this.#booted = false
    clearTimeout(this.#countTimer)
    for (const load of this.#loads.values()) load.abort?.abort()
    this.#loads.clear()
    this.#wired = null
    teardown(this)
  }

  // A script or a morph wrote the value: show it, and say nothing.
  valueValueChanged() {
    if (this.#booted) this.#paint()
  }

  pathValueChanged() {
    if (this.#booted) this.#render()
  }

  expandedValueChanged() {
    if (this.#booted) this.#render()
  }

  // The popover opened: go to the level holding the choice, from an empty
  // search, and load the top level when a url still owes it.
  opened(event) {
    if (event.target !== this.#popoverRoot()) return
    this.#input() && (this.#input().value = "")
    this.#highlight(null)
    if (this.revealSelectedValue && this.modeValue !== "tree") {
      const first = this.valueValue[0]
      const chain = first ? this.#chain(first) : []
      if (!first || chain.length) this.#setPath(chain.slice(0, -1), "reveal", { quiet: true })
    }
    this.#render()
    this.#ensureTop()
    this.#announceLevel()
  }

  // The popover closed: the search empties and a pending load is dropped.
  closed(event) {
    if (event.target !== this.#popoverRoot()) return
    this.#pending = null
    for (const [ key, load ] of this.#loads) {
      if (load.state === "loading") {
        load.abort?.abort()
        this.#loads.delete(key)
      }
    }
    const input = this.#input()
    if (input) input.value = ""
    this.#highlight(null)
    this.#render()
    this.#announce("")
  }

  // A button's command, commandfor this cascader: --clear empties the choice.
  command(event) {
    if (event.command !== "--clear" || !this.valueValue.length) return
    this.valueValue = []
    this.#paint()
    this.#emit([], null, "clear")
  }

  // A morph put the server's attributes back: once it is done, show the
  // controller's state again (and listen on a panel the morph replaced).
  morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.#booted) return
      if (this.#panel() !== this.#wired) {
        teardown(this)
        this.#wire()
      }
      this.#render()
      this.#paint()
    })
  }

  // --- wiring -------------------------------------------------------------

  #wire() {
    const panel = this.#panel()
    if (!panel) return
    this.#wired = panel
    const scope = scopeOf(this)
    scope.listen(panel, "click", (event) => this.#onClick(event))
    scope.listen(panel, "mousedown", (event) => this.#onMouseDown(event))
    scope.listen(panel, "pointermove", (event) => this.#onPointerMove(event))
    scope.listen(panel, "keydown", (event) => this.#onKeydown(event))
    scope.listen(panel, "input", (event) => this.#onInput(event))
    const content = panel.closest('[data-slot="popover-content"]')
    if (content) scope.listen(content, MOUNT_FOCUS, (event) => this.#onMountFocus(event, content))
  }

  #panel() {
    return this.panelValue ? document.getElementById(this.panelValue) : null
  }

  #popoverRoot() {
    return this.element.querySelector(':scope > [data-slot="popover"]')
  }

  #input() {
    return this.#panel()?.querySelector(SLOT("input")) ?? null
  }

  #list() {
    return this.#panel()?.querySelector(SLOT("list")) ?? null
  }

  // --- the rows -----------------------------------------------------------

  // Every real row, its row by value and the rows under each parent.
  #index() {
    const rows = Array.from(this.#list()?.querySelectorAll(ROW) ?? []).filter((row) => !row.hasAttribute("data-more"))
    const byValue = new Map()
    const children = new Map()
    for (const row of rows) {
      byValue.set(row.dataset.value, row)
      const parent = row.dataset.parent ?? ""
      if (!children.has(parent)) children.set(parent, [])
      children.get(parent).push(row)
    }
    return { rows, byValue, children }
  }

  // A value's ancestors and itself, top first, as values.
  #chain(value, index = this.#index()) {
    const chain = []
    const seen = new Set()
    let row = index.byValue.get(value)
    while (row && !seen.has(row.dataset.value)) {
      seen.add(row.dataset.value)
      chain.unshift(row.dataset.value)
      row = index.byValue.get(row.dataset.parent ?? "")
    }
    return chain
  }

  #query() {
    return (this.#input()?.value ?? "").trim().toLocaleLowerCase()
  }

  #matches(row, query) {
    if (!query) return true
    if ((row.dataset.label ?? "").toLocaleLowerCase().includes(query)) return true
    return (row.dataset.keywords ?? "").split("\n").some((word) => word && word.toLocaleLowerCase().includes(query))
  }

  // The path, without values no row carries.
  #path(index) {
    return this.pathValue.filter((value) => index.byValue.has(value))
  }

  // Which rows show, which branches read open, and whether the rows come
  // from many levels.
  #view(index = this.#index()) {
    const query = this.#query()
    const shown = new Set()
    let open = new Set(this.expandedValue)
    let deep = false
    if (this.modeValue === "tree") {
      if (query) {
        const keep = new Set()
        for (const row of index.rows) {
          if (this.#matches(row, query)) for (const value of this.#chain(row.dataset.value, index)) keep.add(value)
        }
        open = new Set([ ...open, ...keep ])
        for (const row of index.rows) if (keep.has(row.dataset.value)) shown.add(row)
      } else {
        for (const row of index.rows) {
          const ancestors = this.#chain(row.dataset.value, index).slice(0, -1)
          if (ancestors.every((value) => open.has(value))) shown.add(row)
        }
      }
      return { shown, open, deep, query, parent: "" }
    }
    const path = this.#path(index)
    const parent = path.at(-1) ?? ""
    const level = index.children.get(parent) ?? []
    if (!query || this.searchScopeValue === "level") {
      for (const row of level) if (this.#matches(row, query)) shown.add(row)
    } else {
      deep = true
      const within = this.searchScopeValue === "global" ? null : parent
      for (const row of index.rows) {
        if (shown.size >= DEEP_LIMIT) break
        if (!this.#matches(row, query)) continue
        if (within && !this.#chain(row.dataset.value, index).slice(0, -1).includes(within)) continue
        shown.add(row)
      }
    }
    return { shown, open, deep, query, parent }
  }

  // Shows the rows the view calls for, and the parts around them.
  #render() {
    const panel = this.#panel()
    const list = this.#list()
    if (!panel || !list) return
    const index = this.#index()
    const view = this.#view(index)
    const tree = this.modeValue === "tree"
    for (const row of index.rows) {
      this.#toggle(row, !view.shown.has(row))
      if (tree && row.hasAttribute("data-branch")) {
        const open = view.open.has(row.dataset.value)
        this.#write(row, "aria-expanded", String(open))
        this.#write(row, "data-expanded", open ? "" : null)
      }
    }
    let mores = 0
    for (const more of list.querySelectorAll(`${ROW}[data-more]`)) {
      const parent = more.dataset.parent ?? ""
      const visible = !view.query && (tree
        ? parent === "" || (view.open.has(parent) && view.shown.has(index.byValue.get(parent)))
        : parent === view.parent)
      this.#toggle(more, !visible)
      if (visible) mores += 1
    }
    this.#write(list, "data-search", view.deep ? "deep" : null)
    const path = tree ? [] : this.#path(index)
    const parentRow = index.byValue.get(view.parent)
    const name = view.deep && this.searchScopeValue === "global"
      ? this.#say("root_level")
      : parentRow?.dataset.label ?? this.#say("root_level")
    this.#write(list, "aria-label", name)
    this.#renderEmpty(panel, view.shown.size + mores, view)
    const back = panel.querySelector(SLOT("back"))
    if (back) this.#toggle(back, tree || path.length === 0)
    this.#renderTrail(panel, path, index)
    const input = this.#input()
    if (input && !input.dataset.placeholder) {
      const words = parentRow && !tree && this.searchScopeValue !== "global"
        ? this.#say("search_in", { label: parentRow.dataset.label })
        : this.#say("search")
      this.#write(input, "placeholder", words)
    }
    if (this.#highlighted && (this.#highlighted.hidden || !this.#highlighted.isConnected)) this.#highlight(null)
  }

  // The empty part: shown with no rows, saying why (loading, failed, none).
  #renderEmpty(panel, count, view) {
    const empty = panel.querySelector(SLOT("empty"))
    if (!empty) return
    const key = this.modeValue === "tree" ? "" : view.parent
    const load = view.query ? null : this.#loads.get(key)
    const state = load?.state === "error" ? "error" : load?.state === "loading" ? "loading" : "empty"
    this.#write(empty, "data-state", state)
    this.#toggle(empty, count > 0)
  }

  // The trail: the levels from the top, folded, the current one last.
  #renderTrail(panel, path, index) {
    const trail = panel.querySelector(SLOT("breadcrumb"))
    if (!trail) return
    const hidden = this.modeValue === "tree" || path.length === 0
    this.#toggle(trail, hidden)
    const key = hidden ? "" : path.join("\u0000")
    if (trail.dataset.trail === key) return
    trail.dataset.trail = key
    if (hidden) return
    const interactive = trail.hasAttribute("data-interactive")
    const nodes = path.map((value) => ({ value, label: index.byValue.get(value)?.dataset.label ?? value }))
    const segments = fold(nodes, Number(trail.dataset.maxSegments || 3), trail.dataset.collapse || "middle")
    const pieces = []
    segments.forEach((segment, position) => {
      if (position > 0) pieces.push(this.#piece("crumb-separator").firstElementChild)
      if (Array.isArray(segment)) {
        const ellipsis = this.#piece("crumb-ellipsis")
        ellipsis.title = segment.map((node) => node.label).join(` ${this.#say("path_separator")} `)
        pieces.push(ellipsis)
      } else if (segment === nodes.at(-1) || !interactive) {
        const current = this.#piece("crumb-current")
        current.textContent = segment.label
        if (segment !== nodes.at(-1)) current.removeAttribute("aria-current")
        pieces.push(current)
      } else {
        const button = this.#piece("crumb")
        button.textContent = segment.label
        button.dataset.depth = String(nodes.indexOf(segment) + 1)
        pieces.push(button)
      }
    })
    trail.replaceChildren(...pieces)
  }

  // --- the choice ---------------------------------------------------------

  // Every mark the choice decides: the rows, the counts, the trigger's
  // text, the form's fields and the root's empty state.
  #paint() {
    const index = this.#index()
    const chosen = new Set(this.valueValue)
    const below = new Map()
    for (const value of chosen) {
      for (const ancestor of this.#chain(value, index).slice(0, -1)) below.set(ancestor, (below.get(ancestor) ?? 0) + 1)
    }
    const partials = this.cascadeValue && this.multipleValue
    for (const row of index.rows) {
      const value = row.dataset.value
      const selected = chosen.has(value)
      const partial = partials && !selected && (below.get(value) ?? 0) > 0
      this.#write(row, "data-selected", selected ? "" : null)
      this.#write(row, "data-indeterminate", partial ? "" : null)
      this.#write(row, "aria-checked", partial ? "mixed" : null)
      this.#write(row, "aria-selected", String(selected))
      this.#write(row, "data-state", selected ? "selected" : partial ? "partial" : "unselected")
      if (row.hasAttribute("data-branch")) this.#paintCount(row, below.get(value) ?? 0)
    }
    this.#write(this.element, "data-empty", chosen.size ? null : "")
    for (const display of this.displayTargets) this.#paintDisplay(display, index, chosen)
    this.#paintFields()
  }

  // A branch's number: its count, or with multiple the chosen below it.
  #paintCount(row, chosenBelow) {
    const count = Number(row.dataset.count || 0)
    const counted = this.multipleValue && chosenBelow > 0
    const number = counted ? chosenBelow : count
    const tag = row.querySelector(SLOT("item-count"))
    if (tag) {
      if (tag.textContent !== String(number)) tag.textContent = String(number)
      this.#write(tag, "data-selected-count", counted ? "" : null)
      this.#toggle(tag, number <= 0)
    }
    const details = row.querySelector(SLOT("item-details"))
    if (details) {
      const words = [ this.#items(count) ]
      if (counted) words.push(this.#say("selected_count", { count: chosenBelow }))
      if (this.modeValue !== "tree") words.push(this.#say("branch"))
      const text = words.map((word) => `, ${word}`).join("")
      if (details.textContent !== text) details.textContent = text
    }
  }

  // The trigger's text, built from the pieces the server left.
  #paintDisplay(display, index, chosen) {
    const values = this.valueValue
    const settings = display.dataset
    const key = `${settings.display}|${values.join("\u0000")}|${values.map((value) => index.byValue.has(value)).join()}`
    if (display.dataset.painted === key) return
    const first = display.dataset.painted === undefined
    display.dataset.painted = key
    if (first) return
    const pieces = []
    if (!values.length) {
      const placeholder = this.#piece("placeholder")
      placeholder.textContent = settings.placeholder ?? ""
      pieces.push(placeholder)
    } else if (settings.display === "count" || (this.multipleValue && values.length > 1 && settings.display !== "list")) {
      pieces.push(document.createTextNode(this.#say("selected_count", { count: values.length })))
    } else if (settings.display === "list") {
      pieces.push(this.#listPiece(settings, index, chosen))
    } else {
      const chain = this.#chain(values[0], index)
      const nodes = (chain.length ? chain : [ values[0] ]).map((value) => ({
        value, label: index.byValue.get(value)?.dataset.label ?? value
      }))
      const leafRow = index.byValue.get(values[0])
      const icon = leafRow?.querySelector(SLOT("item-icon"))
      if (settings.showIcon !== undefined && icon) {
        const holder = this.#piece("icon")
        holder.replaceChildren(...Array.from(icon.childNodes, (node) => node.cloneNode(true)))
        pieces.push(holder)
      }
      const segments = settings.display === "leaf"
        ? [ nodes.at(-1) ]
        : fold(nodes, Number(settings.maxSegments || 3), settings.collapse || "middle")
      segments.forEach((segment, position) => {
        if (position > 0) pieces.push(this.#piece("separator").firstElementChild)
        if (Array.isArray(segment)) {
          const ellipsis = this.#piece("ellipsis")
          ellipsis.title = segment.map((node) => node.label).join(` ${this.#say("path_separator")} `)
          pieces.push(ellipsis)
        } else {
          const step = this.#piece(position === segments.length - 1 ? "segment" : "segment-muted")
          step.textContent = segment.label
          pieces.push(step)
        }
      })
    }
    display.replaceChildren(...pieces)
  }

  // A :list value: the names (a chosen branch standing for its subtree
  // with the parent strategy), then the number of chosen leaves.
  #listPiece(settings, index, chosen) {
    const piece = this.#piece("list")
    let values = this.valueValue
    if (settings.strategy === "parent") {
      values = values.filter((value) => !chosen.has(index.byValue.get(value)?.dataset.parent ?? ""))
    } else if (settings.strategy === "child") {
      const parents = new Set(this.valueValue.map((value) => index.byValue.get(value)?.dataset.parent))
      values = values.filter((value) => !parents.has(value))
    }
    piece.querySelector('[data-template-part="names"]').textContent =
      values.map((value) => index.byValue.get(value)?.dataset.label ?? value).join(", ")
    const count = piece.querySelector('[data-template-part="count"]')
    const words = settings.count ? JSON.parse(settings.count) : null
    if (words) {
      const leaves = this.valueValue.filter((value) => !index.byValue.get(value)?.hasAttribute("data-branch")).length
      count.textContent = `· ${(leaves === 1 ? words.one : words.other).replaceAll("%{count}", String(leaves))}`
    } else {
      count.remove()
    }
    return piece
  }

  // The hidden inputs a form submits.
  #paintFields() {
    if (!this.hasFieldsTarget || !this.nameValue) return
    const name = this.multipleValue ? `${this.nameValue}[]` : this.nameValue
    const current = Array.from(this.fieldsTarget.querySelectorAll("input"), (input) => input.value)
    if (current.join("\u0000") === this.valueValue.join("\u0000")) return
    this.fieldsTarget.replaceChildren(...this.valueValue.map((value) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = name
      input.value = value
      return input
    }))
  }

  // A person chose (or let go of) a row.
  #commit(row) {
    const value = row.dataset.value
    const current = this.valueValue
    const selecting = !this.multipleValue || !current.includes(value)
    if (selecting && row.hasAttribute("data-disabled")) return
    if (!this.multipleValue) {
      if (current[0] !== value) {
        this.valueValue = [ value ]
        this.#paint()
        this.#emit([ value ], row, "select")
      }
      if (this.closeOnSelectValue && !this.inlineValue) this.#close()
      else this.#clearQuery()
      return
    }
    let next
    if (this.cascadeValue) {
      next = this.#cascade(current, value, selecting)
      if (selecting && this.maxValue > 0 && next.length > this.maxValue && next.length > current.length) {
        this.#announce(this.#say("max_reached", { max: this.maxValue }))
        return
      }
      const before = new Set(current)
      const after = new Set(next)
      const swept = (selecting ? next : current)
        .filter((entry) => entry !== value && (selecting ? !before.has(entry) : !after.has(entry))).length
      if (swept > 0) {
        const key = selecting ? "cascade_selected" : "cascade_deselected"
        this.#announce(this.#say(key, { label: row.dataset.label, items: this.#items(swept) }))
      }
    } else if (current.includes(value)) {
      next = current.filter((entry) => entry !== value)
    } else if (this.maxValue <= 0 || current.length < this.maxValue) {
      next = [ ...current, value ]
    } else {
      this.#announce(this.#say("max_reached", { max: this.maxValue }))
      return
    }
    this.valueValue = next
    this.#paint()
    this.#clearQuery()
    this.#emit(next, row, selecting ? "select" : "deselect")
  }

  // The value with a row and its known subtree chosen (or let go), and
  // each ancestor chosen exactly when every choosable child of it is.
  #cascade(selected, value, select) {
    const index = this.#index()
    const next = new Set(selected)
    const choosable = (row) => row.hasAttribute("data-selectable")
    const walk = (row) => {
      if (row.dataset.value === value || choosable(row)) {
        if (select) next.add(row.dataset.value)
        else next.delete(row.dataset.value)
      }
      for (const child of index.children.get(row.dataset.value) ?? []) walk(child)
    }
    const start = index.byValue.get(value)
    if (start) walk(start)
    let parent = start?.dataset.parent ?? ""
    const seen = new Set([ value ])
    while (parent && !seen.has(parent)) {
      seen.add(parent)
      const parentRow = index.byValue.get(parent)
      const children = (index.children.get(parent) ?? []).filter(choosable)
      const full = children.length > 0 && children.every((child) => next.has(child.dataset.value)) &&
        Boolean(parentRow) && choosable(parentRow)
      if (full) next.add(parent)
      else next.delete(parent)
      parent = parentRow?.dataset.parent ?? ""
    }
    return Array.from(next)
  }

  #emit(values, row, reason) {
    const value = this.multipleValue ? values : (values[0] ?? "")
    const path = row ? this.#chain(row.dataset.value) : []
    const node = row ? { value: row.dataset.value, label: row.dataset.label } : null
    this.dispatch("change", { detail: { value, path, reason, node } })
  }

  #close() {
    const root = this.#popoverRoot()
    if (root) root.setAttribute(OPEN_VALUE, "false")
  }

  #clearQuery() {
    const input = this.#input()
    if (input && input.value) {
      input.value = ""
      this.#render()
    }
  }

  // --- moving through the tree -------------------------------------------

  // A press, Enter or Right on a branch: open its level (or expand it in a
  // tree), loading its children first when they are still to come.
  #navigate(row) {
    if (row.hasAttribute("data-disabled")) return
    const value = row.dataset.value
    if (this.modeValue === "tree") {
      const open = row.hasAttribute("data-expanded")
      if (!open && row.hasAttribute("data-unloaded")) return this.#request(row, { kind: "expand" })
      return this.#toggleExpanded(value)
    }
    const index = this.#index()
    const trail = this.#list()?.dataset.search === "deep" ? this.#chain(value, index) : [ ...this.#path(index), value ]
    if (row.hasAttribute("data-unloaded")) return this.#request(row, { kind: "trail", trail })
    this.#setPath(trail, "drill")
  }

  #setPath(trail, reason, { quiet = false } = {}) {
    const same = trail.length === this.pathValue.length && trail.every((value, position) => value === this.pathValue[position])
    const input = this.#input()
    if (input) input.value = ""
    this.#highlight(null)
    if (!same) this.pathValue = trail
    this.#render()
    if (quiet) return
    if (!same) this.dispatch("navigate", { detail: { path: trail, reason } })
    this.#announceLevel()
  }

  #popLevel() {
    this.#pending = null
    if (this.pathValue.length) this.#setPath(this.#path(this.#index()).slice(0, -1), "back")
  }

  #toggleExpanded(value) {
    const open = !this.expandedValue.includes(value)
    this.expandedValue = open ? [ ...this.expandedValue, value ] : this.expandedValue.filter((entry) => entry !== value)
    this.#render()
    this.dispatch("expand", { detail: { expanded: this.expandedValue, value, open } })
    const row = this.#index().byValue.get(value)
    const label = row?.dataset.label ?? value
    if (open) {
      const count = Number(row?.dataset.count || 0)
      this.#announce(this.#say("expanded_announcement", { label, items: this.#items(count) }))
    } else {
      this.#announce(this.#say("collapsed_announcement", { label }))
    }
  }

  // A row's press, Enter on it: load more, open a level, or choose.
  #activate(row) {
    if (!row || row.hasAttribute("data-disabled")) return
    if (row.hasAttribute("data-more")) return this.#loadMore(row)
    const branch = row.hasAttribute("data-branch")
    const selectable = row.hasAttribute("data-selectable")
    if (branch && !selectable) return this.#navigate(row)
    if (selectable) this.#commit(row)
  }

  // --- events -------------------------------------------------------------

  #onMountFocus(event, content) {
    if (event.target !== content) return
    const input = this.#input()
    if (!input) return
    event.preventDefault()
    input.focus()
  }

  #onClick(event) {
    const target = event.target
    if (!(target instanceof Element)) return
    if (target.closest(SLOT("back"))) {
      this.#popLevel()
      this.#input()?.focus()
      return
    }
    const crumb = target.closest(`button${SLOT("crumb")}`)
    if (crumb) {
      this.#pending = null
      this.#setPath(this.#path(this.#index()).slice(0, Number(crumb.dataset.depth)), "breadcrumb")
      this.#input()?.focus()
      return
    }
    if (target.closest(SLOT("retry"))) {
      this.#input()?.focus()
      const key = this.modeValue === "tree" ? "" : (this.#path(this.#index()).at(-1) ?? "")
      this.#load(key, "")
      return
    }
    const row = target.closest(ROW)
    if (!row || !this.#list()?.contains(row)) return
    const expander = target.closest(SLOT("item-expander"))
    if (expander) {
      if (row.hasAttribute("data-disabled")) {
        if (this.expandedValue.includes(row.dataset.value)) this.#toggleExpanded(row.dataset.value)
      } else {
        this.#navigate(row)
      }
      return
    }
    if (target.closest(SLOT("item-chevron")) && row.hasAttribute("data-selectable")) {
      this.#navigate(row)
      return
    }
    this.#highlight(row)
    this.#activate(row)
  }

  // A press anywhere in the panel but a control keeps focus in the field
  // (a disabled row takes no pointer, so its press lands on the list).
  #onMouseDown(event) {
    if (!(event.target instanceof Element)) return
    if (!event.target.closest('input, button, a[href], textarea, select, [tabindex]:not([tabindex="-1"])')) event.preventDefault()
  }

  #onPointerMove(event) {
    if (!(event.target instanceof Element)) return
    const row = event.target.closest(ROW)
    if (row && row !== this.#highlighted && !row.hasAttribute("data-disabled") && this.#list()?.contains(row)) {
      this.#highlight(row, { scroll: false })
    }
  }

  #onInput(event) {
    if (!event.target.matches?.(SLOT("input"))) return
    this.#highlight(null)
    this.#render()
    clearTimeout(this.#countTimer)
    this.#countTimer = setTimeout(() => this.#announceResults(), COUNT_DELAY)
  }

  #onKeydown(event) {
    const input = event.target
    if (!(input instanceof HTMLInputElement) || !input.matches(SLOT("input"))) return
    if (event.isComposing || event.keyCode === 229) return
    const atStart = input.selectionStart === 0 && input.selectionEnd === 0
    const atEnd = input.selectionStart === input.value.length && input.selectionEnd === input.value.length
    const rtl = getComputedStyle(input).direction === "rtl"
    const forward = rtl ? "ArrowLeft" : "ArrowRight"
    const backward = rtl ? "ArrowRight" : "ArrowLeft"
    switch (event.key) {
      case "ArrowDown":
        if (event.altKey) return
        event.preventDefault()
        this.#move(1)
        return
      case "ArrowUp":
        if (event.altKey) return
        event.preventDefault()
        this.#move(-1)
        return
      case "Enter":
        event.preventDefault()
        if (this.#highlighted) this.#activate(this.#highlighted)
        return
      case "Backspace":
        if (!input.value && this.modeValue !== "tree" && this.pathValue.length) {
          event.preventDefault()
          this.#popLevel()
        }
        return
      default:
        break
    }
    if (event.key === forward && atEnd) this.#forward(event)
    else if (event.key === backward && atStart) this.#backward(event)
  }

  // Right: open the highlighted branch; in a tree, step into an open one.
  #forward(event) {
    const row = this.#highlighted
    if (!row || !row.hasAttribute("data-branch")) return
    event.preventDefault()
    if (this.modeValue !== "tree" || !row.hasAttribute("data-expanded")) {
      this.#navigate(row)
      return
    }
    const next = this.#navigable()[this.#navigable().indexOf(row) + 1]
    if (next && Number(next.dataset.depth) === Number(row.dataset.depth) + 1) this.#highlight(next)
  }

  // Left: go up a level; in a tree, collapse an open branch or step to the
  // parent.
  #backward(event) {
    if (this.modeValue !== "tree") {
      if (this.pathValue.length) {
        event.preventDefault()
        this.#popLevel()
      }
      return
    }
    const row = this.#highlighted
    if (!row) return
    if (row.hasAttribute("data-branch") && row.hasAttribute("data-expanded") && this.expandedValue.includes(row.dataset.value)) {
      event.preventDefault()
      this.#toggleExpanded(row.dataset.value)
      return
    }
    const parent = this.#index().byValue.get(row.dataset.parent ?? "")
    if (parent && !parent.hidden) {
      event.preventDefault()
      this.#highlight(parent)
    }
  }

  // The rows the arrows walk: shown and not disabled, in order.
  #navigable() {
    return Array.from(this.#list()?.querySelectorAll(ROW) ?? [])
      .filter((row) => !row.hidden && !row.hasAttribute("data-disabled"))
  }

  // One step down or up. Past either end the highlight clears, and the
  // next step wraps; past the last row a footer's first control takes
  // focus when the panel has one.
  #move(step) {
    const rows = this.#navigable()
    const at = this.#highlighted ? rows.indexOf(this.#highlighted) : -1
    if (at === -1) {
      this.#highlight(step > 0 ? rows[0] ?? null : rows.at(-1) ?? null)
      return
    }
    const next = rows[at + step]
    if (!next && step > 0) {
      const footer = this.#panel()?.querySelector(FOOTER)
      const stop = footer?.matches(TABBABLE) ? footer : footer?.querySelector(TABBABLE)
      if (stop) {
        this.#highlight(null)
        stop.focus()
        return
      }
    }
    this.#highlight(next ?? null)
  }

  #highlight(row, { scroll = true } = {}) {
    if (this.#highlighted && this.#highlighted !== row) this.#highlighted.removeAttribute("data-highlighted")
    this.#highlighted = row
    const input = this.#input()
    if (row) {
      row.setAttribute("data-highlighted", "")
      if (input) this.#write(input, "aria-activedescendant", row.id || null)
      if (scroll) this.#reveal(row)
    } else if (input) {
      this.#write(input, "aria-activedescendant", null)
    }
  }

  // Scrolls the list (and nothing else) to bring a row into view.
  #reveal(row) {
    const scroller = row.closest(SLOT("list-scroll"))
    if (!scroller) return
    const box = scroller.getBoundingClientRect()
    const rect = row.getBoundingClientRect()
    if (rect.top < box.top + 4) scroller.scrollTop -= box.top + 4 - rect.top
    else if (rect.bottom > box.bottom - 4) scroller.scrollTop += rect.bottom - box.bottom + 4
  }

  // --- loading ------------------------------------------------------------

  // The top level, when a url still owes it.
  #ensureTop() {
    if (this.urlValue && this.#panel()?.hasAttribute("data-unloaded") && !this.#loads.has("")) this.#load("", "")
  }

  // Asks for a branch's children and holds the move until they land.
  #request(row, intent) {
    this.#pending = { value: row.dataset.value, ...intent }
    this.#load(row.dataset.value, "")
    this.#announce(this.#say("loading"))
  }

  #loadMore(more) {
    if (more.dataset.state === "loading") return
    this.#load(more.dataset.parent ?? "", more.dataset.cursor ?? "")
  }

  async #load(parent, cursor) {
    if (!this.urlValue || this.#loads.get(parent)?.state === "loading") return
    const abort = new AbortController()
    this.#loads.set(parent, { state: "loading", abort, cursor })
    this.#paintLoads()
    try {
      const url = new URL(this.urlValue, document.baseURI)
      url.searchParams.delete("parent")
      url.searchParams.delete("cursor")
      if (parent) url.searchParams.set("parent", parent)
      if (cursor) url.searchParams.set("cursor", cursor)
      const response = await fetch(url, { headers: { Accept: "text/html" }, signal: abort.signal })
      if (!response.ok) throw new Error(`${response.status}`)
      const level = levelIn(await response.text(), parent, cursor)
      if (!level) throw new Error("no level")
      if (this.#loads.get(parent)?.abort !== abort || !this.#booted) return
      this.#loads.delete(parent)
      this.#insert(parent, level)
      this.#settle(parent)
    } catch (error) {
      if (this.#loads.get(parent)?.abort !== abort) return
      if (abort.signal.aborted) {
        this.#loads.delete(parent)
      } else {
        this.#loads.set(parent, { state: "error", cursor })
        this.#announce(this.#say("error"))
      }
      this.#paintLoads()
      this.#render()
    }
  }

  // The level's rows go in after the parent's subtree (the top level's at
  // the end), at their depth, disabled under a disabled parent.
  #insert(parent, level) {
    const list = this.#list()
    if (!list) return
    const index = this.#index()
    const parentRow = parent ? index.byValue.get(parent) : null
    const base = parentRow ? Number(parentRow.dataset.depth) + 1 : 0
    list.querySelector(`${ROW}[data-more][data-parent="${CSS.escape(parent)}"]`)?.remove()
    let anchor = null
    if (parentRow) {
      const all = Array.from(list.querySelectorAll(ROW))
      const from = all.indexOf(parentRow)
      anchor = all.slice(from + 1).find((row) => Number(row.dataset.depth) <= Number(parentRow.dataset.depth)) ?? null
    }
    const tree = this.modeValue === "tree"
    for (const row of Array.from(level.children)) {
      if (!row.matches(ROW)) continue
      const depth = base + Number(row.dataset.depth || 0)
      row.dataset.depth = String(depth)
      row.id = `${this.panelValue}-loaded-${this.#ids += 1}`
      if (tree) row.setAttribute("aria-level", String(depth + 1))
      if (parentRow?.hasAttribute("data-disabled")) {
        row.setAttribute("data-disabled", "")
        row.setAttribute("aria-disabled", "true")
        row.removeAttribute("data-selectable")
      }
      list.insertBefore(row, anchor)
    }
    parentRow?.removeAttribute("data-unloaded")
    if (!parent) this.#panel()?.removeAttribute("data-unloaded")
    this.#paintLoads()
    this.#paint()
    this.#render()
  }

  // A load landed: make the move it held, unless the person moved on.
  #settle(parent) {
    const pending = this.#pending
    if (!pending || pending.value !== parent) {
      this.#announceLevel()
      return
    }
    this.#pending = null
    const row = this.#index().byValue.get(parent)
    if (!row || row.hasAttribute("data-disabled")) return
    if (pending.kind === "expand") this.#toggleExpanded(parent)
    else this.#setPath(pending.trail, "drill")
  }

  // Each loading or failed level shows it on its branch's chevron (or
  // expander) and on its Load more row; the empty part shows the level on
  // screen's.
  #paintLoads() {
    const list = this.#list()
    if (!list) return
    for (const row of list.querySelectorAll(ROW)) {
      const more = row.hasAttribute("data-more")
      const load = this.#loads.get(more ? row.dataset.parent ?? "" : row.dataset.value)
      const state = load?.state === "loading" ? "loading" : load?.state === "error" ? "error" : "idle"
      if (more) {
        this.#write(row, "data-state", state)
        continue
      }
      for (const box of row.querySelectorAll(`${SLOT("item-chevron")}, ${SLOT("item-expander")}`)) {
        this.#write(box, "data-state", state)
      }
    }
    this.#render()
  }

  // --- the live region ----------------------------------------------------

  #announceLevel() {
    const index = this.#index()
    const view = this.#view(index)
    const count = view.shown.size
    const parentRow = index.byValue.get(view.parent)
    if (this.#loads.get(view.parent)?.state === "loading") return this.#announce(this.#say("loading"))
    const text = parentRow && this.modeValue !== "tree"
      ? this.#say("level_announcement", { label: parentRow.dataset.label, depth: this.#path(index).length + 1, items: this.#items(count) })
      : this.#say("root_announcement", { items: this.#items(count) })
    this.#announce(text)
  }

  #announceResults() {
    const view = this.#view()
    if (!view.query) return this.#announceLevel()
    const count = Array.from(view.shown).filter((row) => this.#matches(row, view.query)).length
    this.#announce(count === 0 ? this.#say("empty") : count === 1 ? this.#say("result") : this.#say("results", { count }))
  }

  // Clears the region, then writes a frame later, so a repeat is heard.
  #announce(text) {
    const status = this.#panel()?.querySelector(SLOT("status"))
    if (!status) return
    status.textContent = ""
    if (text) requestAnimationFrame(() => { status.textContent = text })
  }

  // --- helpers ------------------------------------------------------------

  #say(key, values = {}) {
    let text = this.labelsValue?.[key] ?? ""
    for (const [ name, value ] of Object.entries(values)) text = text.replaceAll(`%{${name}}`, String(value))
    return text
  }

  #items(count) {
    return this.#say(count === 1 ? "item" : "items", { count })
  }

  // A copy of one of the pieces the server left in the root's template.
  #piece(name) {
    const template = this.element.querySelector(`:scope > template${SLOT("templates")}`)
    const piece = template?.content.querySelector(`[data-template="${name}"]`)
    const copy = piece ? piece.cloneNode(true) : document.createElement("span")
    copy.removeAttribute("data-template")
    return copy
  }

  #toggle(element, hidden) {
    if (element.hidden !== hidden) element.hidden = hidden
  }

  // Sets an attribute only when it differs; null removes it.
  #write(element, name, text) {
    if (text === null || text === undefined) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== text) {
      element.setAttribute(name, text)
    }
  }
}

// A path folded to at most max steps: an array stands for the hidden ones.
function fold(nodes, max, collapse) {
  if (collapse === "none" || max <= 0 || nodes.length <= max) return nodes
  if (collapse === "start") return [ nodes.slice(0, nodes.length - max), ...nodes.slice(nodes.length - max) ]
  const tail = nodes.slice(nodes.length - (max - 1))
  const hidden = nodes.slice(1, nodes.length - tail.length)
  return hidden.length ? [ nodes[0], hidden, ...tail ] : nodes
}

// The level a url answered: the template for this parent and page.
function levelIn(text, parent, cursor) {
  const doc = new DOMParser().parseFromString(text, "text/html")
  const levels = Array.from(doc.querySelectorAll('template[data-slot="reui-cascader-level"]'))
  const level = levels.find((template) => (template.dataset.parent ?? "") === parent && (template.dataset.cursor ?? "") === (cursor ?? "")) ??
    (levels.length === 1 ? levels[0] : null)
  return level ? document.importNode(level.content, true) : null
}
