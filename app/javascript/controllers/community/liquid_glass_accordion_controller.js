// Liquid glass accordion: the motion of the glass pills and tiles, over Poetry's accordion. Poetry's
// accordion owns which items are open (data-open on each item and panel), the keyboard and the
// ARIA; this watches what it writes and moves the glass to match, on the glass engine's own frame,
// so each pill's or tile's glass is drawn at the size its host has on that same frame.
//
// Pills (variant "pills"): a pill that opens grows, width and height together, from its label to
// its card, while the pills above and below make room; one that closes shrinks back. A pill caught
// half way turns where it is. Its label and its card are cut to the pill's size while it moves.
// Focus moves into a card as it opens, and back to its pill when Escape or Close shuts it. The
// Previous and Next buttons open the item above or below without closing the card, skip disabled
// items and are aria-disabled at either end; the three buttons show only while a card is open.
//
// Tiles (variant "tiles"): a tile that opens springs to its content's height, a little past it
// unless bounce is false, steps 10 px away from its neighbours and rounds its corners; the tiles
// that face it round theirs. A tile that closes sinks as far under nothing and comes back.
//
// Every glass host is told (liquid-glass-measure) only when its box changed. The engine and the
// layer are imported only in a browser with WebGL2; without them the same motion runs on frames
// of its own and the frosted panels still move. Reduced motion (Poetry's data-motion on <html>,
// else the visitor's setting) takes every size at once. The tempo is the nearest
// data-liquid-glass-tempo: "quick" is quicker. A Turbo morph puts the server's markup back: the
// pills and the tiles are bound again, at rest.
//
// Ported from glass-accordion.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah
// Gürşen), https://github.com/bilalgursen/liquid-glass: its bindPills and bindTiles, line for line
// where they are plain logic, under the item's names.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ENGINE = "controllers/community/liquid_glass_liquid_glass/engine"
const LAYER = "controllers/community/liquid_glass_liquid_glass/glass_layer"

/** The engine's getGlassEngine and the layer's lightGlass, once imported (only with WebGL2). */
let glass = null
let loading = null
const loadGlass = () => {
  if (typeof WebGL2RenderingContext === "undefined") return Promise.resolve(null)
  loading ??= Promise.all([import(ENGINE), import(LAYER)])
    .then(([engine, layer]) => (glass = { getGlassEngine: engine.getGlassEngine, lightGlass: layer.lightGlass }))
    .catch(() => null)
  return loading
}
const getGlassEngine = () => glass?.getGlassEngine() ?? null
const lightGlass = (host) => glass?.lightGlass(host)

/** Reduced motion as the core reads it: Poetry's data-motion on <html> decides, else the visitor's setting. */
const motionPolicy = () => {
  const media = window.matchMedia("(prefers-reduced-motion: reduce)")
  return {
    get matches() {
      const setting = document.documentElement.dataset.motion
      return setting === "reduce" || (setting !== "full" && media.matches)
    }
  }
}

/**
 * The pills' motion: a pill becomes a card over 450 ms on cubic-bezier(0.645, 0.045, 0.355, 1),
 * width and height together. (The label's and the content's own times are in the item's
 * stylesheet.) The size is written on each frame of the engine, as the glass is drawn at it.
 */
const MORPH = { seconds: 0.45, closeSeconds: 0.45, ease: [0.645, 0.045, 0.355, 1] }
/** The quick tempo: the card grows in 300 ms and shrinks in 250. */
const MORPH_QUICK = { seconds: 0.3, closeSeconds: 0.25 }

/**
 * The tiles' motion: the height is a spring of stiffness 300 and damping 20 on a mass of 1 (it
 * goes 11% past its size about 240 ms in and has settled by 650 ms). Without the bounce the same
 * spring is critically damped (2√300 ≈ 35). The space round the open tile and the corners run on
 * the same spring.
 */
const STIFFNESS = 300
const DAMPING = { bounce: 20, flat: 35 }
/** The quick tempo: stiffness 545 and damping 35 go about 3% past the size, settled by 250 ms; without the bounce, 47. */
const TILES_QUICK = { stiffness: 545, bounce: 35, flat: 47 }
/** How far the open tile steps away from its neighbours, and how round a tile's free corners are (px). */
const GAP = 10
const CORNER = 18

