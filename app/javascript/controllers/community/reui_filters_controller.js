// Filters: the query a person edits, kept here and drawn as chips or as
// the condition builder. The server renders the query; this keeps it in
// step after every edit, adding a chip or a row from the templates the
// component renders beside the chrome.
//
// A popover's panel is empty until it opens: a press on a chip's
// condition or value, a builder cell or Add filter clones the editor
// it needs into the panel first (the condition menu, the field's options,
// a text box, a range, True or False, the field picker, or the field's
// own editor), filled for the rule. Picking a field adds a rule and opens
// its condition menu; picking a condition while building opens the value
// editor. A menu commits on each pick (a several-pick list stays open), a
// box on Enter or Apply. The kebab duplicates, negates, wraps, moves or
// removes. The chip row is one Tab stop with the arrows between chips,
// Alt with an arrow moving one, Delete removing one and Enter opening its
// next step; the builder is one Tab stop with the arrows between cells,
// Alt with ArrowUp or ArrowDown moving a row. A grip drags a row after 5px
// of travel, onto a line between rows or into a group (Alt copies).
//
// Every edit writes the query value and the hidden input, speaks the
// count, and dispatches change with { value, reason }. A script or a
// morph writing the query value redraws with no event; a button's
// command "--query" sets the query to the button's value.
//
// Adapted from ReUI's filters (MIT, Copyright (c) 2025 Keenthemes Inc),
// https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"

const TOKEN = "__RID__"
const OPEN = "data-poetry--core--popover-open-value"
const SEP = "\u001f"
const TRAVEL = 5
const SEAM = 6
const ROW = '[data-slot="reui-filters-row"]'
const CELL = "[data-reui-filters-cell]"
const SURFACE = "[data-reui-filters-surface]"
const MULTI = new Set(["many"])

export default class extends Controller {
  static targets = ["input", "status", "toolbar", "panel"]
  static events = ["change"]
  static values = { query: Object, schema: Object, words: Object, settings: Object }

  #booted = false
  #query = null
  #fields = new Map()
  #leaves = []
  #seq = 0
  #pending = new Set()
  #wired = new WeakSet()
  #sessions = new WeakMap()
  #focus = null
  #drag = null
  #suppressClick = false

  connect() {
    this.#index()
    this.#query = normalize(this.queryValue)
    this.#wire(this.element, "root")
    const advanced = this.element.querySelector('[data-reui-filters-holder="advanced"]')
    if (advanced) {
      const content = this.#contentOf(advanced.querySelector('[data-reui-filters-segment="advanced"]'))
      if (content) this.#wire(content, "panel")
    }
    this.element.addEventListener("poetry:menu:select", this.#onMenuSelect)
    this.#booted = true
    this.#render()
    this.#readouts()
  }

  disconnect() {
    this.#booted = false
    this.element.removeEventListener("poetry:menu:select", this.#onMenuSelect)
    this.#endDrag()
  }

  // A script or a morph wrote the query: draw it, say nothing.
  queryValueChanged(value) {
    if (!this.#booted) return
    if (JSON.stringify(value) === JSON.stringify(this.#query)) return
    this.#query = normalize(value)
    this.#render()
    this.#readouts()
  }

  // A button's command: "--query" sets the query to the button's value.
  command(event) {
    if (event.command !== "--query") return
    try {
      this.#adopt(normalize(JSON.parse(event.source?.value || "{}")))
    } catch {
      // A value that is not a query changes nothing.
    }
  }

  // ------------------------------------------------------------------
  // The schema.

  #index() {
    this.#fields.clear()
    this.#leaves = []
    const walk = (list) => {
      for (const field of list || []) {
        this.#fields.set(field.path.join(SEP), field)
        if (field.children) walk(field.children)
        else if (!field.disabled) this.#leaves.push(field)
      }
    }
    walk(this.schemaValue.fields)
  }

  #field(path) {
    return this.#fields.get((path || []).join(SEP))
  }

  #operators(field) {
    return (field && this.schemaValue.operators?.[field.operators]) || []
  }

  #operator(field, value) {
    return this.#operators(field).find((operator) => operator.value === value)
  }

  #options(field) {
    return (field && this.schemaValue.options?.[field.options]) || []
  }

