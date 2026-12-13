// Date reel: turns the picker's reels. The server renders every reel at rest on the value, and
// Poetry's segmented field (the date-field controller) over them: each segment lies over its own
// reel, out of sight, and stays the spinbutton the keyboard, typing, the form and assistive
// technology use. This controller follows what the segments hold and turns the reels to it; a
// reel a person turns lands on an entry and hands it to the field.
//
// Flick a reel and it glides on and lands on an entry; drag it past its first or last entry and
// it stretches and comes back; a tap above or below the band turns that entry in; the wheel turns
// it too. The month, the day, the hour and the minute go round; the year and AM/PM end. A value
// set from elsewhere (a button's --set command) turns the reels on a softer spring, one after
// another, and the first time half the picker is seen the reels turn in, one after another.
// Reduced motion (Poetry's data-motion on <html>, else the visitor's setting) takes every reel
// to its entry at once and skips the way in.
//
// The spring and the stretch are the glass engine's (stepSpring, rubberBand), loaded with it
// only once a picker connects; until then a reel goes to its entry at once. A change is reported
// once a reel has come to rest, and on every change from the keyboard: the field's input fires
// change, and this controller dispatches community--liquid-glass-date-reel:change with the ISO
// value.
//
// Ported from glass-date-reel.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah
// Gürşen), https://github.com/bilalgursen/liquid-glass: DATE_REEL, the reels' loop and their
// drawing are the original's.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ENGINE = "controllers/community/liquid_glass_liquid_glass/engine"
const FIELD = "poetry--core--date-field"
const SEGMENT = '[data-slot="date-field-segment"]'
const PRESSED = "data-liquid-glass-date-reel-pressed"
const INTRO = "data-liquid-glass-date-reel-intro"

/**
 * The reels' geometry and motion, in rows (one row = `row` px), the original's:
 *   angle   - a row turns the drum this far (radians: 20°)
 *   radius  - the drum's radius, in rows
 *   depth   - how far the eye is, in radii (the perspective that narrows a row as it turns away)
 *   fade    - a row's opacity is cos(angle)^fade
 *   drag    - px the finger moves for one row (about a row of the drum's arc at the band)
 *   friction - a flick glides on with velocity × e^(−friction·t), and lands on the entry it reaches
 *   spring  - a reel let go or stepped by a key settles on this spring
 *   set     - a value set from elsewhere turns the reels on this softer one
 *   stretch - past its first or last entry a reel follows the finger through rubberBand(d, limit, resistance)
 *   wheel   - px of a wheel's deltaY for one row, followed on a stiffer spring (`wheelSpring`)
 *   stagger - seconds between two reels setting off together (the way in, a value set from elsewhere)
 *   intro   - rows each reel turns on its way in (one more for each reel after the first)
 *   reveal  - the reels' fade on their way in: its length, its curve, and how long after its start the reel turns
 */
export const DATE_REEL = {
  row: 36,
  angle: (20 * Math.PI) / 180,
  radius: 3.36,
  depth: 4,
  fade: 1.5,
  drag: 42,
  friction: 3,
  spring: { omega: 17.5, zeta: 1.04 },
  set: { omega: 12.75, zeta: 1.04 },
  stretch: { limit: 3, resistance: 0.5 },
  wheel: 60,
  wheelSpring: { omega: 52.5, zeta: 1.18 },
  stagger: 0.07,
  intro: 6,
  reveal: { duration: 0.36, ease: "cubic-bezier(.22,1,.36,1)", turn: 0.12 }
}

// Rows drawn on each side of the band: past 4, a row has turned away (its angle passes 90°).
const SIDE = 5
const NODES = SIDE * 2 + 1

// The engine's spring and rubber band, once it has loaded.
let stepSpring = null
let rubberBand = null
let loading = null
const loadEngine = () =>
  (loading ??= import(ENGINE)
    .then((engine) => {
      ;({ stepSpring, rubberBand } = engine)
      return true
    })
    .catch((error) => {
      console.warn("Date reel: its motion is unavailable", error)
      return false
    }))

