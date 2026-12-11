import { Controller } from "@hotwired/stimulus"

// The rich text editor: loads Lexical (MIT, Meta) as ES modules, mounts it
// on the document the server drew, and keeps the hidden field, the counter,
// the placeholder and the toolbar in step with it. Each change writes the
// editor state's JSON to the hidden field and dispatches
// community--astryx-component-richtext-rich-text-editor:change with
// { value }. Escape then Tab leaves the editor; the toolbar's buttons
// format the selection, its selector sets the block, and its link popover
// (or Cmd/Ctrl+K) writes a link, giving focus back to the editor when it
// closes. Adapted from Astryx's RichTextEditor and RichTextEditorToolbar
// (MIT, Copyright (c) 2026 Meta Platforms, Inc.), packages/richtext at
// v0.7.22.

const PACKAGES = [
  "lexical", "@lexical/rich-text", "@lexical/history", "@lexical/list", "@lexical/link", "@lexical/code",
  "@lexical/markdown", "@lexical/selection", "@lexical/utils", "@lexical/extension", "@lexical/table"
]
const DEFAULT_LIBRARY = "https://cdn.jsdelivr.net/npm/%{package}@0.52.0/+esm"
// One load per address pattern, shared by every editor on the page; a
// failed load is forgotten, so the next connect tries again.
const libraries = new Map()

const ACTION = "data-astryx-component-richtext-rich-text-editor-action"
const BUTTON = "data-astryx-component-richtext-rich-text-editor-button"
const FORMATS = ["bold", "italic", "underline", "strikethrough", "code"]
const BLOCK_SLOT = '[data-slot="astryx-component-richtext-rich-text-editor-block"]'
const OPTION = '[data-slot="astryx-component-selector-option"]'
const OPTION_ICON = '[data-slot="astryx-component-selector-option-icon"]'
const VALUE_TEXT = '[data-slot="astryx-component-selector-value-text"]'
const VALUE_ICON = '[data-slot="astryx-component-selector-value-icon"]'
const ESCAPE_EXEMPT = new Set(["Escape", "Tab", "Shift", "Control", "Alt", "Meta"])
const NEW_TAB = { target: "_blank", rel: "noopener noreferrer" }
// A task item's mark for the stylesheet, its checkbox's wrapper class and
// the item key it carries, the box's size and the original's check.
const TASK = "data-astryx-component-richtext-rich-text-editor-task"
const TASK_KEY = "data-astryx-component-richtext-rich-text-editor-task-key"
const TASK_BOX = "astryx-component-richtext-rich-text-editor-task-box"
const TASK_BOX_SIZE = 20
const CHECK_PATH = "M8.5 2.5L4 7.5L1.5 5"
const SVG = "http://www.w3.org/2000/svg"
// The original's task state on a bulleted item, one pair per loaded engine.
const taskStates = new WeakMap()