  #option(field, value) {
    return this.#options(field).find((option) => option.value === String(value))
  }

  #chain(path) {
    const chain = []
    for (let at = 1; at <= path.length; at++) {
      const field = this.#field(path.slice(0, at))
      if (!field) break
      chain.push(field)
    }
    return chain
  }

  #word(key, vars = {}) {
    let text = this.wordsValue[key] ?? key
    for (const [name, value] of Object.entries(vars)) text = text.replaceAll(`%{${name}}`, String(value))
    return text
  }

  // ------------------------------------------------------------------
  // The query.

  #find(id, node = this.#query, parent = null, index = -1) {
    if (node.id === id) return { node, parent, index }
    if (node.type !== "group") return null
    for (let at = 0; at < node.rules.length; at++) {
      const found = this.#find(id, node.rules[at], node, at)
      if (found) return found
    }
    return null
  }

  #nextId() {
    let id
    do {
      id = `${this.settingsValue.id}-f${++this.#seq}`
    } while (this.#find(id))
    return id
  }

  // A person's edit: keep it, write it, draw it, say it.
  #commit(next, reason, announcement) {
    if (JSON.stringify(next) === JSON.stringify(this.#query)) return
    this.#query = next
    this.queryValue = next
    this.#render()
    this.#readouts()
    this.#announce(announcement ?? (["add", "remove", "duplicate", "clear"].includes(reason) ? this.#countSentence() : ""))
    this.dispatch("change", { detail: { value: clone(next), reason } })
  }

  // A page or a script set the query.
  #adopt(next) {
    this.#query = next
    this.queryValue = next
    this.#render()
    this.#readouts()
  }

  #edit(reason, mutate, announcement) {
    const next = clone(this.#query)
    if (mutate(next) === false) return
    this.#commit(next, reason, announcement)
  }

  #updateRule(id, changes) {
    this.#edit("update", (query) => {
      const found = this.#find(id, query)
      if (!found || found.node.type !== "rule") return false
      Object.assign(found.node, changes)
      if (found.node.value === undefined) delete found.node.value
      if (!found.node.negated) delete found.node.negated
    })
  }

  #remove(id) {
    const wasGroup = this.#find(id)?.node.type === "group"
    this.#edit("remove", (query) => {
      const prune = (group) => {
        group.rules = group.rules.filter((child) => child.id !== id)
        for (const child of group.rules) if (child.type === "group") prune(child)
        group.rules = group.rules.filter((child) => child.type !== "group" || child.rules.length > 0)
      }
      prune(query)
    }, wasGroup ? this.#word("group_removed") : undefined)
  }

  #duplicate(id) {
    this.#edit("duplicate", (query) => {
      const found = this.#find(id, query)
      if (!found?.parent) return false
      const copy = (node) => ({ ...clone(node), id: this.#nextId(), ...(node.type === "group" ? { rules: node.rules.map(copy) } : {}) })
      found.parent.rules.splice(found.index + 1, 0, copy(found.node))
    })
  }

  #negate(id) {
    const found = this.#find(id)
    const rule = found?.node
    const field = rule && this.#field(rule.path)
    if (!field) return
    const operator = this.#operator(field, rule.operator)
    const inverse = operator?.inverse && this.#operator(field, operator.inverse)
    this.#edit("negate", (query) => {
      const node = this.#find(id, query).node
      if (inverse) node.operator = inverse.value
      else if (node.negated) delete node.negated
      else node.negated = true
    })
  }

  #moveBy(id, delta) {
    const found = this.#find(id)
    if (!found?.parent) return
    const to = found.index + delta
    if (to < 0 || to >= found.parent.rules.length) return
    this.#edit("reorder", (query) => {
      const { parent, index } = this.#find(id, query)
      const [node] = parent.rules.splice(index, 1)
      parent.rules.splice(to, 0, node)
    }, this.#word("reorder_announcement", { label: this.#nodeLabel(found.node), position: to + 1, total: found.parent.rules.length }))
  }

  #moveTo(id, parentId, index, copy = false) {
    const found = this.#find(id)
    if (!found?.parent) return
    if (!copy && this.#contains(found.node, parentId)) return
    this.#edit(copy ? "duplicate" : "reorder", (query) => {
      const source = this.#find(id, query)
      const destination = this.#find(parentId, query)?.node
      if (!destination || destination.type !== "group") return false
      let at = index
      let node = source.node
      if (copy) {
        const fresh = (entry) => ({ ...clone(entry), id: this.#nextId(), ...(entry.type === "group" ? { rules: entry.rules.map(fresh) } : {}) })
        node = fresh(source.node)
      } else {
        if (source.parent.id === parentId && source.index < index) at -= 1
        if (source.parent.id === parentId && at === source.index) return false
        source.parent.rules.splice(source.index, 1)
      }
      destination.rules.splice(Math.max(0, Math.min(at, destination.rules.length)), 0, node)
    })
  }

  #contains(node, id) {
    if (node.id === id) return true
    return node.type === "group" && node.rules.some((child) => this.#contains(child, id))
  }

  #nodeLabel(node) {
    if (node.type === "group") return node.combinator === "and" ? this.#word("group_all") : this.#word("group_any")
    return this.#pathText(node.path)
  }

  #countSentence() {
    const count = flatten(this.#query).length
    return count === 1 ? this.#word("count_one") : this.#word("count_other", { count })
  }

  // ------------------------------------------------------------------
  // Listening, at the root and on each panel this fills or owns.

  #wire(element, kind) {
    if (this.#wired.has(element)) return
    this.#wired.add(element)
    if (kind !== "root") element.setAttribute("data-reui-filters-surface", kind)
    element.addEventListener("click", (event) => this.#guard(event, element, () => this.#beforeOpen(event)), true)
    element.addEventListener("keydown", (event) => this.#guard(event, element, () => this.#beforeOpenKey(event)), true)
    element.addEventListener("click", (event) => this.#guard(event, element, () => this.#onClick(event)))
    element.addEventListener("keydown", (event) => this.#guard(event, element, () => this.#onKeydown(event)))
    element.addEventListener("change", (event) => this.#guard(event, element, () => this.#onChange(event)))
    if (kind === "editor") {
      element.addEventListener("community--reui-cascader:change", (event) => this.#onSelect(event, element))
      element.addEventListener("poetry:toggle-group:change", (event) => this.#onCustom(event, element))
      element.addEventListener("poetry:radio-group:change", (event) => this.#onCustom(event, element))
      element.addEventListener("poetry:checkbox:change", (event) => this.#onCustom(event, element))
      element.addEventListener("poetry:switch:change", (event) => this.#onCustom(event, element))
    } else {
      element.addEventListener("pointerdown", (event) => this.#guard(event, element, () => this.#onPointerDown(event)))
      element.addEventListener("focusin", (event) => this.#guard(event, element, () => this.#onFocusIn(event)))
    }
  }

  // An event is the listener's own when it rose from its element and not
  // from a panel inside it that listens for itself.
  #guard(event, element, handle) {
    if (!(event.target instanceof Element)) return
    const surface = event.target.closest(SURFACE)
    if (element === this.element ? surface && this.element.contains(surface) : surface !== element) return
    handle()
  }

  #contentOf(trigger) {
    const id = trigger?.getAttribute("aria-controls")
    return id ? document.getElementById(id) : null
  }

  #holderOf(trigger) {
    return trigger?.closest('[data-slot="popover"]')
  }

  #nodeOf(element) {
    const owner = element?.closest("[data-rule-id], [data-reui-filters-node]")
    return owner?.dataset.ruleId || owner?.dataset.reuiFiltersNode || null
  }

  // A press about to open a popover: fill its panel first.
  #beforeOpen(event) {
    const trigger = event.target.closest("[data-reui-filters-segment]")
    if (!trigger || trigger.disabled) return
    if (this.#suppressClick) {
      this.#suppressClick = false
      event.preventDefault()
      event.stopPropagation()
      return
    }
    const part = trigger.dataset.reuiFiltersSegment
    if (part === "menu") return this.#prepareMenu(trigger)
    if (part === "advanced" || trigger.getAttribute("aria-expanded") === "true") return
    this.#prepare(trigger)
  }

  #beforeOpenKey(event) {
    const trigger = event.target.closest('[data-reui-filters-segment="menu"]')
    if (trigger && ["Enter", " ", "ArrowDown", "ArrowUp"].includes(event.key)) this.#prepareMenu(trigger)
  }

  // ------------------------------------------------------------------
  // Filling a panel.

  #prepare(trigger, options = {}) {
    const part = trigger.dataset.reuiFiltersSegment
    const content = this.#contentOf(trigger)
    if (!content) return
    const ruleId = part === "builder" ? null : this.#nodeOf(trigger)
    const rule = ruleId ? this.#find(ruleId)?.node : null
    const field = rule ? this.#field(rule.path) : null
    const session = { part, ruleId, trigger, holder: this.#holderOf(trigger), building: options.building ?? false }
    let editor
    if (part === "builder" || part === "field") {
      editor = this.#picker(rule)
      session.kind = "fields"
    } else if (part === "operator" && field) {
      editor = this.#operatorMenu(rule, field)
      session.kind = "operators"
      session.building = !rule.operator
    } else if (part === "value" && field) {
      ;({ editor, kind: session.kind, multiple: session.multiple } = this.#valueEditor(rule, field))
    }
    if (!editor) return
    content.replaceChildren(editor)
    content.setAttribute("aria-label", field?.label || this.#word(part === "builder" ? "add_filter" : "fields_label"))
    this.#wire(content, "editor")
    this.#sessions.set(content, session)
  }

  #clone(name) {
    const template = this.element.querySelector(`template[data-reui-filters-template="${CSS.escape(name)}"]`)
    if (!template) return null
    const fragment = template.content.cloneNode(true)
    const fresh = `k${++this.#seq}`
    for (const element of fragment.querySelectorAll("*")) {
      for (const attribute of [...element.attributes]) {
        if (attribute.value.includes(TOKEN)) element.setAttribute(attribute.name, attribute.value.replaceAll(TOKEN, fresh))
      }
    }
    this.#fillIcons(fragment)
    return fragment.firstElementChild
  }

  #icon(key) {
    if (!key) return null
    const template = this.element.querySelector(`template[data-reui-filters-template="icon:${CSS.escape(key)}"]`)
    return template ? template.content.cloneNode(true) : null
  }

  #fillIcons(root) {
    for (const slot of root.querySelectorAll("[data-reui-filters-icon]")) {
      const icon = this.#icon(slot.dataset.reuiFiltersIcon)
      if (icon) slot.replaceChildren(icon)
    }
  }

  // A list from its template: the cascader inline, its rows ordered and
  // marked for the rule before it connects.
  #list(name, { kind, selected = [], order = null, dividers = [], searchable = true, placeholder, label, width, path } = {}) {
    const editor = this.#clone(name)
    if (!editor) return null
    if (kind) editor.dataset.reuiFiltersEditor = kind
    if (width) editor.className = width
    editor.setAttribute("data-reui-filters-searchable", String(searchable))
    const root = editor.querySelector("[data-reui-filters-menu]")
    root.setAttribute("data-community--reui-cascader-value-value", JSON.stringify(selected))
    if (path) root.setAttribute("data-community--reui-cascader-path-value", JSON.stringify(path))
    const rows = new Map([...root.querySelectorAll('[data-slot="reui-cascader-item"]')].map((row) => [row.dataset.value, row]))
    if (order) {
      for (const value of order) {
        const row = rows.get(value)
        if (row) row.parentElement.append(row)
      }
    }
    for (const value of dividers) rows.get(value)?.setAttribute("data-reui-filters-divider", "")
    const input = root.querySelector('input[role="combobox"]')
    if (input && placeholder) input.placeholder = placeholder
    if (input && label) input.setAttribute("aria-label", label)
    return editor
  }

  // The field picker, opened at the level holding the rule's field.
  #picker(rule) {
    const path = rule ? rule.path.slice(0, -1).map((_, at) => JSON.stringify(rule.path.slice(0, at + 1))) : []
    return this.#list("picker", { kind: "fields", label: this.#word("fields_label"), width: "w-auto min-w-56 gap-0 p-0", path })
  }

  #operatorMenu(rule, field) {
    return this.#list(`operators:${field.operators}`, {
      kind: "operators", selected: rule.operator ? [rule.operator] : [], searchable: false,
      placeholder: this.#word("search_operators"), label: field.label, width: "w-auto min-w-40 gap-0 p-0"
    })
  }

  #valueEditor(rule, field) {
    const operator = this.#operator(field, rule.operator)
    const arity = operator?.arity || "one"
    if (arity === "none") return {}
    if (field.editor) {
      const editor = this.#clone(`custom:${field.path.join(SEP)}`)
      this.#seedCustom(editor, field, rule.value)
      return { editor, kind: `custom:${field.editor}` }
    }
    if (arity === "range") return { editor: this.#rangeEditor(rule, field), kind: "range" }
    const optionBacked = ["select", "multiselect"].includes(field.type) || field.options
    if (optionBacked) {
      const multiple = MULTI.has(arity)
      return { editor: this.#optionEditor(rule, field, multiple), kind: "options", multiple }
    }
    if (field.type === "boolean") {
      const selected = typeof rule.value === "boolean" ? [String(rule.value)] : []
      const editor = this.#list("editor:boolean", { kind: "boolean", selected, searchable: false, label: field.label, width: "w-40 min-w-0 gap-0 p-0" })
      return { editor, kind: "boolean" }
    }
    const kind = field.type === "number" ? "number" : "text"
    const editor = this.#clone(`editor:${kind}`)
    if (field.className) editor.className = `${editor.className} ${field.className}`
    const input = editor.querySelector('[data-reui-filters-input="value"]')
    input.value = rule.value === undefined || rule.value === null ? "" : String(rule.value)
    input.placeholder = field.placeholder || (kind === "text" ? this.#word("value_placeholder") : "")
    input.setAttribute("aria-label", field.label)
    return { editor, kind }
  }

  #rangeEditor(rule, field) {
    const editor = this.#clone("editor:range")
    const [from, to] = Array.isArray(rule.value) ? rule.value : []
    const set = (bound, value, labelKey) => {
      const input = editor.querySelector(`[data-reui-filters-input="${bound}"]`)
      input.value = value === undefined || value === null ? "" : String(value)
      input.setAttribute("aria-label", this.#word(labelKey, { field: field.label }))
    }
    set("from", from, "range_from")
    set("to", to, "range_to")
    return editor
  }

  // The options, picked ones first when the field pins them and the
  // exclusive one last, each group sorted by label when the field asks.
  #optionEditor(rule, field, multiple) {
    const picked = new Set(values(rule.value).map(String))
    const options = this.#options(field)
    const exclusive = options.filter((option) => option.exclusive)
    const rest = options.filter((option) => !option.exclusive)
    const sort = (list) => (field.sort === "label" ? [...list].sort((a, b) => a.label.localeCompare(b.label)) : list)
    const chosen = field.pin ? sort(rest.filter((option) => picked.has(option.value))) : []
    const others = sort(field.pin ? rest.filter((option) => !picked.has(option.value)) : rest)
    const ordered = [...chosen, ...others, ...sort(exclusive)]
    const dividers = ordered.filter((option, index) => index > 0 &&
      ((chosen.length && index === chosen.length) || (option.exclusive && !ordered[index - 1].exclusive))).map((option) => option.value)
    return this.#list(`options:${field.options}:${multiple ? "many" : "one"}`, {
      kind: "options", selected: [...picked], order: ordered.map((option) => option.value), dividers,
      searchable: field.searchable !== false, placeholder: field.placeholder || this.#word("search_options"),
      label: field.label, width: ["w-48 min-w-0 gap-0 p-0", field.className].filter(Boolean).join(" ")
    })
  }
  // A field's own editor, showing the rule's value before it connects.
  #seedCustom(editor, field, value) {
    if (!editor) return
    const picked = new Set(values(value).map(String))
    for (const item of editor.querySelectorAll('[data-slot="toggle-group-item"]')) {
      const on = picked.has(item.dataset.value)
      item.toggleAttribute("data-pressed", on)
      item.setAttribute("aria-pressed", String(on))
    }
    const radios = editor.querySelector('[data-slot="radio-group"]')
    if (radios) radios.setAttribute("data-poetry--core--radio-group-value-value", value === undefined || value === null ? "" : String(value))
    for (const box of editor.querySelectorAll("[data-reui-filters-check]")) setChecked(box, picked.has(box.dataset.reuiFiltersCheck))
    const toggle = editor.querySelector('[data-slot="switch"]')
    if (toggle) setChecked(toggle, value === true)
    const select = editor.querySelector("select")
    if (select) {
      for (const option of select.options) option.toggleAttribute("selected", option.value === (value ?? "").toString())
    }
    this.#tally(editor, picked.size)
  }

  #tally(editor, count) {
    const tally = editor.querySelector("[data-reui-filters-tally]")
    if (tally) tally.textContent = this.#word("value_count", { count })
    const clear = editor.querySelector('[data-reui-filters-do="clear-picks"]')
    if (clear) clear.disabled = count === 0
  }

  // ------------------------------------------------------------------
  // Opening and closing.

  #open(trigger, options = {}) {
    const holder = this.#holderOf(trigger)
    if (!holder || holder.hidden) return
    this.#prepare(trigger, options)
    holder.setAttribute(OPEN, "true")
  }

  #close(session) {
    session?.holder?.setAttribute(OPEN, "false")
  }

  // Runs once the popover has closed (its exit run), or soon after.
  #afterClose(holder, run) {
    let done = false
    const go = () => {
      if (done) return
      done = true
      holder?.removeEventListener("poetry:popover:closed", go)
      requestAnimationFrame(() => run())
    }
    holder?.addEventListener("poetry:popover:closed", go)
    setTimeout(go, 350)
  }

  #segment(ruleId, part) {
    const owner = this.#elementOf(ruleId)
    return owner?.querySelector(`[data-reui-filters-segment="${part}"]`) || null
  }

  #elementOf(id) {
    if (!id) return null
    const escaped = CSS.escape(id)
    const own = this.element.querySelector(`[data-rule-id="${escaped}"], [data-reui-filters-node="${escaped}"]`)
    if (own) return own
    const panel = this.hasPanelTarget ? this.panelTarget : null
    return panel?.querySelector(`[data-reui-filters-node="${escaped}"]`) || null
  }

  // ------------------------------------------------------------------
  // What a panel's editor says.

  // A pick in a list: the cascader's change, its node the row pressed.
  #onSelect(event, content) {
    const session = this.#sessions.get(content)
    const detail = event.detail || {}
    const value = detail.node?.value ?? [].concat(detail.value ?? []).at(-1)
    if (!session || value === undefined) return
    if (session.kind === "fields") {
      if (detail.node && (detail.node.children?.length || detail.node.branch)) return
      return this.#pickField(session, JSON.parse(value))
    }
    const rule = this.#find(session.ruleId)?.node
    const field = rule && this.#field(rule.path)
    if (!field) return this.#close(session)
    if (session.kind === "operators") return this.#pickOperator(session, rule, field, value)
    if (session.kind === "boolean") {
      this.#close(session)
      if (detail.reason === "deselect") return
      return this.#updateRule(rule.id, { value: value === "true" })
    }
    if (session.kind !== "options") return
    if (!session.multiple) {
      this.#close(session)
      if (detail.reason === "deselect") return
      return this.#updateRule(rule.id, { value })
    }
    const before = values(rule.value).map(String)
    let next = before.includes(value) ? before.filter((entry) => entry !== value) : [...before, value]
    const exclusive = (entry) => Boolean(this.#option(field, entry)?.exclusive)
    if (!before.includes(value)) {
      if (exclusive(value)) next = [value]
      else next = next.filter((entry) => !exclusive(entry))
      const cleared = before.length + 1 - next.length
      if (cleared > 0) this.#announce(this.#word("exclusive_announcement", { label: this.#option(field, value)?.label ?? value, count: cleared }))
    }
    this.#updateRule(rule.id, { value: next })
    const root = content.querySelector("[data-reui-filters-menu]")
    const written = JSON.stringify(next)
    if (root && root.getAttribute("data-community--reui-cascader-value-value") !== written) {
      root.setAttribute("data-community--reui-cascader-value-value", written)
    }
  }

  #pickField(session, path) {
    const field = this.#field(path)
    if (!field) return
    if (session.part === "builder") {
      const id = this.#nextId()
      this.#close(session)
      this.#edit("add", (query) => {
        query.rules.push({ id, type: "rule", path, operator: "" })
      })
      this.#afterClose(session.holder, () => {
        const trigger = this.#segment(id, "operator")
        if (trigger) this.#open(trigger, { building: true })
      })
      return
    }
    const rule = this.#find(session.ruleId)?.node
    if (!rule) return
    const pending = this.#pending.has(rule.id)
    this.#pending.delete(rule.id)
    this.#close(session)
    if (path.join(SEP) !== rule.path.join(SEP)) {
      this.#updateRule(rule.id, { path, operator: pending ? "" : (this.#defaultOperator(field) || ""), value: undefined, negated: undefined })
    } else {
      this.#render()
    }
    if (pending) {
      this.#afterClose(session.holder, () => {
        const trigger = this.#segment(rule.id, "operator")
        if (trigger) this.#open(trigger, { building: true })
      })
    }
  }

  #defaultOperator(field) {
    const operators = this.#operators(field).filter((operator) => !operator.hidden)
    return (field.defaultOperator && operators.find((operator) => operator.value === field.defaultOperator)?.value) || operators[0]?.value
  }

  #pickOperator(session, rule, field, value) {
    const chosen = this.#operator(field, value)
    if (value === rule.operator) return this.#close(session)
    const building = !rule.operator
    this.#updateRule(rule.id, { operator: value, value: coerce(rule.value, this.#operator(field, rule.operator), chosen) })
    this.#close(session)
    if (building && chosen && chosen.arity !== "none") {
      this.#afterClose(session.holder, () => {
        const inline = this.#elementOf(rule.id)?.querySelector("[data-reui-filters-inline]:not([hidden])")
        if (inline) return inline.focus()
        const trigger = this.#segment(rule.id, "value")
        if (trigger) this.#open(trigger)
      })
    }
  }

  #onCustom(event, content) {
    const session = this.#sessions.get(content)
    const rule = session && this.#find(session.ruleId)?.node
    if (!rule) return
    const kind = session.kind
    if (kind === "custom:toggles") return this.#updateRule(rule.id, { value: event.detail?.values ?? [] })
    if (kind === "custom:radios") {
      this.#close(session)
      return this.#updateRule(rule.id, { value: event.detail?.value ?? undefined })
    }
    if (kind === "custom:switch") {
      this.#close(session)
      return this.#updateRule(rule.id, { value: Boolean(event.detail?.checked) })
    }
    if (kind === "custom:checks") {
      const picked = [...content.querySelectorAll("[data-reui-filters-check]")]
        .filter((box) => box.getAttribute("aria-checked") === "true").map((box) => box.dataset.reuiFiltersCheck)
      this.#tally(content, picked.length)
      this.#updateRule(rule.id, { value: picked })
    }
  }

  // A box's Apply, Discard, a range's, and Clear in a checklist.
  #editorAction(button, action, content) {
    const session = this.#sessions.get(content)
    if (!session) return
    if (action === "cancel") return this.#close(session)
    if (action === "clear-picks") {
      for (const box of content.querySelectorAll("[data-reui-filters-check]")) setChecked(box, false)
      this.#tally(content, 0)
      return this.#updateRule(session.ruleId, { value: [] })
    }
    if (action === "commit") this.#commitBox(session, content)
  }

  #commitBox(session, content) {
    const rule = this.#find(session.ruleId)?.node
    if (!rule) return this.#close(session)
    const read = (bound) => content.querySelector(`[data-reui-filters-input="${bound}"]`)?.value ?? ""
    let value
    if (session.kind === "range") value = [toNumber(read("from")), toNumber(read("to"))]
    else if (session.kind === "number") value = toNumber(read("value"))
    else value = read("value")
    this.#close(session)
    this.#updateRule(rule.id, { value })
  }

  // ------------------------------------------------------------------
  // Presses.

  #onClick(event) {
    const button = event.target.closest("[data-reui-filters-do]")
    if (!button || button.getAttribute("role") === "menuitem" || button.disabled) return
    const action = button.dataset.reuiFiltersDo
    const content = button.closest(SURFACE)
    if (content?.dataset.reuiFiltersSurface === "editor") return this.#editorAction(button, action, content)
    if (action === "clear") return this.#edit("clear", (query) => { query.rules = [] })
    if (action === "add-rule") return this.#addRow(this.#query.id)
    if (action === "add-into") return this.#addRow(this.#nodeOf(button))
    if (action === "add-group") return this.#addGroup()
    if (action === "combinator") return this.#toggleCombinator(button)
  }

  #toggleCombinator(button) {
    const row = button.closest(ROW)
    const parentId = row?.parentElement?.closest("[data-reui-filters-children]")?.dataset.reuiFiltersChildren
    const group = parentId && this.#find(parentId)?.node
    if (!group) return
    const combinator = group.combinator === "and" ? "or" : "and"
    this.#edit("combinator", (query) => { this.#find(parentId, query).node.combinator = combinator },
      combinator === "and" ? this.#word("group_all") : this.#word("group_any"))
  }

  #addRow(parentId) {
    const leaf = this.#leaves[0]
    if (!leaf || !parentId) return
    const id = this.#nextId()
    this.#pending.add(id)
    this.#edit("add", (query) => {
      this.#find(parentId, query).node.rules.push({ id, type: "rule", path: leaf.path, operator: "" })
    })
    this.#focus = { id, cell: "field" }
    requestAnimationFrame(() => {
      const trigger = this.#segment(id, "field")
      if (trigger) {
        trigger.focus()
        this.#open(trigger)
      }
    })
  }

  #addGroup() {
    const id = this.#nextId()
    this.#edit("add", (query) => { query.rules.push({ id, type: "group", combinator: "or", rules: [] }) }, this.#word("group_added"))
    requestAnimationFrame(() => this.#elementOf(id)?.querySelector('[data-reui-filters-cell="add"]')?.focus())
  }

  // A kebab's pick, once its menu has closed.
  #onMenuSelect = (event) => {
    const item = event.detail?.item
    const action = item?.dataset?.reuiFiltersDo
    if (!action) return
    const content = item.closest('[data-slot="dropdown-menu-content"]')
    const trigger = content && document.querySelector(`[aria-controls="${CSS.escape(content.id)}"]`)
    const id = this.#nodeOf(trigger)
    if (!id) return
    const target = item.dataset.reuiFiltersTarget
    setTimeout(() => this.#menuAction(action, id, target), 0)
  }

  #menuAction(action, id, target) {
    const found = this.#find(id)
    if (!found) return
    const index = found.index
    const parentId = found.parent?.id
    if (action === "duplicate") this.#duplicate(id)
    else if (action === "negate") this.#negate(id)
    else if (action === "remove") this.#remove(id)
    else if (action === "wrap") {
      this.#edit("add", (query) => {
        const spot = this.#find(id, query)
        spot.parent.rules.splice(spot.index, 1, { id: this.#nextId(), type: "group", combinator: "or", rules: [spot.node] })
      }, this.#word("group_added"))
    } else if (action === "ungroup") {
      this.#edit("remove", (query) => {
        const spot = this.#find(id, query)
        spot.parent.rules.splice(spot.index, 1, ...spot.node.rules)
      }, this.#word("group_removed"))
    } else if (action === "move-up") this.#moveBy(id, -1)
    else if (action === "move-down") this.#moveBy(id, 1)
    else if (action === "move-top") this.#moveTo(id, this.#query.id, this.#query.rules.length)
    else if (action === "move-group" && target) this.#moveTo(id, target, this.#find(target)?.node.rules.length ?? 0)
    requestAnimationFrame(() => this.#refocus(id, parentId, index))
  }

  // Focus back on the node, or the one that took its place, or Add filter.
  #refocus(id, parentId, index) {
    if (document.activeElement && document.activeElement !== document.body) return
    const element = this.#elementOf(id)
    const parent = parentId && this.#find(parentId)?.node
    const neighbour = parent?.rules[Math.min(index, parent.rules.length - 1)]
    const target = element || this.#elementOf(neighbour?.id)
    const focusable = target && (target.matches('[data-slot="reui-filters-chip"]') ? target : this.#cells(target)[0])
    if (focusable) return focusable.focus()
    this.element.querySelector('[data-reui-filters-segment="builder"], [data-reui-filters-do="add-rule"]')?.focus()
  }

  // The move items of a builder kebab, for where this node can go.
  #prepareMenu(trigger) {
    const id = this.#nodeOf(trigger)
    const content = this.#contentOf(trigger)
    const found = id && this.#find(id)
    if (!content || !found?.parent) return
    const show = (item, on) => {
      item.hidden = !on
      item.toggleAttribute("data-disabled", !on)
      item.setAttribute("aria-disabled", String(!on))
    }
    const up = content.querySelector('[data-reui-filters-do="move-up"]')
    if (!up) return
    show(up, found.index > 0)
    show(content.querySelector('[data-reui-filters-do="move-down"]'), found.index < found.parent.rules.length - 1)
    show(content.querySelector('[data-reui-filters-do="move-top"]'), found.parent.id !== this.#query.id)
    const model = content.querySelector('[data-reui-filters-do="move-group"]:not([data-reui-filters-target])')
    for (const copy of content.querySelectorAll("[data-reui-filters-target]")) copy.remove()
    let position = 0
    const visit = (group, inside) => {
      for (const child of group.rules) {
        if (child.type !== "group") continue
        position += 1
        const within = inside || child.id === id
        if (!within && child.id !== found.parent.id) {
          const copy = model.cloneNode(true)
          show(copy, true)
          copy.dataset.reuiFiltersTarget = child.id
          copy.querySelector("span:last-child").textContent = this.#word("move_to_group", { position })
          model.before(copy)
        }
        visit(child, within)
      }
    }
    visit(this.#query, false)
  }

  // ------------------------------------------------------------------
  // Keys.

  #onKeydown(event) {
    const target = event.target
    if (target.matches?.('[data-slot="reui-filters-chip"]')) return this.#chipKey(event, target)
    const content = target.closest(SURFACE)
    if (content?.dataset.reuiFiltersSurface === "editor") return this.#editorKey(event, content)
    if (target.matches?.("[data-reui-filters-inline]")) this.#inlineKey(event, target)
    if (target.matches?.(CELL) && target.closest('[data-slot="reui-filters-panel"]')) this.#cellKey(event, target)
  }

  #editorKey(event, content) {
    const session = this.#sessions.get(content)
    if (!session || event.key !== "Enter" || event.isComposing) return
    if (!event.target.matches("[data-reui-filters-input]")) return
    event.preventDefault()
    this.#commitBox(session, content)
  }

  #chipKey(event, chip) {
    const chips = [...this.toolbarTarget.children]
    const at = chips.indexOf(chip)
    const rtl = getComputedStyle(chip).direction === "rtl"
    const forward = rtl ? "ArrowLeft" : "ArrowRight"
    const backward = rtl ? "ArrowRight" : "ArrowLeft"
    const id = chip.dataset.ruleId
    const to = (index) => {
      event.preventDefault()
      chips[Math.max(0, Math.min(index, chips.length - 1))]?.focus()
    }
    if (event.altKey && (event.key === forward || event.key === backward)) {
      event.preventDefault()
      this.#moveBy(id, event.key === forward ? 1 : -1)
      return requestAnimationFrame(() => this.#elementOf(id)?.focus())
    }
    if (event.key === forward) return to(at + 1)
    if (event.key === backward) return to(at - 1)
    if (event.key === "Home") return to(0)
    if (event.key === "End") return to(chips.length - 1)
    if (event.key === "Delete" || event.key === "Backspace") {
      event.preventDefault()
      this.#remove(id)
      return requestAnimationFrame(() => {
        const left = [...this.toolbarTarget.children]
        const next = left[Math.min(at, left.length - 1)]
        if (next) next.focus()
        else this.element.querySelector('[data-reui-filters-segment="builder"]')?.focus()
      })
    }
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault()
      const rule = this.#find(id)?.node
      const operator = rule && this.#operator(this.#field(rule.path), rule.operator)
      const part = rule?.operator && operator?.arity !== "none" ? "value" : "operator"
      const trigger = chip.querySelector(`[data-reui-filters-segment="${part}"]`)
      if (trigger) {
        trigger.focus()
        this.#open(trigger)
      }
    }
  }

  #inlineKey(event, input) {
    if (event.key === "Enter" && !event.isComposing) {
      event.preventDefault()
      this.#commitInline(input)
    } else if (event.key === "Escape") {
      const rule = this.#find(this.#nodeOf(input))?.node
      const committed = rule?.value === undefined || rule?.value === null ? "" : String(rule.value)
      if (input.value === committed) return
      event.preventDefault()
      event.stopPropagation()
      input.value = committed
    }
  }

  #cellKey(event, cell) {
    const panel = cell.closest('[data-slot="reui-filters-panel"]')
    const row = cell.closest(ROW)
    const id = row?.dataset.reuiFiltersNode
    if (!id) return
    if (event.altKey && (event.key === "ArrowUp" || event.key === "ArrowDown")) {
      if (!this.settingsValue.reorderable) return
      event.preventDefault()
      this.#focus = { id, cell: cell.dataset.reuiFiltersCell }
      this.#moveBy(id, event.key === "ArrowDown" ? 1 : -1)
      return requestAnimationFrame(() => this.#focusCell(id, cell.dataset.reuiFiltersCell))
    }
    const editing = cell.matches("[data-reui-filters-inline]")
    const isMenu = cell.getAttribute("aria-haspopup") === "menu"
    const column = cell.dataset.reuiFiltersCell
    const content = ["combinator", "field", "operator", "value"]
    const band = content.includes(column) ? content : ["drag", "menu", "add", "remove"]
    if ((event.key === "ArrowDown" || event.key === "ArrowUp") && !isMenu) {
      const all = [...panel.querySelectorAll(CELL)].filter((entry) => this.#visible(entry) && band.includes(entry.dataset.reuiFiltersCell))
      const rows = [...new Set(all.map((entry) => entry.closest(ROW)))]
      const next = rows[rows.indexOf(row) + (event.key === "ArrowDown" ? 1 : -1)]
      if (!next) return
      event.preventDefault()
      const cells = this.#cells(next)
      const byColumn = new Map(cells.map((entry) => [entry.dataset.reuiFiltersCell, entry]))
      const at = band.indexOf(column)
      for (let step = 0; step < band.length; step++) {
        const candidate = (step && byColumn.get(band[at - step])) || byColumn.get(band[at + step])
        if (candidate) return candidate.focus()
      }
      return cells[0]?.focus()
    }
    if (editing) return
    const cells = this.#cells(row)
    const at = cells.indexOf(cell)
    const rtl = getComputedStyle(cell).direction === "rtl"
    const go = (target) => {
      if (!target) return
      event.preventDefault()
      target.focus()
    }
    if (event.key === (rtl ? "ArrowLeft" : "ArrowRight")) return go(cells[at + 1])
    if (event.key === (rtl ? "ArrowRight" : "ArrowLeft")) return go(cells[at - 1])
    const rows = [...panel.querySelectorAll(ROW)].filter((entry) => this.#cells(entry).length)
    if (event.key === "Home") return go(event.ctrlKey ? this.#cells(rows[0])[0] : cells[0])
    if (event.key === "End") {
      const scope = event.ctrlKey ? this.#cells(rows[rows.length - 1]) : cells
      return go(scope[scope.length - 1])
    }
    if (event.key === "Delete" || event.key === "Backspace") {
      event.preventDefault()
      const index = rows.indexOf(row)
      this.#remove(id)
      requestAnimationFrame(() => {
        const left = [...panel.querySelectorAll(ROW)].filter((entry) => this.#cells(entry).length)
        const next = left[Math.min(index, left.length - 1)]
        if (next) this.#cells(next)[0]?.focus()
        else panel.querySelector('[data-reui-filters-do="add-rule"]')?.focus()
      })
    }
  }

  #visible(element) {
    return !element.closest("[hidden]") && !element.hidden
  }

  // A row's own cells, nested rows' left out.
  #cells(row) {
    if (!row) return []
    return [...row.querySelectorAll(CELL)].filter((cell) => cell.closest(ROW) === row && this.#visible(cell))
  }

  #focusCell(id, column) {
    const cells = this.#cells(this.#elementOf(id))
    ;(cells.find((cell) => cell.dataset.reuiFiltersCell === column) || cells[0])?.focus()
  }

  #onFocusIn(event) {
    const cell = event.target.closest?.(CELL)
    if (!cell || !cell.closest('[data-slot="reui-filters-panel"]')) return
    const id = cell.closest(ROW)?.dataset.reuiFiltersNode
    if (!id) return
    this.#focus = { id, cell: cell.dataset.reuiFiltersCell }
    this.#roving()
  }

  #onChange(event) {
    if (event.target.matches?.("[data-reui-filters-inline]")) return this.#commitInline(event.target)
    const content = event.target.closest(SURFACE)
    const session = content && this.#sessions.get(content)
    if (session?.kind === "custom:native_select" && event.target.matches("select")) {
      this.#close(session)
      this.#updateRule(session.ruleId, { value: event.target.value === "" ? undefined : event.target.value })
    }
  }

  #commitInline(input) {
    const rule = this.#find(this.#nodeOf(input))?.node
    const field = rule && this.#field(rule.path)
    if (!field) return
    const text = input.value
    const committed = rule.value === undefined || rule.value === null ? "" : String(rule.value)
    if (text === committed) return
    if (field.type === "number") {
      if (text.trim() === "") return this.#updateRule(rule.id, { value: undefined })
      const number = Number(text)
      if (!Number.isFinite(number)) {
        input.value = committed
        return
      }
      return this.#updateRule(rule.id, { value: number })
    }
    this.#updateRule(rule.id, { value: text })
  }

  // ------------------------------------------------------------------
  // Dragging a row by its grip.

  #onPointerDown(event) {
    const grip = event.target.closest("[data-reui-filters-grip]")
    if (!grip || event.button !== 0 || !this.settingsValue.reorderable) return
    const row = grip.closest(ROW)
    const panel = grip.closest('[data-slot="reui-filters-panel"]')
    if (!row || !panel) return
    this.#drag = { grip, row, panel, id: row.dataset.reuiFiltersNode, x: event.clientX, y: event.clientY, live: false, drop: null }
    try {
      grip.setPointerCapture(event.pointerId)
    } catch {
      // A pointer that cannot be captured still drags by its moves.
    }
    grip.addEventListener("pointermove", this.#onDragMove)
    grip.addEventListener("pointerup", this.#onDragEnd)
    grip.addEventListener("pointercancel", this.#onDragCancel)
    document.addEventListener("keydown", this.#onDragKey, true)
  }

  #onDragMove = (event) => {
    const drag = this.#drag
    if (!drag) return
    if (!drag.live) {
      if (Math.hypot(event.clientX - drag.x, event.clientY - drag.y) < TRAVEL) return
      drag.live = true
      drag.row.setAttribute("data-dragging", "")
    }
    event.preventDefault()
    this.#markDrop(null)
    drag.drop = this.#dropAt(event.clientX, event.clientY)
    drag.copy = event.altKey
    this.#markDrop(drag.drop)
  }

  #onDragEnd = (event) => {
    const drag = this.#drag
    if (!drag) return
    const { drop, live, id } = drag
    const copy = event.altKey
    this.#endDrag()
    if (!live) return
    this.#suppressClick = true
    setTimeout(() => { this.#suppressClick = false }, 0)
    if (drop) this.#moveTo(id, drop.parentId, drop.index, copy)
  }

  #onDragCancel = () => this.#endDrag()

  #onDragKey = (event) => {
    if (event.key !== "Escape" || !this.#drag) return
    event.preventDefault()
    event.stopPropagation()
    this.#endDrag()
  }

  #endDrag() {
    const drag = this.#drag
    if (!drag) return
    this.#drag = null
    this.#markDrop(null)
    drag.row.removeAttribute("data-dragging")
    drag.grip.removeEventListener("pointermove", this.#onDragMove)
    drag.grip.removeEventListener("pointerup", this.#onDragEnd)
    drag.grip.removeEventListener("pointercancel", this.#onDragCancel)
    document.removeEventListener("keydown", this.#onDragKey, true)
  }

  // Where a release at x, y lands: into a group's strip, or before or
  // after the deepest row under it.
  #dropAt(x, y) {
    const { panel, row: source } = this.#drag
    const inside = (rect, grow = 0) => x >= rect.left && x <= rect.right && y >= rect.top - grow && y <= rect.bottom + grow
    const depth = (element) => Number(element.closest(ROW)?.dataset.depth || 0)
    let zone = null
    for (const candidate of panel.querySelectorAll("[data-reui-filters-drop]")) {
      if (source.contains(candidate) || !this.#visible(candidate) || !inside(candidate.getBoundingClientRect())) continue
      if (!zone || depth(candidate) > depth(zone)) zone = candidate
    }
    if (zone) {
      const parentId = zone.dataset.reuiFiltersDrop
      const group = this.#find(parentId)?.node
      const index = zone.dataset.reuiFiltersDropIndex === "0" ? 0 : (group?.rules.length ?? 0)
      return { parentId, index, zone }
    }
    let row = null
    for (const candidate of panel.querySelectorAll(ROW)) {
      if (candidate === source || source.contains(candidate)) continue
      if (!inside(candidate.getBoundingClientRect(), SEAM)) continue
      if (!row || Number(candidate.dataset.depth) > Number(row.dataset.depth)) row = candidate
    }
    if (!row) return null
    const found = this.#find(row.dataset.reuiFiltersNode)
    if (!found?.parent) return null
    const rect = row.getBoundingClientRect()
    const after = y > rect.top + rect.height / 2
    return { parentId: found.parent.id, index: found.index + (after ? 1 : 0), row, edge: after ? "after" : "before" }
  }

  #markDrop(drop) {
    const panel = this.#drag?.panel || (this.hasPanelTarget ? this.panelTarget : null)
    for (const element of panel?.querySelectorAll("[data-drop-edge], [data-drop-into]") || []) {
      element.removeAttribute("data-drop-edge")
      element.removeAttribute("data-drop-into")
    }
    if (!drop) return
    if (drop.row) drop.row.setAttribute("data-drop-edge", drop.edge)
    else (drop.zone.closest('[data-slot="reui-filters-group"]') || drop.zone).setAttribute("data-drop-into", "")
  }

  // ------------------------------------------------------------------
  // Drawing.

  #render() {
    if (this.settingsValue.variant === "advanced") this.#renderPanel()
    else this.#renderChips()
    const count = flatten(this.#query).length
    this.element.toggleAttribute("data-compact", count > 0)
    const clear = this.element.querySelector('[data-slot="reui-filters-clear"]')
    if (clear) clear.hidden = this.#query.rules.length === 0
    if (this.hasInputTarget) this.inputTarget.value = JSON.stringify(this.#query)
  }

  #renderChips() {
    if (!this.hasToolbarTarget) return
    const toolbar = this.toolbarTarget
    const rules = flatten(this.#query)
    const existing = new Map([...toolbar.children].map((chip) => [chip.dataset.ruleId, chip]))
    let previous = null
    rules.forEach((rule, index) => {
      let chip = existing.get(rule.id)
      existing.delete(rule.id)
      if (!chip) chip = this.#clone("chip")
      if (!chip) return
      this.#drawChip(chip, rule)
      const slot = previous ? previous.nextElementSibling : toolbar.firstElementChild
      if (slot !== chip) toolbar.insertBefore(chip, slot)
      previous = chip
    })
    for (const chip of existing.values()) chip.remove()
    const focused = toolbar.contains(document.activeElement) ? document.activeElement.closest('[data-slot="reui-filters-chip"]') : null
    const chips = [...toolbar.children]
    chips.forEach((chip, index) => {
      const stop = focused ? chip === focused : index === 0
      write(chip, "tabindex", stop ? "0" : "-1")
    })
  }

  #drawChip(chip, rule) {
    const field = this.#field(rule.path)
    const operator = field && this.#operator(field, rule.operator)
    const takes = Boolean(rule.operator) && operator?.arity !== "none"
    write(chip, "data-rule-id", rule.id)
    write(chip, "aria-label", this.#chipName(rule, field, operator))
    chip.toggleAttribute("data-incomplete", !rule.operator)
    const fieldPart = chip.querySelector('[data-reui-filters-part="field"]')
    this.#drawPath(fieldPart, rule.path, field)
    write(fieldPart, "title", this.#pathText(rule.path))
    const operatorTrigger = chip.querySelector('[data-reui-filters-segment="operator"]')
    setText(operatorTrigger, this.#operatorLabel(rule, operator))
    operatorTrigger.toggleAttribute("data-incomplete", !rule.operator)
    const valueTrigger = chip.querySelector('[data-reui-filters-segment="value"]')
    this.#holderOf(valueTrigger).hidden = !takes || !field
    if (takes && field) this.#drawValue(valueTrigger, valueTrigger, rule, field, operator)
    const menu = chip.querySelector('[data-reui-filters-segment="menu"]')
    write(menu, "aria-label", this.#word("chip_menu", { field: field?.label ?? rule.path.join(" ") }))
  }

  #drawValue(trigger, holder, rule, field, operator) {
    const key = JSON.stringify([rule.value ?? null, rule.operator, rule.path])
    if (holder.dataset.reuiFiltersDrawn !== key) {
      holder.replaceChildren(this.#valueNode(field, operator, rule.value))
      holder.dataset.reuiFiltersDrawn = key
    }
    write(trigger, "aria-label", this.#valueText(field, operator, rule.value))
    trigger.toggleAttribute("data-empty", empty(rule.value))
    const many = Array.isArray(rule.value) && rule.value.length > 1 && operator?.arity !== "range"
    const full = many ? this.#word("value_detail", { summary: this.#valueText(field, operator, rule.value), values: rule.value.map((entry) => this.#option(field, entry)?.label ?? entry).join(", ") }) : null
    if (full) write(trigger, "title", full)
    else trigger.removeAttribute("title")
  }

  #drawPath(holder, path, field) {
    const key = path.join(SEP)
    if (!holder || holder.dataset.reuiFiltersDrawn === key) return
    holder.dataset.reuiFiltersDrawn = key
    const icon = holder.querySelector('[data-reui-filters-part="icon"]')
    const text = holder.querySelector('[data-reui-filters-part="path"]')
    icon?.replaceChildren(this.#icon(field?.icon) || "")
    text?.replaceChildren(this.#pathNode(path))
  }

  #pathNode(path) {
    const chain = this.#chain(path)
    if (!chain.length) return document.createTextNode(path.join(this.#word("path_separator")))
    const max = Math.max(1, Number(this.settingsValue.maxPathSegments) || 3)
    const mode = this.settingsValue.pathCollapse
    let segments = chain.map((field) => ({ field }))
    if (mode !== "none" && chain.length > max) {
      segments = mode === "middle" && max > 1
        ? [{ field: chain[0] }, { ellipsis: true }, ...chain.slice(-(max - 1)).map((field) => ({ field }))]
        : [{ ellipsis: true }, ...chain.slice(-max).map((field) => ({ field }))]
    }
    const wrap = document.createElement("span")
    wrap.className = "flex min-w-0 items-center"
    wrap.dataset.slot = "reui-filters-path"
    segments.forEach((segment, index) => {
      if (index) wrap.append(this.#clone("separator") || "")
      if (segment.ellipsis) {
        const dots = this.#clone("ellipsis")
        dots?.setAttribute("title", this.#pathText(path))
        wrap.append(dots || "...")
      } else {
        const span = document.createElement("span")
        span.textContent = segment.field.label
        wrap.append(span)
      }
    })
    return wrap
  }

  #pathText(path) {
    const chain = this.#chain(path)
    return (chain.length ? chain.map((field) => field.label) : path).join(this.#word("path_separator"))
  }

  #operatorLabel(rule, operator) {
    if (!operator) return rule.operator || this.#word("select_condition")
    return rule.negated ? this.#word("negated", { operator: operator.label }) : operator.label
  }

  #chipName(rule, field, operator) {
    if (!field) return this.#word("remove")
    let text = `${this.#pathText(rule.path)} ${this.#operatorLabel(rule, operator)}`
    if (rule.operator && operator?.arity !== "none") {
      text += ` ${empty(rule.value) ? this.#word("no_value") : this.#valueText(field, operator, rule.value)}`
    }
    if (!rule.operator) text += `, ${this.#word("incomplete")}`
    return text
  }

  // The value as words: the accessible name and the plain look.
  #valueText(field, operator, value) {
    const optionBacked = ["select", "multiselect"].includes(field.type) || field.options
    if (empty(value)) return optionBacked ? this.#word("select_placeholder") : (field.placeholder || this.#word("value_placeholder"))
    if (field.valueLabels && String(value) in field.valueLabels) return field.valueLabels[String(value)]
    if (operator?.arity === "range") {
      const [from, to] = values(value)
      return this.#word("value_range", { from: this.#number(field, from), to: this.#number(field, to) })
    }
    if (Array.isArray(value)) {
      if (value.length === 1) return this.#option(field, value[0])?.label ?? String(value[0])
      return this.#word("value_count", { count: value.length })
    }
    if (typeof value === "boolean") return this.#word(String(value))
    if (field.unit) return this.#number(field, value)
    return this.#option(field, value)?.label ?? String(value)
  }

  #number(field, value) {
    if (value === undefined || value === null || value === "") return ""
    if (!field.unit) return String(value)
    const figure = Number(value)
    return Number.isFinite(figure) ? `${field.unit}${figure.toLocaleString("en-US")}` : String(value)
  }

  // The value as drawn, the field's display first.
  #valueNode(field, operator, value) {
    const span = (className, ...children) => {
      const element = document.createElement("span")
      if (className) element.className = className
      element.append(...children.filter((child) => child !== null && child !== undefined))
      return element
    }
    const display = "flex min-w-0 items-center gap-1.5"
    const count = "text-xs text-muted-foreground tabular-nums"
    if (field.display === "stack") {
      const picked = values(value).map((entry) => this.#option(field, entry)).filter(Boolean)
      if (!picked.length) return document.createTextNode(field.emptyText || this.#word("select_placeholder"))
      if (picked.length === 1) return span(display, this.#icon(picked[0].icon), picked[0].label)
      const max = Number(field.stackMax) || 4
      const overflow = field.stackCount === "overflow"
      const number = overflow ? picked.length - max : picked.length
      const icons = span("flex items-center", ...picked.slice(0, max).map((option) => span(["flex first:ms-0", field.stackClass].filter(Boolean).join(" "), this.#icon(option.icon))))
      return span(display, icons, number > 0 ? span(count, overflow ? `+${number}` : String(number)) : null)
    }
    if (field.display === "labels") {
      const picked = values(value)
      if (!picked.length) return document.createTextNode(field.emptyText || this.#word("select_placeholder"))
      const max = Number(field.labelsMax) || 1
      const shown = picked.slice(0, max).map((entry) => this.#option(field, entry)?.label ?? entry).join(", ")
      return span(display, span("truncate", shown), picked.length > max ? span(`${count} shrink-0`, `+${picked.length - max}`) : null)
    }
    if (field.display === "pattern") {
      const term = String(value ?? "").trim()
      if (!term) return document.createTextNode(field.emptyText || field.placeholder || this.#word("value_placeholder"))
      const kind = operator?.value
      const loose = kind === "contains" || kind === "not_contains"
      const dots = () => span("shrink-0 self-center text-muted-foreground", "...")
      return span(`${display} gap-0`, (loose || kind === "ends_with") ? dots() : null, span("truncate", term), (loose || kind === "starts_with") ? dots() : null)
    }
    if (field.emptyText && empty(value)) return document.createTextNode(field.emptyText)
    const text = this.#valueText(field, operator, value)
    const single = values(value).length === 1 ? values(value)[0] : null
    const icon = single !== null ? this.#icon(this.#option(field, single)?.icon) : null
    return icon ? span(display, icon, text) : document.createTextNode(text)
  }

  // The builder: the tree, its empty state and its footer.
  #renderPanel() {
    if (!this.hasPanelTarget) return
    const panel = this.panelTarget
    const body = panel.querySelector('[data-slot="reui-filters-body"]')
    this.#renderGroup(body, this.#query, 1)
    body.hidden = this.#query.rules.length === 0
    const emptyState = panel.querySelector('[data-slot="reui-filters-empty"]')
    if (emptyState) emptyState.hidden = this.#query.rules.length > 0
    const footer = panel.querySelector('[data-slot="reui-filters-footer"]')
    footer?.toggleAttribute("data-empty", this.#query.rules.length === 0)
    const count = flatten(this.#query).length
    const clearAll = panel.querySelector('[data-slot="reui-filters-footer"] [data-reui-filters-do="clear"]')
    if (clearAll) clearAll.hidden = count === 0
    write(panel, "aria-description", this.#countSentence())
    const badge = this.element.querySelector("[data-reui-filters-count]")
    if (badge) {
      badge.textContent = String(count)
      badge.hidden = count === 0
      const trigger = badge.closest("[data-reui-filters-segment]")
      if (count) write(trigger, "aria-label", `${this.#word("advanced_filter")}, ${this.#countSentence()}`)
      else trigger?.removeAttribute("aria-label")
    }
    this.#roving()
  }

  #renderGroup(container, group, depth) {
    const placeholder = container.querySelector(":scope > [data-reui-filters-empty]")
    const existing = new Map([...container.querySelectorAll(`:scope > ${ROW}`)].map((row) => [row.dataset.reuiFiltersNode, row]))
    let previous = null
    group.rules.forEach((node, index) => {
      let row = existing.get(node.id)
      if (row && (node.type === "group") !== row.hasAttribute("data-reui-filters-group")) row = null
      existing.delete(node.id)
      if (!row) row = this.#clone(node.type === "group" ? "group" : "row")
      if (!row) return
      if (node.type === "group") this.#drawGroup(row, node, index, group, depth)
      else this.#drawRow(row, node, index, group, depth)
      const slot = previous ? previous.nextElementSibling : container.firstElementChild
      if (slot !== row) container.insertBefore(row, slot)
      previous = row
    })
    for (const row of existing.values()) row.remove()
    if (placeholder) {
      container.append(placeholder)
      placeholder.hidden = group.rules.length > 0
    }
  }

  #drawCombinator(row, index, parent) {
    const part = row.querySelector(':scope > [data-reui-filters-part="combinator"]')
    const kind = String(Math.min(index, 2))
    if (part.dataset.reuiFiltersKind !== kind) {
      part.replaceChildren(this.#clone(`combinator:${kind}`) || "")
      part.dataset.reuiFiltersKind = kind
    }
    if (kind === "0") return
    const word = parent.combinator === "or" ? this.#word("or") : this.#word("and")
    const label = part.querySelector(kind === "1" ? ".truncate" : "span") || part.firstElementChild
    setText(label, word)
    if (kind === "1") {
      const toggle = part.querySelector("[data-reui-filters-cell]")
      write(toggle, "aria-label", this.#word("combinator_label", { word }))
      write(toggle, "title", this.#word("combinator_label", { word }))
    }
  }

  #canMove(parent) {
    if (!this.settingsValue.reorderable) return false
    return parent.id !== this.#query.id || this.#query.rules.length > 1
  }

  #drawRow(row, rule, index, parent, depth) {
    const field = this.#field(rule.path)
    const operator = field && this.#operator(field, rule.operator)
    const pending = this.#pending.has(rule.id)
    const takes = Boolean(rule.operator) && operator?.arity !== "none"
    write(row, "data-reui-filters-node", rule.id)
    write(row, "data-depth", String(depth))
    write(row, "aria-label", this.#word("row_label", { condition: `${this.#pathText(rule.path)} ${this.#operatorLabel(rule, operator)}`, depth }))
    this.#drawCombinator(row, index, parent)
    const fieldTrigger = row.querySelector('[data-reui-filters-segment="field"]')
    this.#drawPath(fieldTrigger, rule.path, field)
    write(fieldTrigger, "title", this.#pathText(rule.path))
    row.querySelector('[data-reui-filters-part="operator-box"]').hidden = pending
    const valueBox = row.querySelector('[data-reui-filters-part="value-box"]')
    valueBox.hidden = pending
    const operatorTrigger = row.querySelector('[data-reui-filters-segment="operator"]')
    setText(operatorTrigger.querySelector(".truncate"), this.#operatorLabel(rule, operator))
    write(operatorTrigger, "title", this.#operatorLabel(rule, operator))
    const input = valueBox.querySelector("[data-reui-filters-inline]")
    const valueTrigger = valueBox.querySelector('[data-reui-filters-segment="value"]')
    const inline = takes && field?.inline && operator?.arity === "one"
    input.hidden = !inline
    this.#holderOf(valueTrigger).hidden = !takes || inline
    if (inline) {
      const text = rule.value === undefined || rule.value === null ? "" : String(rule.value)
      if (document.activeElement !== input && input.value !== text) input.value = text
      write(input, "placeholder", field.placeholder || this.#word("value_placeholder"))
      write(input, "aria-label", field.label)
      if (field.type === "number") write(input, "inputmode", "decimal")
      else input.removeAttribute("inputmode")
    } else if (takes && field) {
      this.#drawValue(valueTrigger, valueTrigger.querySelector('[data-slot="reui-filters-cell-text"]') || valueTrigger.firstElementChild, rule, field, operator)
    }
    const grip = row.querySelector(":scope > div > [data-reui-filters-grip], :scope [data-reui-filters-grip]")
    if (grip && grip.closest(ROW) === row) grip.hidden = !this.#canMove(parent)
    const menu = [...row.querySelectorAll('[data-reui-filters-segment="menu"]')].find((entry) => entry.closest(ROW) === row)
    write(menu, "aria-label", this.#word("chip_menu", { field: field?.label ?? rule.path.join(" ") }))
  }

  #drawGroup(row, group, index, parent, depth) {
    write(row, "data-reui-filters-node", group.id)
    write(row, "data-depth", String(depth))
    const description = group.combinator === "or" ? this.#word("group_any") : this.#word("group_all")
    write(row, "aria-label", this.#word("group_label", { description, depth }))
    this.#drawCombinator(row, index, parent)
    const card = row.querySelector('[data-slot="reui-filters-group"]')
    for (const zone of card.querySelectorAll(":scope > [data-reui-filters-drop], :scope > [data-reui-filters-children] > [data-reui-filters-empty]")) {
      write(zone, "data-reui-filters-drop", group.id)
    }
    const children = card.querySelector(":scope > [data-reui-filters-children]")
    write(children, "data-reui-filters-children", group.id)
    this.#renderGroup(children, group, depth + 1)
    const footer = card.querySelector(":scope > [data-reui-filters-drop]:last-child")
    const grip = footer?.querySelector("[data-reui-filters-grip]")
    if (grip) grip.hidden = !this.#canMove(parent)
  }

  // One Tab stop in the builder: the cell last focused, else the first.
  #roving() {
    if (!this.hasPanelTarget) return
    const panel = this.panelTarget
    const cells = [...panel.querySelectorAll(CELL)].filter((cell) => this.#visible(cell))
    const stop = (this.#focus && cells.find((cell) => cell.closest(ROW)?.dataset.reuiFiltersNode === this.#focus.id && cell.dataset.reuiFiltersCell === this.#focus.cell)) || cells[0]
    for (const cell of panel.querySelectorAll(CELL)) write(cell, "tabindex", cell === stop ? "0" : "-1")
  }

  // ------------------------------------------------------------------
  // The page's readouts and the live region.

  #readouts() {
    if (!this.element.id) return
    for (const element of document.querySelectorAll(`[data-reui-filters-for="${CSS.escape(this.element.id)}"]`)) {
      const show = element.dataset.reuiFiltersShow
      let text = ""
      if (show === "count") text = String(flatten(this.#query).length)
      else if (show === "json") text = JSON.stringify(this.#query, null, 2)
      else if (show === "expression") text = this.#expression()
      if (element.textContent !== text) element.textContent = text
    }
  }

  #expression() {
    const columns = new Map()
    for (const field of this.#fields.values()) if (field.column) columns.set(field.path.join("."), field.column)
    const literal = (value) => (typeof value === "number" || typeof value === "boolean" ? String(value) : `'${value}'`)
    const describe = (node, depth) => {
      if (node.type === "rule") {
        const key = node.path.join(".")
        const column = columns.get(key) || key
        if (!node.operator) return `${column} ...`
        const word = EXPRESSION_WORDS[node.operator] || node.operator
        const list = values(node.value)
        let text
        if (node.value === undefined || node.value === null) text = `${column} ${word}`
        else if (node.operator === "between" || node.operator === "not_between") text = `${column} ${word} ${literal(list[0])} and ${literal(list[1])}`
        else if (list.length > 1) text = `${column} ${word} (${list.map(literal).join(", ")})`
        else text = `${column} ${word} ${literal(list[0])}`
        return node.negated ? `NOT (${text})` : text
      }
      const inner = node.rules.map((child) => describe(child, depth + 1)).filter(Boolean)
      if (!inner.length) return ""
      const joined = inner.join(` ${node.combinator.toUpperCase()} `)
      return depth === 0 ? joined : `(${joined})`
    }
    return describe(this.#query, 0) || "everything"
  }

  #announce(text) {
    if (!text || !this.hasStatusTarget) return
    const status = this.statusTarget
    status.textContent = ""
    requestAnimationFrame(() => { status.textContent = text })
  }
}

const EXPRESSION_WORDS = {
  contains: "contains", not_contains: "does not contain", starts_with: "starts with", ends_with: "ends with",
  is: "is", is_not: "is not", empty: "is empty", not_empty: "is not empty", eq: "=", neq: "!=", gt: ">",
  gte: ">=", lt: "<", lte: "<=", between: "between", not_between: "not between", is_any_of: "is any of",
  is_none_of: "is none of", has_any_of: "has any of", has_all_of: "has all of", has_none_of: "has none of"
}

function clone(value) {
  return JSON.parse(JSON.stringify(value))
}

function normalize(value) {
  const query = value && typeof value === "object" && value.type === "group" ? clone(value) : { id: "root", type: "group", combinator: "and", rules: [] }
  const walk = (group) => {
    group.rules = (group.rules || []).map((node) => {
      if (node.type === "group" || node.rules) {
        const child = { ...node, type: "group", combinator: node.combinator || "and" }
        walk(child)
        return child
      }
      return { ...node, type: "rule", path: (node.path || []).map(String), operator: node.operator || "" }
    })
  }
  walk(query)
  return query
}

function flatten(node) {
  return node.type === "rule" ? [node] : node.rules.flatMap(flatten)
}

function values(value) {
  if (value === undefined || value === null || value === "") return []
  return Array.isArray(value) ? value : [value]
}

function empty(value) {
  return values(value).length === 0
}

function toNumber(text) {
  if (String(text).trim() === "") return undefined
  const number = Number(text)
  return Number.isFinite(number) ? number : undefined
}

// A value reshaped for a new operator's arity: kept, narrowed or widened.
function coerce(value, from, to) {
  const next = to?.arity || "one"
  if (next === "none") return undefined
  if (value === undefined || value === null) return value
  if ((from?.arity || "one") === next) return value
  const list = Array.isArray(value) ? value : [value]
  if (next === "many") return list
  if (next === "one") return list[0]
  if (next === "range") return [list[0], list[1]]
  return value
}

function write(element, name, text) {
  if (element && element.getAttribute(name) !== text) element.setAttribute(name, text)
}

function setText(element, text) {
  if (element && element.textContent !== text) element.textContent = text
}

// The checked state a checkbox or a switch shows, on it and its parts.
function setChecked(control, on) {
  for (const element of [control, ...control.querySelectorAll("[data-checked], [data-unchecked]")]) {
    element.toggleAttribute("data-checked", on)
    element.toggleAttribute("data-unchecked", !on)
  }
  control.setAttribute("aria-checked", String(on))
}
