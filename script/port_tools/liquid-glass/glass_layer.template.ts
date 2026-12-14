// The template build_modules.rb assembles glass_layer.js from (run it from the repository root:
// bundle exec ruby script/port_tools/liquid-glass/build_modules.rb). Everything above the HEADER
// marker is left out. The marker takes the module's header comment, %%SPEC%% the modules' import
// path, %%LINES a-b%% the original glass-layer.tsx's lines a to b as they are, and %%COMMENT a-b%%
// the same lines commented out; every other line is written here.
%%HEADER%%
// GlassLayer's effect is mountGlassLayer(canvas, options) below, its body line for line (the
// original's lines 560-1323). The module's own parts are exported as they are: whenSettled,
// lightGlass, followGlass and the constants. GlassSwap is swapContent(element, content), a DOM
// function. GLASS_CSS is the item's stylesheet. GlassStyles, GlassReveal, GLASS_REVEAL,
// useGlassTempo and sameLook serve the original's components only and are left out (the item that needs GlassReveal adds
// it). The original's glass- names (its attributes, custom properties and measure event) take
// the liquid-glass- prefix: the host is data-liquid-glass-host, the bend --liquid-glass-bend.
//
// The original's own words, from here (its lines 3-43):
//
%%LINES 3-43%%

import { drawAround, drawDom } from '%%SPEC%%/dom_snapshot'
import {
  BUD,
  DESIGN_HEIGHT,
  PULL,
  SPRINGS,
  clamp,
  cohesionSoftness,
  getGlassEngine,
  lerp,
  mixRgb,
  rgbCss,
  smooth,
  stepSpring,
  surfaceColorOf,
} from '%%SPEC%%/engine'

// The options, as the original types them (its lines 71-211). mountGlassLayer takes
// GlassLayerProps as a plain object; `pulse` is the handle's pulse() instead.
//
%%COMMENT 71-211%%

%%LINES 213-287%%

export { PRESS_SCALE, HOVER_SCALE, HOVER_GROW, MAX_GROW_PX, DROPLET_GAP, PULSE, NOD_AT, PULSE_KICK, PULSE_BEND, SETTLE, GROW, GROW_WIDE }

%%LINES 467-498%%

/** What each element was last given by swapContent, so the same again plays nothing. */
const swapped = new WeakMap()
/**
 * GlassSwap (the original's lines 344-385) for the DOM: what a button says or shows, changing as
 * it does in every glass button. Called with what `element` now shows: plain text (a string or a
 * number) comes in letter by letter, each letter out of a blur and the dark, read once by a
 * screen reader from a visually hidden copy; anything else (a Node: an icon) rises in as one
 * piece out of a soft blur. The same text or Node again plays nothing. Call it only on a change:
 * nothing plays for what the server rendered.
 */
export function swapContent(element, content) {
  if (content === null || content === undefined || typeof content === 'boolean') return
  const look = typeof content === 'number' ? String(content) : content
  if (swapped.get(element) === look) return
  swapped.set(element, look)
  if (typeof look === 'string') {
    const letters = document.createElement('span')
    letters.setAttribute('aria-hidden', 'true')
    Array.from(look, (char, i) => {
      const letter = document.createElement('span')
      letter.setAttribute('data-glass-letter', '')
      letter.style.setProperty('--glass-c', String(i))
      letter.textContent = char
      letters.append(letter)
    })
    const said = document.createElement('span')
    said.className = 'sr-only'
    said.textContent = look
    element.replaceChildren(letters, said)
    return
  }
  const piece = document.createElement('span')
  piece.setAttribute('data-glass-in', '')
  piece.style.display = 'inline-flex'
  piece.append(look)
  element.replaceChildren(piece)
}

/**
 * GlassLayer as a function of its canvas. `element` is the canvas, a child of the glass's host
 * (the element marked data-liquid-glass-host); `options` are GlassLayerProps (above), with their
 * defaults. The body below is the original's effect, line for line, under what the component
 * held around it (its refs, the original's lines 527-557). Returns the layer's handle:
 * - update(options): the props again. tint, blur, optics, restHeight, droplet and pulseHold are
 *   read on the next frame (the glass redraws, never rebuilds; a droplet that goes from apart to
 *   merged or back nods once). A change of material, backdrop, live, slack, except, trigger,
 *   disabled, swell or pull builds the glass again, as the original's effect runs again for them.
 * - pulse(): the glass answers once, as if hovered and pressed for a moment (`pulse`).
 * - nod(): a hover's swell alone, the one a droplet splitting off or melting in gives.
 * - dispose(): the effect's cleanup: the host gets back what the layer wrote on it.
 * Without WebGL2, with `disabled`, or before the first frame is drawn, nothing is written and the
 * host keeps its own CSS look.
 */
export function mountGlassLayer(element, options = {}) {
  const canvasRef = { current: element }
  const dropletRef = { current: 'none' }
  const tuneRef = { current: {} }
  const pokeRef = { current: null }
  const pulseRef = { current: null }
  const pulseHoldRef = { current: undefined }
  const nodRef = { current: null }
  const lastDroplet = { current: undefined }
  let built = null
  let cleanup = undefined

  const effect = ({ material, backdrop, live, roomX, roomY, fixedWidth, except, trigger, disabled, swell, pull }) => {
%%LINES 560-1323%%
  }

  const update = (next = {}) => {
    // The props and their defaults (the original's lines 509-526), and what it makes of them (lines 528-537).
    const { material = 'clear', droplet = 'none', tint = 0.6, blur = 0, backdrop, live = false, slack = 0, except, trigger, disabled = false, swell = true, pulseHold, pull = true, restHeight, optics } = next
    dropletRef.current = droplet
    const roomX = Math.max(0, typeof slack === 'number' ? slack : (slack.x ?? 0))
    const roomY = Math.max(0, typeof slack === 'number' ? slack : (slack.y ?? 0))
    const fixedWidth = typeof slack === 'object' && !!slack.fixedWidth
    tuneRef.current = { tint, blur, optics, restHeight }
    pulseHoldRef.current = pulseHold
    // Tint, frost and optics are read on every frame: changing them redraws, never rebuilds (line 539).
    pokeRef.current?.()
    // The droplet splitting off or melting in: the glass swells once, as under a hover (lines 546-551).
    const from = lastDroplet.current
    lastDroplet.current = droplet
    if (from !== undefined && from !== droplet && from !== 'none' && droplet !== 'none') nodRef.current?.()
    // The effect runs again when what it was built with changes (its dependencies, line 1324).
    const deps = [material, backdrop, live, roomX, roomY, fixedWidth, except, trigger, disabled, swell, pull]
    if (built && deps.every((value, i) => Object.is(value, built[i]))) return
    cleanup?.()
    built = deps
    cleanup = effect({ material, backdrop, live, roomX, roomY, fixedWidth, except, trigger, disabled, swell, pull })
  }

  update(options)
  return {
    update,
    // A pulse plays when it is asked for, never for the props the glass was mounted with (lines 552-557).
    pulse: () => pulseRef.current?.(),
    nod: () => nodRef.current?.(),
    dispose: () => {
      cleanup?.()
      cleanup = undefined
      built = null
    },
  }
}
