// Liquid glass toast: Poetry's toaster as a stack of glass toasts. Poetry's toaster and toast own
// the behaviour (the region and its hotkey, the visible limit and its queue, each toast's timer,
// the announcements, Escape and the close button); this controller owns what is glass and what
// moves.
//
// Every Poetry toast that lands in the toaster (rendered in it, stamped from a <template>, or
// appended by a Turbo Stream) is made a glass host as it lands: it takes the core's controller
// with the glass values the server wrote (the glass value) and the canvas the glass is drawn in.
// The stack is laid out from custom properties written here (each toast's place, own height and
// the height of those in front of it; the stack's count, front height and height), which the
// item's stylesheet mixes by --liquid-glass-toast-open into a pile (each toast behind the newest
// as tall as it, 5% smaller and 10 px lower) or a list (each under the one before it, below the
// header), so the stack opens and closes as one transition. A toast on its way out keeps the
// place it had.
//
// A toast that arrives comes up out of nothing on a spring (CSS runs it, from the custom
// properties written here). With motion and WebGL2, the page leans in towards the place it is
// about to stand first (the core's gatherPage), and the toast waits until the lean is half way.
// A press on the pile (on a toast, not on its buttons, not at the end of a drag), or the
// keyboard's focus coming into it, opens the list; Show less folds it, Clear dismisses every
// toast, and a list left with one toast folds by itself. The clear button opens from its cross
// into its word while the pointer or the keyboard's focus is on it, and Show less folds into its
// arrow: both faces are measured here and the stylesheet runs the change. The header's frost is
// layers of backdrop blur, written here because they depend on the blur and on where the screen
// ends. A toast is swiped away towards the edge the stack stands on or the end it is aligned to.
// While the pointer or focus is anywhere in the stack, every toast's timer is held. While
// anything in the stack moves, the glass follows it (the core's followGlass).
//
// Ported from glass-toast.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: GlassToaster, GlassToast and ToastHead.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const LAYER = "controllers/community/liquid_glass_liquid_glass/glass_layer"
const GATHER = "controllers/community/liquid_glass_liquid_glass/glass_gather"
const TOAST = '[data-slot="toast"]'
const TOAST_CONTROLLER = "poetry--core--toast"
const PRESSABLE = "button, a, input, textarea, select"
// A toast comes up once the page has leant in half way (wait, a share of the lean's time), from
// 80% of its size on the spring a dialog's pane rises on, while the page softens around the
// place in a ring 40 px wide.
const ARRIVE = { wait: 0.5, from: 0.8, mass: 1, stiffness: 256, damping: 19.2, haze: 40 }
// How long after a toast is shown the page begins to lean in (ms): a toast only passing through has gone by then.
const LEAD = 48
// The header's row, and the room it takes with the gap under it (px).
const HEAD = 54
// The header's frost: how far it reaches past the row's sides, how it grows from nothing at its
// edges, how many layers it is and how blurred it is at most, as a share of the toasts' blur.
const HAZE = { x: 40, rampX: 143, rampTop: 120, rampBottom: 0, layers: 4, peak: 2 }
// A swipe begins after 6 px and dismisses past 45 px, or faster than 0.11 px a millisecond.
const SWIPE = { start: 6, distance: 45, speed: 0.11 }

/** A spring from 0 to 1 as a CSS linear() easing and the time it is sampled over (s), in 24 steps. */
function springEasing({ mass, stiffness, damping }) {
  const omega = Math.sqrt(Math.max(1, stiffness) / Math.max(0.05, mass))
  const zeta = Math.max(0.05, damping / (2 * Math.sqrt(Math.max(1, stiffness) * Math.max(0.05, mass))))
  const time = Math.min(3, Math.max(0.15, Math.log(500) / (Math.min(zeta, 1) * omega)))
  const at = (t) => {
    if (zeta < 1) {
      const wd = omega * Math.sqrt(1 - zeta * zeta)
      return 1 - Math.exp(-zeta * omega * t) * (Math.cos(wd * t) + ((zeta * omega) / wd) * Math.sin(wd * t))
    }
    return 1 - Math.exp(-omega * t) * (1 + omega * t)
  }
  const steps = 24
  const points = Array.from({ length: steps + 1 }, (_, i) => (i === steps ? 1 : Number(at((time * i) / steps).toFixed(3))))
  return { time, easing: `linear(${points.join(",")})` }
}

