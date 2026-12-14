// Emoji picker: a search, category tabs and a grid of emoji by category,
// with a preview and a skin tone menu, in Poetry's popover or inline. The
// server renders the parts and skeleton rows; this controller fetches
// emojibase's data (data.json, messages.json and the shortcode files)
// from dataUrl once per page, shares it with every picker on the page,
// and draws the grid from it when the panel shows.
//
// The search is a combobox over the grid's listbox: typing ranks names,
// shortcodes and keywords; the arrows move a highlight through the grid
// (aria-activedescendant) while the search keeps focus; Enter picks the
// highlighted emoji (the best match while searching) and Shift+Enter
// keeps the popover open. The grid is a tab stop of its own, where typing
// goes on in the search. The tabs jump the grid and follow its scroll.
// A pick writes the value (unless controlled), stores the emoji in the
// recent list, inserts it into insertInto's field, dispatches change with
// { value, emoji, skinTone } and closes the popover. The skin tone and the
// recent list live in localStorage under their keys, shared live by every
// picker and tab using them. A value written by a script or a morph
// repaints with no event. Buttons command the picker: "--select" (value:
// an emoji), "--random" (value: category keys) and "--clear".
//
// Poetry moves an open popover's panel to the end of body, so every
// listener inside the panel is bound on the panel itself.
//
// Adapted from ReUI's emoji-picker (MIT, Copyright (c) 2025 Keenthemes Inc),
// https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const POPOVER = "poetry--core--popover"
const MOUNT_FOCUS = "poetry--core--focus-scope:mount-auto-focus"
const UNMOUNT_FOCUS = "poetry--core--focus-scope:unmount-auto-focus"
const MENU_CHANGE = "poetry:menu:change"
const slot = (name) => `[data-slot="reui-emoji-picker-${name}"]`
const TRIGGER = "[data-reui-emoji-picker-trigger]"
const TABBABLE = 'button:not(:disabled), [href], input:not(:disabled), select:not(:disabled), textarea:not(:disabled), [tabindex]:not([tabindex="-1"])'

/** The Unicode categories, in their standard order. */
export const EMOJI_PICKER_CATEGORIES = [
  "smileys", "people", "nature", "food", "travel", "activities", "objects", "symbols", "flags"
]

/** The pinned emojibase-data release fetched by default. */
export const EMOJI_PICKER_DATA_URL = "https://cdn.jsdelivr.net/npm/emojibase-data@17.0.0"

// emojibase group numbers. Group 2 holds the bare tone and hair components.
const GROUPS = [ "smileys", "people", null, "nature", "food", "travel", "activities", "objects", "symbols", "flags" ]
const MESSAGE_GROUPS = {
  "smileys-emotion": "smileys", "people-body": "people", "animals-nature": "nature", "food-drink": "food",
  "travel-places": "travel", activities: "activities", objects: "objects", symbols: "symbols", flags: "flags"
}
const ENGLISH_ONLY_SHORTCODES = new Set([ "github", "iamcal" ])
// The locale lands in a URL path, so only a BCP 47 shape gets through.
const LOCALE_PATTERN = /^[a-z]{2,3}(?:-[a-z0-9]{2,8})*$/i
const RECENT_CAP = 48
const HAND = "\u270B"
const TONE_MODIFIERS = [ "", "\u{1F3FB}", "\u{1F3FC}", "\u{1F3FD}", "\u{1F3FE}", "\u{1F3FF}" ]
const FALLBACK_HEIGHT = 320

const asNumber = (value) => (typeof value === "number" && Number.isFinite(value) ? value : 0)
const asStrings = (value) =>
  Array.isArray(value) ? value.filter((item) => typeof item === "string") : typeof value === "string" ? [ value ] : []

/**
 * Turns emojibase's data.json, messages.json and shortcode files into
 * picker data. Entries it cannot read are dropped rather than trusted.
 *
 * @param {unknown} raw - data.json
 * @param {{ locale?: string, messages?: unknown, shortcodes?: unknown[] }} [options]
 * @returns {{ locale: string, emojis: Object[], categories: Object }}
 */
export function normalizeEmojibaseData(raw, options = {}) {
  if (!Array.isArray(raw)) throw new Error("Unexpected emoji data")
  const locale = options.locale ?? "en"
  const codes = new Map()
  for (const map of options.shortcodes ?? []) {
    if (!map || typeof map !== "object") continue
    for (const [ hexcode, value ] of Object.entries(map)) {
      const known = codes.get(hexcode) ?? []
      codes.set(hexcode, [ ...known, ...asStrings(value).filter((code) => !known.includes(code)) ])
    }
  }
  const sorted = []
  for (const item of raw) {
    const category = typeof item?.group === "number" ? GROUPS[item.group] : undefined
    if (!category || typeof item.emoji !== "string" || typeof item.hexcode !== "string") continue
    // Mixed tones in one sequence are left out: one tone choice cannot reach them.
    const skins = []
    let skinVersion = 0
    for (const skin of Array.isArray(item.skins) ? item.skins : []) {
      const tone = skin?.tone
      if (typeof tone !== "number" || tone < 1 || tone > 5 || typeof skin.emoji !== "string") continue
      skins[tone - 1] = skin.emoji
      skinVersion = Math.max(skinVersion, asNumber(skin.version))
    }
    const version = asNumber(item.version)
    const emoji = {
      id: item.hexcode, emoji: item.emoji, label: typeof item.label === "string" ? item.label : "",
      tags: asStrings(item.tags), shortcodes: codes.get(item.hexcode) ?? [], category, version,
      order: asNumber(item.order)
    }
    if (skins.filter(Boolean).length === 5) {
      emoji.skins = skins
      if (skinVersion > version) emoji.skinVersion = skinVersion
    }
    sorted.push(emoji)
  }
  sorted.sort((a, b) => a.order - b.order)
  const emojis = sorted.map(({ order: _order, ...emoji }) => emoji)
  const categories = {}
  const groups = options.messages?.groups
  for (const group of Array.isArray(groups) ? groups : []) {
    const key = MESSAGE_GROUPS[group?.key]
    if (key && typeof group.message === "string" && group.message) {
      categories[key] = group.message.charAt(0).toLocaleUpperCase(locale) + group.message.slice(1)
    }
  }
  return { locale, emojis, categories }
}

const dataCache = new Map()
const dataReady = new Map()
// Every picker hears when data it uses arrives, whichever picker asked.
const dataEvents = new EventTarget()

const presetsOf = (shortcodes) => (shortcodes === false ? [] : [ shortcodes ?? "github" ].flat())
const dataKey = (options) =>
  [ options.url ?? EMOJI_PICKER_DATA_URL, options.locale ?? "en", presetsOf(options.shortcodes).join("+") ].join("|")

async function fetchEmojiPickerData(options) {
  const locale = options.locale ?? "en"
  if (!LOCALE_PATTERN.test(locale)) throw new Error(`Invalid emoji locale: ${locale}`)
  const base = (options.url ?? EMOJI_PICKER_DATA_URL).replace(/\/+$/, "")
  const json = async (file) => {
    const response = await fetch(`${base}/${file}`)
    if (!response.ok) throw new Error(`${response.status} for ${file}`)
    return response.json()
  }
  // Only the emoji themselves are required; names and codes degrade.
  const optional = (file) => json(file).catch(() => undefined)
  const [ raw, messages, ...shortcodes ] = await Promise.all([
    json(`${locale}/data.json`),
    optional(`${locale}/messages.json`),
    ...presetsOf(options.shortcodes).map((preset) =>
      optional(`${ENGLISH_ONLY_SHORTCODES.has(preset) ? "en" : locale}/shortcodes/${preset}.json`))
  ])
  return normalizeEmojibaseData(raw, { locale, messages, shortcodes })
}

