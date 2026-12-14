import { Controller } from "@hotwired/stimulus"

// The rich text editor: loads the tiptap editor engine (MIT) as ES
// modules, mounts it on the document the server drew, and runs the menus
// the server rendered: the floating menu on an empty line, the bubble menu
// over a selection (its Text and Format selectors, the link and clear
// formatting) and the slash command menu, filtered by what follows the
// "/". Each change writes the document to the hidden field, updates the
// count and dispatches community--kibo-ui-editor:update with { json, html }.
// Adapted from Kibo UI's editor (MIT, Copyright (c) 2023 Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.

const TIPTAP = "3.35.2"
// The engine's packages: the key the controller reads, the name, the version.
const PACKAGES = [
  ["core", "@tiptap/core", TIPTAP],
  ["starterKit", "@tiptap/starter-kit", TIPTAP],
  ["list", "@tiptap/extension-list", TIPTAP],
  ["table", "@tiptap/extension-table", TIPTAP],
  ["subscript", "@tiptap/extension-subscript", TIPTAP],
  ["superscript", "@tiptap/extension-superscript", TIPTAP],
  ["typography", "@tiptap/extension-typography", TIPTAP],
  ["extensions", "@tiptap/extensions", TIPTAP],
  ["codeBlock", "@tiptap/extension-code-block-lowlight", TIPTAP],
  ["textStyle", "@tiptap/extension-text-style", TIPTAP],
  ["suggestion", "@tiptap/suggestion", TIPTAP],
  ["bubble", "@tiptap/extension-bubble-menu", TIPTAP],
  ["floating", "@tiptap/extension-floating-menu", TIPTAP],
  ["lowlight", "lowlight", "3.3.0"],
  ["dom", "@floating-ui/dom", "1.8.0"]
]
// One load per address pattern, shared by every editor on the page; a
// failed load is forgotten, so the next connect tries again.
const libraries = new Map()

const POPOVER = '[data-slot="popover"]'
const POPOVER_CONTENT = '[data-slot="popover-content"]'
const COMMAND_ITEM = '[data-slot="command-item"]'
const COMMAND_EMPTY = '[data-slot="command-empty"]'
const CHECK = "[data-kibo-ui-editor-check]"

// What each block type's button does, and when it shows its check (the
// original's rules, Text's included).
const NODES = {
  text: [(c) => c.toggleNode("paragraph", "paragraph"),
    (e) => !e.isActive("paragraph") && !e.isActive("bulletList") && !e.isActive("orderedList")],
  heading_1: [(c) => c.toggleHeading({ level: 1 }), (e) => e.isActive("heading", { level: 1 })],
  heading_2: [(c) => c.toggleHeading({ level: 2 }), (e) => e.isActive("heading", { level: 2 })],
  heading_3: [(c) => c.toggleHeading({ level: 3 }), (e) => e.isActive("heading", { level: 3 })],
  bullet_list: [(c) => c.toggleBulletList(), (e) => e.isActive("bulletList")],
  ordered_list: [(c) => c.toggleOrderedList(), (e) => e.isActive("orderedList")],
  task_list: [(c) => c.toggleList("taskList", "taskItem"), (e) => e.isActive("taskItem")],
  quote: [(c) => c.toggleNode("paragraph", "paragraph").toggleBlockquote(), (e) => e.isActive("blockquote")],
  code: [(c) => c.toggleCodeBlock(), (e) => e.isActive("codeBlock")],
  table: [(c) => c.insertTable({ rows: 3, cols: 3, withHeaderRow: true }), (e) => e.isActive("table")]
}
const MARKS = {
  bold: [(c) => c.toggleBold(), "bold"],
  italic: [(c) => c.toggleItalic(), "italic"],
  underline: [(c) => c.toggleUnderline(), "underline"],
  strike: [(c) => c.toggleStrike(), "strike"],
  code: [(c) => c.toggleCode(), "code"],
  superscript: [(c) => c.toggleSuperscript(), "superscript"],
  subscript: [(c) => c.toggleSubscript(), "subscript"]
}
// The slash menu's commands, after the "/" and its query are deleted.
const SLASH = {
  text: (c) => c.toggleNode("paragraph", "paragraph"),
  task_list: (c) => c.toggleList("taskList", "taskItem"),
  heading_1: (c) => c.setNode("heading", { level: 1 }),
  heading_2: (c) => c.setNode("heading", { level: 2 }),
  heading_3: (c) => c.setNode("heading", { level: 3 }),
  bullet_list: (c) => c.toggleBulletList(),
  ordered_list: (c) => c.toggleOrderedList(),
  quote: (c) => c.toggleNode("paragraph", "paragraph").toggleBlockquote(),
  code: (c) => c.toggleCodeBlock(),
  table: (c) => c.insertTable({ rows: 3, cols: 3, withHeaderRow: true })
}