const TILES = "[data-liquid-glass-accordion-item]"
const PILLS = "[data-liquid-glass-accordion-item],[data-liquid-glass-accordion-control]"
const ROOT = '[data-slot="liquid-glass-accordion"]'
/** A pill's two parts, as Poetry's accordion marks them: its heading (the label) and its panel (the card). */
const PARTS = { heading: "accordion-header", panel: "accordion-content" }

// ── What both accordions share ──

const px = (value) => `${value.toFixed(2)}px`

/**
 * Runs a motion a frame at a time until it rests (`advance` says whether it still moves), on
 * the engine's own frame, before it draws: the glass is then drawn with the size its host has
 * on that same frame. Without the engine (no WebGL2: plain panels) it runs on frames of its own.
 */
function onFrames(advance) {
  let running = false
  let release = null
  let frame = 0
  let last = 0
  const tick = (now) => {
    const dt = Math.min(0.064, Math.max(0, (now - last) / 1000))
    last = now
    running = advance(dt)
    frame = running ? requestAnimationFrame(tick) : 0
  }
  return {
    run() {
      if (running) return
      running = true
      const engine = getGlassEngine()
      if (engine) release = engine.drive((dt) => (running = advance(dt)))
      else {
        last = performance.now()
        frame = requestAnimationFrame(tick)
      }
    },
    stop() {
      release?.()
      cancelAnimationFrame(frame)
    }
  }
}

/**
 * The glass follows its host: its size, its corners, and where it now is on the page. Only a
 * host that changed is told, one whose own motion moved it (`own`) or that another pushed
 * along. Called once every host is written, so the page is laid out once for all of them.
 */
function follow(hosts, own, placed) {
  for (const host of hosts) {
    const box = host.getBoundingClientRect()
    const at = `${box.left.toFixed(2)}|${box.top.toFixed(2)}|${box.width.toFixed(2)}|${box.height.toFixed(2)}`
    if (!own.has(host) && at === placed.get(host)) continue
    placed.set(host, at)
    host.dispatchEvent(new Event("liquid-glass-measure"))
  }
}

// ── The pills ──

/** A CSS `cubic-bezier(x1, y1, x2, y2)`: how far along (0–1) it is at a share of its time (0–1). */
function bezier(x1, y1, x2, y2) {
  const at = (a, b, t) => 3 * a * t * (1 - t) ** 2 + 3 * b * t * t * (1 - t) + t ** 3
  const slope = (a, b, t) => 3 * a * (1 - t) ** 2 + 6 * (b - a) * t * (1 - t) + 3 * (1 - b) * t * t
  return (x) => {
    if (x <= 0) return 0
    if (x >= 1) return 1
    let t = x
    for (let i = 0; i < 8; i++) {
      const d = slope(x1, x2, t)
      if (Math.abs(d) < 1e-6) break
      t = Math.min(1, Math.max(0, t - (at(x1, x2, t) - x) / d))
    }
    return at(y1, y2, t)
  }
}

const EASE = bezier(...MORPH.ease)

/** One side of a pill on its way from one size to another: where it is (`x`), `t` seconds into `d`. */
const tween = () => ({ from: 0, to: 0, x: 0, t: 0, d: 0, k: 1 })

/**
 * Heads a side for a new size, from where it is. Turned back before it arrived, the way back
 * takes as much less time as the way it had come was short of the whole, as a reversed CSS
 * transition does, so a pill pressed again half way does not crawl back.
 */
function head(side, from, to, time) {
  const back = side.t < side.d && Math.abs(to - side.from) < 0.5
  const come = side.d > 0 ? EASE(Math.min(1, side.t / side.d)) : 1
  side.k = back ? Math.min(1, Math.max(0, come * side.k + (1 - side.k))) : 1
  side.from = side.x = from
  side.to = to
  side.t = 0
  side.d = (to >= from ? time.seconds : time.closeSeconds) * side.k
}

/** `dt` seconds on. Returns whether the side still moves. */
function walk(side, dt) {
  side.t += dt
  if (side.t >= side.d) {
    side.x = side.to
    return false
  }
  side.x = side.from + (side.to - side.from) * EASE(side.t / side.d)
  return true
}

/**
 * Drives the pills of one accordion: reads which are open from the DOM whenever that changes,
 * heads each pill that changed for its new size, and writes width and height every frame until
 * it is there. Focus follows the card. `report` is told the items, in order, when they change;
 * `told` after every change of what is open. Returns the cleanup.
 */