const SPRING = springEasing(ARRIVE)

/** The frost's layers for the toasts' blur of `blur` px, cut by `cut` px at the sides: how blurred each is, and its mask. */
function hazeLayers(blur, cut) {
  const n = Math.max(1, Math.round(HAZE.layers))
  const squares = (n * (n + 1) * (2 * n + 1)) / 6
  const most = Math.max(0, blur * HAZE.peak)
  return Array.from({ length: n }, (_, i) => {
    const at = (length, step, less = 0) => `${((Math.max(0, length) * step) / n - less).toFixed(1)}px`
    const across = `linear-gradient(to right, transparent ${at(HAZE.rampX, i, cut.left)}, #000 ${at(HAZE.rampX, i + 1, cut.left)}, #000 calc(100% - ${at(HAZE.rampX, i + 1, cut.right)}), transparent calc(100% - ${at(HAZE.rampX, i, cut.right)}))`
    const down = `linear-gradient(to bottom, transparent ${at(HAZE.rampTop, i)}, #000 ${at(HAZE.rampTop, i + 1)}, #000 calc(100% - ${at(HAZE.rampBottom, i + 1)}), transparent calc(100% - ${at(HAZE.rampBottom, i)}))`
    return { blur: `blur(${((most * (i + 1)) / Math.sqrt(squares)).toFixed(2)}px)`, mask: `${across}, ${down}` }
  })
}

export default class extends Controller {
  static targets = ["head", "haze", "layer", "reveal", "less", "clear"]

  static values = {
    // The attributes a toast takes as it lands ({ host, canvas }): the core's glass, as the server wrote it.
    glass: Object,
    // The page leans in towards a toast as it arrives.
    gather: { type: Boolean, default: true },
    // The stack is always a list.
    expanded: Boolean,
    // How far the stack keeps from the edges of the screen, in px.
    offset: { type: Number, default: 16 },
    // The toasts' tint (0 to 1) and frost (px): the look before the glass draws, and the header's frost.
    tint: { type: Number, default: 0.6 },
    blur: { type: Number, default: 10.25 }
  }

  #listed = false
  #count = 0
  #staying = 0
  #holds = new Set()
  #timers = new Set()
  #down = null
  #swipe = null
  #gather = null
  #follow = null
  #frame = 0