/**
 * Fetches and normalizes emojibase data once per address, locale and
 * shortcode set; every picker on the page shares the request. A failed
 * load is forgotten, so the next call retries.
 *
 * @param {{ url?: string, locale?: string, shortcodes?: string | string[] | false }} [options]
 * @returns {Promise<{ locale: string, emojis: Object[], categories: Object }>}
 */
export function loadEmojiPickerData(options = {}) {
  const key = dataKey(options)
  let pending = dataCache.get(key)
  if (!pending) {
    pending = fetchEmojiPickerData(options).then(
      (data) => {
        dataReady.set(key, data)
        dataEvents.dispatchEvent(new CustomEvent("ready", { detail: { key } }))
        return data
      },
      (error) => {
        dataCache.delete(key)
        throw error
      }
    )
    dataCache.set(key, pending)
  }
  return pending
}

// What the device can draw. A colour glyph ignores fillStyle, so red and
// blue draws match pixel for pixel; a missing glyph's box takes the colour,
// and a sequence the font cannot join draws wider than one glyph.
const EMOJI_FONT = '"Apple Color Emoji", "Twemoji Mozilla", "Segoe UI Emoji", "Segoe UI Symbol", "Noto Color Emoji", sans-serif'
const FULL_SUPPORT = { version: Infinity, flags: true }
const supportCache = new WeakMap()
const PROBE = 20

function drawsAsEmoji(context, text) {
  const draw = (color) => {
    context.clearRect(0, 0, PROBE * 2, PROBE * 2)
    context.fillStyle = color
    context.fillText(text, 0, 0)
    return context.getImageData(0, 0, PROBE * 2, PROBE).data
  }
  const red = draw("rgb(255 0 0)")
  const blue = draw("rgb(0 0 255)")
  let ink = false
  for (let index = 3; index < red.length; index += 4) {
    if (!red[index] && !blue[index]) continue
    ink = true
    if (red[index - 3] !== blue[index - 3] || red[index - 1] !== blue[index - 1]) return false
  }
  return ink && context.measureText(text).width < PROBE * 1.6
}

// Country flags and subdivision flags: what Windows draws as letters.
const isRegionalFlag = (text) => /^(?:[\u{1F1E6}-\u{1F1FF}]{2}|\u{1F3F4}[\u{E0060}-\u{E007F}]+)$/u.test(text)

// The newest Emoji version this device draws, probed with the first emoji
// of each version, newest first, plus a flag. A probe that fails even the
// oldest version is unreliable, so it reports full support.
function detectSupport(emojis) {
  const cached = supportCache.get(emojis)
  if (cached) return cached
  let support = FULL_SUPPORT
  const canvas = document.createElement("canvas")
  canvas.width = PROBE * 2
  canvas.height = PROBE * 2
  const context = canvas.getContext("2d", { willReadFrequently: true })
  if (context) {
    context.font = `${PROBE}px ${EMOJI_FONT}`
    context.textBaseline = "top"
    const samples = new Map()
    for (const emoji of emojis) {
      if (emoji.src || isRegionalFlag(emoji.emoji)) continue
      if (!samples.has(emoji.version)) samples.set(emoji.version, emoji.emoji)
    }
    const versions = [ ...samples.keys() ].sort((a, b) => b - a)
    const found = versions.find((version) => drawsAsEmoji(context, samples.get(version)))
    if (found !== undefined) {
      support = { version: found === versions[0] ? Infinity : found, flags: drawsAsEmoji(context, "\u{1F1EA}\u{1F1FA}") }
    }
  }
  supportCache.set(emojis, support)
  return support
}

// Accents drop, and hiragana reads as katakana, so ねこ finds ネコ.
const fold = (text) =>
  text.normalize("NFKD").replace(/\p{M}/gu, "").toLowerCase()
    .replace(/[ぁ-ゖ]/g, (kana) => String.fromCharCode(kana.charCodeAt(0) + 0x60))

const searchIndexCache = new WeakMap()

function searchIndexOf(emoji) {
  let index = searchIndexCache.get(emoji)
  if (!index) {
    const label = fold(emoji.label)
    index = {
      label, words: label.split(/[\s:,-]+/).filter(Boolean), tags: emoji.tags.map(fold), shortcodes: emoji.shortcodes.map(fold)
    }
    searchIndexCache.set(emoji, index)
  }
  return index
}

// Best field match for one term: exact beats a prefix beats a substring,
// and a name or shortcode beats a keyword.
function scoreTerm(index, term) {
  let best = 0
  const take = (score) => {
    if (score > best) best = score
  }
  if (index.label === term) take(100)
  for (const code of index.shortcodes) {
    if (code === term) take(100)
    else if (code.startsWith(term)) take(80)
    else if (code.includes(term)) take(30)
  }
  if (index.label.startsWith(term)) take(75)
  for (const word of index.words) if (word.startsWith(term)) take(70)
  for (const tag of index.tags) {
    if (tag === term) take(60)
    else if (tag.startsWith(term)) take(50)
    else if (tag.includes(term)) take(20)
  }
  if (best === 0 && index.label.includes(term)) take(35)
  return best
}

/**
 * Ranks emoji against a query. Every word must match the name, a keyword
 * or a shortcode; colons around a shortcode are ignored. Ties keep the
 * input order.
 *
 * @param {Object[]} emojis
 * @param {string} query
 * @param {{ limit?: number }} [options]
 * @returns {Object[]}
 */
export function searchEmojis(emojis, query, options = {}) {
  const terms = fold(query).replace(/:/g, " ").split(/\s+/).filter(Boolean)
  if (terms.length === 0) return []
  const exact = query.trim()
  const scored = []
  emojis.forEach((emoji, at) => {
    if (exact && isEmojiValue(emoji, exact)) {
      scored.push({ emoji, score: 1000, at })
      return
    }
    const index = searchIndexOf(emoji)
    let score = 0
    for (const term of terms) {
      const termScore = scoreTerm(index, term)
      if (termScore === 0) return
      score += termScore
    }
    scored.push({ emoji, score, at })
  })
  scored.sort((a, b) => b.score - a.score || a.at - b.at)
  const ranked = scored.map((entry) => entry.emoji)
  return options.limit === undefined ? ranked : ranked.slice(0, options.limit)
}

/**
 * The value a pick stores: the toned native emoji, or :shortcode: for a
 * custom one.
 *
 * @param {Object} emoji
 * @param {number} [skinTone=0]
 * @returns {string}
 */
export function getEmojiValue(emoji, skinTone = 0) {
  if (emoji.src) return `:${emoji.shortcodes[0] ?? emoji.id}:`
  return (skinTone > 0 && emoji.skins?.[skinTone - 1]) || emoji.emoji
}

// Values compare without the variation selector.
const bare = (text) => text.replace(/️/g, "")

/**
 * Whether a stored value is this emoji: any tone, with or without VS16.
 *
 * @param {Object} emoji
 * @param {string} value
 * @returns {boolean}
 */