// Poetry's data-motion on <html> ("reduce" or "full") decides, else the visitor's setting.
const motionReduced = () => {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

/** The fade of a reel on its way in, after the reels before it. */
const fade = (order) => `opacity ${DATE_REEL.reveal.duration}s ${DATE_REEL.reveal.ease} ${order * DATE_REEL.stagger}s`
const mod = (a, n) => ((a % n) + n) % n
const pad2 = (v) => String(v).padStart(2, "0")
const daysIn = (year, month) => new Date(Date.UTC(year, month, 0)).getUTCDate()
const index = (spec, value) => Math.round((value - spec.min) / spec.step)
const valueAt = (spec, i) => spec.min + (spec.cyclic ? mod(i, spec.count) : Math.max(0, Math.min(spec.count - 1, i))) * spec.step

/** The ISO value for these segments' values with one of them changed (empty ones take now). */
function compose(present, mode, change) {
  const now = new Date()
  const f = {}
  for (const [type, value] of present) f[type] = change[type] ?? value ?? undefined
  const has = (t) => present.has(t)
  const twelve = has("dayPeriod")
  const hour24 = !has("hour")
    ? 0
    : twelve
      ? ((f.hour ?? (now.getHours() % 12 || 12)) % 12) + ((f.dayPeriod ?? (now.getHours() >= 12 ? 1 : 0)) === 1 ? 12 : 0)
      : (f.hour ?? now.getHours()) % 24
  const time = `${pad2(hour24)}:${pad2(f.minute ?? 0)}`
  if (mode === "time") return time
  const year = f.year ?? now.getFullYear()
  const month = f.month ?? now.getMonth() + 1
  const day = Math.min(f.day ?? now.getDate(), daysIn(year, month))
  const date = `${String(year).padStart(4, "0")}-${pad2(month)}-${pad2(day)}`
  return mode === "date" ? date : `${date}T${time}`
}

/** All the reels of one picker, and the one loop that turns them. */
class Reels {
  reels = new Map()
  raf = 0
  last = 0
  still = false
  commit = () => {}
  /** When a key last went down in a reel: a value that changes just after it is the key's. */
  keyAt = -Infinity

  /** Without the engine's spring, or with motion reduced, a reel goes to its entry at once. */
  get reduced() {
    return !stepSpring || motionReduced()
  }

  wake() {
    if (this.raf) return
    this.last = performance.now()
    this.raf = requestAnimationFrame(this.frame)
  }

  stop() {
    cancelAnimationFrame(this.raf)
    this.raf = 0
  }

  frame = (now) => {
    this.raf = 0
    const dt = Math.min(0.05, Math.max(0, (now - this.last) / 1000))
    this.last = now
    this.still = this.reduced
    let moving = false
    for (const reel of this.reels.values()) {
      const turning = reel.motion !== "rest" && reel.motion !== "drag"
      if (this.step(reel, dt)) moving = true
      if (turning) this.draw(reel)
    }
    if (moving) this.wake()
  }

  /** Sends a reel to an entry on the spring, from where it is and as fast as it goes. */
  settle(reel, target, { commit = false, wait = 0, pace = DATE_REEL.spring } = {}) {
    reel.target = target
    reel.pace = pace
    reel.commit = commit
    reel.wait = wait
    reel.motion = "spring"
    reel.spring.x = reel.pos
    if (this.reduced) reel.wait = 0
    this.wake()
  }

  /** The entry a reel lands on from a position (clamped when it ends). */
  land(reel, at) {
    const i = Math.round(at)
    return reel.spec.cyclic ? i : Math.max(0, Math.min(reel.spec.count - 1, i))
  }

  step(reel, dt) {
    if (reel.motion === "rest" || reel.motion === "drag") return false
    if (reel.wait > 0) {
      reel.wait -= dt
      return true
    }
    if (this.still) {
      reel.pos = reel.target
      return this.rest(reel)
    }
    if (reel.motion === "glide") {
      const left = (reel.target - reel.pos) * Math.exp(-reel.rate * dt)
      reel.pos = reel.target - left
      reel.spring.v = reel.rate * left
      if (Math.abs(left) < 0.002) {
        reel.pos = reel.target
        return this.rest(reel)
      }
      return true
    }
    if (reel.motion === "wheel") {
      reel.wheelIdle += dt
      if (reel.wheelIdle > 0.15) reel.wheelTarget = this.land(reel, reel.wheelTarget)
      const moving = stepSpring(reel.spring, reel.wheelTarget, DATE_REEL.wheelSpring, dt)
      reel.pos = reel.spring.x
      if (!moving && reel.wheelIdle > 0.15) {
        reel.target = reel.wheelTarget
        return this.rest(reel)
      }
      return true
    }
    const moving = stepSpring(reel.spring, reel.target, reel.pace, dt)
    reel.pos = reel.spring.x
    return moving || !this.rest(reel)
  }

  /** The reel has landed: keep its position small, and hand the field the entry if a person turned it there. */
  rest(reel) {
    const { spec } = reel
    reel.motion = "rest"
    reel.spring.v = 0
    if (spec.cyclic) {
      const wrapped = mod(reel.target, spec.count)
      reel.pos += wrapped - reel.target
      reel.target = wrapped
    }
    reel.spring.x = reel.pos
    if (reel.commit) {
      reel.commit = false
      const value = valueAt(spec, reel.target)
      if (value !== reel.value) {
        reel.value = value
        this.commit(spec.type, value)
      }
    }
    return false
  }

  /** Lays the reel's rows on the drum: up and down a circle, narrowed by perspective, faded as they turn away. */
  draw(reel) {
    const { row, angle, radius, depth, fade } = DATE_REEL
    const R = radius * row
    const D = depth * R
    const base = Math.round(reel.pos)
    for (let k = -SIDE; k <= SIDE; k++) {
      const i = base + k
      const slot = mod(i, NODES)
      const off = i - reel.pos
      const theta = off * angle
      const inside = reel.spec.cyclic || (i >= 0 && i < reel.spec.count)
      const text = inside ? reel.spec.label(valueAt(reel.spec, i)) : ""
      const visible = Math.abs(theta) < Math.PI / 2 - 1e-3
      const cos = Math.cos(theta)
      const p = D / (D + R * (1 - cos))
      const transform = visible ? `translate3d(0px, ${(R * Math.sin(theta)).toFixed(2)}px, 0px) scale(${p.toFixed(4)}, ${(p * cos).toFixed(4)})` : "scale(0)"
      const opacity = visible ? Math.pow(cos, fade).toFixed(3) : "0"
      for (const [nodes, lens] of [
        [reel.drum, false],
        [reel.lens, true]
      ]) {
        const node = nodes[slot]
        if (!node) continue
        if (reel.shown[slot + (lens ? NODES : 0)] !== text) {
          node.textContent = text
          reel.shown[slot + (lens ? NODES : 0)] = text
        }
        node.style.transform = transform
        node.style.opacity = lens ? (visible ? "1" : "0") : opacity
      }
    }
  }
}

export default class extends Controller {
  static targets = ["reel"]

  static values = {
    // datetime, date or time: the field under the reels.
    mode: { type: String, default: "datetime" },
    // The language of the month names and AM/PM (the page's when empty).
    locale: String,
    // Minutes between two entries of the minute reel.
    minuteStep: { type: Number, default: 1 },
    // The years the year reel runs through.
    yearMin: Number,
    yearMax: Number,
    // The reels turn in the first time half the picker is seen.
    intro: { type: Boolean, default: true },
    // Marked invalid by the server, whatever the value.
    invalid: Boolean
  }

  #reels = new Reels()
  #segments = new Map()
  #field = null
  #group = null
  #input = null
  #watch = null
  #seen = null
  #dragging = null
  #writing = false
  #names = new Map()

  connect() {
    this.#field = this.element.querySelector(`[data-controller~="${FIELD}"]`)
    this.#group = this.#field?.querySelector('[data-slot$="-field-group"]')
    this.#input = this.#field?.querySelector('[data-slot$="-field-input"]')
    if (!this.#group || !this.#input) return

    const scope = scopeOf(this)
    this.#reels = new Reels()
    this.#reels.commit = (type, value) => this.#write(compose(this.#read(), this.modeValue, { [type]: value }))
    const intro = this.introValue && !motionReduced()
    if (intro) this.element.setAttribute(INTRO, "")

    this.#watch = new MutationObserver((records) => this.#changed(records))
    this.#watch.observe(this.#group, {
      childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ["aria-valuenow", "data-placeholder"]
    })
    scope.defer(() => {
      this.#watch.disconnect()
      this.#seen?.disconnect()
      this.#reels.stop()
    })
    scope.listen(this.element, "pointerdown", this.#press)
    scope.listen(window, "pointermove", this.#move)
    scope.listen(window, "pointerup", this.#release)
    scope.listen(window, "pointercancel", this.#release)
    scope.listen(this.element, "wheel", this.#wheel, { passive: false })
    scope.listen(this.element, "keydown", this.#key, true)
    scope.listen(this.element, "focusout", this.#leave)
    scope.listen(this.#input, "change", this.#report)
    scope.listen(this.element, "turbo:morph-element", () => this.#redraw())

    if (this.#group.querySelector(SEGMENT)) this.#adopt()
    this.#mark()
    loadEngine().then((loaded) => {
      if (!this.element.isConnected || !intro) return
      if (loaded && !motionReduced()) this.#awaitIntro()
      else this.element.removeAttribute(INTRO)
    })
  }

  disconnect() {
    teardown(this)
    this.#dragging = null
    this.element.removeAttribute("data-dragging")
  }

  /** A button's command (commandfor this picker): --set with an ISO value turns the reels to it. */
  command(event) {
    if (event.command !== "--set" || !event.source?.value) return
    this.#reels.keyAt = -Infinity
    this.#write(event.source.value)
  }

  // --- the field's segments ---

  /** The field built its segments (again): each reel follows its segment, in the segments' order. */
  #changed(records) {
    if (records.some((record) => record.type === "childList" && record.target === this.#group)) this.#adopt()
    else this.#follow()
  }

  #adopt() {
    const segments = [...this.#group.querySelectorAll(SEGMENT)]
    this.#segments = new Map(segments.map((segment) => [segment.dataset.type, segment]))
    const columns = new Map(this.reelTargets.map((column) => [column.dataset.type, column]))
    for (const [type, column] of columns) {
      const hide = !this.#segments.has(type)
      if (column.hidden !== hide) column.hidden = hide
      if (hide) this.#reels.reels.delete(type)
    }
    // The reels in the segments' order (the page's language may order them otherwise).
    let before = null
    for (const type of this.#segments.keys()) {
      const column = columns.get(type)
      if (!column) continue
      const place = before ? before.nextElementSibling : column.parentElement.firstElementChild
      if (place !== column) before ? before.after(column) : column.parentElement.prepend(column)
      before = column
    }
    // A press turns the reel: no on-screen keyboard.
    for (const segment of segments) if (segment.getAttribute("inputmode") !== "none") segment.setAttribute("inputmode", "none")
    this.#follow()
  }

  /**
   * Each reel's entries kept up to date (a month changes the days), then a value that changed
   * from outside the reels (a key, a typed digit, a value set from elsewhere, a month that
   * shortens the day) turns them to it on the spring, the shorter way round, one after another.
   * A key or a typed digit turns them on the spring a release lands on; anything else on a softer one.
   */
  #follow() {
    const values = this.#read()
    for (const [type, segment] of this.#segments) {
      const spec = this.#specOf(type, segment, values)
      const raw = values.get(type) === null ? 0 : index(spec, values.get(type))
      const at = spec.cyclic ? raw : Math.max(0, Math.min(spec.count - 1, raw))
      let reel = this.#reels.reels.get(type)
      if (!reel) {
        reel = {
          spec, pos: at, target: at, value: values.get(type), motion: "rest", spring: { x: at, v: 0 }, pace: DATE_REEL.spring,
          rate: DATE_REEL.friction, wait: 0, commit: false, wheelTarget: at, wheelIdle: 0, drag: null, el: null, drum: [], lens: [], shown: []
        }
        this.#reels.reels.set(type, reel)
        this.#bind(reel, type)
      } else if (reel.spec.key !== spec.key) {
        const resting = reel.motion === "rest"
        reel.spec = spec
        if (resting) reel.pos = reel.target = reel.spring.x = at
        this.#bind(reel, type)
      }
    }

    const pace = performance.now() - this.#reels.keyAt < 250 ? DATE_REEL.spring : DATE_REEL.set
    let order = 0
    for (const type of this.#segments.keys()) {
      const reel = this.#reels.reels.get(type)
      const value = values.get(type)
      if (!reel || value === null) continue
      // A value past a reel that ends (a year typed outside its reel) holds the reel at its end.
      const want = reel.spec.cyclic ? index(reel.spec, value) : Math.max(0, Math.min(reel.spec.count - 1, index(reel.spec, value)))
      const current = reel.spec.cyclic ? mod(reel.target, reel.spec.count) : reel.target
      reel.value = value
      if (want === current) continue
      if (reel.motion === "drag") continue
      let to = want
      if (reel.spec.cyclic) {
        const n = reel.spec.count
        let d = mod(want - current, n)
        if (d > n / 2) d -= n
        to = reel.target + d
      }
      this.#reels.settle(reel, to, { wait: order * DATE_REEL.stagger, pace })
      order++
    }
  }

  /** Ties a reel to its column's rows, measures it by its entries and draws it. */
  #bind(reel, type) {
    const column = this.reelTargets.find((target) => target.dataset.type === type)
    reel.el = column
    reel.drum = [...(column?.querySelector('[data-slot="liquid-glass-date-reel-drum"]')?.children ?? [])]
    reel.lens = [...(column?.querySelector('[data-slot="liquid-glass-date-reel-lens"]')?.children ?? [])]
    reel.shown = []
    const sizer = column?.querySelector('[data-slot="liquid-glass-date-reel-sizer"]')
    if (sizer) {
      const { spec } = reel
      const labels = Array.from({ length: Math.min(spec.count, 400) }, (_, i) => spec.label(spec.min + i * spec.step))
      const shown = [...sizer.children]
      if (shown.length !== labels.length || shown.some((entry, i) => entry.textContent !== labels[i])) {
        const model = shown[0]
        sizer.replaceChildren(...labels.map((label) => {
          const entry = model ? model.cloneNode(false) : document.createElement("span")
          entry.textContent = label
          return entry
        }))
      }
    }
    this.#reels.draw(reel)
  }

  /** What each segment holds (null while it is empty). */
  #read() {
    return new Map([...this.#segments].map(([type, segment]) => [type, this.#valueOf(segment)]))
  }

  #valueOf(segment) {
    if (segment.hasAttribute("data-placeholder")) return null
    const now = segment.getAttribute("aria-valuenow")
    if (now) return Number(now)
    const text = segment.textContent.trim()
    if (segment.dataset.type === "dayPeriod") return this.#periods().findIndex((name) => name.toLowerCase() === text.toLowerCase()) === 1 ? 1 : 0
    const number = parseInt(text, 10)
    return Number.isNaN(number) ? null : number
  }

  #locale() {
    return this.localeValue || document.documentElement.lang || navigator.language
  }

  /** The names of AM and PM in the page's language. */
  #periods() {
    const locale = this.#locale()
    if (!this.#names.has(`dayPeriod:${locale}`)) {
      const fmt = new Intl.DateTimeFormat(locale, { hour: "numeric", hour12: true, timeZone: "UTC" })
      const name = (h) => fmt.formatToParts(Date.UTC(2001, 0, 1, h)).find((p) => p.type === "dayPeriod")?.value ?? (h < 12 ? "AM" : "PM")
      this.#names.set(`dayPeriod:${locale}`, [name(9), name(21)])
    }
    return this.#names.get(`dayPeriod:${locale}`)
  }

  /** The month names in the page's language. */
  #months() {
    const locale = this.#locale()
    if (!this.#names.has(`month:${locale}`)) {
      const fmt = new Intl.DateTimeFormat(locale, { month: "short", timeZone: "UTC" })
      this.#names.set(`month:${locale}`, Array.from({ length: 12 }, (_, m) => fmt.format(Date.UTC(2001, m, 1))))
    }
    return this.#names.get(`month:${locale}`)
  }

  /** What a reel shows: its entries (min + i × step, i < count), whether it goes round, and their names. */
  #specOf(type, segment, values) {
    const locale = this.#locale()
    if (type === "month") {
      const names = this.#months()
      return { type, key: `month:${locale}`, min: 1, count: 12, step: 1, cyclic: true, label: (v) => names[v - 1] ?? "" }
    }
    if (type === "year") {
      const min = this.yearMinValue
      const count = this.yearMaxValue - min + 1
      return { type, key: `year:${min}:${count}`, min, count, step: 1, cyclic: false, label: String }
    }
    if (type === "dayPeriod") {
      const names = this.#periods()
      return { type, key: `dayPeriod:${locale}`, min: 0, count: 2, step: 1, cyclic: false, label: (v) => names[v] ?? "" }
    }
    let min = Number(segment.getAttribute("aria-valuemin") || NaN)
    let max = Number(segment.getAttribute("aria-valuemax") || NaN)
    if (type === "day") {
      // The day runs to the end of the month the picker holds.
      const month = values.get("month")
      ;[min, max] = [1, month ? daysIn(values.get("year") ?? 2000, month) : 31]
    } else if (Number.isNaN(min) || Number.isNaN(max)) {
      ;[min, max] = type === "hour" ? (this.#segments.has("dayPeriod") ? [1, 12] : [0, 23]) : [0, 59]
    }
    const step = type === "minute" ? this.minuteStepValue : 1
    const twoDigits = type === "minute" || type === "second" || (type === "hour" && min === 0)
    return {
      type, key: `${type}:${min}:${max}:${step}`, min, count: Math.floor((max - min) / step) + 1, step, cyclic: true,
      label: (v) => (twoDigits ? pad2(v) : String(v))
    }
  }

  /**
   * Hands the field a value: its input takes it and Poetry's controller reads it again (it builds
   * its segments anew), focus stays on the segment of the same kind, and the input fires change.
   */
  #write(iso) {
    const input = this.#input
    if (!input || input.value === iso) return
    const active = document.activeElement
    const focused = active?.matches?.(SEGMENT) && this.#group.contains(active) ? active.dataset.type : null
    const pressed = focused && active.hasAttribute(PRESSED)
    input.value = iso
    const field = this.application.getControllerForElementAndIdentifier(this.#field, FIELD)
    this.#writing = true
    try {
      field?.disconnect()
      field?.connect()
    } finally {
      this.#writing = false
    }
    this.#adopt()
    const segment = focused && this.#segments.get(focused)
    if (segment) {
      if (pressed) segment.setAttribute(PRESSED, "")
      segment.focus({ preventScroll: true })
    }
    input.dispatchEvent(new Event("change", { bubbles: true }))
  }

  /** The input's value changed: mark a value outside min and max, and report it. */
  #report = () => {
    this.#mark()
    this.dispatch("change", { detail: { value: this.#input.value } })
  }

  #mark() {
    const { validity } = this.#input
    const invalid = this.invalidValue || validity.rangeUnderflow || validity.rangeOverflow
    if (this.element.hasAttribute("data-invalid") !== invalid) this.element.toggleAttribute("data-invalid", invalid)
  }

  /** A Turbo morph put the server's markup back: lay the reels out and draw them again. */
  #redraw() {
    this.#adopt()
    for (const [type, reel] of this.#reels.reels) this.#bind(reel, type)
    this.#mark()
  }

  // --- the way in ---

  #awaitIntro() {
    this.#seen = new IntersectionObserver(
      (entries) => {
        if (!entries.some((entry) => entry.isIntersecting)) return
        this.#seen.disconnect()
        this.#seen = null
        this.#playIntro()
      },
      { threshold: 0.5 }
    )
    this.#seen.observe(this.element)
  }

  // Each reel turns in from DATE_REEL.intro rows back (a reel that ends comes from its other
  // end), one after another, as it fades in.
  #playIntro() {
    let order = 0
    for (const type of this.#segments.keys()) {
      const reel = this.#reels.reels.get(type)
      if (!reel) continue
      const { spec } = reel
      const to = reel.target
      let from = to - DATE_REEL.intro - order
      if (!spec.cyclic && from < 0) from = to + DATE_REEL.intro + order < spec.count ? to + DATE_REEL.intro + order : to === 0 ? Math.min(spec.count - 1, 1) : 0
      reel.pos = from
      reel.motion = "glide"
      reel.rate = DATE_REEL.friction
      reel.wait = order * DATE_REEL.stagger + DATE_REEL.reveal.turn
      reel.commit = false
      this.#reels.draw(reel)
      for (const part of reel.el?.querySelectorAll('[data-slot="liquid-glass-date-reel-drum"], [data-slot="liquid-glass-date-reel-lens"]') ?? []) {
        part.style.transition = fade(order)
      }
      order++
    }
    this.element.removeAttribute(INTRO)
    this.#reels.wake()
  }

  // --- a person turning a reel ---

  /** The reel under an event's target (its segment lies over it). */
  #reelAt(target) {
    const segment = target?.closest?.(SEGMENT)
    if (!segment || !this.#group.contains(segment)) return [null, null]
    return [segment, this.#reels.reels.get(segment.dataset.type) ?? null]
  }

  // The press focuses the reel's segment (for the keyboard) without placing a caret, and without
  // the focus ring: the segment is marked pressed, and the ring waits for a key.
  #press = (event) => {
    const [segment, reel] = this.#reelAt(event.target)
    if (!reel || this.#input.disabled || event.button !== 0) return
    event.preventDefault()
    segment.setAttribute(PRESSED, "")
    segment.focus({ preventScroll: true })
    if (this.#input.readOnly) return
    try {
      segment.setPointerCapture(event.pointerId)
    } catch {
      // The pointer is followed on the window either way.
    }
    // A reel caught while it turns stops where it is.
    reel.motion = "drag"
    reel.wait = 0
    reel.drag = { y0: event.clientY, pos0: reel.pos, samples: [{ t: performance.now(), y: event.clientY }], moved: 0, pointer: event.pointerId }
    this.#dragging = reel
    this.element.setAttribute("data-dragging", "")
  }

  #move = (event) => {
    const reel = this.#dragging
    const drag = reel?.drag
    if (!drag || drag.pointer !== event.pointerId) return
    drag.moved = Math.max(drag.moved, Math.abs(event.clientY - drag.y0))
    drag.samples.push({ t: performance.now(), y: event.clientY })
    if (drag.samples.length > 8) drag.samples.shift()
    // One row per row of arc at the band: the drum's face moves with the finger.
    const raw = drag.pos0 - (event.clientY - drag.y0) / DATE_REEL.drag
    const { limit, resistance } = DATE_REEL.stretch
    const stretch = (d) => (rubberBand ? rubberBand(d, limit, resistance) : 0)
    const last = reel.spec.count - 1
    reel.pos = reel.spec.cyclic ? raw : raw < 0 ? -stretch(-raw) : raw > last ? last + stretch(raw - last) : raw
    this.#reels.draw(reel)
  }

  #release = (event) => {
    const reel = this.#dragging
    const drag = reel?.drag
    if (!drag || drag.pointer !== event.pointerId) return
    reel.drag = null
    this.#dragging = null
    this.element.removeAttribute("data-dragging")
    const { spec } = reel
    const reels = this.#reels
    // A tap off the band turns the entry that was tapped in.
    if (drag.moved < 4 && event.type === "pointerup") {
      const box = reel.el.getBoundingClientRect()
      const R = DATE_REEL.radius * DATE_REEL.row
      const y = Math.max(-1, Math.min(1, (event.clientY - (box.top + box.height / 2)) / R))
      const rows = Math.asin(y) / DATE_REEL.angle
      reels.settle(reel, reels.land(reel, reel.pos + rows), { commit: true })
      return
    }
    // The finger's speed over its last moves (60 ms), in entries a second: none if it had stopped.
    const now = performance.now()
    const recent = drag.samples.filter((s) => now - s.t < 60)
    const first = recent[0]
    const end = recent[recent.length - 1]
    const span = first && end ? (end.t - first.t) / 1000 : 0
    const v = span > 0.004 ? -((end.y - first.y) / DATE_REEL.drag) / span : 0
    reel.spring.v = v
    const past = !spec.cyclic && (reel.pos < 0 || reel.pos > spec.count - 1)
    if (!past && Math.abs(v) > 0.5) {
      // A flick glides on and slows by friction; it lands on the entry it reaches, and the glide is
      // reshaped a little so that it ends there exactly.
      const target = reels.land(reel, reel.pos + v / DATE_REEL.friction)
      const rate = v / (target - reel.pos)
      if (rate > 1 && rate < 8) {
        reel.target = target
        reel.rate = rate
        reel.motion = "glide"
        reel.commit = true
        reel.wait = 0
        reels.wake()
        return
      }
      reels.settle(reel, target, { commit: true })
      reel.spring.v = v
      return
    }
    reels.settle(reel, reels.land(reel, reel.pos), { commit: true })
  }

  // The wheel turns the reel too (not the page); it lands on the nearest entry once the wheel stops.
  #wheel = (event) => {
    const [, reel] = this.#reelAt(event.target)
    if (!reel || this.#input.disabled || this.#input.readOnly) return
    event.preventDefault()
    const dy = event.deltaMode === 1 ? event.deltaY * 16 : event.deltaMode === 2 ? event.deltaY * reel.el.clientHeight : event.deltaY
    if (reel.motion !== "wheel") {
      reel.wheelTarget = reel.motion === "rest" ? reel.target : reel.pos
      reel.spring.x = reel.pos
    }
    reel.motion = "wheel"
    reel.commit = true
    reel.wait = 0
    reel.wheelIdle = 0
    reel.wheelTarget += dy / DATE_REEL.wheel
    if (!reel.spec.cyclic) reel.wheelTarget = Math.max(0, Math.min(reel.spec.count - 1, reel.wheelTarget))
    this.#reels.wake()
  }

  // Keys the reel takes over from the field. With a minute step, the arrow keys go from entry to
  // entry (the field steps by one minute), and a typed minute between two entries is taken to the
  // nearer one when the reel is left. The year reel ends where its entries end (the field's year
  // runs from 1 to 9999 and goes round): Home and End go to its first and last year, and the
  // arrows stop there.
  #key = (event) => {
    const [segment, reel] = this.#reelAt(event.target)
    if (!segment) return
    this.#reels.keyAt = performance.now()
    if (event.key !== "Shift") segment.removeAttribute(PRESSED)
    const value = this.#valueOf(segment)
    if (!reel || this.#input.readOnly || this.#input.disabled || value === null) return
    const { spec } = reel
    const at = index(spec, value)
    let to = null
    if (spec.type === "year") {
      const by = { ArrowUp: 1, ArrowDown: -1, PageUp: 5, PageDown: -5 }[event.key]
      if (event.key === "Home") to = 0
      else if (event.key === "End") to = spec.count - 1
      else if (by) to = Math.max(0, Math.min(spec.count - 1, at + by))
    } else if (spec.step > 1) {
      const by = { ArrowUp: 1, ArrowDown: -1, PageUp: 3, PageDown: -3 }[event.key]
      if (by) to = at + by
    }
    if (to === null) return
    event.preventDefault()
    event.stopPropagation()
    this.#write(compose(this.#read(), this.modeValue, { [spec.type]: valueAt(spec, to) }))
  }

  #leave = (event) => {
    const [segment, reel] = this.#reelAt(event.target)
    if (!segment) return
    segment.removeAttribute(PRESSED)
    if (this.#writing || !reel || reel.spec.type !== "minute" || reel.spec.step === 1) return
    // After the focus has moved on, so that it stays where it went.
    setTimeout(() => {
      const minute = this.#segments.get("minute")
      const value = minute && this.#valueOf(minute)
      if (!this.element.isConnected || value === null || value === undefined || value % reel.spec.step === 0) return
      this.#write(compose(this.#read(), this.modeValue, { minute: valueAt(reel.spec, index(reel.spec, value)) }))
    })
  }
}
