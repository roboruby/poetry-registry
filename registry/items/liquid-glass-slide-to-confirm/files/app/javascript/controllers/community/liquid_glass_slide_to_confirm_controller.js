// Liquid glass slide to confirm: a slide-to-confirm track whose thumb is a liquid glass lens. Drag
// the thumb to the end to run one deliberate action; let go early and it springs back.
//
//   idle      ( › )  Slide to send $240       the thumb rests as frosted white glass; the label is
//                                             dim and a band of light keeps crossing it, at rest
//                                             and under the glass alike (shimmer)
//   drag      ███═( › )  to send $240         clear glass: it bends the fill and the label it
//                                             passes and stretches with its speed; its icon takes
//                                             the fill's text colour; the fill trails it on a
//                                             bridge that thins as they pull apart, and the track
//                                             swells round it like a membrane. The end confirms
//                                             as the thumb reaches it, finger still down; against
//                                             the start the wall gives a little
//   pending              Sending ((◌))        the track draws in to a ring round the thumb; the
//                                             chevron gives way to a spinner
//   success                 Sent  ( ✓ )       the glass takes the fill's colour and the chevron's
//                                             stroke bends into a check. It stays confirmed,
//                                             unless reset-after is set: then the track opens
//                                             first, the label leaving with its edge, and the
//                                             thumb flies home after it, squashing a little as it
//                                             lands against the start
//
// Keyboard: the arrows move the thumb in tenths, Page Up and Page Down in quarters, End confirms,
// Home returns it, and holding Space or Enter glides it to the end.
//
// Reaching the end dispatches community--liquid-glass-slide-to-confirm:confirm. A listener that
// passes a promise to event.detail.waitUntil keeps the slide pending (the spinner and the pending
// label) until it settles: fulfilled, it succeeds; rejected, the thumb springs back, the error
// label replaces the instruction until the next slide and :error is dispatched with the reason.
// With no promise it succeeds at once.
//
// With pull-page the page leans in as the thumb is pulled and goes back with it when it is let go
// early: the core's pullPage (glass_sweep.js), as the original's docs have the page around the
// slide call it, so that the sweepPage a :confirm listener plays takes the page from where the
// slide left it. It is loaded only where a sweep can play (WebGL2, view transitions, motion not
// reduced), and stopped when the slide disconnects.
//
// The springs are the glass engine's (stepSpring and its SPRINGS), imported when a slide connects.
// In a browser with WebGL2 the engine also draws the thumb as glass into the slide's canvas (one
// WebGL2 context for every glass on the page), the page snapshot painting the track, the fill and
// the label beneath it. Without WebGL2, or with reduced motion (Poetry's data-motion on <html>,
// else the visitor's setting), the thumb is the plain white disc the server rendered, which follows
// the finger on the controller's own loop; with reduced motion every state shows at once. A Turbo
// morph puts the server's attributes back: the slide is bound again from the state it holds.
//
// Ported from glass-slide-to-confirm.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah
// Gürşen), https://github.com/bilalgursen/liquid-glass: GlassSlideToConfirm's effect, line for
// line, under the item's names, and its render as the controller's.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ENGINE = "controllers/community/liquid_glass_liquid_glass/engine"
const SNAPSHOT = "controllers/community/liquid_glass_liquid_glass/dom_snapshot"
const SWEEP = "controllers/community/liquid_glass_liquid_glass/glass_sweep"
const SLOT = "liquid-glass-slide-to-confirm"
/** Where the sweep after the slide may come from (pull-from); any other is the sweep's own default. */
const SIDES = ["top", "bottom", "left", "right", "center"]
/** Poetry's data-motion on <html> decides, else the visitor's setting (the engine's motionPolicy, copied). */
const motionReduced = () => {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

/**
 * The engine's module, and the page snapshot's in a browser with WebGL2 (it paints the track for
 * the glass), imported once. Null when the engine cannot load.
 */
let loading = null
const loadGlass = () =>
  (loading ??= import(ENGINE)
    .then(async (engine) => {
      const snapshot = typeof WebGL2RenderingContext === "undefined" ? null : await import(SNAPSHOT).catch(() => null)
      return { engine, drawAround: snapshot?.drawAround ?? null, drawDom: snapshot?.drawDom ?? null }
    })
    .catch((error) => {
      console.warn("Liquid glass unavailable", error)
      return null
    }))

/** The thumb is designed 80 units tall; the optics are scaled to the slider's 120-unit lens. */
const OPTION_UNITS = 80
/**
 * A flick confirms too: let go while the thumb still moves forward at least `speed` px per ms
 * (over the last `window` ms of the drag) and is past `from` of the way, and it confirms as if
 * dragged to the end. Slower, or short of `from`, it goes back home.
 */
const FLICK = { speed: 0.6, from: 0.5, window: 80 }
const OPTICS = (OPTION_UNITS * 1.35) / 120
/** The lens swells evenly while it is held or travels, so the thumb stays round. */
const SWELL = 0.12
/** Speed stretches the thumb along its travel, like a drop: up to +20 % wide, −12 % tall. */
const STRETCH_W = 0.2
const STRETCH_H = 0.12
/** The fill's tail follows the thumb about 90 ms behind and overshoots it by a hair as it lands. */
const TAIL = { omega: 17, zeta: 0.8 }
/** The bridge between the tail and the thumb pinches in by this share of their distance, up to this share of the thumb's radius. */
const NECK_SLOPE = 0.2
const NECK_PINCH = 0.74
/** The track swells round the held thumb like a membrane: a bell this share of the track's height tall… */
const BULGE = 0.043
/** …this many thumb radii wide, growing by up to this share with the thumb's speed… */
const BULGE_REACH = 1.35
const BULGE_SPEED = 0.8
/** …on an underdamped spring, so its edge wobbles once as it settles. */
const MEMBRANE = { omega: 24, zeta: 0.32 }
/** A thumb that lands past the end takes the track's end with it, by this share of its way… */
const RUBBER_TRACK = 0.78
/** …but neither end of the track ever reaches further out than this (px), however hard the pull. */
const OVERFLOW = 16
/** Pushed against the start the thumb leans into the wall: the wall gives this share of its way (up to the thumb's inset). */
const WALL_GIVE = 0.75
/**
 * Landing against the start (not pushed there by a finger) the thumb squashes instead of passing
 * the wall: narrower by this share per thumb width it pushes in, at most this share, and taller
 * by this share of that.
 */
const SQUASH_RATE = 1.15
const SQUASH = 0.2
const SQUASH_TALL = 0.6
/** The fill swells with the track, by this share of the track's bell. */
const FILL_BULGE = 0.8
/** Reaching this far (px) out from under the thumb, the fill is fully shown. */
const FILL_SHOWN = 6
/** The track's and the fill's shape at rest: their boxes are 8 px taller on both sides, to leave the swell room. */
const REST = "inset(8px 0 round 999px)"
/** Holding Space or Enter glides the thumb to the end in this many seconds. */
const HOLD_SECONDS = 0.9
/** Milliseconds between two idle nudges. */
const HINT_EVERY = 4200
/**
 * The label's shimmer: the label is dim, and a band of light reaching `spread` px per letter to
 * either side of its middle crosses it from left to right every `seconds`, from a quarter of the
 * label's width before it to a quarter past it. The lit label lies under a mask of the band's
 * shape, and the mask and the label move against each other by `reach` % of the label's width to
 * either side (the 75% in their classes, where they wait): two transforms, which need no painting.
 */
const SHIMMER = { seconds: 2, spread: 2, reach: 75 }
/** The band's width for a label of so many letters, written to the custom property its mask reads. */
const bandOf = (band, letters) => band?.style.setProperty(`--${SLOT}-band`, `${2 * SHIMMER.spread * letters}px`)
/** Once confirmed, the spinner takes the chevron's place when the track is this far drawn in. */
const SPIN_AT = 0.6
const SPIN = { omega: 18, zeta: 1 }
/** On a success the white disc dissolves into the fill's colour… */
const DISSOLVE = { omega: 40, zeta: 1 }
/** …and the chevron's three points travel to the check's. */
const MORPH = { omega: 20, zeta: 1 }
/**
 * An icon of the page's own cannot bend into the check: the two swap in place instead. The one
 * that leaves shrinks to this scale, blurs by this many px and fades, while the other comes in the
 * same way reversed, both at once and in about 0.3 s.
 */
const SWAP = { omega: 30, zeta: 1 }
const SWAP_SCALE = 0.25
const SWAP_BLUR = 4
/** Opening again, the dissolved disc stays until the track is this far drawn in, and the thumb waits at the end until it is this close to open. */
const REFORM = 0.75
const REOPEN = 0.09
/**
 * As the check appears the thumb swells and settles, as a button does under the pointer: by this
 * share of its width at most, on the button's own two springs (a kick that peaks at about 1 on each).
 */
const POP = 0.12
const POP_KICK_X = 29
const POP_KICK_Y = 18.7
/** The track counts as drawn in round the thumb from here on (0–1 of the way): a success shows only then. */
const DRAWN = 0.99
/** The track draws into the thumb, and opens out of it again, in one glide that does not rebound. */
const DRAW = { omega: 13.4, zeta: 1 }
/** Once the track is open again the thumb flies home, quicker than an early release springs back. */
const HOME = { omega: 22, zeta: 0.75 }

// The thumb's mark is one stroke of three points: a chevron at 0, a check at 1.
const CHEVRON = [9.5, 5.5, 16, 12, 9.5, 18.5]
const CHECK = [4.5, 12.75, 10.5, 18.75, 19.5, 5.25]
const markPath = (lerp, k) => {
  const p = CHEVRON.map((from, i) => +lerp(from, CHECK[i], k).toFixed(2))
  return `M${p[0]} ${p[1]}L${p[2]} ${p[3]}L${p[4]} ${p[5]}`
}

/**
 * GlassSlideToConfirm's effect: the slide of the track `root`, whose canvas is `canvas`. `live()`
 * answers what the gesture reads, always the latest: { run, threshold, hint, disabled, state,
 * fill, mirror, shimmers }. Returns `unlock` (open the track again), `wake` (a new state: start the
 * marks' springs, look at the shimmer again), `dispose` (the effect's cleanup) and `reading` (the
 * springs, for a probe).
 */
function bindSlide(root, canvas, live, { engine: kit, drawAround, drawDom }) {
  const { SPRINGS, clamp, getGlassEngine, lerp, mixRgb, motionPolicy, smooth, stepSpring, surfaceColorOf } = kit
  const ctx = canvas?.getContext("2d")
  if (!root || !canvas || !ctx) return null
  const part = (name) => root.querySelector(`[data-slot="${SLOT}-${name}"]`)
  const track = part("track")
  const bed = part("bed")
  const label = part("label")
  const fill = part("fill")
  const copy = part("copy")
  const status = part("status")
  const thumb = part("thumb")
  const disc = part("disc")
  const done = part("done")
  const mark = part("mark")
  const glyph = part("glyph")
  const spinner = part("spinner")
  const check = part("check")
  if (!track || !bed || !label || !fill || !copy || !status || !thumb || !disc || !done || !mark || !spinner || !check) return null
  // The default chevron bends into the check; an icon of the page's own fades to it instead.
  const ink = mark.querySelector(`[data-slot="${SLOT}-ink"]`)
  const checkPath = check.querySelector("path")
  // The glass draws only in a browser with WebGL2, once the page snapshot has loaded.
  let engine = typeof WebGL2RenderingContext !== "undefined" && drawDom ? getGlassEngine() : null
  const reduced = motionPolicy()

  // Geometry (CSS px): track width and height, thumb diameter and inset, the thumb's travel.
  let W = 0
  let h = 0
  let d = 0
  let pad = 0
  let travel = 1
  let color = [1, 1, 1]
  /** The fill's colour: the glass takes it on a success. */
  let fillColor = [0.2, 0.57, 1]
  let surface = [1, 1, 1]
  // The gesture. `locked`: the thumb's home is the end (the action is running or done).
  let input = "none"
  let locked = live().state !== "idle"
  let arrived = locked
  // Opening again: the track opens first, the thumb waits at the end.
  let reopening = false
  let dragGoal = 0
  let grab = 0
  /** The one pointer a drag follows (a second finger changes nothing), and where it has been lately: for a flick. */
  let finger = -1
  let trail = []
  let hold = 0
  let keyValue = 0
  let nudged = false
  /** The idle nudge has pushed the thumb, and nobody has touched it since. */
  let nudging = false
  let lensOn = false
  let valueNow = ""
  const x = { x: 0, v: 0 }
  // The fill's tail: it trails the thumb both ways. Ahead of it the thumb pulls a thinning
  // bridge; on the way back the tail is absorbed after the thumb has passed.
  const tail = { x: 0, v: 0 }
  let stretchX = 1
  let stretchY = 1
  let shown = 0
  // The membrane: how far the track is pushed outward round the held thumb (0…1 and a wobble).
  const swell = { x: 0, v: 0 }
  let margin = 8
  let rim = 8
  let shaped = false
  let fillVeil = ""
  // The thumb is flying home after the track opened again.
  let homing = false
  let bulged = false
  const press = { x: 0, v: 0 }
  const collapse = { x: locked ? 1 : 0, v: 0 }
  // The thumb's marks: the spinner's share, the disc dissolved into the fill, chevron (0) to check (1).
  const spin = { x: 0, v: 0 }
  const dissolve = { x: 0, v: 0 }
  const morph = { x: 0, v: 0 }
  const swap = { x: 0, v: 0 }
  // The swell that greets the check, wider and taller on springs of their own.
  const popX = { x: 0, v: 0 }
  const popY = { x: 0, v: 0 }
  let greeted = live().state === "success"
  let marks = ""
  // The label's shimmer: its band runs while the label shows (not once the track has drawn in,
  // nor out of view, nor with reduced motion).
  let faded = false
  let shimmering = false
  let bands = []
  const syncShimmer = () => {
    const band = part("band")
    const lit = band?.firstElementChild
    const on = !!band && !!lit && live().shimmers && view.visible && !faded && !reduced.matches
    if (on === shimmering) return
    shimmering = on
    bands.forEach((one) => one.cancel())
    bands = []
    if (!on || !band || !lit) return
    // The band and the lit label under it move against each other: the label stays where it is.
    const to = `translateX(${SHIMMER.reach}%)`
    const from = `translateX(${-SHIMMER.reach}%)`
    const timing = { duration: SHIMMER.seconds * 1000, iterations: Infinity }
    bands = [band.animate({ transform: [from, to] }, timing), lit.animate({ transform: [to, from] }, timing)]
  }
  /**
   * The band in the glass's picture of the track. The picture cannot see a mask, so the band is
   * left out of it and painted here: the lit label, cut to where the band is now, and only ahead
   * of the fill, which covers the label behind the thumb.
   *
   * The lit label itself is the same on every frame: only the band moves over it. So its picture
   * is taken once, kept (`litPicture`), and copied out for each frame before the band's shape is
   * cut from the copy. It is taken again when anything it is drawn from changes: its size, its
   * text, its colour or font, the page's language, a font that has loaded, or the colours read
   * again (a theme). On a thumb that is dragged this is one picture of the track a frame, not two.
   */
  let scratch = null
  let litPicture = null
  let litKey = ""
  const forgetLit = () => void (litKey = "")
  const paintBand = (back, origin) => {
    const band = shimmering ? part("band") : null
    const lit = band?.firstElementChild
    if (!band || !lit) return
    const at = lit.getBoundingClientRect()
    const lane = band.getBoundingClientRect()
    const wide = Math.ceil(at.width)
    const tall = Math.ceil(at.height)
    const pen = (scratch ??= document.createElement("canvas")).getContext("2d")
    const inked = (litPicture ??= document.createElement("canvas")).getContext("2d")
    if (!pen || !inked || !wide || !tall) return
    const dpr = Math.min(2, window.devicePixelRatio || 1)
    scratch.width = Math.ceil(wide * dpr)
    scratch.height = Math.ceil(tall * dpr)
    const look = getComputedStyle(lit)
    // (Its size in whole px: the box it is read from moves with the band, and its width wavers in the fourth decimal as it does.)
    const key = `${wide}|${tall}|${dpr}|${lit.textContent}|${look.color}|${look.font}|${look.letterSpacing}|${look.textTransform}|${look.direction}|${document.documentElement.lang}`
    if (key !== litKey) {
      litKey = key
      litPicture.width = scratch.width
      litPicture.height = scratch.height
      inked.setTransform(dpr, 0, 0, dpr, 0, 0)
      drawDom(inked, lit, { origin: at })
    }
    pen.drawImage(litPicture, 0, 0)
    pen.setTransform(dpr, 0, 0, dpr, 0, 0)
    const mid = lane.left + lane.width / 2 - at.left
    const half = SHIMMER.spread * (lit.textContent ?? "").length
    const light = pen.createLinearGradient(mid - half, 0, mid + half, 0)
    light.addColorStop(0, "rgba(0,0,0,0)")
    light.addColorStop(0.5, "#000")
    light.addColorStop(1, "rgba(0,0,0,0)")
    pen.globalCompositeOperation = "destination-in"
    pen.fillStyle = light
    pen.fillRect(0, 0, wide, tall)
    back.save()
    if (fillVeil !== "hidden") {
      const ahead = fill.getBoundingClientRect().right - origin.left
      back.beginPath()
      back.rect(ahead, -1e4, 2e4, 2e4)
      back.clip()
    }
    back.globalAlpha = Number(label.style.opacity || 1)
    back.drawImage(scratch, at.left - origin.left, at.top - origin.top, wide, tall)
    back.restore()
  }

  const measure = () => {
    W = root.offsetWidth
    h = root.offsetHeight
    d = thumb.offsetWidth
    pad = (h - d) / 2
    travel = Math.max(1, W - h)
    margin = Math.max(0, -bed.offsetTop)
    rim = Math.max(0, pad - fill.offsetTop)
    root.style.setProperty(`--${SLOT}-ink`, getComputedStyle(fill).color)
    copy.style.width = `${W - h}px`
    if (arrived && input === "none") x.x = tail.x = travel
    if (engine) {
      const c = engine.resolveColor(getComputedStyle(disc).backgroundColor)
      color = [c[0], c[1], c[2]]
      const f = engine.resolveColor(getComputedStyle(done).backgroundColor)
      fillColor = [f[0], f[1], f[2]]
      const page = engine.resolveColor(surfaceColorOf(root.parentElement))
      surface = [page[0], page[1], page[2]]
    }
  }

  /** Writes the springs to the DOM: thumb, fill, both labels, the retreating track. */
  const write = () => {
    const p = clamp(x.x / travel)
    const c = clamp(collapse.x)
    const off = c * travel
    const r = d / 2
    // Landing against the start the thumb squashes into the wall; a finger only leans it in.
    const push = input === "drag" ? 0 : Math.max(0, -x.x)
    const squash = Math.min(SQUASH, (SQUASH_RATE * push) / d)
    // Where the thumb sits: past the start it leans in only as far as its squashed edge stays inside the track.
    const at = Math.max(x.x, -(pad + r * squash))
    shown = at
    // The fill starts at the thumb's squashed edge, so its cap stays under the disc.
    const back = Math.min(0, shown + r * squash)
    // In the fill's own box: where the tail's cap and the thumb sit.
    const tailAt = Math.max(0, tail.x - off - back)
    const headAt = Math.max(0, shown - off - back)
    const gap = headAt - tailAt
    const shift = 12 * p
    const speed = clamp(Math.abs(x.v) / (22 * d))
    // Against the start the wall gives a little; past the end the track stretches after the thumb.
    const lead = Math.min(OVERFLOW, WALL_GIVE * Math.min(pad, Math.max(0, -at)))
    const stretch = Math.min(OVERFLOW, RUBBER_TRACK * Math.max(0, at - travel))
    stretchX = (1 + STRETCH_W * speed) * (1 - squash) * (1 + POP * popX.x)
    stretchY = (1 - STRETCH_H * speed) * (1 + SQUASH_TALL * squash) * (1 + POP * popY.x)
    disc.style.scale = Math.abs(stretchX - 1) > 0.004 || Math.abs(stretchY - 1) > 0.004 ? `${stretchX.toFixed(3)} ${stretchY.toFixed(3)}` : ""
    const fade = String(+((1 - 0.7 * p) * (1 - smooth(0, 1 / 3, c))).toFixed(3))
    // The membrane: how far the held thumb pushes the track outward, and how wide that bell is.
    const amp = Math.max(0, swell.x) * BULGE * h * (1 + BULGE_SPEED * speed)
    const reach = (BULGE_REACH * d) / 2
    thumb.style.translate = `${shown.toFixed(2)}px`
    track.style.left = `${(off - lead).toFixed(2)}px`
    track.style.right = `${(-stretch).toFixed(2)}px`
    fill.style.translate = `${(off + back).toFixed(2)}px`
    fill.style.width = `${(Math.max(tailAt, headAt) + d).toFixed(2)}px`
    // The fill's outline: the tail's pill and the thumb's disc, joined by a bridge that thins as
    // they pull apart. Its long edges rise with the track's bell, a little less.
    const lift = amp * FILL_BULGE
    if (gap > 0.5 || lift > 0.02) {
      const a = tailAt + r
      const b = headAt + r
      const rise = (at) => lift * Math.exp(-(((at - b) / reach) ** 2))
      const steps = Math.max(1, Math.round((a - r) / 6))
      let upper = ""
      let lower = ""
      for (let i = 0; i <= steps; i++) {
        const at = r + ((a - r) * i) / steps
        const up = rise(at)
        upper += `L${at.toFixed(1)} ${(rim - up).toFixed(2)}`
        lower = `L${at.toFixed(1)} ${(rim + d + up).toFixed(2)}${lower}`
      }
      let end = a
      let over = ""
      let under = ""
      if (gap > 0.5) {
        const waist = Math.min(NECK_SLOPE * gap, NECK_PINCH * r)
        const mid = (a + gap / 2).toFixed(1)
        const top = (rim + waist).toFixed(2)
        const low = (rim + d - waist).toFixed(2)
        over = `C${mid} ${top} ${mid} ${top} ${b.toFixed(1)} ${(rim - rise(b)).toFixed(2)}`
        under = `C${mid} ${low} ${mid} ${low} ${a.toFixed(1)} ${(rim + d + rise(a)).toFixed(2)}`
        end = b
      }
      const first = rise(r)
      const last = rise(end)
      const cap = (by) => `A${r} ${(r + by).toFixed(2)} 0 0 1 `
      fill.style.clipPath = `path('M${r} ${(rim - first).toFixed(2)}${upper}${over}${cap(last)}${end.toFixed(1)} ${(rim + d + last).toFixed(2)}${under}${lower}${cap(first)}${r} ${(rim - first).toFixed(2)}Z')`
      shaped = true
    } else if (shaped) {
      fill.style.clipPath = REST
      shaped = false
    }
    // Lying only under the thumb, the fill would just fringe its edge: under the flat disc it
    // waits hidden, and under the glass it shows only as far as the glass is clear, so the
    // frosting lens never rims itself in the fill's colour. It comes out over its first few pixels of reach.
    const out = Math.max(tailAt, headAt) - 0.5
    // A bare track (fill: false) never shows it.
    const show = live().fill ? lerp(lensOn ? clamp(press.x) : 0, 1, clamp(out / FILL_SHOWN)) : 0
    const veil = show < 0.01 ? "hidden" : show > 0.99 ? "" : String(+show.toFixed(3))
    if (veil !== fillVeil) {
      fillVeil = veil
      fill.style.visibility = veil === "hidden" ? "hidden" : ""
      fill.style.opacity = veil === "hidden" ? "" : veil
    }
    // The track's outline: a pill whose long edges rise in a bell round the thumb.
    const width = W - off + lead + stretch
    if (amp > 0.02 && width - h > 1) {
      const R = h / 2
      const centre = pad + shown + d / 2 - off + lead
      const rise = (at) => amp * Math.exp(-(((at - centre) / reach) ** 2))
      const steps = Math.max(2, Math.round((width - h) / 6))
      let upper = ""
      let lower = ""
      for (let i = 0; i <= steps; i++) {
        const at = R + ((width - h) * i) / steps
        const up = rise(at)
        upper += `L${at.toFixed(1)} ${(margin - up).toFixed(2)}`
        lower = `L${at.toFixed(1)} ${(margin + h + up).toFixed(2)}${lower}`
      }
      const start = rise(R)
      const end = rise(width - R)
      const cap = (by) => `A${R} ${(R + by).toFixed(2)} 0 0 1 `
      bed.style.clipPath = `path('M${R} ${(margin - start).toFixed(2)}${upper}${cap(end)}${(width - R).toFixed(1)} ${(margin + h + end).toFixed(2)}${lower}${cap(start)}${R} ${(margin - start).toFixed(2)}Z')`
      bulged = true
    } else if (bulged) {
      bed.style.clipPath = REST
      bulged = false
    }
    label.style.translate = `${shift.toFixed(2)}px`
    label.style.opacity = fade
    faded = +fade < 0.01
    // The copy on the fill stays exactly over the label, wherever the fill starts.
    copy.style.translate = `${(shift - off - back).toFixed(2)}px`
    copy.style.opacity = fade
    status.style.opacity = String(+smooth(0.5, 1, c).toFixed(3))
    const s = +clamp(spin.x).toFixed(3)
    const u = +clamp(dissolve.x).toFixed(3)
    const k = +clamp(morph.x).toFixed(3)
    // How far the check has taken the icon's place.
    const v = +clamp(swap.x).toFixed(3)
    const next = `${s} ${u} ${k} ${v} ${lensOn}`
    if (next !== marks) {
      marks = next
      // Without the glass the success colour comes in a little ahead of the disc's fading, and
      // leaves a little after it. With the glass, the glass itself takes the fill's colour.
      done.style.opacity = lensOn ? "0" : String(+Math.sqrt(u).toFixed(3))
      // The grey track gives way under it, so no grey rim shows round the disc.
      bed.style.opacity = u > 0 ? String(+(1 - u).toFixed(3)) : ""
      // Left to its classes until it dissolves, so the glass can still hide it.
      disc.style.opacity = u > 0 && !lensOn ? String(+(1 - u).toFixed(3)) : ""
      mark.style.opacity = String(+((1 - s) * (1 - v)).toFixed(3))
      spinner.style.opacity = String(s)
      check.style.opacity = String(+((1 - s) * v).toFixed(3))
      if (ink && checkPath) {
        const path = markPath(lerp, k)
        ink.setAttribute("d", path)
        checkPath.setAttribute("d", path)
      } else if (glyph) {
        // An icon of the page's own and the check swap in place: one shrinks, blurs and fades as the other comes in.
        const leave = v > 0 && v < 1
        glyph.style.scale = leave ? String(+lerp(1, SWAP_SCALE, v).toFixed(3)) : ""
        glyph.style.filter = leave ? `blur(${+(SWAP_BLUR * v).toFixed(2)}px)` : ""
        check.style.scale = leave ? String(+lerp(SWAP_SCALE, 1, v).toFixed(3)) : ""
        check.style.filter = leave ? `blur(${+(SWAP_BLUR * (1 - v)).toFixed(2)}px)` : ""
      }
    }
    // Port edit: the original's value follows the nudge too, a few hundredths and back every 4.2 s, though nobody
    // moved the slide. Here it stays 0 until somebody does.
    const now = nudging ? "0" : String(Math.round(p * 100))
    if (now !== valueNow) root.setAttribute("aria-valuenow", (valueNow = now))
  }

  const stopLens = () => {
    if (!lensOn) return
    lensOn = false
    press.x = press.v = 0
    delete root.dataset.liquidGlassMoving
    delete root.dataset.liquidGlassTraveling
    view.dirty = true
  }
  const startLens = () => {
    if (lensOn || !engine || !view.visible || reduced.matches) return
    measure()
    lensOn = true
  }
  const commit = () => {
    locked = true
    input = "none"
    root.style.cursor = ""
  }

  /**
   * The track's box on screen, read at the start of a frame the glass is drawn on, before this
   * frame writes the thumb, the track and the fill: read in `lens` after those writes, it made the
   * browser lay the page out again on every frame of a slide. Nothing written here moves the
   * track itself (its parts are absolute and translated), so it is the box `lens` would read.
   */
  let early = null
  let active = false
  const tick = (dt, still) => {
    early = active && lensOn ? root.getBoundingClientRect() : null
    active = step(dt, still)
    return active
  }
  /** One step of every spring. Driven by the glass engine, or by our own loop without WebGL2. */
  const step = (dt, still) => {
    let goal = locked ? travel : 0
    if (input === "drag") {
      // The finger may pass the start: the thumb follows it there ever less. It never passes
      // the end, which confirms as it is reached (`onMove`).
      goal = dragGoal < 0 ? (pad * dragGoal) / (d / 2 - dragGoal) : Math.min(dragGoal, travel)
    } else if (input === "keys") goal = keyValue * travel
    else if (input === "hold") {
      hold = still ? 1 : Math.min(1, hold + dt / HOLD_SECONDS)
      goal = hold * travel
      if (hold >= 1) commit()
    }
    let moving = false
    if (still) {
      x.x = tail.x = goal
      x.v = tail.v = swell.x = swell.v = 0
      stopLens()
    } else {
      const following = input === "drag" || input === "hold"
      if (input !== "none") homing = false
      const a = stepSpring(x, goal, following ? SPRINGS.drag : homing ? HOME : SPRINGS.slide, dt)
      if (!a) homing = false
      // The lens stays clear until it is within 6 % of the thumb's width from its target.
      const open = lensOn && (following || Math.abs(x.x - goal) > d * 0.06)
      const b = lensOn && stepSpring(press, open ? 1 : 0, SPRINGS.press, dt)
      if (lensOn) {
        // While the lens is clear the icon is written in the fill's text colour. On a bare track
        // the clear glass shows the page itself, so a thumb that has landed keeps that colour
        // until the lens is half frosted over: the icon then never sits dark on dark glass.
        const landing = locked && input === "none" && !live().fill && press.x > 0.5
        if (!open && !landing) delete root.dataset.liquidGlassTraveling
        else if ("liquidGlassMoving" in root.dataset) root.dataset.liquidGlassTraveling = ""
      }
      const c = stepSpring(tail, x.x, TAIL, dt)
      const e = stepSpring(swell, following ? 1 : 0, MEMBRANE, dt)
      moving = a || b || c || e
    }
    // The thumb reached the end: the action starts and the track draws into the thumb.
    if (locked && !arrived && !reopening && Math.abs(x.x - travel) <= d * 0.06) {
      arrived = true
      nudged = true
      live().run()
    }
    const target = arrived ? 1 : 0
    let closing = false
    if (still) {
      collapse.x = target
      collapse.v = 0
    } else closing = stepSpring(collapse, target, DRAW, dt)
    // The track is open again: the thumb goes home.
    let freed = false
    if (reopening && collapse.x <= REOPEN) {
      reopening = locked = false
      freed = homing = true
    }
    const now = live().state
    // A success shows once the track has drawn in round the thumb, however soon it came: the
    // glass takes the fill's colour and the icon turns into the check only then.
    const confirmed = now === "success" && input === "none" && collapse.x > DRAWN
    // The check's first frame kicks the swell, once per success.
    if (confirmed && !greeted && !still) {
      popX.v += POP_KICK_X
      popY.v += POP_KICK_Y
      // The thumb is lit as it swells, as a button is by a press (the engine's rule, above GLOW).
      engine?.light(view, { on: disc, press: true, brief: true })
    }
    greeted = confirmed
    const spinGoal = now === "pending" && collapse.x > SPIN_AT ? 1 : 0
    // Opening again, the disc forms back once the track has let go of the thumb.
    const dissolveGoal = confirmed || (now !== "success" && dissolve.x > 0.5 && collapse.x > REFORM) ? 1 : 0
    const morphGoal = confirmed ? 1 : 0
    let marking = false
    if (still) {
      spin.x = spinGoal
      dissolve.x = swap.x = dissolveGoal
      morph.x = morphGoal
      popX.x = popY.x = 0
      spin.v = dissolve.v = morph.v = swap.v = popX.v = popY.v = 0
    } else {
      // The spinner comes in softly and leaves as fast as the disc dissolves.
      const a = stepSpring(spin, spinGoal, spinGoal ? SPIN : DISSOLVE, dt)
      const b = stepSpring(dissolve, dissolveGoal, DISSOLVE, dt)
      const c = stepSpring(morph, morphGoal, MORPH, dt)
      // The default chevron bends into the check as the disc dissolves; an icon of the page's own swaps with it at its own pace.
      const e = stepSpring(swap, dissolveGoal, ink ? DISSOLVE : SWAP, dt)
      const f = stepSpring(popX, 0, SPRINGS.hoverX, dt)
      const g = stepSpring(popY, 0, SPRINGS.hoverY, dt)
      marking = a || b || c || e || f || g
    }
    write()
    syncShimmer()
    // While the glass is clear over a shimmering label, its picture is taken on every frame: the band moves in it.
    const glinting = shimmering && lensOn && press.x > 0.05
    return moving || closing || marking || freed || glinting || (input === "hold" && !still)
  }

  let raf = 0
  let last = 0
  const loop = (now) => {
    raf = 0
    const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60
    last = now
    if (tick(dt, reduced.matches)) raf = requestAnimationFrame(loop)
    else last = 0
  }
  const wake = () => {
    if (engine) engine.wake()
    else if (!raf) raf = requestAnimationFrame(loop)
  }

  const view = {
    canvas,
    ctx,
    dirty: false,
    visible: false,
    step: tick,
    lens: (refresh) => {
      if (!lensOn || !engine) return null
      // A theme switch (or anything else that asks for the colours again): the thumb is glass at
      // rest too, so it reads its own colour, the fill's and the page's again here.
      if (refresh) {
        measure()
        forgetLit()
      }
      const p = clamp(press.x, -0.12, 1.15)
      const pc = clamp(press.x)
      const frost = 1 - pc
      // Room for the thumb's shadow on either side: its far, soft part reaches about 0.6 of the
      // thumb's width past its edge while it is held, and the canvas fades out over its last 14 px.
      // A thumb that ended in success is lit past its edge (the engine's halo, which fades over
      // some 70 px): the canvas keeps that much more room, or the light would be cut off square
      // a little above the thumb. It is made as the slide ends, not as the success shows: a
      // canvas that changes size takes its picture of the page again, and that must not be the
      // frame the thumb swells on.
      const spill = live().state !== "idle" ? 72 : 0
      const padX = Math.round(d * 0.75 + 12) + OVERFLOW + spill
      const padTop = Math.round(d * 0.3 + 6) + spill
      const padBottom = Math.round(d * 1.1 + 8) + spill
      const box = early ?? root.getBoundingClientRect()
      early = null
      const cx = pad + shown + d / 2
      const gl = engine
      return {
        left: -padX,
        top: -padTop,
        width: W + 2 * padX,
        height: h + padTop + padBottom,
        unit: d / OPTION_UNITS,
        cx: padX + cx,
        cy: padTop + h / 2,
        hx: (d / 2) * (1 + SWELL * p) * stretchX,
        hy: (d / 2) * (1 + SWELL * p) * stretchY,
        radius: 999,
        bodyX: 0,
        bevel: lerp(OPTION_UNITS * 0.42, 62 * OPTICS, pc),
        shadow: 0.12 * lerp(0.55, 1, pc),
        shadowSoftness: 34 * OPTICS * lerp(0.6, 1, pc),
        shadowOffset: 22 * OPTICS * lerp(0.5, 1, pc),
        strength: 1,
        color: mixRgb(color, fillColor, clamp(dissolve.x)),
        surface,
        edgeClear: 0,
        refraction: {
          // What lies beneath the thumb: the track, the label and the fill.
          paint: (back) => {
            back.translate(padX, padTop)
            drawDom(back, root, {
              origin: box,
              skip: (el) => el === canvas || el === thumb || el.dataset?.slot === `${SLOT}-band`,
              onStale: () => {
                view.dirty = true
                gl.wake()
              }
            })
            paintBand(back, box)
          },
          refract: lerp(6, 37, pc) * OPTICS * lerp(0.06, 1, pc),
          magnify: 0.12 * pc,
          dispersion: 0.12 * pc,
          blurCenter: lerp(0.35, 4, frost),
          blurEdge: lerp(2.2, 4, frost),
          frost,
          // The track is painted whole on every frame the thumb moves, and the thumb reads only
          // what lies round it: only that part is uploaded.
          part: true
        },
        cursorLight: true,
        pointerLight: true,
        // With mirror, what the thumb's rim mirrors while it is held (clear): the page round the track.
        reflection: live().mirror
          ? {
              height: d,
              paint: (around, reach) => {
                drawAround(around, document.body, { left: box.left - padX, top: box.top - padTop, width: W + 2 * padX, height: h + padTop + padBottom }, reach, {
                  skip: (el) => el === canvas || el === thumb || el.hasAttribute("data-liquid-glass-skip"),
                  onStale: () => {
                    view.dirty = true
                    gl.wake()
                  }
                })
              }
            }
          : undefined,
        screenX: box.left + cx,
        screenY: box.top + h / 2
      }
    },
    // The flat disc hides only once the lens has drawn its first frame. The icon takes the
    // fill's text colour only while the glass is clear, never on the frosted glass at rest.
    drawn: () => {
      if (!lensOn || "liquidGlassMoving" in root.dataset) return
      root.dataset.liquidGlassMoving = ""
      if (input !== "none" || press.x > 0.05) root.dataset.liquidGlassTraveling = ""
    },
    // The GPU context is gone: the plain disc takes over, on our own loop.
    lost: () => {
      engine = null
      stopLens()
      wake()
    }
  }

  const usable = () => !locked && !live().disabled && live().state === "idle"
  const localX = (e) => e.clientX - root.getBoundingClientRect().left
  const onMove = (e) => {
    if (input !== "drag" || e.pointerId !== finger) return
    dragGoal = localX(e) - grab
    const t = e.timeStamp
    trail.push({ x: dragGoal, t })
    while (trail.length > 2 && t - trail[0].t > FLICK.window) trail.shift()
    // The end confirms by itself, without waiting for the finger to lift: a touch that ends
    // in a system gesture or outside the window may never send its pointerup.
    if (dragGoal >= travel) commit()
    wake()
  }
  const onUp = (e) => {
    if (input !== "drag" || e.pointerId !== finger) return
    finger = -1
    root.style.cursor = ""
    const way = clamp(dragGoal, 0, travel) / travel
    const first = trail[0]
    const speed = first && e.timeStamp - first.t > 0 && e.timeStamp - first.t <= FLICK.window * 2 ? (dragGoal - first.x) / (e.timeStamp - first.t) : 0
    trail = []
    if (e.type === "pointerup" && (way >= live().threshold || (way >= FLICK.from && speed >= FLICK.speed))) commit()
    else input = "none"
    wake()
  }
  const onDown = (e) => {
    if (e.button !== 0 || input === "drag" || !usable()) return
    const at = localX(e)
    const left = pad + x.x
    // Only the thumb starts a slide: a press elsewhere on the track does nothing.
    if (at < left - 10 || at > left + d + 10) return
    nudged = true
    nudging = false
    input = "drag"
    finger = e.pointerId
    grab = at - x.x
    dragGoal = x.x
    trail = [{ x: x.x, t: e.timeStamp }]
    // Keeps the slide alive when the finger leaves the track (a scripted pointer cannot be captured).
    try {
      root.setPointerCapture(e.pointerId)
    } catch {}
    root.style.cursor = "grabbing"
    startLens()
    wake()
  }
  const onKeyDown = (e) => {
    if (!usable()) return
    const k = e.key
    const by = k === "ArrowRight" || k === "ArrowUp" ? 0.1 : k === "ArrowLeft" || k === "ArrowDown" ? -0.1 : k === "PageUp" ? 0.25 : k === "PageDown" ? -0.25 : 0
    const holds = k === " " || k === "Enter"
    if (!by && !holds && k !== "Home" && k !== "End") return
    e.preventDefault()
    if (input === "drag" || (holds && e.repeat)) return
    nudged = true
    nudging = false
    if (holds) {
      input = "hold"
      hold = clamp(x.x / travel)
    } else {
      keyValue = k === "Home" ? 0 : k === "End" ? 1 : clamp((input === "keys" ? keyValue : 0) + by)
      input = "keys"
      if (keyValue >= 0.999) commit()
      else if (keyValue <= 0.001) input = "none"
    }
    startLens()
    wake()
  }
  const letGo = () => {
    if (input !== "hold" && input !== "keys") return
    input = "none"
    wake()
  }
  const onKeyUp = (e) => {
    if (input === "hold" && (e.key === " " || e.key === "Enter")) letGo()
  }

  root.addEventListener("pointerdown", onDown)
  root.addEventListener("pointermove", onMove)
  root.addEventListener("pointerup", onUp)
  root.addEventListener("pointercancel", onUp)
  root.addEventListener("keydown", onKeyDown)
  root.addEventListener("keyup", onKeyUp)
  root.addEventListener("blur", letGo)
  const io = new IntersectionObserver(([entry]) => {
    view.visible = entry.isIntersecting
    // The thumb is glass at rest too: white, then the fill's colour once confirmed.
    if (view.visible) {
      startLens()
      view.dirty = true
      wake()
    }
    syncShimmer()
  })
  io.observe(root)
  const ro = new ResizeObserver(() => {
    measure()
    write()
    if (lensOn) view.dirty = true
    wake()
  })
  ro.observe(root)
  // Port addition: the motion setting changing (the visitor's, or Poetry's data-motion on <html>)
  // wakes the slide, so the glass starts drawing, or stops, at once rather than at the next touch.
  const media = window.matchMedia("(prefers-reduced-motion: reduce)")
  const onMotion = () => {
    if (view.visible) startLens()
    view.dirty = true
    syncShimmer()
    wake()
  }
  media.addEventListener("change", onMotion)
  const motionWatch = new MutationObserver(onMotion)
  motionWatch.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
  // A font that has loaded draws the lit label anew: its kept picture is taken again on the next frame drawn.
  document.fonts?.addEventListener("loadingdone", forgetLit)
  // The idle nudge: a small push the spring returns, until the thumb has been touched.
  const nudge = setInterval(() => {
    if (nudged || !live().hint || !usable() || input !== "none" || !view.visible || reduced.matches || document.hidden) return
    nudging = true
    x.v = 8 * d
    wake()
  }, HINT_EVERY)
  measure()
  write()
  engine?.add(view)

  const dispose = () => {
    engine?.remove(view)
    cancelAnimationFrame(raf)
    clearInterval(nudge)
    bands.forEach((one) => one.cancel())
    ctx.clearRect(0, 0, canvas.width, canvas.height)
    io.disconnect()
    ro.disconnect()
    document.fonts?.removeEventListener("loadingdone", forgetLit)
    media.removeEventListener("change", onMotion)
    motionWatch.disconnect()
    root.removeEventListener("pointerdown", onDown)
    root.removeEventListener("pointermove", onMove)
    root.removeEventListener("pointerup", onUp)
    root.removeEventListener("pointercancel", onUp)
    root.removeEventListener("keydown", onKeyDown)
    root.removeEventListener("keyup", onKeyUp)
    root.removeEventListener("blur", letGo)
    root.style.cursor = ""
    delete root.dataset.liquidGlassMoving
    delete root.dataset.liquidGlassTraveling
    root.style.removeProperty(`--${SLOT}-ink`)
  }
  return {
    unlock: () => {
      if (!locked) return
      // The track opens first; the thumb waits at the end and then goes home as it is,
      // a white disc: the glass opens only under a finger.
      arrived = false
      reopening = true
      input = "none"
      wake()
    },
    wake: () => {
      syncShimmer()
      wake()
    },
    dispose,
    reading: () => ({ x: x.x, travel, press: press.x, collapse: collapse.x, dissolve: dissolve.x, morph: morph.x, swap: swap.x, spin: spin.x, lens: lensOn, glass: !!engine, shimmering, input })
  }
}

export default class extends Controller {
  static values = {
    // Share of the track the thumb must pass before letting go confirms.
    threshold: { type: Number, default: 0.9 },
    // Milliseconds after a success before the track opens again (0: it stays confirmed).
    resetAfter: { type: Number, default: 0 },
    // Nudge the thumb every few seconds until it has been touched.
    hint: { type: Boolean, default: true },
    // The label is dim and a band of light crosses it.
    shimmer: { type: Boolean, default: true },
    // The thumb pulls a fill behind it (false: a bare track).
    fill: { type: Boolean, default: true },
    // The held thumb's rim mirrors the page round the track.
    mirror: { type: Boolean, default: false },
    disabled: { type: Boolean, default: false },
    pendingLabel: String,
    successLabel: String,
    errorLabel: String,
    // The page leans in as the thumb is pulled (the core's pullPage), for the sweep a :confirm listener plays.
    pullPage: { type: Boolean, default: false },
    // Where that sweep comes from (top, bottom, left, right or center); unset, the sweep's own default.
    pullFrom: String
  }

  #slide = null
  #mounting = 0
  #alive = false
  #state = "idle"
  #failed = false
  // Swaps animate only after the first slide, never on page load.
  #touched = false
  #lastStatus = ""
  #drawn = { state: "idle", shimmers: null, text: null }
  #resetTimer = 0
  #morphing = false
  /** What stops the page's lean (pullPage's return), and a count that drops a load that came too late. */
  #unpull = () => {}
  #pulls = 0

  connect() {
    const scope = scopeOf(this)
    // A morph puts the server's attributes back: the state is written again and the slide bound again.
    scope.listen(this.element, "turbo:morph-element", () => {
      if (this.#morphing) return
      this.#morphing = true
      queueMicrotask(() => {
        this.#morphing = false
        if (!this.#alive) return
        this.#drawn = { state: null, shimmers: null, text: null }
        this.#render()
        this.#remount()
      })
    })
    scope.defer(() => this.#unmount())
    scope.defer(() => clearTimeout(this.#resetTimer))
    scope.defer(() => this.#stopPull())
    this.#alive = true
    this.#render()
    this.#mount()
    this.#pull(scope)
  }

  disconnect() {
    this.#alive = false
    teardown(this)
  }

  /** Where the action is: "idle", "pending" or "success". */
  state() {
    return this.#state
  }

  /** The slide's springs and whether the glass draws it; null until the engine has loaded. */
  reading() {
    return this.#slide?.reading() ?? null
  }

  /** The instruction, from the slider's name. */
  #text() {
    return this.element.getAttribute("aria-label") ?? ""
  }

  /** Only the instruction shimmers: not an error, nor the label of a disabled slide. */
  #shimmers() {
    return this.shimmerValue && !this.#failed && !this.disabledValue
  }

  /** What the gesture reads: always the latest options and state, without binding the slide again. */
  #live = () => ({
    run: () => this.#run(),
    threshold: this.thresholdValue,
    hint: this.hintValue,
    disabled: this.disabledValue,
    state: this.#state,
    fill: this.fillValue,
    mirror: this.mirrorValue,
    shimmers: this.#shimmers()
  })

  /** The action: pending while a promise given to waitUntil runs, then a success, or back to the start. */
  async #run() {
    this.#touched = true
    this.#failed = false
    this.#setState("pending")
    const waits = []
    try {
      this.dispatch("confirm", { detail: { waitUntil: (promise) => void waits.push(promise) } })
      await Promise.all(waits)
      if (this.#alive) this.#setState("success")
    } catch (error) {
      if (this.#alive) this.#toIdle(true)
      this.dispatch("error", { detail: { error } })
    }
  }

  #toIdle(didFail) {
    this.#failed = didFail
    this.#setState("idle")
    this.#slide?.unlock()
  }

  #setState(state) {
    this.#state = state
    this.#render()
  }

  /** The original's render: what the state shows, written where it changed. */
  #render() {
    const root = this.element
    const state = this.#state
    const part = (name) => root.querySelector(`[data-slot="${SLOT}-${name}"]`)
    const statusText = state === "pending" ? (this.pendingLabelValue ?? "") : state === "success" ? (this.successLabelValue ?? "") : ""
    const errorText = this.hasErrorLabelValue ? this.errorLabelValue : this.#text()
    const text = this.#failed ? errorText : this.#text()
    const shimmers = this.#shimmers()
    if (this.#drawn.state !== state) {
      root.dataset.state = state
      root.setAttribute("aria-valuenow", state === "idle" ? "0" : "100")
      root.setAttribute("aria-busy", String(state === "pending"))
      if (this.disabledValue || state !== "idle") root.setAttribute("aria-disabled", "true")
      else root.removeAttribute("aria-disabled")
    }
    if (statusText) root.setAttribute("aria-valuetext", statusText)
    else root.removeAttribute("aria-valuetext")
    // The last status stays written while the track opens again, so it leaves with the track's edge.
    const status = part("status")
    if (statusText && (statusText !== this.#lastStatus || !status?.firstElementChild?.textContent)) {
      this.#lastStatus = statusText
      const words = document.createElement("span")
      if (this.#touched) words.setAttribute("data-liquid-glass-in", "")
      words.textContent = statusText
      status?.replaceChildren(words)
    }
    const announcer = part("announcer")
    const announce = statusText || (this.#failed ? (this.errorLabelValue ?? "") : "")
    if (announcer && announcer.textContent !== announce) announcer.textContent = announce
    const label = part("label")
    if (label) label.toggleAttribute("data-failed", this.#failed)
    if (this.#drawn.text !== text) {
      for (const name of ["dim", "lit", "copy"]) {
        const words = part(name)
        if (words && words.textContent !== text) words.textContent = text
      }
      bandOf(part("band"), text.length)
    }
    const changed = this.#drawn.state !== state || this.#drawn.shimmers !== shimmers
    this.#drawn = { state, shimmers, text }
    // The thumb's marks are driven by springs: a new state starts them. The shimmer is looked at again too.
    if (changed) this.#slide?.wake()
    clearTimeout(this.#resetTimer)
    if (state === "success" && this.resetAfterValue > 0) this.#resetTimer = setTimeout(() => this.#toIdle(false), this.resetAfterValue)
  }

  /** The slide, once the engine is there: it needs the engine's springs, with WebGL2 or without. */
  #mount() {
    const canvas = this.element.querySelector(`[data-slot="${SLOT}-canvas"]`)
    if (!canvas) return
    const ticket = ++this.#mounting
    loadGlass().then((glass) => {
      if (!glass || ticket !== this.#mounting || !this.element.isConnected) return
      this.#slide = bindSlide(this.element, canvas, this.#live, glass)
    })
  }

  /** The slide taken down: the track keeps the server's look. */
  #unmount() {
    this.#mounting++
    this.#slide?.dispose()
    this.#slide = null
  }

  /** Bound again, as the original's effect runs again on a new mount. */
  #remount() {
    this.#unmount()
    this.#mount()
  }

  /**
   * With pull-page, the page around the slide leans in with the pull: the core's pullPage on the
   * slider, as the original's page calls it on mount. Only where a sweep can play: WebGL2 and view
   * transitions, and once motion is not reduced (a page that turns motion on later gets it then).
   */
  #pull(scope) {
    if (!this.pullPageValue) return
    if (typeof WebGL2RenderingContext === "undefined" || typeof document.startViewTransition !== "function") return
    const ticket = ++this.#pulls
    // (undefined takes the sweep's own default side, SWEEP.from.)
    const from = SIDES.includes(this.pullFromValue) ? this.pullFromValue : undefined
    let started = false
    const watch = new MutationObserver(() => start())
    const unlisten = scope.listen(window.matchMedia("(prefers-reduced-motion: reduce)"), "change", () => start())
    const stopWaiting = () => {
      watch.disconnect()
      unlisten()
    }
    const start = () => {
      if (started || ticket !== this.#pulls || motionReduced()) return
      started = true
      stopWaiting()
      import(SWEEP)
        .then(({ pullPage }) => {
          if (ticket === this.#pulls && this.element.isConnected) this.#unpull = pullPage(this.element, from)
        })
        .catch(() => {})
    }
    scope.defer(stopWaiting)
    watch.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
    start()
  }

  /** The lean stopped: the page is the page again. */
  #stopPull() {
    this.#pulls++
    this.#unpull()
    this.#unpull = () => {}
  }
}