export function isEmojiValue(emoji, value) {
  const target = bare(value)
  return bare(getEmojiValue(emoji)) === target || !!emoji.skins?.some((skin) => bare(skin) === target)
}

/**
 * Finds the emoji a value came from, any tone, or a custom emoji's
 * :shortcode:.
 *
 * @param {Object[]} emojis
 * @param {string | null | undefined} value
 * @returns {Object | undefined}
 */
export function findEmoji(emojis, value) {
  if (!value) return undefined
  return emojis.find((emoji) => isEmojiValue(emoji, value))
}

// Storage: a refused write (private mode, quota) is kept for the page, and
// every picker using a key hears a write to it.
const storageMemory = new Map()
const storageEvents = new EventTarget()

function readStored(key) {
  if (storageMemory.has(key)) return storageMemory.get(key)
  try {
    return window.localStorage.getItem(key)
  } catch {
    return null
  }
}

function writeStored(key, value) {
  try {
    window.localStorage.setItem(key, value)
    storageMemory.delete(key)
  } catch {
    storageMemory.set(key, value)
  }
  storageEvents.dispatchEvent(new CustomEvent("change", { detail: { key } }))
}

function parseRecent(raw) {
  if (!raw) return null
  try {
    const list = JSON.parse(raw)
    if (!Array.isArray(list)) return null
    return list.flatMap((entry) =>
      entry && typeof entry.id === "string" ? [ { id: entry.id, count: Math.max(1, asNumber(entry.count)) } ] : [])
  } catch {
    return null
  }
}

function parseTone(raw) {
  const tone = Number(raw)
  return raw !== null && raw !== "" && Number.isInteger(tone) && tone >= 0 && tone <= 5 ? tone : null
}

// The last item whose top is at or above the offset.
function indexAt(items, offset) {
  let low = 0
  let high = items.length - 1
  let found = 0
  while (low <= high) {
    const middle = (low + high) >> 1
    if (items[middle].top <= offset) {
      found = middle
      low = middle + 1
    } else {
      high = middle - 1
    }
  }
  return found
}

const isTouch = () => !!window.matchMedia?.("(pointer: coarse)").matches

export default class extends Controller {
  static events = [ "change" ]

  static values = {
    // The picked emoji: native, or :shortcode: for a custom one.
    value: String,
    // A pick leaves the value to the host.
    controlled: Boolean,
    // Base address of the emojibase-data copy.
    dataUrl: { type: String, default: EMOJI_PICKER_DATA_URL },
    // The emojibase locale.
    locale: { type: String, default: "en" },
    // The shortcode sets searched and shown.
    shortcodes: { type: Array, default: [ "github" ] },
    // "auto", or the newest Emoji version shown.
    emojiVersion: { type: String, default: "auto" },
    // The sections in order; empty for every one.
    categories: Array,
    // Custom image emoji.
    custom: Array,
    // The custom emoji's categories: { id, label }.
    customCategories: Array,
    // "frequent" orders recent emoji by use, "recent" by last use.
    recentMode: { type: String, default: "frequent" },
    // How many recent emoji show; -1 for two rows.
    recentLimit: { type: Number, default: -1 },
    // The recent list to start from.
    recent: Array,
    // localStorage key of the recent list; empty keeps it for the page.
    recentKey: String,
    // The skin tone before a person picks one.
    skinTone: Number,
    // localStorage key of the skin tone; empty keeps it for the page.
    toneKey: String,
    // Cells per row; 0 fills the panel.
    columns: { type: Number, default: 8 },
    // A pick closes the popover.
    closeOnSelect: { type: Boolean, default: true },
    // The id of a field each pick is inserted into.
    insertInto: String,
    // The words the browser writes.
    labels: Object,
    // The picker takes no pick.
    disabled: Boolean
  }

  #booted = false
  #panel = null
  #content = null
  #data = null
  #status = "idle"
  #all = []
  #byId = new Map()
  #query = ""
  #active = null
  #focused = false
  #layout = { sections: [], rows: [] }
  #tabs = []
  #activeSection = null
  #pinnedRecent = null
  #memoryRecent = []
  #memoryTone = 0
  #goalColumn = null
  #open = false
  #scrolledTo = null
  #pointerDown = false
  #columnsShown = 8
  #painted = ""
  #morphing = false