function bindPills(root, report, quick, told) {
  const pills = new WeakMap()
  const placed = new WeakMap()
  const reduced = motionPolicy()
  let reported = ""
  // A card hidden at once (reduced motion) has dropped focus to the page before the observer
  // runs: the element that lost it to nothing, in this same task, stands in for the focused one.
  let dropped = null
  const drop = (event) => {
    if (event.relatedTarget) return
    dropped = event.target
    setTimeout(() => (dropped = null))
  }
  root.addEventListener("focusout", drop)

  /** This accordion's own: not those of an accordion inside one of its cards. */
  const all = (selector) => [...root.querySelectorAll(selector)].filter((el) => el.closest(ROOT) === root)
  const part = (host, name) => host.querySelector(`:scope > [data-slot="${PARTS[name]}"]`)

  /** A pill on its way has its size written on it; at rest it gives its size back to CSS. */
  const write = (host, pill) => {
    host.style.width = pill.moving ? px(pill.width.x) : ""
    host.style.height = pill.moving ? px(pill.height.x) : ""
    // Its label and its card are cut to that size: Poetry's item has no element round them.
    host.style.setProperty("--liquid-glass-accordion-clip", pill.moving ? `inset(0 calc(100% - ${px(pill.width.x)}) calc(100% - ${px(pill.height.x)}) 0 round ${pill.corner})` : "")
  }

  const frames = onFrames((dt) => {
    const hosts = all(PILLS)
    const own = new Set()
    let moving = false
    for (const host of hosts) {
      const pill = pills.get(host)
      if (!pill?.moving) continue
      // (Both sides are stepped: `||` alone would leave the height where it is.)
      const wide = walk(pill.width, dt)
      const tall = walk(pill.height, dt)
      pill.moving = wide || tall
      write(host, pill)
      own.add(host)
      moving ||= pill.moving
    }
    follow(hosts, own, placed)
    return moving
  })

  /** Heads every pill that opened or closed for its new size. `still`: go there at once. */
  const aim = (still) => {
    const active = document.activeElement === document.body && dropped ? dropped : document.activeElement
    const hosts = all(TILES)
    const entries = hosts.map((host) => ({ value: host.getAttribute("data-liquid-glass-accordion-item") ?? "", disabled: host.hasAttribute("data-disabled") })).filter((entry) => entry.value)
    const key = JSON.stringify(entries)
    if (key !== reported) {
      reported = key
      report(entries)
    }
    const own = new Set()
    let opened = null
    let closed = null
    let moving = false
    for (const host of hosts) {
      const open = host.hasAttribute("data-open")
      const pill = pills.get(host)
      if (!pill) {
        // A pill met for the first time is where it rests: nothing plays as the page loads.
        pills.set(host, { open, width: tween(), height: tween(), moving: false, corner: "28px" })
        continue
      }
      if (open === pill.open) continue
      pill.open = open
      if (open) opened = host
      else closed = host
      // A pill that opens is lit softly as it grows.
      if (open) lightGlass(host)
      // From what it showed to what it shows now: its label, or its content.
      const heading = part(host, "heading")
      const card = part(host, "panel")
      const leaving = open ? heading : card
      const arriving = open ? card : heading
      const grows = !!arriving && !still && !reduced.matches
      if (arriving && grows) {
        // (A pill caught half way turns where it is.)
        const was = leaving ?? arriving
        const from = pill.moving ? { width: pill.width.x, height: pill.height.x } : { width: was.offsetWidth, height: was.offsetHeight }
        const time = quick() ? MORPH_QUICK : MORPH
        head(pill.width, from.width, arriving.offsetWidth, time)
        head(pill.height, from.height, arriving.offsetHeight, time)
        pill.corner = getComputedStyle(host).borderTopLeftRadius
      }
      pill.moving = grows
      // Before the next paint: an opening pill starts from the size it has, not from its card's.
      write(host, pill)
      own.add(host)
      moving ||= pill.moving
    }
    follow(all(PILLS), own, placed)
    if (moving) frames.run()
    // Focus follows the card: into the one a pill has just opened, and back to the pill when
    // its card closes and no other opens (Escape, the close button). The up and down buttons
    // keep it, so pressing one again keeps stepping.
    if (active instanceof HTMLElement && root.contains(active)) {
      const onLabel = !!active.closest(`[data-slot="${PARTS.heading}"]`)
      if (opened && onLabel) part(opened, "panel")?.focus({ preventScroll: true })
      else if (closed && !onLabel && !hosts.some((host) => host.hasAttribute("data-open"))) part(closed, "heading")?.querySelector("button")?.focus({ preventScroll: true })
    }
    // Then the buttons (a Close that has just been pressed goes inert once focus has left it).
    told()
  }

  aim(true)
  // What is open is written on the items and panels (data-open).
  const marked = (node) => node instanceof HTMLElement && (node.matches(`${TILES},[data-slot="${PARTS.panel}"]`) || !!node.querySelector(TILES))
  const observer = new MutationObserver((records) => {
    if (records.some((record) => record.type === "attributes" || [...record.addedNodes, ...record.removedNodes].some(marked))) aim(false)
  })
  observer.observe(root, { subtree: true, childList: true, attributes: true, attributeFilter: ["data-open", "data-disabled"] })
  return () => {
    observer.disconnect()
    root.removeEventListener("focusout", drop)
    frames.stop()
  }
}