/**
 * Loads every package from one address pattern.
 *
 * @param {string} pattern - an address with %{package} and %{version}
 * @returns {Promise<Object<string, Object>>} the modules by key
 */
function load(pattern) {
  let loading = libraries.get(pattern)
  if (!loading) {
    loading = Promise.all(PACKAGES.map(([, name, version]) =>
      import(/* @vite-ignore */ pattern.replaceAll("%{package}", name).replaceAll("%{version}", version))))
      .then((modules) => Object.fromEntries(PACKAGES.map(([key], index) => [key, modules[index]])))
    loading.catch(() => libraries.delete(pattern))
    libraries.set(pattern, loading)
  }
  return loading
}

/**
 * A module's export by name, or its default.
 *
 * @param {Object} module
 * @param {string} name
 * @returns {*}
 */
function pick(module, name) {
  return module[name] ?? module.default?.[name] ?? module.default
}

/**
 * An address as the original takes it: a whole URL, or a bare host with
 * https:// in front; null otherwise.
 *
 * @param {string} text
 * @returns {string | null}
 */
function toHref(text) {
  try {
    return new URL(text).toString()
  } catch {
    try {
      return text.includes(".") && !text.includes(" ") ? new URL(`https://${text}`).toString() : null
    } catch {
      return null
    }
  }
}

/**
 * How well a query finds a command: the earliest place it appears in the
 * command's name, description or search words, near the start only (the
 * original's fuzzy search, at its threshold, finds no later match).
 *
 * @param {string} words - the command's words, one per line
 * @param {string} query
 * @returns {number} 0 is best; Infinity is no match
 */
function score(words, query) {
  const wanted = query.toLowerCase()
  let best = Infinity
  for (const field of words.toLowerCase().split("\n")) {
    const at = field.indexOf(wanted)
    if (at >= 0 && at <= 20) best = Math.min(best, at)
  }
  return best
}

export default class extends Controller {
  static targets = ["document", "floating", "bubble", "slash", "count", "value"]
  static values = {
    library: String,
    content: Object,
    placeholder: String,
    limit: Number,
    classes: Object,
    postAs: { type: String, default: "json" },
    countKind: String,
    editable: { type: Boolean, default: true }
  }
  static events = ["update"]

  #lib = null
  #editor = null
  #generation = 0
  #saved = null
  #listeners = []
  #menus = []
  #slash = null
  #slashFrame = 0

