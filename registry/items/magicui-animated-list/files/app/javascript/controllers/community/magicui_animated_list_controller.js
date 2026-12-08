// Items put in the list after the page has loaded arrive as the original's
// do: one at a time, a delay apart, each springing in from nothing at its
// top while the items below slide down to make room. A Turbo Stream (or a
// morph) that adds an element to the list has it hidden at once; its turn
// comes delay: milliseconds after the last item's (the server's items
// included, whose turns the stylesheet keeps), and then it grows in on the
// original's spring. A stream that removes an item lets it shrink away
// while the rest slide up, then removes it. An element that takes the place
// of one with its id (a replace stream, a prepend of an id already there,
// a morph moving an item) is no arrival and shows as it is. Reduced motion
// applies every change at once.
//
// Adapted from Magic UI's animated-list (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { useMutation } from "@poetry/controllers/behaviors/mutation"
import { useTimeout } from "@poetry/controllers/behaviors/interval"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { prefersReducedMotion } from "@poetry/motion/policy"

// The original's spring (stiffness 350, damping 40, mass 1), sampled every
// 20 ms over the 500 ms it takes to settle, as the stylesheet's keyframe.
const SPRING = "linear(0, 0.054, 0.168, 0.299, 0.424, 0.536, 0.63, 0.707, 0.77, 0.82, 0.86, 0.891, 0.915, 0.934, 0.949, 0.961, 0.97, 0.976, 0.982, 0.986, 0.989, 0.992, 0.994, 0.995, 0.996, 1)"
const SETTLE = 500
const ENTER = "community-magicui-animated-list-enter"

export default class extends Controller {
  static values = {
    // Milliseconds between one item's arrival and the next.
    delay: { type: Number, default: 1000 }
  }

  connect() {
    const scope = scopeOf(this)
    // Each item waiting for its turn, with the display it had.
    this.waiting = new Map()
    this.next = this.#lastServerTurn()
    useMutation(this, this.element, (records) => this.#arrive(records), { childList: true })
    scope.listen(document, "turbo:before-stream-render", (event) => this.#leaveFirst(event))
    useBeforeCache(this, () => this.#showAll())
    scope.defer(() => this.#showAll({ cancel: false }))
  }

  disconnect() {
    teardown(this)
  }

  // When the last of the server's items has its turn: the stylesheet's
  // keyframe still holding one back, or now.
  #lastServerTurn() {
    let last = performance.now()
    for (const item of this.element.children) {
      for (const animation of item.getAnimations()) {
        if (animation.animationName !== ENTER) continue
        const { delay } = animation.effect.getTiming()
        last = Math.max(last, performance.now() + delay - (animation.currentTime ?? 0))
      }
    }
    return last
  }

  // The elements a change put in the list that were not in it before, held
  // back in the order they read from the bottom, as the list reads newest
  // first.
  #arrive(records) {
    const removed = new Set()
    const removedIds = new Set()
    for (const record of records) {
      for (const node of record.removedNodes) {
        if (node.nodeType !== Node.ELEMENT_NODE) continue
        removed.add(node)
        if (node.id) removedIds.add(node.id)
        if (!node.isConnected) this.#forget(node)
      }
    }
    if (prefersReducedMotion()) return

    const added = []
    for (const record of records) {
      for (const node of record.addedNodes) {
        if (node.nodeType !== Node.ELEMENT_NODE || node.parentElement !== this.element) continue
        if (removed.has(node) || (node.id && removedIds.has(node.id)) || this.waiting.has(node)) continue
        added.push(node)
      }
    }
    added.sort((a, b) => (a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING ? 1 : -1))
    for (const item of added) this.#hold(item)
  }

  // Hides a new item until its turn: a delay after the last turn, or after
  // now when the list has none waiting.
  #hold(item) {
    const at = Math.max(performance.now(), this.next) + this.delayValue
    this.next = at
    const display = item.style.display
    item.style.display = "none"
    const cancel = useTimeout(this, () => this.#reveal(item), at - performance.now())
    this.waiting.set(item, { display, cancel })
  }

  // Shows a held item and springs it in from nothing at its top while its
  // room opens, pushing the items below down.
  #reveal(item) {
    const held = this.waiting.get(item)
    if (!held) return
    this.waiting.delete(item)
    item.style.display = held.display
    if (prefersReducedMotion() || !item.isConnected) return

    const [shown, collapsed] = this.#states(item)
    item.animate([ collapsed, shown ], { duration: SETTLE, easing: SPRING })
  }

  // A stream about to remove items of this list: each shrinks away to its
  // top as the rest slide up into its place, and then the stream runs.
  #leaveFirst(event) {
    const stream = event.target
    if (stream.action !== "remove" || prefersReducedMotion()) return
    const items = (stream.targetElements ?? []).filter((item) => item.parentElement === this.element && !this.waiting.has(item))
    if (!items.length) return

    const render = event.detail.render
    event.detail.render = async (element) => {
      await Promise.all(items.map((item) => {
        const [shown, collapsed] = this.#states(item)
        return item.animate([ shown, collapsed ], { duration: SETTLE, easing: SPRING, fill: "forwards" }).finished.catch(() => {})
      }))
      await render(element)
    }
  }

  // An item at rest, and gone: scaled to nothing at its top, faded, its
  // room (its height and the gap below it) given back to the items below.
  #states(item) {
    const rest = getComputedStyle(item).marginBottom
    const gap = item.nextElementSibling ? parseFloat(getComputedStyle(this.element).rowGap) || 0 : 0
    const room = item.getBoundingClientRect().height + gap
    const origin = "50% 0"
    return [
      { opacity: 1, scale: 1, marginBottom: rest, transformOrigin: origin },
      { opacity: 0, scale: 0, marginBottom: `calc(${rest} - ${room}px)`, transformOrigin: origin }
    ]
  }

  #forget(item) {
    const held = this.waiting.get(item)
    if (!held) return
    this.waiting.delete(item)
    held.cancel()
  }

  // Every waiting item shown as it is: before Turbo caches the page, which
  // shows the finished list, and at teardown (whose own clear stops the
  // timers, so they are not cancelled twice).
  #showAll({ cancel = true } = {}) {
    for (const [item, held] of this.waiting) {
      if (cancel) held.cancel()
      item.style.display = held.display
    }
    this.waiting.clear()
  }
}