// ── The tiles ──

const spring = (x) => ({ x, v: 0, to: x })

/** One step of a spring on a mass of 1, in slices of a quarter of a millisecond at most (coarser ones lose some of the bounce). Returns whether it still moves. */
function step(s, stiffness, damping, dt) {
  if (s.x === s.to && s.v === 0) return false
  const slices = Math.max(1, Math.ceil(dt / 0.00025))
  const h = dt / slices
  for (let i = 0; i < slices; i++) {
    s.v += (-stiffness * (s.x - s.to) - damping * s.v) * h
    s.x += s.v * h
  }
  if (Math.abs(s.x - s.to) < 0.05 && Math.abs(s.v) < 0.5) {
    s.x = s.to
    s.v = 0
    return false
  }
  return true
}

/**
 * Drives the tiles of one accordion (the children of `root`, Poetry's accordion): reads which are
 * open from the DOM whenever that changes, aims each tile's springs at its new rest, and writes
 * height, space and corners every frame until they rest. Returns the cleanup.
 */
function bindTiles(root, feel) {
  const tiles = new WeakMap()
  const placed = new WeakMap()
  const reduced = motionPolicy()

  const hostsOf = () => [...root.children].filter((el) => el.hasAttribute("data-liquid-glass-accordion-item"))
  const panelOf = (host) => [...host.children].find((el) => el.matches(`[data-slot="${PARTS.panel}"]`))

  /** Writes a tile as its springs have it. A tile at rest gives its space and corners back to CSS. */
  const write = (host, tile) => {
    const style = host.style
    const edges = tile.marginTop.x !== tile.marginTop.to || tile.marginBottom.x !== tile.marginBottom.to || tile.top.x !== tile.top.to || tile.bottom.x !== tile.bottom.to
    if (edges) {
      const top = px(Math.max(0, tile.top.x))
      const bottom = px(Math.max(0, tile.bottom.x))
      style.marginTop = px(tile.marginTop.x)
      style.marginBottom = px(tile.marginBottom.x)
      style.borderTopLeftRadius = style.borderTopRightRadius = top
      style.borderBottomLeftRadius = style.borderBottomRightRadius = bottom
    } else {
      style.marginTop = style.marginBottom = style.borderTopLeftRadius = style.borderTopRightRadius = style.borderBottomLeftRadius = style.borderBottomRightRadius = ""
    }
    const panel = panelOf(host)
    if (panel) {
      // A height cannot go under nothing: what is left over pulls the tile's own end up instead.
      panel.style.height = tile.settled ? "" : px(Math.max(0, tile.height.x))
      panel.style.marginBottom = tile.settled || tile.height.x >= 0 ? "" : px(tile.height.x)
    }
  }

  /** One frame of the springs, `dt` seconds on: every tile is stepped and written, and its glass told. Returns whether any still moves. */
  const frames = onFrames((dt) => {
    const { k, c } = feel()
    const hosts = hostsOf()
    const own = new Set()
    let moving = false
    for (const host of hosts) {
      const tile = tiles.get(host)
      if (!tile) continue
      const springs = [tile.height, tile.marginTop, tile.marginBottom, tile.top, tile.bottom]
      const was = springs.map((s) => s.x)
      const height = step(tile.height, k, c, dt)
      const edges = [tile.marginTop, tile.marginBottom, tile.top, tile.bottom].map((s) => step(s, k, c, dt)).some(Boolean)
      // Open and at rest: the content keeps its own height from here (it may wrap, or grow).
      const settles = !height && tile.height.to > 0 && !tile.settled
      if (settles) tile.settled = true
      write(host, tile)
      // (A spring that came to rest on this frame no longer moves, and still changed its tile.)
      if (settles || springs.some((s, i) => s.x !== was[i])) own.add(host)
      moving ||= height || edges
    }
    follow(hosts, own, placed)
    return moving
  })

  /** Aims every tile at its rest for what is open now. `still`: go there at once. */
  const aim = (still) => {
    const hosts = hostsOf()
    const open = hosts.map((host) => host.hasAttribute("data-open"))
    const own = new Set()
    let moving = false
    hosts.forEach((host, i) => {
      const above = i > 0 && open[i - 1]
      const below = i < hosts.length - 1 && open[i + 1]
      const rest = {
        marginTop: open[i] ? GAP : i === 0 || above ? 0 : -1,
        marginBottom: open[i] ? GAP : 0,
        top: open[i] || i === 0 || above ? CORNER : 0,
        bottom: open[i] || i === hosts.length - 1 || below ? CORNER : 0
      }
      const panel = panelOf(host)
      let tile = tiles.get(host)
      if (!tile) {
        // A tile met for the first time is where it rests: nothing plays as the page loads.
        tile = { height: spring(0), settled: open[i], open: open[i], marginTop: spring(rest.marginTop), marginBottom: spring(rest.marginBottom), top: spring(rest.top), bottom: spring(rest.bottom) }
        tiles.set(host, tile)
        return
      }
      // A tile that opens is lit softly as it parts from the others.
      if (open[i] && !tile.open && !still && !reduced.matches) lightGlass(host)
      tile.open = open[i]
      tile.marginTop.to = rest.marginTop
      tile.marginBottom.to = rest.marginBottom
      tile.top.to = rest.top
      tile.bottom.to = rest.bottom
      if (open[i]) {
        // Up to the content's height, from wherever the panel is. (An open tile at rest keeps its own.)
        if (!tile.settled) tile.height.to = panel?.firstElementChild?.offsetHeight ?? 0
      } else {
        // A tile at rest comes down from the height it has; one caught half way turns where it is.
        if (tile.settled) {
          tile.height.x = panel?.offsetHeight ?? 0
          tile.height.v = 0
          tile.settled = false
        }
        tile.height.to = 0
      }
      const springs = [tile.height, tile.marginTop, tile.marginBottom, tile.top, tile.bottom]
      const jumps = still || reduced.matches
      if (jumps) {
        for (const s of springs) {
          s.x = s.to
          s.v = 0
        }
        if (open[i]) tile.settled = true
      }
      const turned = springs.some((s) => s.x !== s.to || s.v !== 0)
      // Before the next paint: an opening panel starts from the height it has, not from its own.
      write(host, tile)
      if (turned || jumps) own.add(host)
      moving ||= turned
    })
    follow(hosts, own, placed)
    if (moving) frames.run()
  }

  aim(true)
  // What is open is written on the items and panels (data-open).
  const observer = new MutationObserver((records) => {
    if (records.some((record) => record.type === "attributes" || [...record.addedNodes, ...record.removedNodes].some((node) => node instanceof HTMLElement && node.matches(`${TILES},[data-slot="${PARTS.panel}"]`)))) aim(false)
  })
  observer.observe(root, { subtree: true, childList: true, attributes: true, attributeFilter: ["data-open"] })
  return () => {
    observer.disconnect()
    frames.stop()
  }
}