const SAFE_PROTOCOLS = new Set(["http:", "https:", "mailto:", "tel:"])
const HAS_SCHEME = /^[a-z][a-z0-9+.-]*:/i
const HOST_WITH_PORT = /^(?:localhost|[a-z0-9-]+(?:\.[a-z0-9-]+)+):\d{1,5}(?:[/?#]|$)/i
const URL_MATCHER =
  /((https?:\/\/(www\.)?)|(www\.))[-a-zA-Z0-9@:%._+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_+.~#?&/=]*)/
const EMAIL_MATCHER =
  /((?<![^<>()[\]\\,;:\s@"])[^<>()[\]\\.,;:\s@"]+(\.[^<>()[\]\\.,;:\s@"]+)*|("[^"\r\n]+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))/

/**
 * Loads every package from one address pattern.
 *
 * @param {string} pattern - an address with %{package} for the name
 * @returns {Promise<Object<string, Object>>} the modules by package name
 */
function load(pattern) {
  let loading = libraries.get(pattern)
  if (!loading) {
    loading = Promise.all(PACKAGES.map((name) => import(/* @vite-ignore */ pattern.replaceAll("%{package}", name))))
      .then((modules) => Object.fromEntries(PACKAGES.map((name, index) => [name, modules[index]])))
    loading.catch(() => libraries.delete(pattern))
    libraries.set(pattern, loading)
  }
  return loading
}

/**
 * The node states the original keeps a task in: whether a bulleted item
 * is a task, and whether it is checked.
 *
 * @param {Object} L - the lexical package
 * @returns {{ kind: Object, checked: Object }}
 */
function taskStatesOf(L) {
  let states = taskStates.get(L)
  if (!states) {
    states = {
      kind: L.createState("astryxTask", { parse: (value) => value === true }),
      checked: L.createState("astryxTaskChecked", { parse: (value) => value === true })
    }
    taskStates.set(L, states)
  }
  return states
}

/**
 * An address as a link may take it: http, https, mailto or tel, with
 * https:// in front of a bare host; null when it is none of those.
 *
 * @param {string} entered
 * @returns {string | null}
 */
function toHref(entered) {
  const trimmed = entered.trim()
  if (trimmed === "") return null
  const full = HAS_SCHEME.test(trimmed) && !HOST_WITH_PORT.test(trimmed) ? trimmed : `https://${trimmed}`
  try {
    const parsed = new URL(full)
    return SAFE_PROTOCOLS.has(parsed.protocol.toLowerCase()) ? parsed.href : null
  } catch {
    return null
  }
}

/**
 * Whether a link may point at the address: relative, or an allowed scheme.
 *
 * @param {string} url
 * @returns {boolean}
 */
function allowedTarget(url) {
  try {
    return SAFE_PROTOCOLS.has(new URL(url, "https://relative.invalid/").protocol.toLowerCase())
  } catch {
    return false
  }
}

/**
 * Whether the key press is the primary modifier and K alone.
 *
 * @param {KeyboardEvent} event
 * @returns {boolean}
 */
function isInsertLink(event) {
  if (event.key?.toLowerCase() !== "k" || event.shiftKey || event.altKey) return false
  const apple = /Mac|iPhone|iPad|iPod/.test(navigator.platform || navigator.userAgent)
  return apple ? event.metaKey && !event.ctrlKey : event.ctrlKey && !event.metaKey
}

/**
 * Whether an input method is composing: Escape then cancels the
 * composition and means nothing to the editor.
 *
 * @param {KeyboardEvent} event
 * @returns {boolean}
 */
function isIme(event) {
  return Boolean(event?.isComposing || event?.keyCode === 229)
}

export default class extends Controller {
  static targets = ["content", "placeholder", "value", "count", "counter", "live"]
  static values = {
    theme: Object,
    library: String,
    editable: Boolean,
    disabled: Boolean,
    autoLink: Boolean,
    autofocus: Boolean,
    newTabLinks: { type: Boolean, default: true },
    maxLength: Number,
    words: Object
  }
  static events = ["change"]

  #lib = null
  #editor = null
  #release = null
  #generation = 0
  #saved = null
  #dirty = false
  #listeners = []
  #morphQueued = false
  #canUndo = false
  #canRedo = false
  #block = "paragraph"
  #shownBlock = null
  #isLink = false
  #linkOpen = false
  #linkReturn = null
  #linkSelection = null
  #linkContext = { selectedText: "", url: "", isLink: false }
  #popoverRoot = null
  #panel = null
  #tasks = new Map()
  #placeFrame = 0
  #resizeObserver = null

  /** Wires the page-side listeners, then loads Lexical and mounts it. */
  connect() {
    const generation = ++this.#generation
    this.#bind()
    load(this.libraryValue || DEFAULT_LIBRARY).then(
      (lib) => {
        if (generation !== this.#generation || !this.element.isConnected) return
        this.#mount(lib)
      },
      (error) => {
        if (generation !== this.#generation) return
        this.element.setAttribute("data-load-failed", "")
        console.warn("astryx rich text editor: the editor could not load", error)
      }
    )
  }

  /** Keeps the document for a reconnect, then lets go of Lexical and the listeners. */
  disconnect() {
    this.#generation++
    this.#unmount()
    for (const [target, type, handler] of this.#listeners) target.removeEventListener(type, handler)
    this.#listeners = []
  }

  // --- wiring ---

  /**
   * Adds a listener the disconnect removes.
   *
   * @param {EventTarget} target
   * @param {string} type
   * @param {Function} handler
   */
  #listen(target, type, handler) {
    target.addEventListener(type, handler)
    this.#listeners.push([target, type, handler])
  }

  /** The root's listeners, and the link popover's on its own panel (it leaves the root while open). */
  #bind() {
    this.#listen(this.element, "turbo:before-morph-element", (event) => this.#guardMorph(event))
    this.#listen(this.element, "turbo:morph-element", () => this.#queueMorph())
    this.#listen(this.element, "click", (event) => this.#press(event))
    this.#listen(this.element, "mousedown", (event) => this.#holdFocus(event))
    this.#listen(this.element, "community--astryx-component-selector:change", (event) => this.#chooseBlock(event))
    this.#listen(this.element, "change", (event) => this.#taskToggled(event))
    this.#listen(window, "resize", () => this.#schedulePlacing())
    if (this.hasContentTarget) {
      this.#listen(this.contentTarget, "click", (event) => this.#guardLink(event))
      this.#listen(this.contentTarget, "auxclick", (event) => this.#guardLink(event))
    }

    const button = this.#action("link")
    const panel = button && document.getElementById(button.getAttribute("aria-controls"))
    if (!panel) return

    this.#popoverRoot = button.closest('[data-slot="popover"]')
    this.#panel = panel
    if (!this.#linkOpen) panel.removeAttribute("tabindex")
    this.#listen(this.#popoverRoot, "poetry:popover:open", () => this.#linkOpened())
    this.#listen(this.#popoverRoot, "poetry:popover:closed", (event) => this.#linkClosed(event))
    this.#listen(panel, "click", (event) => this.#panelPress(event))
    this.#listen(panel, "keydown", (event) => this.#panelKey(event))
    this.#listen(panel, "community--astryx-component-text-input:enter", () => this.#applyLink())
    this.#listen(panel, "community--astryx-component-text-input:change", () => this.#showError(false))
    this.#listen(panel, "poetry--core--focus-scope:unmount-auto-focus", (event) => this.#linkUnmount(event))
  }

  // --- mounting ---

  /**
   * Builds the editor on the server's document: the stored state (or the
   * one kept across a reconnect), the nodes, the theme and the plugins.
   *
   * @param {Object<string, Object>} lib
   */
  #mount(lib) {
    this.#lib = lib
    const L = lib.lexical
    const rich = lib["@lexical/rich-text"]
    const list = lib["@lexical/list"]
    const link = lib["@lexical/link"]
    const code = lib["@lexical/code"]
    const table = lib["@lexical/table"]
    const extension = lib["@lexical/extension"]

    const editor = L.createEditor({
      namespace: "astryx-component-richtext-rich-text-editor",
      theme: this.themeValue,
      editable: this.editableValue,
      nodes: [
        rich.HeadingNode, rich.QuoteNode, list.ListNode, list.ListItemNode, link.LinkNode, link.AutoLinkNode,
        code.CodeNode, code.CodeHighlightNode, table.TableNode, table.TableRowNode, table.TableCellNode,
        extension.HorizontalRuleNode
      ],
      onError: (error) => console.error(error)
    })

    const state = this.#saved ?? this.#parse(editor)
    if (state) editor.setEditorState(state, { tag: "history-merge" })
    this.contentTarget.replaceChildren()
    this.#clearTasks()
    // The engine leaves contenteditable to the page that hosts it.
    this.contentTarget.setAttribute("contenteditable", this.editableValue ? "true" : "false")
    editor.setRootElement(this.contentTarget)
    editor.update(() => {
      const root = L.$getRoot()
      if (root.getChildrenSize() === 0) root.append(L.$createParagraphNode())
    }, { tag: "history-merge", discrete: true })
    this.#editor = editor

    this.#release = lib["@lexical/utils"].mergeRegister(
      ...this.#plugins(editor, lib),
      this.#registerChange(editor),
      this.#registerEscape(editor),
      this.#registerToolbar(editor)
    )
    if (typeof ResizeObserver !== "undefined") {
      this.#resizeObserver = new ResizeObserver(() => this.#schedulePlacing())
      this.#resizeObserver.observe(this.contentTarget)
    }

    this.#afterUpdate(editor.getEditorState())
    this.#syncHistory()
    this.element.setAttribute("data-ready", "")
    const preview = document.documentElement.hasAttribute("data-turbo-preview")
    if (this.autofocusValue && this.editableValue && !preview) editor.focus()
  }

  /**
   * Lexical's own plugins: rich text, history, lists, links, tables, tab
   * indentation, Markdown shortcuts and, with auto_link:, auto-linking.
   *
   * @param {Object} editor
   * @param {Object<string, Object>} lib
   * @returns {Function[]} what each registration returns to undo it
   */
  #plugins(editor, lib) {
    const list = lib["@lexical/list"]
    const link = lib["@lexical/link"]
    const table = lib["@lexical/table"]
    const extension = lib["@lexical/extension"]
    const markdown = lib["@lexical/markdown"]
    const registrations = [
      lib["@lexical/rich-text"].registerRichText(editor),
      lib["@lexical/history"].registerHistory(editor, lib["@lexical/history"].createEmptyHistoryState(), 300),
      list.registerList(editor),
      link.registerLink(editor, extension.namedSignals({ validateUrl: undefined, attributes: undefined })),
      table.registerTablePlugin(editor, { hasNestedTables: extension.signal(false) }),
      table.registerTableSelectionObserver(editor, false),
      extension.registerTabIndentation(editor),
      markdown.registerMarkdownShortcuts(editor, [this.#ruleTransformer(lib), markdown.CHECK_LIST, ...markdown.TRANSFORMERS])
    ]
    table.setScrollableTablesActive(editor, true)
    if (this.editableValue) registrations.push(this.#registerTasks(editor))
    if (this.autoLinkValue) {
      registrations.push(link.registerAutoLink(editor, {
        matchers: this.#linkMatchers(link),
        changeHandlers: [],
        excludeParents: [lib["@lexical/code"].$isCodeNode]
      }))
    }
    return registrations
  }

  /**
   * "---", "***" or "___" on a line of its own becomes a horizontal rule.
   *
   * @param {Object<string, Object>} lib
   * @returns {Object} a Markdown element transformer
   */
  #ruleTransformer(lib) {
    const { HorizontalRuleNode, $createHorizontalRuleNode, $isHorizontalRuleNode } = lib["@lexical/extension"]
    return {
      dependencies: [HorizontalRuleNode],
      export: (node) => ($isHorizontalRuleNode(node) ? "***" : null),
      regExp: /^(---|\*\*\*|___)\s?$/,
      replace: (parentNode, _children, _match, isImport) => {
        const line = $createHorizontalRuleNode()
        if (isImport || parentNode.getNextSibling() != null) parentNode.replace(line)
        else parentNode.insertBefore(line)
        line.selectNext()
      },
      type: "element"
    }
  }

  /**
   * Web addresses and email addresses, as links that open in a new tab;
   * an address no link may point at stays text.
   *
   * @param {Object} link - the link package
   * @returns {Function[]}
   */
  #linkMatchers(link) {
    const urls = link.createLinkMatcherWithRegExp(URL_MATCHER, (text) => toHref(text) ?? "about:blank")
    const emails = link.createLinkMatcherWithRegExp(EMAIL_MATCHER, (text) => `mailto:${text}`)
    return [urls, emails].map((matcher) => (text) => {
      const match = matcher(text)
      return match && allowedTarget(match.url) ? { ...match, attributes: NEW_TAB } : null
    })
  }

  /**
   * The stored state from the hidden field; null when it is blank, empty
   * or does not parse, and the editor starts with one empty paragraph.
   *
   * @param {Object} editor
   * @returns {Object | null}
   */
  #parse(editor) {
    const text = this.hasValueTarget ? this.valueTarget.value.trim() : ""
    if (!text) return null
    try {
      const state = editor.parseEditorState(text)
      return state.isEmpty() ? null : state
    } catch (error) {
      console.warn("astryx rich text editor: the value is not a Lexical document", error)
      return null
    }
  }

  /** Keeps the document, then lets go of the editor. */
  #unmount() {
    if (!this.#editor) return
    this.#saved = this.#editor.getEditorState()
    this.#release?.()
    this.#release = null
    this.#resizeObserver?.disconnect()
    this.#resizeObserver = null
    if (this.#placeFrame) cancelAnimationFrame(this.#placeFrame)
    this.#placeFrame = 0
    this.#editor.setRootElement(null)
    this.#editor = null
    if (this.hasContentTarget) this.contentTarget.setAttribute("contenteditable", "false")
    this.element.removeAttribute("data-ready")
  }

  // --- the value, the counter and the placeholder ---

  /**
   * Writes the JSON on each change to the document (not the selection
   * alone, not the editor's own setup), and keeps the placeholder, the
   * counter and inert links in step.
   *
   * @param {Object} editor
   * @returns {Function}
   */
  #registerChange(editor) {
    return editor.registerUpdateListener(({ editorState, dirtyElements, dirtyLeaves, prevEditorState, tags }) => {
      this.#afterUpdate(editorState)
      if (tags.has("history-merge") || prevEditorState.isEmpty()) return
      if (dirtyElements.size === 0 && dirtyLeaves.size === 0) return
      this.#post(editorState)
    })
  }

  /**
   * The placeholder, the counter, the disabled links and the task
   * checkboxes after an update.
   *
   * @param {Object} editorState
   */
  #afterUpdate(editorState) {
    this.#syncTasks(editorState)
    const L = this.#lib.lexical
    const { show, length } = editorState.read(() => ({ show: this.#canShowPlaceholder(L), length: L.$getRoot().getTextContent().length }))
    if (this.hasPlaceholderTarget) {
      const hidden = !show || Boolean(this.#editor?.isComposing())
      if (this.placeholderTarget.hidden !== hidden) this.placeholderTarget.hidden = hidden
    }
    this.#count(length)
    if (this.disabledValue) this.#inertLinks()
  }

  /**
   * Lexical's rule: nothing but one unindented paragraph of empty text.
   *
   * @param {Object} L - the lexical package
   * @returns {boolean}
   */
  #canShowPlaceholder(L) {
    const root = L.$getRoot()
    if (root.getTextContent() !== "") return false
    const blocks = root.getChildren()
    if (blocks.length > 1) return false
    return blocks.every((block) =>
      L.$isElementNode(block) && block.getType() === "paragraph" && block.getIndent() === 0 &&
      block.getChildren().every((child) => L.$isTextNode(child))
    )
  }

  /**
   * The document's JSON into the hidden field, a change a form hears, and
   * the change event.
   *
   * @param {Object} editorState
   */
  #post(editorState) {
    const value = JSON.stringify(editorState.toJSON())
    this.#dirty = true
    if (!this.hasValueTarget || this.valueTarget.value === value) return
    this.valueTarget.value = value
    this.valueTarget.dispatchEvent(new Event("change", { bubbles: true }))
    this.dispatch("change", { detail: { value } })
  }

  /**
   * "count/max", the error colour past the limit, and from 80% of it what
   * is left, said politely.
   *
   * @param {number} used
   */
  #count(used) {
    if (!this.hasCountTarget || !this.hasMaxLengthValue) return
    const max = this.maxLengthValue
    const shown = `${used}/${max}`
    if (this.countTarget.textContent !== shown) this.countTarget.textContent = shown
    const over = used > max
    if (this.counterTarget.hasAttribute("data-over") !== over) this.counterTarget.toggleAttribute("data-over", over)
    let said = ""
    if (used >= max * 0.8) {
      said = over
        ? (this.wordsValue.over ?? "").replace("%{count}", String(used - max))
        : (this.wordsValue.remaining ?? "").replace("%{count}", String(max - used))
    }
    if (this.hasLiveTarget && this.liveTarget.textContent !== said) this.liveTarget.textContent = said
  }

  /** A disabled editor's links: no tab stop, announced disabled. */
  #inertLinks() {
    for (const anchor of this.contentTarget.querySelectorAll("a")) {
      if (anchor.getAttribute("tabindex") !== "-1") anchor.setAttribute("tabindex", "-1")
      if (anchor.getAttribute("aria-disabled") !== "true") anchor.setAttribute("aria-disabled", "true")
    }
  }

  /**
   * A disabled editor's links follow no press.
   *
   * @param {MouseEvent} event
   */
  #guardLink(event) {
    if (this.disabledValue && event.target instanceof Element && event.target.closest("a")) event.preventDefault()
  }

  // --- task items ---

  /**
   * Whether an item is a task, and whether it is checked: the original's
   * node state on a bulleted item, or a check list's own; null for a
   * plain item. Read inside an editor read or update.
   *
   * @param {Object} item - a ListItemNode
   * @returns {"checked" | "unchecked" | null}
   */
  #taskOf(item) {
    const L = this.#lib.lexical
    const states = taskStatesOf(L)
    if (L.$getState(item, states.kind)) return L.$getState(item, states.checked) ? "checked" : "unchecked"
    const parent = item.getParent()
    if (this.#lib["@lexical/list"].$isListNode(parent) && parent.getListType() === "check") {
      return item.getChecked() ? "checked" : "unchecked"
    }
    return null
  }

  /**
   * Makes an item a task in the given state (inside an editor update).
   *
   * @param {Object} item - a ListItemNode
   * @param {boolean} checked
   */
  #setTask(item, checked) {
    const L = this.#lib.lexical
    const parent = item.getParent()
    if (this.#lib["@lexical/list"].$isListNode(parent) && parent.getListType() === "check") {
      item.setChecked(checked)
      return
    }
    const states = taskStatesOf(L)
    L.$setState(item, states.kind, true)
    L.$setState(item, states.checked, checked)
  }

  /**
   * Every task item, in document order, with its key, state and text. A
   * numbered list holds none, and an item that only wraps a nested list
   * is not one.
   *
   * @param {Object} editorState
   * @returns {Array<{ key: string, state: string, label: string }>}
   */
  #tasksIn(editorState) {
    const L = this.#lib.lexical
    const list = this.#lib["@lexical/list"]
    return editorState.read(() => {
      const found = []
      const visit = (node) => {
        if (list.$isListNode(node)) {
          for (const item of node.getChildren()) {
            if (!list.$isListItemNode(item)) continue
            const wrapper = item.getChildrenSize() === 1 && list.$isListNode(item.getFirstChild())
            const state = !wrapper && node.getListType() !== "number" ? this.#taskOf(item) : null
            found.push({ key: item.getKey(), state, label: item.getTextContent() })
            item.getChildren().forEach(visit)
          }
        } else if (L.$isElementNode(node)) {
          node.getChildren().forEach(visit)
        }
      }
      L.$getRoot().getChildren().forEach(visit)
      return found
    })
  }

  /**
   * Keeps each task a list item that owns its checkbox: the check list's
   * checkbox role, state and tab stop come off the item, the item is
   * marked for the stylesheet, and its checkbox (drawn beside the
   * editable text, where nothing foreign may go) follows its state and
   * text. Boxes of items gone are removed.
   *
   * @param {Object} editorState
   */
  #syncTasks(editorState) {
    const editor = this.#editor
    const body = this.contentTarget.parentElement
    if (!editor || !body) return
    const kept = new Set()
    for (const { key, state, label } of this.#tasksIn(editorState)) {
      const element = editor.getElementByKey(key)
      if (!element) continue
      if (state == null) {
        if (element.hasAttribute(TASK)) element.removeAttribute(TASK)
        if (element.hasAttribute("aria-owns")) element.removeAttribute("aria-owns")
        continue
      }
      const id = `${this.contentTarget.id}-task-${key}`
      for (const name of ["role", "aria-checked", "tabindex"]) {
        if (element.hasAttribute(name)) element.removeAttribute(name)
      }
      if (!element.hasAttribute(TASK)) element.setAttribute(TASK, "")
      if (element.getAttribute("aria-owns") !== id) element.setAttribute("aria-owns", id)
      let box = this.#tasks.get(key)
      if (!box || !box.isConnected) {
        box = this.#taskBox(id, key)
        body.append(box)
        this.#tasks.set(key, box)
      }
      const input = box.querySelector("input")
      if (input.checked !== (state === "checked")) input.checked = state === "checked"
      const name = label.trim() || this.wordsValue.task || ""
      if (input.getAttribute("aria-label") !== name) input.setAttribute("aria-label", name)
      kept.add(key)
    }
    for (const [key, box] of this.#tasks) {
      if (kept.has(key)) continue
      box.remove()
      this.#tasks.delete(key)
    }
    this.#schedulePlacing()
  }

  /**
   * One task's checkbox, as the server draws it: no tab stop, read-only
   * unless the editor is editable, disabled with it.
   *
   * @param {string} id
   * @param {string} key
   * @returns {HTMLElement}
   */
  #taskBox(id, key) {
    const box = document.createElement("span")
    box.className = TASK_BOX
    box.id = id
    box.setAttribute(TASK_KEY, key)
    const input = document.createElement("input")
    input.type = "checkbox"
    input.tabIndex = -1
    if (this.disabledValue) input.disabled = true
    else if (!this.editableValue) input.setAttribute("aria-readonly", "true")
    const check = document.createElementNS(SVG, "svg")
    check.setAttribute("viewBox", "0 0 10 10")
    check.setAttribute("aria-hidden", "true")
    check.setAttribute("focusable", "false")
    const path = document.createElementNS(SVG, "path")
    for (const [name, value] of [["d", CHECK_PATH], ["fill", "none"], ["stroke", "currentColor"], ["stroke-width", "1.5"],
      ["stroke-linecap", "round"], ["stroke-linejoin", "round"]]) path.setAttribute(name, value)
    check.append(path)
    box.append(input, check)
    return box
  }

  /** Places the boxes in the next frame, once however often it is asked. */
  #schedulePlacing() {
    if (this.#placeFrame || this.#tasks.size === 0) return
    this.#placeFrame = requestAnimationFrame(() => this.#placeTasks())
  }

  /** Each box over the start of its item's first line, beside the text. */
  #placeTasks() {
    this.#placeFrame = 0
    const editor = this.#editor
    const body = this.hasContentTarget ? this.contentTarget.parentElement : null
    if (!editor || !body) return
    const origin = body.getBoundingClientRect()
    for (const [key, box] of this.#tasks) {
      const element = editor.getElementByKey(key)
      if (!element) continue
      const rect = element.getBoundingClientRect()
      const style = getComputedStyle(element)
      const top = rect.top - origin.top - body.clientTop + parseFloat(style.paddingTop || "0")
      const left = (style.direction === "rtl" ? rect.right - TASK_BOX_SIZE : rect.left) - origin.left - body.clientLeft
      box.style.top = `${top}px`
      box.style.left = `${left}px`
    }
  }

  /** Removes the boxes drawn for an earlier mount. */
  #clearTasks() {
    const body = this.contentTarget.parentElement
    body?.querySelectorAll(`:scope > .${TASK_BOX}`).forEach((box) => box.remove())
    this.#tasks.clear()
  }

  /**
   * A checkbox's change checks or unchecks its item; a read-only or
   * disabled editor's boxes refuse it.
   *
   * @param {Event} event
   */
  #taskToggled(event) {
    const input = event.target
    if (!(input instanceof HTMLInputElement)) return
    const box = input.closest(`.${TASK_BOX}[${TASK_KEY}]`)
    if (!box || !this.element.contains(box)) return
    const editor = this.#editor
    if (!editor || !editor.isEditable()) {
      input.checked = !input.checked
      return
    }
    const key = box.getAttribute(TASK_KEY)
    const checked = input.checked
    editor.update(() => {
      const node = this.#lib.lexical.$getNodeByKey(key)
      if (this.#lib["@lexical/list"].$isListItemNode(node)) this.#setTask(node, checked)
    })
  }

  /**
   * Task editing, as the original's: Mod+Enter checks or unchecks the task
   * holding the caret; Enter in a task makes the new item an unchecked
   * task (at the start of the task, the text keeps its state on the item
   * after, and the new one before it is unchecked); Enter in an empty task
   * is left to the list, which ends it there.
   *
   * @param {Object} editor
   * @returns {Function}
   */
  #registerTasks(editor) {
    const L = this.#lib.lexical
    const list = this.#lib["@lexical/list"]
    const utils = this.#lib["@lexical/utils"]
    const selectedTask = () => {
      const selection = L.$getSelection()
      if (!L.$isRangeSelection(selection)) return null
      return utils.$findMatchingParent(selection.anchor.getNode(), (node) => list.$isListItemNode(node) && this.#taskOf(node) != null)
    }
    return utils.mergeRegister(
      editor.registerCommand(L.INSERT_PARAGRAPH_COMMAND, () => {
        const selection = L.$getSelection()
        const item = selectedTask()
        if (!item || !L.$isRangeSelection(selection) || item.getTextContent().trim() === "") return false
        const state = this.#taskOf(item)
        const anchor = selection.anchor.getNode()
        const atStart = selection.isCollapsed() && selection.anchor.offset === 0 &&
          (anchor.is(item) || anchor.is(item.getFirstDescendant()))
        const created = selection.insertParagraph()
        if (!list.$isListItemNode(created) || this.#taskOf(created) == null) return true
        if (atStart) {
          this.#setTask(created, state === "checked")
          this.#setTask(item, false)
        } else {
          this.#setTask(created, false)
        }
        return true
      }, L.COMMAND_PRIORITY_LOW),
      editor.registerCommand(L.KEY_ENTER_COMMAND, (event) => {
        const modified = event != null && (event.metaKey || event.ctrlKey) && !event.shiftKey && !event.altKey
        const item = modified ? selectedTask() : null
        if (!item) return false
        event.preventDefault()
        this.#setTask(item, this.#taskOf(item) !== "checked")
        return true
      }, L.COMMAND_PRIORITY_LOW)
    )
  }

  // --- Escape then Tab ---

  /**
   * Escape arms a way out: the next Tab moves focus on instead of
   * indenting. Any other key, or leaving the editor, disarms it.
   *
   * @param {Object} editor
   * @returns {Function}
   */
  #registerEscape(editor) {
    const L = this.#lib.lexical
    let armed = false
    return this.#lib["@lexical/utils"].mergeRegister(
      editor.registerCommand(L.KEY_ESCAPE_COMMAND, (event) => {
        if (isIme(event)) return false
        armed = true
        return true
      }, L.COMMAND_PRIORITY_LOW),
      editor.registerCommand(L.KEY_TAB_COMMAND, () => {
        if (!armed) return false
        armed = false
        return true
      }, L.COMMAND_PRIORITY_LOW),
      editor.registerCommand(L.KEY_DOWN_COMMAND, (event) => {
        if (armed && !ESCAPE_EXEMPT.has(event.key)) armed = false
        return false
      }, L.COMMAND_PRIORITY_LOW),
      editor.registerCommand(L.BLUR_COMMAND, () => {
        armed = false
        return false
      }, L.COMMAND_PRIORITY_LOW)
    )
  }

  // --- the toolbar ---

  /**
   * Follows the selection, the history and Cmd/Ctrl+K while there is a
   * toolbar.
   *
   * @param {Object} editor
   * @returns {Function}
   */
  #registerToolbar(editor) {
    const L = this.#lib.lexical
    if (!this.#action("undo") && !this.#action("link")) return () => {}

    const registrations = [
      editor.registerUpdateListener(({ editorState }) => editorState.read(() => this.#syncToolbar())),
      editor.registerCommand(L.SELECTION_CHANGE_COMMAND, () => {
        this.#syncToolbar()
        return false
      }, L.COMMAND_PRIORITY_CRITICAL),
      editor.registerCommand(L.CAN_UNDO_COMMAND, (can) => {
        this.#canUndo = can
        this.#syncHistory()
        return false
      }, L.COMMAND_PRIORITY_CRITICAL),
      editor.registerCommand(L.CAN_REDO_COMMAND, (can) => {
        this.#canRedo = can
        this.#syncHistory()
        return false
      }, L.COMMAND_PRIORITY_CRITICAL)
    ]
    if (this.#panel) {
      registrations.push(editor.registerCommand(L.KEY_DOWN_COMMAND, (event) => {
        if (!isInsertLink(event)) return false
        event.preventDefault()
        this.#openLink()
        return true
      }, L.COMMAND_PRIORITY_NORMAL))
    }
    editor.getEditorState().read(() => this.#syncToolbar())
    return this.#lib["@lexical/utils"].mergeRegister(...registrations)
  }

  /** Inside a read: the pressed formats, the link, the block, and the selection the link popover acts on. */
  #syncToolbar() {
    const L = this.#lib.lexical
    const selection = L.$getSelection()
    if (!L.$isRangeSelection(selection)) return

    for (const format of FORMATS) this.#showPressed(this.#action(format), selection.hasFormat(format))
    this.#noteSelection(selection)
    this.#isLink = this.#linkContext.isLink
    this.#showPressed(this.#action("link"), this.#isLink || this.#linkOpen)

    this.#block = this.#blockOf(selection)
    this.#showBlock(this.#block)
  }

  /**
   * Keeps the range the link popover acts on, its text and its link.
   *
   * @param {Object} selection
   */
  #noteSelection(selection) {
    const { $isLinkNode } = this.#lib["@lexical/link"]
    const node = selection.anchor.getNode()
    const parent = node.getParent()
    const linkNode = $isLinkNode(node) ? node : $isLinkNode(parent) ? parent : null
    this.#linkSelection = selection.clone()
    this.#linkContext = { selectedText: selection.getTextContent(), url: linkNode?.getURL() ?? "", isLink: linkNode != null }
  }

  /**
   * The block the selection starts in, as the selector names it.
   *
   * @param {Object} selection
   * @returns {string}
   */
  #blockOf(selection) {
    const L = this.#lib.lexical
    const { $isListNode, ListNode } = this.#lib["@lexical/list"]
    const { $isHeadingNode, $isQuoteNode } = this.#lib["@lexical/rich-text"]
    const { $findMatchingParent, $getNearestNodeOfType } = this.#lib["@lexical/utils"]
    const anchorNode = selection.anchor.getNode()
    let element = anchorNode.getKey() === "root"
      ? anchorNode
      : $findMatchingParent(anchorNode, (each) => {
        const parent = each.getParent()
        return parent !== null && L.$isRootOrShadowRoot(parent)
      })
    if (element === null) element = anchorNode.getTopLevelElementOrThrow()
    if ($isListNode(element)) {
      const parentList = $getNearestNodeOfType(anchorNode, ListNode)
      const type = parentList ? parentList.getListType() : element.getListType()
      return type === "number" ? "number" : "bullet"
    }
    if ($isHeadingNode(element)) return element.getTag()
    if ($isQuoteNode(element)) return "quote"
    return "paragraph"
  }

  /**
   * The selector's row, label and icon for the block, written only when
   * they change.
   *
   * @param {string} block
   */
  #showBlock(block) {
    const slot = this.element.querySelector(BLOCK_SLOT)
    if (!slot) return
    let chosen = null
    for (const row of slot.querySelectorAll(OPTION)) {
      const on = row.dataset.value === block
      if (on) chosen = row
      const state = String(on)
      if (row.getAttribute("aria-selected") !== state) row.setAttribute("aria-selected", state)
    }
    if (!chosen || this.#shownBlock === block) return
    this.#shownBlock = block
    const text = slot.querySelector(VALUE_TEXT)
    const label = chosen.dataset.label ?? chosen.textContent.trim()
    if (text && text.textContent !== label) text.textContent = label
    const holder = slot.querySelector(VALUE_ICON)
    if (holder) {
      const icon = chosen.querySelector(OPTION_ICON)
      holder.replaceChildren(...(icon ? [...icon.cloneNode(true).childNodes] : []))
      holder.hidden = !icon
    }
  }

  /** Undo and Redo, enabled while there is something to take back or do again. */
  #syncHistory() {
    const editable = this.editableValue
    this.#enable(this.#action("undo"), editable && this.#canUndo)
    this.#enable(this.#action("redo"), editable && this.#canRedo)
  }

  /**
   * @param {HTMLElement | null} button
   * @param {boolean} enabled
   */
  #enable(button, enabled) {
    if (button && button.disabled === enabled) button.disabled = !enabled
  }

  /**
   * @param {HTMLElement | null} button
   * @param {boolean} pressed
   */
  #showPressed(button, pressed) {
    const state = String(pressed)
    if (button && button.getAttribute("aria-pressed") !== state) button.setAttribute("aria-pressed", state)
  }

  /**
   * One of the toolbar's own buttons, by what it does.
   *
   * @param {string} kind
   * @returns {HTMLElement | null}
   */
  #action(kind) {
    return this.element.querySelector(`[${ACTION}="${kind}"]`)
  }

  /**
   * Undo, Redo and the inline formats.
   *
   * @param {MouseEvent} event
   */
  #press(event) {
    const button = event.target instanceof Element ? event.target.closest(`[${ACTION}]`) : null
    if (!button || button.disabled || !this.#editor || !this.element.contains(button)) return
    const L = this.#lib.lexical
    const kind = button.getAttribute(ACTION)
    if (kind === "undo") this.#editor.dispatchCommand(L.UNDO_COMMAND, undefined)
    else if (kind === "redo") this.#editor.dispatchCommand(L.REDO_COMMAND, undefined)
    else if (FORMATS.includes(kind)) this.#editor.dispatchCommand(L.FORMAT_TEXT_COMMAND, kind)
  }

  /**
   * A press on the link button keeps the editor's focus and selection.
   *
   * @param {MouseEvent} event
   */
  #holdFocus(event) {
    if (!(event.target instanceof Element)) return
    if (event.target.closest(`[${ACTION}="link"], .${TASK_BOX}`)) event.preventDefault()
  }

  /**
   * The selector's choice sets the block; choosing the current one keeps it.
   *
   * @param {CustomEvent} event
   */
  #chooseBlock(event) {
    if (!(event.target instanceof Element) || !event.target.closest(BLOCK_SLOT)) return
    const next = event.detail?.value
    const editor = this.#editor
    if (!editor || !editor.isEditable() || !next || next === this.#block) return
    const L = this.#lib.lexical
    const list = this.#lib["@lexical/list"]
    const rich = this.#lib["@lexical/rich-text"]
    if (next === "bullet") return editor.dispatchCommand(list.INSERT_UNORDERED_LIST_COMMAND, undefined)
    if (next === "number") return editor.dispatchCommand(list.INSERT_ORDERED_LIST_COMMAND, undefined)
    editor.update(() => {
      const selection = L.$getSelection()
      if (!L.$isRangeSelection(selection)) return
      this.#lib["@lexical/selection"].$setBlocksType(selection, () => {
        if (next === "quote") return rich.$createQuoteNode()
        if (/^h[1-6]$/.test(next)) return rich.$createHeadingNode(next)
        return L.$createParagraphNode()
      })
    })
  }

  // --- the link popover ---

  /** Cmd/Ctrl+K: brings the link button into view and opens its popover. */
  #openLink() {
    if (!this.#editor?.isEditable()) return
    this.#action("link")?.scrollIntoView?.({ block: "nearest", inline: "nearest" })
    this.#popover()?.open()
  }

  /** The popover's controller. */
  #popover() {
    return this.#popoverRoot && this.application.getControllerForElementAndIdentifier(this.#popoverRoot, "poetry--core--popover")
  }

  /** The panel opened: its name, its buttons and the address field start from the selection's link or text. */
  #linkOpened() {
    this.#linkOpen = true
    this.#linkReturn = null
    this.#panel.setAttribute("tabindex", "-1")
    this.#editor?.getEditorState().read(() => {
      const selection = this.#lib.lexical.$getSelection()
      if (this.#lib.lexical.$isRangeSelection(selection)) this.#noteSelection(selection)
    })
    const context = this.#linkContext
    const input = this.#urlInput()
    if (input) input.value = context.url || (context.selectedText.startsWith("http") ? context.selectedText : "")
    this.#showError(false)
    this.#panel.setAttribute("aria-label", context.isLink ? this.wordsValue.editLink : this.wordsValue.insertLink)
    this.#showButton("apply", !context.isLink)
    this.#showButton("update", context.isLink)
    this.#showButton("remove", context.isLink)
    this.#showPressed(this.#action("link"), true)
  }

  /**
   * The panel closed: Escape gives the editor its focus and selection back.
   *
   * @param {CustomEvent} event
   */
  #linkClosed(event) {
    this.#linkOpen = false
    if (event.detail?.reason === "escape-key" && !this.#linkReturn) this.#linkReturn = "restore"
    this.#panel.removeAttribute("tabindex")
    this.#showPressed(this.#action("link"), this.#isLink)
  }

  /**
   * Where focus goes as the panel closes: back into the editor after
   * Apply, Remove, Cancel or Escape; where the press went otherwise.
   *
   * @param {Event} event
   */
  #linkUnmount(event) {
    if (event.target !== this.#panel || !this.#linkReturn || !this.#editor) return
    const restore = this.#linkReturn === "restore"
    this.#linkReturn = null
    event.preventDefault()
    if (restore) this.#restoreSelection()
    this.contentTarget.focus({ preventScroll: true })
    this.#editor.focus()
  }

  /** The range the popover acts on, back in the editor. */
  #restoreSelection() {
    const saved = this.#linkSelection
    if (!saved) return
    this.#editor.update(() => this.#lib.lexical.$setSelection(saved.clone()))
  }

  /**
   * Apply, Update, Remove and Cancel inside the panel.
   *
   * @param {MouseEvent} event
   */
  #panelPress(event) {
    const button = event.target instanceof Element ? event.target.closest(`[${ACTION}]`) : null
    if (!button) return
    const kind = button.getAttribute(ACTION)
    if (kind === "apply" || kind === "update") this.#applyLink()
    else if (kind === "remove") this.#removeLink()
    else if (kind === "cancel") this.#closeLink("restore")
  }

  /**
   * Escape in the panel cancels. Enter in the address field (which the
   * field turns into Add link) goes no further: focus is back in the
   * editor by now, and the key would break its line.
   *
   * @param {KeyboardEvent} event
   */
  #panelKey(event) {
    if (isIme(event)) return
    if (event.key === "Enter" && event.target === this.#urlInput()) {
      event.preventDefault()
      return
    }
    if (event.key !== "Escape") return
    event.preventDefault()
    this.#closeLink("restore")
  }

  /**
   * Writes the address: at a caret outside a link the address becomes the
   * link's text; otherwise the selection (or the link round the caret)
   * takes it. A refused address shows the error and keeps focus.
   */
  #applyLink() {
    const input = this.#urlInput()
    const editor = this.#editor
    if (!input || !editor) return
    const entered = input.value.trim()
    const href = toHref(entered)
    if (!href) {
      this.#showError(true)
      input.focus()
      return
    }
    const L = this.#lib.lexical
    const link = this.#lib["@lexical/link"]
    const attributes = this.newTabLinksValue ? NEW_TAB : {}
    const saved = this.#linkSelection
    editor.update(() => {
      if (saved) L.$setSelection(saved.clone())
      const selection = L.$getSelection()
      if (L.$isRangeSelection(selection) && selection.isCollapsed()) {
        const node = selection.anchor.getNode()
        if (!link.$isLinkNode(node) && !link.$isLinkNode(node.getParent())) {
          const created = link.$createLinkNode(href, attributes)
          created.append(L.$createTextNode(entered))
          selection.insertNodes([created])
          return
        }
      }
      editor.dispatchCommand(link.TOGGLE_LINK_COMMAND, { url: href, ...attributes })
    })
    this.#closeLink("keep")
  }

  /** Unlinks the link round the selection. */
  #removeLink() {
    if (!this.#editor) return
    this.#restoreSelection()
    this.#editor.dispatchCommand(this.#lib["@lexical/link"].TOGGLE_LINK_COMMAND, null)
    this.#closeLink("keep")
  }

  /**
   * Closes the panel, focus going back to the editor.
   *
   * @param {"keep" | "restore"} mode - whether the saved range comes back first
   */
  #closeLink(mode) {
    this.#linkReturn = mode
    this.#popover()?.close("none")
  }

  /**
   * The error under the address field, its edge, and aria-invalid.
   *
   * @param {boolean} shown
   */
  #showError(shown) {
    const error = this.#panel?.querySelector('[data-slot="astryx-component-richtext-rich-text-editor-link-error"]')
    if (!error) return
    if (error.hidden === shown) error.hidden = !shown
    const field = this.#panel.querySelector('[data-slot="astryx-component-text-input"]')
    const input = this.#urlInput()
    if (shown) {
      field?.setAttribute("data-status", "error")
      input?.setAttribute("aria-invalid", "true")
    } else {
      field?.removeAttribute("data-status")
      input?.removeAttribute("aria-invalid")
    }
  }

  /**
   * @param {string} kind
   * @param {boolean} shown
   */
  #showButton(kind, shown) {
    const holder = this.#panel?.querySelector(`[${BUTTON}="${kind}"]`)
    if (holder && holder.hidden === shown) holder.hidden = !shown
  }

  /** The panel's address input. */
  #urlInput() {
    return this.#panel?.querySelector('input[data-slot="astryx-component-text-input-input"]') ?? null
  }

  // --- morphs ---

  /**
   * A morph leaves the editable document as Lexical drew it.
   *
   * @param {Event} event
   */
  #guardMorph(event) {
    if (!this.hasContentTarget || !this.#editor) return
    if (event.target === this.contentTarget || this.contentTarget.contains(event.target)) event.preventDefault()
  }

  /** A burst of morphed elements: re-apply once. */
  #queueMorph() {
    if (this.#morphQueued) return
    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      this.#reapply()
    })
  }

  /** What a morph put back from the server: the toolbar, the counter, the placeholder and the value. */
  #reapply() {
    const editor = this.#editor
    if (!editor) return
    this.element.setAttribute("data-ready", "")
    if (this.#panel && !this.#linkOpen) this.#panel.removeAttribute("tabindex")
    this.#shownBlock = null
    editor.getEditorState().read(() => this.#syncToolbar())
    this.#syncHistory()
    this.#afterUpdate(editor.getEditorState())
    if (this.#dirty && this.hasValueTarget) this.valueTarget.value = JSON.stringify(editor.getEditorState().toJSON())
  }
}