  connect() {
    const scope = scopeOf(this)
    scope.defer(() => {
      for (const timer of this.#timers) clearTimeout(timer)
      this.#timers.clear()
      cancelAnimationFrame(this.#frame)
      this.#frame = 0
    })
    this.#look()
    const added = new MutationObserver((records) => this.#added(records))
    added.observe(this.element, { childList: true })
    const changed = new MutationObserver((records) => this.#changed(records))
    changed.observe(this.element, { attributes: true, subtree: true, attributeFilter: ["data-ending-style", "hidden"] })
    scope.defer(() => {
      added.disconnect()
      changed.disconnect()
    })
    scope.listen(window, "resize", () => this.#schedule())
    scope.listen(this.element, "transitionrun", () => this.#follow?.(this.element))
    document.fonts?.ready.then(() => this.element.isConnected && this.#schedule())
    for (const toast of this.#toasts()) this.#dress(toast)
    this.#layout()
    this.#measure()
    this.#haze()
    if (typeof WebGL2RenderingContext === "undefined") return
    import(LAYER)
      .then(({ followGlass }) => { this.#follow = followGlass })
      .catch(() => {})
    if (this.gatherValue) {
      import(GATHER)
        .then((gather) => { this.#gather = gather })
        .catch(() => {})
    }
  }

  disconnect() {
    teardown(this)
  }

  // --- actions ---

  /** A press goes down: where (a press that ends far from it is a drag), and perhaps the start of a swipe. */
  down(event) {
    this.#down = { x: event.clientX, y: event.clientY }
    if (event.button !== 0 || !(event.target instanceof Element) || event.target.closest(PRESSABLE)) return
    const toast = event.target.closest(TOAST)
    if (!toast || toast.hasAttribute("data-ending-style")) return
    this.#swipe = { toast, id: event.pointerId, x: event.clientX, y: event.clientY, at: performance.now(), moved: false, dx: 0, dy: 0 }
    this.#follow?.(this.element)
  }

  /** The pointer that went down on a toast moves it, towards the ways it may leave. */
  drag(event) {
    const swipe = this.#swipe
    if (!swipe || event.pointerId !== swipe.id) return
    const dx = event.clientX - swipe.x
    const dy = event.clientY - swipe.y
    if (!swipe.moved) {
      if (Math.hypot(dx, dy) < SWIPE.start) return
      swipe.moved = true
      swipe.toast.setAttribute("data-swiping", "")
      try {
        swipe.toast.setPointerCapture(event.pointerId)
      } catch {
        // (A pointer that has already gone cannot be captured.)
      }
    }
    const ways = this.#ways()
    swipe.dx = (dx > 0 ? ways.right : ways.left) ? dx : 0
    swipe.dy = (dy > 0 ? ways.down : ways.up) ? dy : 0
    swipe.toast.style.setProperty("--liquid-glass-toast-swipe-x", `${swipe.dx}px`)
    swipe.toast.style.setProperty("--liquid-glass-toast-swipe-y", `${swipe.dy}px`)
    this.#follow?.(this.element)
  }

  /** The pointer lets go: a swipe far or fast enough dismisses the toast that way, any other goes back. */
  lift(event) {
    const swipe = this.#swipe
    if (!swipe || event.pointerId !== swipe.id) return
    this.#swipe = null
    if (!swipe.moved) return
    const { toast } = swipe
    const time = Math.max(1, performance.now() - swipe.at)
    const way = [
      ["right", swipe.dx], ["left", -swipe.dx], ["down", swipe.dy], ["up", -swipe.dy]
    ].sort((a, b) => b[1] - a[1])[0]
    toast.removeAttribute("data-swiping")
    if (event.type === "pointerup" && way[1] > SWIPE.start && (way[1] >= SWIPE.distance || way[1] / time >= SWIPE.speed)) {
      toast.setAttribute("data-swipe-direction", way[0])
      this.#controllerOf(toast)?.dismiss("swipe")
    } else {
      toast.style.removeProperty("--liquid-glass-toast-swipe-x")
      toast.style.removeProperty("--liquid-glass-toast-swipe-y")
    }
  }

  /** A press on the pile opens it: on a toast, not on one of its buttons, and not at the end of a drag. */
  press(event) {
    if (this.#open() || this.#count < 2) return
    if (!(event.target instanceof Element) || !event.target.closest(TOAST) || event.target.closest(PRESSABLE)) return
    if (this.#down && Math.hypot(event.clientX - this.#down.x, event.clientY - this.#down.y) > SWIPE.start) return
    this.#listed = true
    this.#render()
  }

  /** The pointer or focus comes into the stack: every timer waits. Focus from the keyboard opens the pile. */
  hold(event) {
    const reason = event.type === "focusin" ? "focus" : "pointer"
    if (!this.#holds.has(reason)) {
      this.#holds.add(reason)
      for (const toast of this.#toasts()) this.#controllerOf(toast)?.pause(`liquid-glass-toast-${reason}`)
    }
    if (reason === "focus" && !this.#open() && this.#count > 1 && event.target.matches?.(":focus-visible")) {
      this.#listed = true
      this.#render()
    }
  }

  /** The pointer or focus leaves the stack: the timers run again. */
  release(event) {
    const reason = event.type === "focusout" ? "focus" : "pointer"
    if (reason === "focus" && event.relatedTarget instanceof Node && this.element.contains(event.relatedTarget)) return
    if (!this.#holds.delete(reason)) return
    for (const toast of this.#toasts()) this.#controllerOf(toast)?.resume(`liquid-glass-toast-${reason}`)
  }

  /** A toast's own controller has connected: it waits too while the stack holds the timers. */
  arrived(event) {
    const controller = event.target instanceof Element ? this.#controllerOf(event.target) : null
    for (const reason of this.#holds) controller?.pause(`liquid-glass-toast-${reason}`)
  }

  /** Show less: the list folds back into the pile. */
  less() {
    this.#listed = false
    this.#render()
  }

  /** Clear: every toast goes. The list stays a list while they go, and folds once they have. */
  clear() {
    for (const toast of this.#toasts()) {
      if (!toast.hidden && !toast.hasAttribute("data-ending-style")) this.#controllerOf(toast)?.dismiss("manual")
    }
  }

  /** The clear button is reached for (the pointer, or the keyboard's focus): it opens into its word. */
  reach(event) {
    if (event.type === "focus" && !event.target.matches?.(":focus-visible")) return
    this.headTarget.toggleAttribute("data-reaching", true)
  }

  /** It is let go: back to its cross. */
  unreach() {
    this.headTarget.toggleAttribute("data-reaching", false)
  }

  // --- internals ---

  /** The options the stylesheet reads from custom properties: the edge, the tint and the frost. */
  #look() {
    this.#set(this.element, "--liquid-glass-toast-edge", `${Math.max(0, this.offsetValue)}px`)
    this.#set(this.element, "--liquid-glass-toast-tint", `${Math.min(1, Math.max(0, this.tintValue)) * 100}%`)
    this.#set(this.element, "--liquid-glass-toast-blur", `${Math.max(0, this.blurValue)}px`)
  }

  /** Toasts added to the toaster: each is made glass, and one that is shown arrives. */
  #added(records) {
    const arrived = []
    for (const record of records) {
      for (const node of record.addedNodes) {
        if (!(node instanceof Element) || !node.matches(TOAST)) continue
        this.#dress(node)
        if (!node.hidden) arrived.push(node)
      }
    }
    for (const toast of arrived) this.#arrive(toast)
    this.#layout()
    for (const toast of arrived) this.#meet(toast)
  }

  /** A toast begins to leave, or the toaster queues or shows one: the stack is laid out again. */
  #changed(records) {
    let relevant = false
    for (const record of records) {
      const toast = record.target
      if (!(toast instanceof Element) || !toast.matches(TOAST) || toast.parentElement !== this.element) continue
      relevant = true
      // A toast on its way out keeps the stack it stood in (at the bottom it stands on the toasts after it).
      if (record.attributeName === "data-ending-style" && toast.hasAttribute("data-ending-style")) {
        for (const name of ["--liquid-glass-toast-count", "--liquid-glass-toast-stack-height"]) {
          toast.style.setProperty(name, this.element.style.getPropertyValue(name))
        }
        if (this.#swipe?.toast === toast) this.#swipe = null
      }
    }
    if (relevant) this.#layout()
  }

  /** Lays the stack out again on the next frame (a new size of the window, fonts that loaded). */
  #schedule() {
    if (this.#frame) return
    this.#frame = requestAnimationFrame(() => {
      this.#frame = 0
      this.#layout()
      this.#measure()
      this.#haze()
    })
  }

  /** The toaster's toasts, in the order they came (the newest last). */
  #toasts() {
    return Array.from(this.element.children).filter((child) => child.matches(TOAST))
  }

  /** Makes a toast a glass host: the core's controller and values, and its canvas first inside it. */
  #dress(toast) {
    if (toast.hasAttribute("data-liquid-glass-host")) return
    const { host = {}, canvas = {} } = this.glassValue
    const surface = document.createElement("canvas")
    for (const [name, value] of Object.entries(canvas)) surface.setAttribute(name, value)
    toast.prepend(surface)
    for (const [name, value] of Object.entries(host)) {
      if (name !== "data-controller") toast.setAttribute(name, value)
    }
    const controllers = (toast.getAttribute("data-controller") || "").split(/\s+/).filter(Boolean)
    if (host["data-controller"] && !controllers.includes(host["data-controller"])) {
      toast.setAttribute("data-controller", [...controllers, host["data-controller"]].join(" "))
    }
  }

  /**
   * A toast that is shown comes up: from nothing for a frame, then on its spring, after the page
   * has leant in half way when it does (this decides now whether it will).
   */
  #arrive(toast) {
    const met = this.gatherValue && !!this.#gather?.canGather()
    const wait = met ? LEAD + Math.round(this.#gather.GATHER.in * ARRIVE.wait) : 0
    toast.toggleAttribute("data-liquid-glass-toast-met", met)
    toast.style.setProperty("--liquid-glass-toast-wait", `${wait}ms`)
    toast.style.setProperty("--liquid-glass-toast-from", String(ARRIVE.from))
    toast.style.setProperty("--liquid-glass-toast-time", `${SPRING.time.toFixed(3)}s`)
    toast.style.setProperty("--liquid-glass-toast-spring", SPRING.easing)
    toast.setAttribute("data-starting-style", "")
    toast.setAttribute("data-arriving", "")
    // Two frames: the first paints it from nothing, the second lets it come.
    requestAnimationFrame(() => requestAnimationFrame(() => toast.removeAttribute("data-starting-style")))
    this.#later(() => toast.removeAttribute("data-arriving"), wait + SPRING.time * 1000 + 50)
  }

  /** The newest toast is met by the page, which leans in towards the middle of where it will stand. */
  #meet(toast) {
    if (!toast.hasAttribute("data-liquid-glass-toast-met") || !toast.hasAttribute("data-front")) return
    this.#later(() => {
      if (!this.#gather || !toast.isConnected || toast.hasAttribute("data-ending-style")) return
      const box = this.element.getBoundingClientRect()
      const height = toast.offsetHeight
      const behind = Math.max(0, this.#staying - 1)
      // At the bottom the newest stands on the toasts behind it: under the list's header, 10 px over each in a pile.
      const y = this.element.dataset.side !== "bottom"
        ? box.top + height / 2
        : this.#open() ? box.top + HEAD + height / 2 : box.bottom - behind * 10 - height / 2
      this.#gather.gatherPage({ x: box.left + box.width / 2, y }, { skip: (element) => element === this.element, haze: ARRIVE.haze })
    }, LEAD)
  }

  /**
   * The stack's measures: each toast that stays, newest first, takes its place, its own height
   * and the height of the toasts in front of it; the newest is the front one. A toast on its way
   * out is left with the place it had.
   */
  #layout() {
    const shown = this.#toasts().filter((toast) => !toast.hidden)
    const staying = shown.filter((toast) => !toast.hasAttribute("data-ending-style")).reverse()
    const heights = staying.map((toast) => this.#natural(toast))
    let offset = 0
    staying.forEach((toast, index) => {
      this.#set(toast, "--liquid-glass-toast-index", String(index))
      this.#set(toast, "--liquid-glass-toast-offset", `${offset}px`)
      this.#set(toast, "--liquid-glass-toast-height", `${heights[index]}px`)
      if (toast.hasAttribute("data-front") !== (index === 0)) toast.toggleAttribute("data-front", index === 0)
      offset += heights[index]
    })
    this.#set(this.element, "--liquid-glass-toast-front-height", `${heights[0] ?? 0}px`)
    this.#set(this.element, "--liquid-glass-toast-stack-height", `${offset}px`)
    this.#set(this.element, "--liquid-glass-toast-count", String(Math.max(1, staying.length)))
    this.#count = shown.length
    this.#staying = staying.length
    this.#render()
  }

  /** How tall a toast is by its content: its tallest part in the row, its padding and its border. */
  #natural(toast) {
    const style = getComputedStyle(toast)
    let tallest = 0
    for (const child of toast.children) {
      const own = getComputedStyle(child)
      if (own.position === "absolute" || own.position === "fixed" || own.display === "none") continue
      tallest = Math.max(tallest, (parseFloat(own.height) || 0) + parseFloat(own.marginTop) + parseFloat(own.marginBottom))
    }
    return tallest + parseFloat(style.paddingTop) + parseFloat(style.paddingBottom) +
      parseFloat(style.borderTopWidth) + parseFloat(style.borderBottomWidth)
  }

  /** A pile or a list, and the header: shown only over a list of two toasts or more that stay. */
  #render() {
    if (this.#count < 2) this.#listed = false
    const open = this.#open()
    const head = open && this.#count > 1
    const shown = head && this.#staying > 1
    this.#toggle(this.element, "data-listed", open)
    this.#toggle(this.element, "data-headed", head)
    if (!this.hasHeadTarget) return
    this.#toggle(this.headTarget, "data-shown", shown)
    if (this.headTarget.inert === shown) this.headTarget.inert = !shown
    if (!shown) this.#toggle(this.headTarget, "data-reaching", false)
  }

  #open() {
    return this.expandedValue || (this.#listed && this.#count > 1)
  }

  /** Each header button's two faces, measured: the stylesheet opens it from one to the other. */
  #measure() {
    for (const reveal of this.revealTargets) {
      const word = reveal.querySelector('[data-slot="liquid-glass-toast-word-text"]')
      const mark = reveal.querySelector('[data-slot="liquid-glass-toast-mark"]')
      const button = reveal.closest("[data-liquid-glass-host]")
      if (!word || !mark || !button) continue
      const wide = parseFloat(getComputedStyle(word).width)
      const narrow = parseFloat(getComputedStyle(mark).width)
      if (!(wide > 0 && narrow > 0)) continue
      this.#set(button, "--liquid-glass-toast-word", `${wide}px`)
      this.#set(button, "--liquid-glass-toast-mark", `${narrow}px`)
      this.#toggle(button, "data-liquid-glass-toast-measured", true)
    }
  }

  /** The header's frost: its layers' blur and masks, cut where the screen ends. */
  #haze() {
    if (!this.hasHeadTarget || !this.hasHazeTarget) return
    const box = this.headTarget.getBoundingClientRect()
    const left = Math.max(0, Math.ceil(HAZE.x - box.left))
    const right = Math.max(0, Math.ceil(HAZE.x - (document.documentElement.clientWidth - box.right)))
    this.hazeTarget.style.setProperty("left", `${left - HAZE.x}px`)
    this.hazeTarget.style.setProperty("right", `${right - HAZE.x}px`)
    hazeLayers(Math.max(0, this.blurValue), { left, right }).forEach((layer, index) => {
      const element = this.layerTargets[index]
      if (!element) return
      element.style.setProperty("-webkit-backdrop-filter", layer.blur)
      element.style.setProperty("backdrop-filter", layer.blur)
      element.style.setProperty("-webkit-mask-image", layer.mask)
      element.style.setProperty("mask-image", layer.mask)
      element.style.setProperty("-webkit-mask-composite", "source-in")
      element.style.setProperty("mask-composite", "intersect")
    })
  }

  /** Where a toast may be swiped to: the edge the stack stands on, and the end it is aligned to. */
  #ways() {
    const { side, align } = this.element.dataset
    return { up: side !== "bottom", down: side === "bottom", right: align === "end", left: align === "start" }
  }

  #controllerOf(toast) {
    return this.application.getControllerForElementAndIdentifier(toast, TOAST_CONTROLLER)
  }

  #later(callback, wait) {
    const timer = setTimeout(() => {
      this.#timers.delete(timer)
      callback()
    }, wait)
    this.#timers.add(timer)
  }

  /** Writes a custom property only when it changes. */
  #set(element, name, value) {
    if (element.style.getPropertyValue(name) !== value) element.style.setProperty(name, value)
  }

  #toggle(element, name, on) {
    if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }
}