// ── The controller ──

export default class extends Controller {
  static targets = ["control"]

  static values = {
    // pills (each opens into a card) or tiles (a block that parts).
    variant: { type: String, default: "pills" },
    // Tiles: the height goes a little past its size before it settles.
    bounce: { type: Boolean, default: true }
  }

  /** The items, in order, as the step buttons find them: their value, and whether they can open. */
  #entries = []
  #unbind = null

  connect() {
    const scope = scopeOf(this)
    scope.defer(() => this.#unbind?.())
    scope.listen(this.element, "turbo:morph-element", () => this.#bind())
    if (this.variantValue !== "tiles") scope.listen(this.element, "keydown", (event) => this.#keydown(event))
    loadGlass()
    this.#bind()
  }

  disconnect() {
    teardown(this)
    this.#unbind = null
  }

  /** Opens the item above the open one, without closing the card. */
  previous(event) {
    this.#step(event, -1)
  }

  /** Opens the item below the open one, without closing the card. */
  next(event) {
    this.#step(event, 1)
  }

  /** Closes the open card; focus returns to its pill. */
  close(event) {
    // (A button pressed with the pointer may not take focus: from here it goes back to the pill.)
    event.currentTarget.focus({ preventScroll: true })
    this.#closeAll()
  }

  #bind() {
    this.#unbind?.()
    const list = this.element.querySelector(':scope > [data-slot="accordion"]')
    if (!list) return
    if (this.variantValue === "tiles") {
      this.#unbind = bindTiles(list, () => this.#feel())
      return
    }
    // A card takes focus as it opens.
    for (const panel of list.querySelectorAll(`:scope > ${TILES} > [data-slot="${PARTS.panel}"]`)) {
      if (panel.getAttribute("tabindex") !== "-1") panel.setAttribute("tabindex", "-1")
    }
    this.#unbind = bindPills(this.element, (entries) => (this.#entries = entries), () => this.#quick(), () => this.#reflect())
  }

  /** The tempo: the nearest data-liquid-glass-tempo, this accordion's own or the page's. */
  #quick() {
    return this.element.closest("[data-liquid-glass-tempo]")?.dataset.liquidGlassTempo === "quick"
  }

  /** The tiles' spring, read on every frame: a change of tempo or bounce takes effect at once. */
  #feel() {
    const bounce = this.bounceValue
    return this.#quick() ? { k: TILES_QUICK.stiffness, c: bounce ? TILES_QUICK.bounce : TILES_QUICK.flat } : { k: STIFFNESS, c: bounce ? DAMPING.bounce : DAMPING.flat }
  }