  /** Wires the listeners, then loads the engine and mounts it. */
  connect() {
    const generation = ++this.#generation
    this.#bind()
    load(this.libraryValue).then(
      (lib) => {
        if (generation !== this.#generation || !this.element.isConnected) return
        this.#mount(lib)
      },
      (error) => {
        if (generation !== this.#generation) return
        this.element.setAttribute("data-load-failed", "")
        console.warn("kibo-ui editor: the engine could not load", error)
      }
    )
  }

  /** Keeps the document for a reconnect, then lets go of the engine and the listeners. */
  disconnect() {
    this.#generation++
    this.#unmount()
    for (const [target, type, handler, options] of this.#listeners) target.removeEventListener(type, handler, options)
    this.#listeners = []
  }

  // --- wiring ---

  #listen(target, type, handler, options) {
    target.addEventListener(type, handler, options)
    this.#listeners.push([target, type, handler, options])
  }

  /** The root's listeners, and each popover panel's (a panel leaves the root while open). */
  #bind() {
    this.#listen(this.element, "click", (event) => this.#press(event))
    this.#listen(this.element, "poetry:popover:open", (event) => this.#popoverOpened(event))
    this.#listen(this.element, "turbo:before-morph-element", (event) => this.#guardMorph(event))
    for (const trigger of this.element.querySelectorAll('[data-slot="popover-trigger"]')) {
      const panel = document.getElementById(trigger.getAttribute("aria-controls"))
      if (!panel) continue
      this.#listen(panel, "click", (event) => this.#press(event))
      this.#listen(panel, "keydown", (event) => this.#panelKey(event))
    }
    if (this.hasSlashTarget) {
      const slash = this.slashTarget
      this.#listen(slash, "mousedown", (event) => event.preventDefault())
      this.#listen(slash, "poetry:command:select", (event) => this.#slashChosen(event))
      this.#listen(slash, "poetry:command:highlight", (event) => this.#slashHighlighted(event))
    }
  }

  // --- mounting ---

  /**
   * Builds the editor on the server's document with the original's
   * extensions, and hands the menus to the engine.
   *
   * @param {Object<string, Object>} lib
   */
  #mount(lib) {
    this.#lib = lib
    const { Editor } = lib.core
    const C = this.classesValue
    const { CharacterCount, Placeholder } = lib.extensions
    const { Table, TableRow, TableCell, TableHeader } = lib.table
    const { TaskList, TaskItem } = lib.list
    const lowlight = lib.lowlight.createLowlight(lib.lowlight.all)
    const content = this.#saved ?? (this.hasContentValue ? this.contentValue : this.documentTarget.innerHTML)

    const extensions = [
      pick(lib.starterKit, "StarterKit").configure({
        codeBlock: false,
        bulletList: { HTMLAttributes: { class: C.bullet_list } },
        orderedList: { HTMLAttributes: { class: C.ordered_list } },
        listItem: { HTMLAttributes: { class: C.list_item } },
        blockquote: { HTMLAttributes: { class: C.blockquote } },
        code: { HTMLAttributes: { class: C.code, spellcheck: "false" } },
        horizontalRule: { HTMLAttributes: { class: C.horizontal_rule } },
        dropcursor: { color: "var(--border)", width: 4 }
      }),
      pick(lib.typography, "Typography"),
      Placeholder.configure({ placeholder: this.placeholderValue, emptyEditorClass: "is-editor-empty" }),
      CharacterCount.configure({ limit: this.hasLimitValue ? this.limitValue : null }),
      pick(lib.codeBlock, "CodeBlockLowlight").configure({ lowlight, HTMLAttributes: { class: C.code_block } }),
      pick(lib.superscript, "Superscript"),
      pick(lib.subscript, "Subscript"),
      this.#slashExtension(lib),
      Table.configure({ HTMLAttributes: { class: C.table }, allowTableNodeSelection: true }),
      TableRow.configure({ HTMLAttributes: { class: C.table_row } }),
      TableCell.configure({ HTMLAttributes: { class: C.table_cell } }),
      TableHeader.configure({ HTMLAttributes: { class: C.table_header } }),
      TaskList.configure({ HTMLAttributes: { class: C.task_list } }),
      TaskItem.configure({ HTMLAttributes: { class: C.task_item } }),
      pick(lib.textStyle, "TextStyleKit")
    ]
    this.#menus = []
    if (this.hasFloatingTarget) {
      extensions.push(pick(lib.floating, "FloatingMenu").configure({ element: this.#detach(this.floatingTarget) }))
    }
    if (this.hasBubbleTarget) {
      const bubble = this.#detach(this.bubbleTarget)
      extensions.push(pick(lib.bubble, "BubbleMenu").configure({
        element: bubble,
        shouldShow: ({ editor, view, state, from, to }) => this.#bubbleShows(lib, bubble, { editor, view, state, from, to })
      }))
    }

    this.#editor = new Editor({
      element: { mount: this.documentTarget },
      extensions,
      content,
      editable: this.editableValue,
      injectCSS: false,
      onUpdate: ({ editor }) => this.#changed(editor),
      onTransaction: ({ editor }) => this.#syncMenus(editor)
    })
    this.#saved = null
    this.element.setAttribute("data-ready", "")
    this.#count(this.#editor)
    this.#writeValue(this.#editor)
    this.#syncMenus(this.#editor)
  }

  /**
   * The engine's rule for the bubble menu (a selection with text, the
   * editor or the menu focused), with focus in a selector's panel counted
   * as in the menu: the panels leave the menu while open.
   *
   * @param {Object<string, Object>} lib
   * @param {HTMLElement} bubble
   * @param {Object} props - the engine's
   * @returns {boolean}
   */
  #bubbleShows(lib, bubble, { editor, view, state, from, to }) {
    const active = document.activeElement
    const inMenu = bubble.contains(active) || this.#panels().some((panel) => panel.contains(active))
    const emptyText = !state.doc.textBetween(from, to).length && lib.core.isTextSelection(state.selection)
    return (view.hasFocus() || inMenu) && !state.selection.empty && !emptyText && editor.isEditable
  }