  connect() {
    const scope = scopeOf(this)
    this.#memoryRecent = parseRecent(JSON.stringify(this.recentValue)) ?? []
    this.#memoryTone = parseTone(String(this.skinToneValue)) ?? 0
    this.#resolve()
    scope.listen(storageEvents, "change", (event) => this.#storageChanged(event.detail.key))
    scope.listen(dataEvents, "ready", (event) => {
      if (this.#status !== "ready" && event.detail.key === this.#dataKey()) this.#loaded(dataReady.get(event.detail.key))
    })
    scope.listen(window, "storage", (event) => {
      if (event.key === null || event.key === this.recentKeyValue || event.key === this.toneKeyValue) {
        storageMemory.delete(event.key)
        this.#storageChanged(event.key)
      }
    })
    this.#booted = true
    this.#applyTone()
    this.#reflectValue()
    if (this.#panel?.dataset.surface === "inline") this.#request()
    else if (dataReady.has(this.#dataKey())) this.#request()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  // A script or a morph wrote the value: show it, and say nothing.
  valueValueChanged() {
    if (this.#booted) this.#reflectValue()
  }

  // Hovering or focusing the trigger starts the fetch, so the grid is
  // ready on open.
  prefetch(event) {
    if (event.target instanceof Element && event.target.closest(TRIGGER)) this.#request()
  }

  // The popover opened: a fresh search, the grid drawn, the top in view.
  opened(event) {
    if (!this.#ownsPopover(event)) return
    this.#open = true
    this.#reset()
    this.#request()
    this.#paint()
    this.#scrollTo(0)
  }

  // The popover closed: the next open starts over.
  closed(event) {
    if (!this.#ownsPopover(event)) return
    this.#open = false
    this.#pinnedRecent = null
    this.#setActive(null)
  }

  // A button's command, commandfor this picker.
  command(event) {
    const value = event.source?.value ?? ""
    if (event.command === "--clear") {
      this.#commit("", null)
      this.#close()
    } else if (event.command === "--select") {
      const emoji = this.#findByValue(value)
      if (emoji) this.#pick(emoji, { shiftKey: false })
    } else if (event.command === "--random") {
      const keys = value.split(/[\s,]+/).filter(Boolean)
      const pool = this.#all.filter((emoji) => keys.length === 0 || keys.includes(emoji.category))
      if (pool.length) this.#pick(pool[Math.floor(Math.random() * pool.length)], { shiftKey: false })
    }
  }

  // A morph puts the server's attributes back: once it is done, show the
  // picker's state again.
  morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.#booted) return
      this.#painted = ""
      this.#applyTone()
      this.#reflectValue()
      this.#paint()
    })
  }

  // --- wiring ---

  // Finds the panel and the popover holding it, and listens on the panel
  // itself, which travels with the popover.
  #resolve() {
    const scope = scopeOf(this)
    const trigger = this.element.querySelector(TRIGGER)
    const contentId = trigger?.getAttribute("aria-controls")
    this.#content = contentId ? document.getElementById(contentId) : null
    this.#panel = this.#content?.querySelector(slot("panel")) ?? this.element.querySelector(slot("panel"))
    const panel = this.#panel
    if (!panel) return
    scope.listen(panel, "input", (event) => this.#typed(event))
    scope.listen(panel, "keydown", (event) => this.#keydown(event))
    scope.listen(panel, "click", (event) => this.#clicked(event))
    scope.listen(panel, "pointerdown", (event) => this.#pressed(event))
    scope.listen(panel, "pointermove", (event) => this.#hovered(event))
    scope.listen(panel, "focusin", (event) => this.#focusIn(event))
    scope.listen(panel, "focusout", (event) => this.#focusOut(event))
    scope.listen(panel, MENU_CHANGE, (event) => this.#menuChanged(event))
    const list = this.#part("list")
    if (list) scope.listen(list, "scroll", () => this.#scrolled())
    if (typeof ResizeObserver !== "undefined" && list) {
      const observer = new ResizeObserver(() => this.#resized())
      observer.observe(list)
      scope.defer?.(() => observer.disconnect())
    }
    if (this.#content) {
      const content = this.#content
      scope.listen(content, MOUNT_FOCUS, (event) => {
        if (event.target !== content) return
        const target = (isTouch() ? null : this.#search()) ?? this.#part("list")
        if (!target) return
        event.preventDefault()
        target.focus({ preventScroll: true })
      })
      scope.listen(content, UNMOUNT_FOCUS, (event) => {
        const field = this.#field()
        if (event.target !== content || !field) return
        event.preventDefault()
        field.focus()
      })
      scope.listen(content, "keydown", (event) => this.#cycle(event))
    }
  }

  #ownsPopover(event) {
    const root = event.target instanceof Element ? event.target.closest(`[data-controller~="${POPOVER}"]`) : null
    return !!root && !!this.#content && root.querySelector(TRIGGER)?.getAttribute("aria-controls") === this.#content.id
  }

  #part(name) {
    return this.#panel?.querySelector(slot(name)) ?? null
  }

  #search() {
    return this.#panel?.querySelector("[data-reui-emoji-picker-search]") ?? null
  }

  #field() {
    return this.insertIntoValue ? document.getElementById(this.insertIntoValue) : null
  }

  #visible() {
    return !!this.#panel && (this.#panel.dataset.surface === "inline" || this.#open)
  }

  // --- data ---

  #dataKey() {
    return dataKey({ url: this.dataUrlValue, locale: this.localeValue, shortcodes: this.shortcodesValue })
  }

  #request() {
    if (this.#status === "loading" || this.#status === "ready") return
    const key = this.#dataKey()
    const ready = dataReady.get(key)
    if (ready) {
      this.#loaded(ready)
      return
    }
    this.#status = "loading"
    this.#paint()
    loadEmojiPickerData({ url: this.dataUrlValue, locale: this.localeValue, shortcodes: this.shortcodesValue }).then(
      (data) => {
        if (this.#booted) this.#loaded(data)
      },
      () => {
        if (!this.#booted) return
        this.#status = "error"
        this.#paint()
      }
    )
  }

  #loaded(data) {
    this.#data = data
    this.#status = "ready"
    const setting = this.emojiVersionValue
    const support = setting === "auto" ? detectSupport(data.emojis) : { version: Number(setting) || Infinity, flags: true }
    const unicode = data.emojis.flatMap((emoji) => {
      if (emoji.version > support.version) return []
      if (!support.flags && isRegionalFlag(emoji.emoji)) return []
      return emoji.skins && (emoji.skinVersion ?? 0) > support.version ? [ { ...emoji, skins: undefined } ] : [ emoji ]
    })
    const custom = this.customValue.map((emoji) => ({
      id: String(emoji.id), emoji: "", label: String(emoji.label ?? ""), tags: (emoji.tags ?? []).map(String),
      shortcodes: emoji.shortcodes?.length ? emoji.shortcodes.map(String) : [ String(emoji.id) ],
      category: emoji.category || "custom", version: 0, src: String(emoji.src)
    }))
    this.#all = [ ...custom, ...unicode ]
    this.#byId = new Map(this.#all.map((emoji) => [ emoji.id, emoji ]))
    this.#painted = ""
    this.#applyTone()
    this.#reflectValue()
    this.#paint()
  }

  #findByValue(value) {
    return value ? (findEmoji(this.#all, value) ?? (this.#data ? findEmoji(this.#data.emojis, value) : undefined)) : undefined
  }

  // --- sections and layout ---

  #label(key, fallback = "") {
    return this.labelsValue?.[key] ?? fallback
  }

  #formatLabel(label) {
    return label.charAt(0).toLocaleUpperCase() + label.slice(1)
  }

  #categoryLabel(key) {
    const custom = this.customCategoriesValue.find((category) => category.id === key)
    if (custom) return custom.label
    if (!EMOJI_PICKER_CATEGORIES.includes(key)) return this.#label("custom", "Custom")
    const own = this.#data && this.#data.locale !== "en" ? this.#data.categories[key] : undefined
    return own ?? this.#label(key, key)
  }

  #order() {
    if (this.categoriesValue.length) return [ ...new Set(this.categoriesValue) ]
    const customIds = [ ...this.customCategoriesValue.map((category) => category.id), ...this.#all.filter((emoji) => emoji.src).map((emoji) => emoji.category) ]
    return [ ...new Set([ "recent", ...customIds, ...EMOJI_PICKER_CATEGORIES ]) ]
  }

  #recentEntries() {
    if (this.recentKeyValue) return parseRecent(readStored(this.recentKeyValue)) ?? this.#memoryRecent
    return this.#memoryRecent
  }

  #recentEmojis() {
    const limit = this.recentLimitValue < 0 ? this.#columnsShown * 2 : this.recentLimitValue
    const entries = this.#pinnedRecent ?? this.#recentEntries()
    const ordered = this.recentModeValue === "frequent" ? [ ...entries ].sort((a, b) => b.count - a.count) : entries
    return ordered.flatMap((entry) => this.#byId.get(entry.id) ?? []).slice(0, limit)
  }

  // Every section with emoji, whatever the query: the tabs.
  #tabSections() {
    const grouped = new Map()
    for (const emoji of this.#all) {
      const list = grouped.get(emoji.category)
      if (list) list.push(emoji)
      else grouped.set(emoji.category, [ emoji ])
    }
    return this.#order().flatMap((key) => {
      const emojis = key === "recent" ? this.#recentEmojis() : grouped.get(key)
      if (!emojis?.length) return []
      const label = key === "recent" ? this.#label(this.recentModeValue === "recent" ? "recent" : "frequent") : this.#categoryLabel(key)
      return [ { id: key, label, emojis } ]
    })
  }

  // What the grid shows: the tabs' sections, or the search results.
  #sections() {
    if (!this.#query.trim()) return this.#tabs
    const results = searchEmojis(this.#all, this.#query)
    return results.length ? [ { id: "search", label: this.#label("searchResults", "Search results"), emojis: results } ] : []
  }

  // The panel's geometry, from its custom properties.
  #size() {
    const style = getComputedStyle(this.#panel)
    const read = (name, fallback) => parseFloat(style.getPropertyValue(`--reui-emoji-picker-${name}`)) || fallback
    return { cell: read("cell", 30), header: read("header", 28), gutter: read("gutter", 3) }
  }

  #buildLayout(sections, columns, size) {
    const layoutSections = []
    const rows = []
    let top = 0
    sections.forEach((section, index) => {
      const firstRow = rows.length
      const count = Math.ceil(section.emojis.length / columns)
      for (let row = 0; row < count; row++) {
        rows.push({ section: index, top: top + size.header + row * size.cell, cells: section.emojis.slice(row * columns, (row + 1) * columns) })
      }
      const height = size.header + count * size.cell
      layoutSections.push({ section, top, height, firstRow })
      top += height
    })
    return { sections: layoutSections, rows, size }
  }

  // --- painting ---

  // Shows the panel's state: the skeleton, the error, the tabs, and the
  // grid once the data is in and the panel shows.
  #paint() {
    const panel = this.#panel
    if (!panel) return
    const status = this.#status === "ready" ? "ready" : this.#status === "error" ? "error" : "loading"
    this.#write(panel, "data-status", status)
    const list = this.#part("list")
    const loading = this.#part("loading")
    const error = this.#part("error")
    if (loading) loading.hidden = status !== "loading"
    if (error) error.hidden = status !== "error"
    if (list) {
      list.hidden = status === "error"
      this.#write(list, "aria-busy", status === "ready" ? null : "true")
    }
    if (status !== "ready") {
      this.#drawTabs()
      return
    }
    this.#measureColumns()
    this.#tabs = this.#tabSections()
    this.#drawTabs()
    if (this.#visible()) this.#drawGrid()
  }

  #measureColumns() {
    const list = this.#part("list")
    if (this.columnsValue > 0) {
      this.#columnsShown = this.columnsValue
    } else if (list && list.clientWidth > 0) {
      const size = this.#size()
      this.#columnsShown = Math.max(1, Math.floor((list.clientWidth - size.gutter * 2) / size.cell))
      this.#panel.style.setProperty("--reui-emoji-picker-columns", String(this.#columnsShown))
    }
  }

  // Draws the sections, unless what they hold has not changed.
  #drawGrid() {
    const grid = this.#part("grid")
    const list = this.#part("list")
    if (!grid || !list) return
    const sections = this.#sections()
    const key = [ this.#query, this.#columnsShown, this.#currentTone(), this.#value(),
      sections.map((section) => `${section.id}:${section.emojis.length}:${section.emojis[0]?.id}`).join(",") ].join("|")
    const size = this.#size()
    this.#layout = this.#buildLayout(sections, this.#columnsShown, size)
    if (key !== this.#painted) {
      this.#painted = key
      grid.replaceChildren(...this.#layout.sections.map((section, index) => this.#sectionNode(section, index)))
    }
    grid.hidden = false
    const empty = this.#part("empty")
    const none = this.#layout.rows.length === 0
    if (empty) empty.hidden = !none
    list.tabIndex = this.disabledValue || none ? -1 : 0
    this.#markActive()
    this.#scrolled({ own: true })
    this.#announceCount()
  }

  #sectionNode(entry, index) {
    const listId = this.#part("list").id
    const template = this.#panel.querySelector('template[data-reui-emoji-picker-template="section"]')
    const node = template.content.firstElementChild.cloneNode(true)
    const header = node.querySelector(slot("section-header"))
    const rows = node.querySelector(slot("rows"))
    const headerId = `${listId}-${index}`
    header.id = headerId
    header.textContent = entry.section.label
    node.setAttribute("aria-labelledby", headerId)
    node.dataset.section = entry.section.id
    const cell = this.#panel.querySelector('template[data-reui-emoji-picker-template="cell"]').content.firstElementChild
    const tone = this.#currentTone()
    const columns = this.#columnsShown
    const total = entry.section.emojis.length
    const fragment = document.createDocumentFragment()
    entry.section.emojis.forEach((emoji, position) => {
      const row = entry.firstRow + Math.floor(position / columns)
      const col = position % columns
      const option = cell.cloneNode(true)
      option.id = `${listId}-${row}-${col}`
      option.dataset.row = String(row)
      option.dataset.col = String(col)
      option.setAttribute("aria-label", this.#formatLabel(emoji.label))
      option.setAttribute("aria-posinset", String(position + 1))
      option.setAttribute("aria-setsize", String(total))
      const selected = this.#isSelected(emoji)
      option.setAttribute("aria-selected", String(selected))
      if (selected) option.dataset.selected = "true"
      this.#fillGlyph(option.firstElementChild, emoji, getEmojiValue(emoji, emoji.skins ? tone : 0))
      fragment.append(option)
    })
    rows.append(fragment)
    return node
  }

  // Writes an emoji into a glyph: its text, or a custom emoji's image.
  #fillGlyph(glyph, emoji, text) {
    if (!glyph) return
    if (emoji?.src) {
      const image = document.createElement("img")
      image.src = emoji.src
      image.alt = ""
      image.width = 64
      image.height = 64
      image.draggable = false
      image.className = this.element.dataset.reuiEmojiPickerImageClass ?? ""
      image.dataset.slot = "reui-emoji-picker-image"
      glyph.replaceChildren(image)
    } else if (glyph.textContent !== text || glyph.firstElementChild) {
      glyph.textContent = text
    }
  }

  #isSelected(emoji) {
    const value = this.#value()
    if (!value) return false
    const target = bare(value)
    return bare(getEmojiValue(emoji)) === target || !!emoji.skins?.some((skin) => bare(skin) === target)
  }

  // The tabs: shown for sections with emoji, enabled once the data is in,
  // the current one following the grid's scroll (none while searching).
  #drawTabs() {
    const categories = this.#part("categories")
    if (!categories) return
    const ready = this.#status === "ready"
    const shown = new Set(this.#tabs.map((section) => section.id))
    const triggers = [ ...categories.querySelectorAll('[data-slot="tabs-trigger"]') ]
    const visible = triggers.filter((trigger) => {
      const key = trigger.dataset.value
      const hidden = ready ? !shown.has(key) : !EMOJI_PICKER_CATEGORIES.includes(key)
      if (trigger.hidden !== hidden) trigger.hidden = hidden
      const disabled = !ready || this.disabledValue
      if (trigger.disabled !== disabled) trigger.disabled = disabled
      this.#write(trigger, "data-disabled", disabled ? "" : null)
      return !hidden
    })
    const current = this.#query.trim() ? "" : (this.#activeSection ?? visible[0]?.dataset.value ?? "")
    const stop = visible.find((trigger) => trigger.dataset.value === current) ?? visible[0]
    for (const trigger of triggers) {
      const active = trigger.dataset.value === current
      this.#write(trigger, "data-active", active ? "" : null)
      this.#write(trigger, "aria-selected", String(active))
      this.#write(trigger, "tabindex", trigger === stop ? "0" : "-1")
    }
  }

  // --- the highlight ---

  #position() {
    if (this.#active) {
      const sectionIndex = this.#layout.sections.findIndex((entry) => entry.section.id === this.#active.section)
      if (sectionIndex >= 0) {
        const entry = this.#layout.sections[sectionIndex]
        const at = entry.section.emojis.findIndex((emoji) => emoji.id === this.#active.id)
        if (at >= 0) return { row: entry.firstRow + Math.floor(at / this.#columnsShown), col: at % this.#columnsShown }
      }
    }
    // With a query and nothing chosen yet, the first result is highlighted.
    if (this.#query.trim() && this.#layout.rows.length) return { row: 0, col: 0 }
    return null
  }

  #activeEmoji() {
    const at = this.#position()
    return at ? (this.#layout.rows[at.row]?.cells[at.col] ?? null) : null
  }

  #setActive(cell) {
    this.#active = cell
    if (cell?.source !== "keyboard") this.#goalColumn = null
    this.#markActive()
  }

  // Marks the highlighted cell, names it to the search and the list, and
  // keeps a keyboard highlight in view.
  #markActive() {
    const list = this.#part("list")
    if (!list) return
    const at = this.#position()
    const id = at ? `${list.id}-${at.row}-${at.col}` : null
    const keyboard = this.#focused && this.#active?.source === "keyboard" && !!at
    for (const cell of list.querySelectorAll(`${slot("emoji")}[data-active]`)) {
      if (cell.id !== id) {
        cell.removeAttribute("data-active")
        cell.removeAttribute("data-keyboard")
      }
    }
    const cell = id ? document.getElementById(id) : null
    if (cell) {
      this.#write(cell, "data-active", "")
      this.#write(cell, "data-keyboard", keyboard ? "" : null)
    }
    this.#write(list, "data-keyboard", keyboard ? "" : null)
    this.#write(list, "aria-activedescendant", cell ? id : null)
    const search = this.#search()
    if (search) this.#write(search, "aria-activedescendant", cell ? id : null)
    if (keyboard && at) this.#keepInView(at.row)
    this.#drawPreview()
  }

  #keepInView(rowIndex) {
    const list = this.#part("list")
    const row = this.#layout.rows[rowIndex]
    if (!list || !row) return
    const { cell, header, gutter } = this.#layout.size
    const height = list.clientHeight || FALLBACK_HEIGHT
    if (row.top - header < list.scrollTop) this.#scrollTo(row.top - header)
    else if (row.top + cell + gutter > list.scrollTop + height) this.#scrollTo(row.top + cell + gutter - height)
  }

  #scrollTo(top) {
    const list = this.#part("list")
    if (!list) return
    list.scrollTop = top
    this.#scrolledTo = list.scrollTop
    this.#scrolled({ own: true })
  }

  // The grid scrolled: a scroll the keyboard did not make hands the
  // highlight to the pointer; the fades and the current tab follow.
  #scrolled({ own = false } = {}) {
    const list = this.#part("list")
    if (!list) return
    const top = list.scrollTop
    if (!own && (this.#scrolledTo === null || Math.abs(top - this.#scrolledTo) > 1) && this.#active?.source === "keyboard") {
      this.#active = { ...this.#active, source: "pointer" }
      this.#markActive()
    }
    this.#write(list, "data-overflow-start", top > 1 ? "" : null)
    this.#write(list, "data-overflow-end", top + list.clientHeight < list.scrollHeight - 1 ? "" : null)
    const sections = this.#layout.sections
    const section = sections.length ? sections[indexAt(sections, top + 1)]?.section.id ?? null : null
    if (section !== this.#activeSection) {
      this.#activeSection = section
      if (!this.#query.trim()) this.#drawTabs()
    }
  }

  #resized() {
    if (this.columnsValue > 0 || this.#status !== "ready" || !this.#visible()) return
    const before = this.#columnsShown
    this.#measureColumns()
    if (this.#columnsShown !== before) {
      this.#tabs = this.#tabSections()
      this.#drawGrid()
    }
  }

  // Moves the highlight; with none, the keyboard starts at the first row
  // in view under the sticky header.
  #move(to) {
    const { rows } = this.#layout
    if (rows.length === 0) return
    const at = this.#position()
    let row = 0
    let col = 0
    if (!at && to !== "first" && to !== "last") to = "visible"
    if (to === "visible") {
      const list = this.#part("list")
      const offset = (list?.scrollTop ?? 0) + this.#layout.size.header - 1
      row = indexAt(rows, offset)
      if (rows[row].top < offset && row + 1 < rows.length) row++
      this.#goalColumn = null
    } else if (at && to !== "first" && to !== "last") {
      row = at.row
      col = at.col
      const vertical = to === "up" || to === "down" || to === "pageUp" || to === "pageDown"
      if (vertical) col = this.#goalColumn ?? col
      const page = Math.max(1, Math.floor(((this.#part("list")?.clientHeight || FALLBACK_HEIGHT) - this.#layout.size.header) / this.#layout.size.cell))
      if (to === "next") {
        if (col + 1 < rows[row].cells.length) col++
        else if (row + 1 < rows.length) [ row, col ] = [ row + 1, 0 ]
      } else if (to === "prev") {
        if (col > 0) col--
        else if (row > 0) [ row, col ] = [ row - 1, rows[row - 1].cells.length - 1 ]
      } else if (to === "down") row = Math.min(row + 1, rows.length - 1)
      else if (to === "pageDown") row = Math.min(row + page, rows.length - 1)
      else if (to === "pageUp") row = Math.max(row - page, 0)
      else if (to === "up") {
        // Up from the top row hands the arrows back to the search caret.
        if (row === 0 && !this.#query.trim()) {
          this.#setActive(null)
          return
        }
        row = Math.max(row - 1, 0)
      }
      this.#goalColumn = vertical ? col : null
      col = Math.min(col, rows[row].cells.length - 1)
    } else if (to === "last") {
      row = rows.length - 1
      col = rows[row].cells.length - 1
      this.#goalColumn = null
    } else {
      this.#goalColumn = null
    }
    const goal = this.#goalColumn
    this.#active = { section: this.#layout.sections[rows[row].section].section.id, id: rows[row].cells[col].id, source: "keyboard" }
    this.#goalColumn = goal
    this.#markActive()
  }

  // --- events inside the panel ---

  #typed(event) {
    if (!event.target.matches?.("[data-reui-emoji-picker-search]")) return
    this.#setQuery(event.target.value, { write: false })
  }

  #setQuery(query, { write = true } = {}) {
    this.#query = query
    const search = this.#search()
    if (write && search && search.value !== query) search.value = query
    const clear = this.#panel?.querySelector("[data-reui-emoji-picker-clear]")
    if (clear) clear.hidden = !query
    this.#active = null
    this.#goalColumn = null
    this.#announce("")
    if (this.#status === "ready" && this.#visible()) {
      this.#drawTabs()
      this.#drawGrid()
      this.#scrollTo(0)
    }
  }

  #keydown(event) {
    const search = this.#search()
    const list = this.#part("list")
    if (event.target === search) {
      if (event.defaultPrevented) return
      // In a popover Escape closes it; inline it clears the search.
      if (event.key === "Escape" && this.#query && this.#panel.dataset.surface === "inline") {
        event.preventDefault()
        this.#setQuery("")
        return
      }
      this.#navigate(event, true)
    } else if (event.target === list) {
      const typed = (event.key.length === 1 && event.key !== " ") || event.key === "Backspace"
      if (search && typed && !event.isComposing && !event.altKey && !event.ctrlKey && !event.metaKey) {
        search.focus()
        return
      }
      this.#navigate(event, false)
    }
  }

  #navigate(event, fromSearch) {
    if (event.isComposing || event.altKey || event.ctrlKey || event.metaKey) return
    // Left and Right belong to the caret until the arrows enter the grid.
    const inGrid = !fromSearch || this.#active?.source === "keyboard"
    const rtl = getComputedStyle(event.target).direction === "rtl"
    const at = this.#position()
    const run = (to) => {
      event.preventDefault()
      this.#move(to)
    }
    switch (event.key) {
      case "ArrowDown":
        return run(at ? "down" : "visible")
      case "ArrowUp":
        if (at) return run("up")
        return fromSearch ? undefined : run("visible")
      case "ArrowRight":
      case "ArrowLeft":
        if (!inGrid) return
        return run((event.key === "ArrowRight") !== rtl ? "next" : "prev")
      case "PageDown":
        return run("pageDown")
      case "PageUp":
        return run("pageUp")
      case "Home":
      case "End":
        if (fromSearch) return
        return run(event.key === "Home" ? "first" : "last")
      case "Enter":
      case " ": {
        if (event.key === " " && fromSearch) return
        const emoji = this.#activeEmoji()
        if (!emoji) return
        event.preventDefault()
        return this.#pick(emoji, event)
      }
    }
  }

  // Tab cycles inside the popover; the tabs rove, so only tab stops count.
  #cycle(event) {
    if (event.defaultPrevented || event.key !== "Tab" || event.altKey || event.ctrlKey || event.metaKey) return
    const content = this.#content
    const items = [ ...content.querySelectorAll(TABBABLE) ].filter((item) => item.tabIndex >= 0 && !item.closest("[hidden]"))
    const first = items[0]
    const last = items[items.length - 1]
    if (!event.shiftKey && document.activeElement === last) {
      event.preventDefault()
      first?.focus()
    } else if (event.shiftKey && document.activeElement === first) {
      event.preventDefault()
      last?.focus()
    }
  }

  #clicked(event) {
    const target = event.target instanceof Element ? event.target : null
    if (!target) return
    const cell = target.closest(slot("emoji"))
    if (cell && this.#part("list")?.contains(cell)) {
      const emoji = this.#layout.rows[Number(cell.dataset.row)]?.cells[Number(cell.dataset.col)]
      if (emoji && !this.disabledValue) this.#pick(emoji, event)
      return
    }
    const tab = target.closest('[data-slot="tabs-trigger"]')
    if (tab && this.#part("categories")?.contains(tab) && !tab.disabled) {
      this.#jump(tab.dataset.value)
      return
    }
    if (target.closest("[data-reui-emoji-picker-clear]")) {
      this.#setQuery("")
      this.#search()?.focus()
      return
    }
    if (target.closest("[data-reui-emoji-picker-retry]")) {
      this.#status = "idle"
      this.#request()
    }
  }

  // A press on a cell keeps focus in the search, so typing goes on; a
  // panel that does not hold focus yet takes it there (on the grid for a
  // finger, where the search would raise the keyboard).
  #pressed(event) {
    const target = event.target instanceof Element ? event.target : null
    const list = this.#part("list")
    if (!target || !list) return
    if (target === list) {
      this.#pointerDown = true
      return
    }
    if (!target.closest(slot("emoji"))) return
    event.preventDefault()
    const search = this.#search()
    if (document.activeElement === search || document.activeElement === list) return
    const focusTarget = event.pointerType === "touch" ? list : (search ?? list)
    if (focusTarget === list) this.#pointerDown = true
    focusTarget.focus({ preventScroll: true })
  }

  #hovered(event) {
    const cell = event.target instanceof Element ? event.target.closest(slot("emoji")) : null
    if (!cell || !this.#part("list")?.contains(cell)) return
    const emoji = this.#layout.rows[Number(cell.dataset.row)]?.cells[Number(cell.dataset.col)]
    if (!emoji) return
    const section = this.#layout.sections[this.#layout.rows[Number(cell.dataset.row)].section].section.id
    if (this.#active?.id === emoji.id && this.#active.section === section && this.#active.source === "pointer") return
    this.#setActive({ section, id: emoji.id, source: "pointer" })
  }

  #focusIn(event) {
    const list = this.#part("list")
    if (event.target !== this.#search() && event.target !== list) return
    this.#focused = true
    if (event.target === list) {
      const fromPointer = this.#pointerDown || isTouch()
      this.#pointerDown = false
      // Tabbing in starts at the first emoji in view.
      if (!fromPointer && this.#active?.source !== "keyboard") {
        this.#move("visible")
        return
      }
    }
    this.#markActive()
  }

  #focusOut(event) {
    if (event.target !== this.#search() && event.target !== this.#part("list")) return
    this.#pointerDown = false
    this.#focused = false
    this.#markActive()
  }

  // A tone picked in the skin tone menu.
  #menuChanged(event) {
    if (event.detail?.kind !== "radio" || !(event.target instanceof Element)) return
    if (!event.target.closest(slot("skin-tone"))) return
    const tone = parseTone(String(event.detail.value))
    if (tone !== null) this.#setTone(tone)
  }

  // A jump scrolls the grid to a section; during a search it clears it.
  #jump(id) {
    if (this.#query.trim()) this.#setQuery("")
    this.#setActive(null)
    const entry = this.#layout.sections.find((item) => item.section.id === id)
    if (entry) this.#scrollTo(entry.top)
    this.#activeSection = id
    this.#drawTabs()
  }

  #reset() {
    this.#pinnedRecent = null
    this.#active = null
    this.#focused = false
    this.#goalColumn = null
    this.#query = ""
    const search = this.#search()
    if (search) search.value = ""
    const clear = this.#panel?.querySelector("[data-reui-emoji-picker-clear]")
    if (clear) clear.hidden = true
    this.#announce("")
  }