  /** This accordion's pills. */
  #items() {
    const list = this.element.querySelector(':scope > [data-slot="accordion"]')
    return list ? [...list.children].filter((el) => el.hasAttribute("data-liquid-glass-accordion-item")) : []
  }

  /** The values of the open items. */
  #open() {
    return this.#items().filter((item) => item.hasAttribute("data-open")).map((item) => item.getAttribute("data-liquid-glass-accordion-item"))
  }

  /** The item `offset` away from the open one that can open, if there is one. */
  #next(open, offset) {
    const entries = this.#entries
    let i = entries.findIndex((entry) => open.includes(entry.value))
    if (i === -1) return undefined
    do {
      i += offset
    } while (entries[i]?.disabled)
    return entries[i]
  }

  /** Opens only the item `offset` away, through Poetry's triggers: the one to open first, then the others close. */
  #step(event, offset) {
    if (event.currentTarget.getAttribute("aria-disabled") === "true") return
    const to = this.#next(this.#open(), offset)
    if (!to) return
    const items = this.#items()
    const target = items.find((item) => item.getAttribute("data-liquid-glass-accordion-item") === to.value)
    if (target && !target.hasAttribute("data-open")) this.#trigger(target)?.click()
    for (const item of items) if (item !== target && item.hasAttribute("data-open")) this.#trigger(item)?.click()
  }

  /** Closes every open item it can. Returns whether one closed. */
  #closeAll() {
    const open = this.#items().filter((item) => item.hasAttribute("data-open"))
    for (const item of open) this.#trigger(item)?.click()
    return open.some((item) => !item.hasAttribute("data-open"))
  }

  #trigger(item) {
    return item.querySelector(':scope > [data-slot="accordion-header"] > [data-slot="accordion-trigger"]')
  }

  // Escape hands the open card back to its pill. (Focus follows: see bindPills.)
  #keydown(event) {
    if (event.key !== "Escape" || event.defaultPrevented || !this.#open().length) return
    if (this.#closeAll()) event.preventDefault()
  }

  /** The step and close buttons: shown and reachable while a card is open; Previous and Next aria-disabled at either end. */
  #reflect() {
    const open = this.#open()
    const shown = open.length > 0
    for (const button of this.controlTargets) {
      const span = button.closest('[data-slot="liquid-glass-accordion-control"]')
      if (span && span.hasAttribute("data-shown") !== shown) span.toggleAttribute("data-shown", shown)
      if (button.inert === shown) button.inert = !shown
      const kind = button.dataset.liquidGlassAccordionControl
      if (kind !== "previous" && kind !== "next") continue
      const end = !this.#next(open, kind === "previous" ? -1 : 1)
      if ((button.getAttribute("aria-disabled") === "true") !== end) {
        if (end) button.setAttribute("aria-disabled", "true")
        else button.removeAttribute("aria-disabled")
      }
    }
  }
}