  /**
   * Takes a menu out of the page for the engine, which puts it back while
   * it shows.
   *
   * @param {HTMLElement} menu
   * @returns {HTMLElement}
   */
  #detach(menu) {
    this.#menus.push(menu)
    menu.hidden = false
    menu.remove()
    return menu
  }

  /** Keeps the document, lets go of the engine, and puts the menus back. */
  #unmount() {
    this.#hideSlash()
    if (!this.#editor) return
    this.#saved = this.#editor.getJSON()
    const html = this.#editor.getHTML()
    this.#editor.destroy()
    this.#editor = null
    if (this.hasDocumentTarget) this.documentTarget.innerHTML = html
    for (const menu of this.#menus) {
      menu.hidden = true
      if (!menu.isConnected) this.element.append(menu)
    }
    this.#menus = []
    this.element.removeAttribute("data-ready")
  }

  // --- changes ---

  /**
   * A change to the document: the hidden field, the count and the event.
   *
   * @param {Object} editor
   */
  #changed(editor) {
    this.#count(editor)
    this.#writeValue(editor)
    this.dispatch("update", { detail: { json: editor.getJSON(), html: editor.getHTML() } })
  }

  #count(editor) {
    if (!this.hasCountTarget) return
    const storage = editor.storage.characterCount
    const shown = String(this.countKindValue === "characters" ? storage.characters() : storage.words())
    if (this.countTarget.textContent !== shown) this.countTarget.textContent = shown
  }

  #writeValue(editor) {
    if (!this.hasValueTarget) return
    const value = this.postAsValue === "html" ? editor.getHTML() : JSON.stringify(editor.getJSON())
    if (this.valueTarget.value !== value) this.valueTarget.value = value
  }

  /**
   * The checks and pressed states of every menu button, and the link's.
   *
   * @param {Object} editor
   */
  #syncMenus(editor) {
    const buttons = [...this.#menus.flatMap((menu) => [...menu.querySelectorAll("[data-kibo-ui-editor-node], [data-kibo-ui-editor-mark]")]),
      ...this.#panels().flatMap((panel) => [...panel.querySelectorAll("[data-kibo-ui-editor-node], [data-kibo-ui-editor-mark]")])]
    for (const button of new Set(buttons)) {
      const node = button.getAttribute("data-kibo-ui-editor-node")
      const mark = button.getAttribute("data-kibo-ui-editor-mark")
      const active = node ? Boolean(NODES[node]?.[1](editor)) : Boolean(MARKS[mark] && editor.isActive(MARKS[mark][1]))
      const pressed = String(active)
      if (button.getAttribute("aria-pressed") !== pressed) button.setAttribute("aria-pressed", pressed)
      const check = button.querySelector(CHECK)
      if (check && check.hidden === active) check.hidden = !active
    }
    const label = this.#find("[data-kibo-ui-editor-link-label]")
    if (label) label.toggleAttribute("data-active", editor.isActive("link"))
  }

  /** The popover panels of the bubble menu, wherever they are. */
  #panels() {
    const triggers = this.#menus.flatMap((menu) => [...menu.querySelectorAll('[data-slot="popover-trigger"]')])
    return triggers.map((trigger) => document.getElementById(trigger.getAttribute("aria-controls"))).filter(Boolean)
  }

  /**
   * An element in the root, a detached menu or a popover panel.
   *
   * @param {string} selector
   * @returns {Element | null}
   */
  #find(selector) {
    for (const scope of [this.element, ...this.#menus, ...this.#panels()]) {
      const found = scope.querySelector(selector)
      if (found) return found
    }
    return null
  }

  // --- the menus' buttons ---

  /**
   * A press on a menu button: a block type, a mark, the link's buttons or
   * clear formatting.
   *
   * @param {MouseEvent} event
   */
  #press(event) {
    const button = event.target instanceof Element ? event.target.closest("button") : null
    if (!button || !this.#editor) return
    const node = button.getAttribute("data-kibo-ui-editor-node")
    const mark = button.getAttribute("data-kibo-ui-editor-mark")
    const link = button.getAttribute("data-kibo-ui-editor-link")
    if (node && NODES[node]) this.#fromPanel(button, () => this.#run(NODES[node][0]))
    else if (mark && MARKS[mark]) this.#fromPanel(button, () => this.#run(MARKS[mark][0]))
    else if (link === "apply") this.#applyLink(button)
    else if (link === "remove") this.#fromPanel(button, () => this.#run((c) => c.unsetLink()))
    else if (button.hasAttribute("data-kibo-ui-editor-clear")) this.#run((c) => c.clearNodes().unsetAllMarks())
  }

  /**
   * Runs a command on the editor, focused first.
   *
   * @param {Function} command - takes the chain, answers it
   */
  #run(command) {
    if (!this.#editor) return
    command(this.#editor.chain().focus()).run()
  }

  /**
   * Closes the popover a button is in, then acts, so focus goes back to
   * the editor after the popover has given it to its trigger.
   *
   * @param {Element} button
   * @param {Function} act
   */
  #fromPanel(button, act) {
    const panel = button.closest(POPOVER_CONTENT)
    const trigger = panel && document.querySelector(`[aria-controls="${panel.id}"]`)
    const root = trigger?.closest(POPOVER)
    const popover = root && this.application.getControllerForElementAndIdentifier(root, "poetry--core--popover")
    if (!popover) {
      act()
      return
    }
    root.addEventListener("poetry:popover:closed", () => act(), { once: true })
    popover.close()
  }

  /**
   * A popover opened: the link's shows an empty field, and the remove
   * button on a link.
   *
   * @param {Event} event
   */
  #popoverOpened(event) {
    const trigger = event.target.querySelector?.('[data-kibo-ui-editor-selector="link"]')
    if (!trigger || !this.#editor) return
    const panel = document.getElementById(trigger.getAttribute("aria-controls"))
    if (!panel) return
    const linked = Boolean(this.#editor.getAttributes("link").href)
    const field = panel.querySelector("[data-kibo-ui-editor-link-field]")
    if (field) field.value = ""
    panel.querySelector('[data-kibo-ui-editor-link="apply"]').hidden = linked
    panel.querySelector('[data-kibo-ui-editor-link="remove"]').hidden = !linked
  }

  /**
   * Enter in the link field applies it.
   *
   * @param {KeyboardEvent} event
   */
  #panelKey(event) {
    if (event.key !== "Enter" || !event.target.matches?.("[data-kibo-ui-editor-link-field]")) return
    event.preventDefault()
    this.#applyLink(event.target)
  }

  /**
   * Links the selection to the field's address, then closes the popover.
   *
   * @param {Element} from - an element in the link popover
   */
  #applyLink(from) {
    const panel = from.closest(POPOVER_CONTENT)
    const field = panel?.querySelector("[data-kibo-ui-editor-link-field]")
    const href = field ? toHref(field.value) : null
    if (!href) return
    this.#fromPanel(from, () => this.#run((c) => c.setLink({ href })))
  }

  // --- the slash menu ---

  /**
   * The "/" suggestion: the engine finds the query, this controller shows
   * the Command list under it and runs the chosen command.
   *
   * @param {Object<string, Object>} lib
   * @returns {Object} a tiptap extension
   */
  #slashExtension(lib) {
    const controller = this
    const Suggestion = pick(lib.suggestion, "Suggestion")
    return lib.core.Extension.create({
      name: "kiboUiEditorSlash",
      addProseMirrorPlugins() {
        return [Suggestion({
          editor: this.editor,
          char: "/",
          items: ({ query }) => controller.#slashMatches(query),
          command: () => {},
          render: () => ({
            onStart: (props) => controller.#slashStart(props),
            onUpdate: (props) => controller.#slashUpdate(props),
            onKeyDown: ({ event }) => controller.#slashKey(event),
            onExit: () => controller.#hideSlash()
          })
        })]
      }
    })
  }

  /**
   * The commands a query finds, best first.
   *
   * @param {string} query
   * @returns {string[]}
   */
  #slashMatches(query) {
    if (!this.hasSlashTarget) return []
    const items = [...this.slashTarget.querySelectorAll(COMMAND_ITEM)]
    if (!query) return items.map((item) => item.dataset.value)
    return items
      .map((item, index) => ({ value: item.dataset.value, index, rank: score(item.dataset.kiboUiEditorSearch || "", query) }))
      .filter((entry) => entry.rank !== Infinity)
      .sort((a, b) => a.rank - b.rank || a.index - b.index)
      .map((entry) => entry.value)
  }

  #slashStart(props) {
    if (!this.hasSlashTarget || !this.#editor) return
    this.#slash = { props, dismissed: false }
    const menu = this.slashTarget
    menu.style.position = "fixed"
    menu.style.left = "0px"
    menu.style.top = "0px"
    menu.hidden = false
    this.#listen(window, "scroll", this.#placeSlashSoon, true)
    this.#slashShow(props)
  }

  #slashUpdate(props) {
    if (!this.#slash) return
    this.#slash.props = props
    if (!this.#slash.dismissed) this.#slashShow(props)
  }

  /**
   * Filters, orders and highlights the list, then places it under the "/".
   *
   * @param {Object} props - the suggestion's
   */
  #slashShow(props) {
    const menu = this.slashTarget
    const items = [...menu.querySelectorAll(COMMAND_ITEM)]
    const shown = props.items
    const list = items[0]?.parentElement
    for (const item of items) {
      const visible = shown.includes(item.dataset.value)
      if (item.hidden === visible) item.hidden = !visible
      item.toggleAttribute("data-hidden", !visible)
    }
    if (list) for (const value of shown) list.append(items.find((item) => item.dataset.value === value))
    const empty = menu.querySelector(COMMAND_EMPTY)
    if (empty) empty.hidden = shown.length > 0
    const first = items.find((item) => item.dataset.value === shown[0])
    const command = this.#command()
    if (first && command) command.highlightItem(first)
    menu.hidden = false
    this.#placeSlash()
  }

  #placeSlashSoon = () => {
    if (this.#slashFrame) return
    this.#slashFrame = requestAnimationFrame(() => {
      this.#slashFrame = 0
      this.#placeSlash()
    })
  }

  /** Places the list 10px below the start of the query, flipped above when it does not fit. */
  #placeSlash() {
    if (!this.#slash || !this.#lib) return
    const { computePosition, flip, offset, shift } = this.#lib.dom
    const rect = this.#slash.props.clientRect?.()
    if (!rect) return
    const menu = this.slashTarget
    computePosition({ getBoundingClientRect: () => rect }, menu, {
      placement: "bottom-start", strategy: "fixed", middleware: [offset(10), flip(), shift({ padding: 8 })]
    }).then(({ x, y }) => {
      if (!this.#slash) return
      menu.style.position = "fixed"
      menu.style.left = `${x}px`
      menu.style.top = `${y}px`
    })
  }

  /**
   * The editor's keys while the list shows: arrows move the highlight,
   * Enter runs it, Escape closes the list.
   *
   * @param {KeyboardEvent} event
   * @returns {boolean} whether the key was taken
   */
  #slashKey(event) {
    if (!this.#slash || this.#slash.dismissed) return false
    if (event.key === "Escape") {
      this.#slash.dismissed = true
      this.slashTarget.hidden = true
      this.documentTarget.removeAttribute("aria-activedescendant")
      return true
    }
    if (!["ArrowUp", "ArrowDown", "Enter"].includes(event.key)) return false
    event.preventDefault()
    this.#command()?.keydown({ key: event.key, metaKey: false, ctrlKey: false, preventDefault() {} })
    return true
  }

  /** The Command list's controller. */
  #command() {
    const root = this.hasSlashTarget ? this.slashTarget.querySelector('[data-slot="command"]') : null
    return root ? this.application.getControllerForElementAndIdentifier(root, "poetry--core--command") : null
  }

  /**
   * A command was chosen: the "/" and its query go, the command runs.
   *
   * @param {CustomEvent} event
   */
  #slashChosen(event) {
    const run = SLASH[event.detail?.value]
    if (!run || !this.#slash || !this.#editor) return
    const { range } = this.#slash.props
    this.#hideSlash()
    run(this.#editor.chain().focus().deleteRange(range)).run()
  }

  #slashHighlighted(event) {
    const item = event.detail?.item
    if (item?.id && this.#slash) this.documentTarget.setAttribute("aria-activedescendant", item.id)
  }

  #hideSlash() {
    if (!this.#slash) return
    this.#slash = null
    if (this.#slashFrame) cancelAnimationFrame(this.#slashFrame)
    this.#slashFrame = 0
    const listener = this.#listeners.findIndex(([target, type, handler]) => target === window && type === "scroll" && handler === this.#placeSlashSoon)
    if (listener >= 0) {
      window.removeEventListener("scroll", this.#placeSlashSoon, true)
      this.#listeners.splice(listener, 1)
    }
    if (this.hasSlashTarget) this.slashTarget.hidden = true
    if (this.hasDocumentTarget) this.documentTarget.removeAttribute("aria-activedescendant")
  }

  // --- morphs ---

  /**
   * A morph leaves the editable document and the menus as the engine drew them.
   *
   * @param {Event} event
   */
  #guardMorph(event) {
    if (!this.#editor || !this.hasDocumentTarget) return
    if (this.documentTarget.contains(event.target) || this.#menus.some((menu) => menu.contains(event.target))) event.preventDefault()
  }
}