  // --- picks and the value ---

  #value() {
    return this.valueValue
  }

  #pick(emoji, event) {
    if (this.disabledValue) return
    const tone = emoji.skins ? this.#currentTone() : 0
    const value = getEmojiValue(emoji, tone)
    this.#recordRecent(emoji.id)
    this.#commit(value, emoji, tone)
    this.#insert(value, emoji)
    if (this.closeOnSelectValue && !event?.shiftKey && this.#open) this.#close()
    else this.#announce(this.#label("selected", "%{label} selected").replace("%{label}", this.#formatLabel(emoji.label)))
  }

  #commit(value, emoji, tone = this.#currentTone()) {
    if (!this.controlledValue && value !== this.valueValue) {
      this.valueValue = value
      this.#reflectValue()
    }
    this.dispatch("change", { detail: { value, emoji: emoji ?? null, skinTone: tone } })
  }

  // Inserts a pick at the caret of insertInto's field, replacing its
  // selection; a custom emoji's :shortcode: keeps a space each side.
  #insert(value, emoji) {
    const field = this.#field()
    if (!field || !("value" in field) || typeof field.setSelectionRange !== "function") return
    const text = field.value
    const start = field.selectionStart ?? text.length
    const end = field.selectionEnd ?? start
    let before = text.slice(0, start)
    let after = text.slice(end)
    let chunk = value
    if (emoji?.src) {
      chunk = `${before && !before.endsWith(" ") ? " " : ""}${value}${after.startsWith(" ") ? "" : " "}`
    }
    field.value = before + chunk + after
    const caret = before.length + chunk.length + (emoji?.src && after.startsWith(" ") ? 1 : 0)
    field.setSelectionRange(caret, caret)
    field.dispatchEvent(new Event("input", { bubbles: true }))
  }

  #recordRecent(id) {
    const entries = this.#recentEntries()
    if (this.#pinnedRecent === null) this.#pinnedRecent = entries
    const previous = entries.find((entry) => entry.id === id)
    const next = [ { id, count: (previous?.count ?? 0) + 1 }, ...entries.filter((entry) => entry.id !== id) ].slice(0, RECENT_CAP)
    if (this.recentKeyValue) writeStored(this.recentKeyValue, JSON.stringify(next))
    else this.#memoryRecent = next
  }

  #close() {
    const root = this.#content ? document.querySelector(`[aria-controls="${CSS.escape(this.#content.id)}"]`)?.closest(`[data-controller~="${POPOVER}"]`) : null
    if (root) this.application.getControllerForElementAndIdentifier(root, POPOVER)?.close()
  }

  // The value everywhere it shows: the trigger, the drawn values, the
  // hidden field, the grid's marks, the preview and the command buttons.
  #reflectValue() {
    const value = this.#value()
    const emoji = this.#findByValue(value)
    for (const trigger of this.element.querySelectorAll(TRIGGER)) {
      this.#write(trigger, "data-placeholder", value ? null : "")
      const name = this.element.dataset.reuiEmojiPickerName || this.#label("trigger", "Add emoji")
      const label = value ? `${name}: ${emoji ? this.#formatLabel(emoji.label) : value}` : (trigger.dataset.reuiEmojiPickerEmptyLabel || name)
      this.#write(trigger, "aria-label", label)
    }
    this.#drawValues()
    for (const field of this.element.querySelectorAll(slot("field"))) {
      if (field.value !== value) field.value = value
    }
    const list = this.#part("list")
    if (list) {
      for (const cell of list.querySelectorAll(slot("emoji"))) {
        const entry = this.#layout.rows[Number(cell.dataset.row)]?.cells[Number(cell.dataset.col)]
        const selected = !!entry && this.#isSelected(entry)
        this.#write(cell, "aria-selected", String(selected))
        this.#write(cell, "data-selected", selected ? "true" : null)
      }
    }
    this.#drawPreview()
    this.#guard()
  }

  // Every drawn value: the picker's, or a fixed one (in the tone when
  // asked), as text or a custom emoji's image.
  #drawValues() {
    const parts = new Set([ ...this.element.querySelectorAll(slot("value")), ...(this.#panel?.querySelectorAll(slot("value")) ?? []) ])
    for (const part of parts) {
      const fixed = part.dataset.reuiEmojiPickerFixed
      let text = fixed ?? this.#value()
      const emoji = this.#findByValue(text)
      if (fixed !== undefined && part.hasAttribute("data-reui-emoji-picker-toned") && emoji?.skins) {
        text = getEmojiValue(emoji, this.#currentTone())
      }
      const holder = part.querySelector("[data-reui-emoji-picker-glyph-holder]")
      const placeholder = part.querySelector(slot("value-placeholder"))
      this.#write(part, "data-placeholder", text ? null : "")
      if (holder) {
        holder.hidden = !text
        let glyph = holder.querySelector(slot("glyph"))
        if (text && !glyph) {
          glyph = document.createElement("span")
          glyph.dataset.slot = "reui-emoji-picker-glyph"
          glyph.className = this.element.dataset.reuiEmojiPickerGlyphClass ?? ""
          holder.replaceChildren(glyph)
        }
        if (text && glyph) this.#fillGlyph(glyph, emoji?.src ? emoji : null, text)
      }
      if (placeholder) placeholder.hidden = !!text
    }
  }

  // The highlighted emoji, the value while nothing is highlighted, or the hint.
  #drawPreview() {
    const preview = this.#part("preview")
    if (!preview) return
    const active = this.#activeEmoji()
    const emoji = active ?? this.#findByValue(this.#value()) ?? null
    const shown = preview.querySelector(slot("preview-emoji"))
    const empty = preview.querySelector(slot("preview-empty"))
    if (shown) shown.hidden = !emoji
    if (empty) empty.hidden = !!emoji
    if (!emoji || !shown) return
    const text = active ? getEmojiValue(emoji, emoji.skins ? this.#currentTone() : 0) : this.#value()
    this.#fillGlyph(shown.querySelector(slot("glyph")), emoji, text)
    const label = shown.querySelector(slot("preview-label"))
    const code = shown.querySelector(slot("preview-code"))
    if (label) label.textContent = this.#formatLabel(emoji.label)
    if (code) {
      code.textContent = emoji.shortcodes[0] ? `:${emoji.shortcodes[0]}:` : ""
      code.hidden = !emoji.shortcodes[0]
    }
  }

  // Disables each command button that has nothing to do yet.
  #guard() {
    const id = this.element.id
    if (!id) return
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"]`)) {
      const command = button.getAttribute("command")
      let blocked
      if (command === "--clear") blocked = !this.#value()
      else if (command === "--select" || command === "--random") blocked = this.#status !== "ready"
      else continue
      if (button.disabled !== blocked) button.disabled = blocked
    }
  }

  // --- skin tone ---

  #currentTone() {
    if (this.toneKeyValue) return parseTone(readStored(this.toneKeyValue)) ?? this.#memoryTone
    return this.#memoryTone
  }

  #setTone(tone) {
    if (this.toneKeyValue) writeStored(this.toneKeyValue, String(tone))
    else {
      this.#memoryTone = tone
      this.#applyTone()
    }
  }

  // The tone everywhere it shows: the menu's button and choice, the grid,
  // the toned values and the preview.
  #applyTone() {
    const tone = this.#currentTone()
    const menu = this.#part("skin-tone")
    if (menu) {
      const words = this.labelsValue?.skinTones ?? []
      const button = menu.querySelector("[data-reui-emoji-picker-tone-button]")
      if (button) {
        this.#write(button, "aria-label", `${this.#label("skinTone", "Skin tone")}: ${words[tone] ?? tone}`)
        const glyph = button.querySelector("[data-reui-emoji-picker-tone-glyph]")
        const text = HAND + TONE_MODIFIERS[tone]
        if (glyph && glyph.textContent !== text) glyph.textContent = text
      }
      const menuContent = document.getElementById(button?.getAttribute("aria-controls") ?? "")
      const group = (menuContent ?? menu).querySelector("[data-reui-emoji-picker-tones]")
      if (group) {
        this.#write(group, "data-value", String(tone))
        for (const item of group.querySelectorAll('[role="menuitemradio"]')) {
          const checked = item.dataset.value === String(tone)
          this.#write(item, "aria-checked", String(checked))
          this.#write(item, checked ? "data-checked" : "data-unchecked", "")
          this.#write(item, checked ? "data-unchecked" : "data-checked", null)
        }
      }
    }
    if (this.#status === "ready" && this.#visible()) this.#drawGrid()
    this.#drawValues()
    this.#drawPreview()
  }

  #storageChanged(key) {
    if (!this.#booted) return
    if (key === null || key === this.toneKeyValue) this.#applyTone()
    if ((key === null || key === this.recentKeyValue) && this.#status === "ready") {
      this.#tabs = this.#tabSections()
      this.#drawTabs()
    }
  }

  // --- announcements ---

  #announceCount() {
    if (!this.#query.trim()) return
    const count = this.#layout.rows.reduce((sum, row) => sum + row.cells.length, 0)
    const text = count === 1 ? this.#label("foundOne", "1 emoji found") : this.#label("foundOther", "%{count} emoji found").replace("%{count}", String(count))
    this.#announce(text)
  }

  // Clears the live region at once and writes it a frame later, so a
  // repeated message is heard again.
  #announce(text) {
    const status = this.#part("status")
    if (!status) return
    status.textContent = ""
    if (text) requestAnimationFrame(() => {
      status.textContent = text
    })
  }

  // Sets an attribute only when it differs; null removes it.
  #write(element, name, text) {
    if (!element) return
    if (text === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== text) {
      element.setAttribute(name, text)
    }
  }
}
