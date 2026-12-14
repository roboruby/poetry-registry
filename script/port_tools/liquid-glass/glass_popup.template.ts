// The template build_modules.rb assembles glass_popup.js from (run it from the repository root:
// bundle exec ruby script/port_tools/liquid-glass/build_modules.rb). Everything above the HEADER
// marker is left out. The marker takes the module's header comment, %%SPEC%% the modules' import
// path, %%LINES a-b%% the original glass-popup.tsx's lines a to b as they are, and %%COMMENT a-b%%
// the same lines commented out; every other line is written here.
%%HEADER%%
// What follows is the original's popup, createMorph, line for line (its lines 67-1662), with its
// stylesheet (CSS) and its constants (SURFACE_CARD, OVER_CENTER, OVER_EDGE). The hook and the
// components become plain functions over elements, after the original's last line:
// - createGlassPopup({ matchWidth, opening, from, tempo }) is useGlassPopup: one popup, which
//   opens by `stretch` (the default: out of the control on a neck), `morph` (the control becomes
//   the surface, which lies over it) or `grow` (the control's glass grows into the surface,
//   wherever it lies). popup.setTempo(tempo) changes its tempo later.
// - mountGlassPopupAnchor(control, popup) is GlassPopupAnchor: the control's share of the glass,
//   its canvas made the control's first child. Call it once; it returns the cleanup.
// - mountGlassPopupSurface(content, popup) is GlassPopupSurface: the surface's share, its canvas,
//   hold and shadow made the content's first children. React mounts it as the content opens and
//   unmounts it once the content has left: call it when the content gets data-open, and its
//   cleanup once the content is hidden.
// - glassPopupText(text, { delay, className }) is GlassPopupText (an element), and
//   spellLabel(element) is spellLabel: each plain text inside the element is spelled letter by
//   letter, and the function it returns puts the text back.
// The stylesheet is adopted by the document the first time an anchor or a surface mounts, where
// the original renders it in a <style> (a constructed stylesheet, which a strict content security
// policy allows). GlassStyles is the core's own stylesheet, and GlassPopupContext (React's) is
// left out: the caller keeps the popup. The original's glass- names take the liquid-glass- prefix
// (data-liquid-glass-popup, --liquid-glass-i), and its keyframes glass-<name> are
// community-liquid-glass-liquid-glass-<name>.
//
// The original's own words, from here (its lines 3-59):
//
%%LINES 3-59%%

import { drawAround, drawDom } from '%%SPEC%%/dom_snapshot'
import {
  GLOW,
  GLOW_SMALL,
  GOOEY,
  HANDED_ON,
  MENU,
  MORPH,
  MORPH_GLOW,
  MORPH_GLOW_SMALL,
  QUICK,
  SPRINGS,
  TEMPO_CSS,
  clamp,
  getGlassEngine,
  lerp,
  mixRgb,
  rgbCss,
  smooth,
  stepSpring,
  surfaceColorOf,
  tempoOf,
} from '%%SPEC%%/engine'
import { whenSettled } from '%%SPEC%%/glass_layer'

%%LINES 67-1697%%

// (GlassPopupContext, the original's line 1699, is React's: the caller keeps the popup.)

%%LINES 1701-1701%%

/** The stylesheet the original renders with its anchor, adopted by the document once. */
let adopted = null
function adoptStyles() {
  if (typeof CSSStyleSheet === 'undefined' || !('adoptedStyleSheets' in document)) return
  if (!adopted) {
    adopted = new CSSStyleSheet()
    adopted.replaceSync(CSS)
  }
  if (!document.adoptedStyleSheets.includes(adopted)) document.adoptedStyleSheets = [...document.adoptedStyleSheets, adopted]
}

/** A canvas of the glass, laid out as the original's: out of the flow, under its parent's content. */
function glassCanvas() {
  const canvas = document.createElement('canvas')
  canvas.setAttribute('aria-hidden', 'true')
  Object.assign(canvas.style, canvasStyle)
  return canvas
}

/**
 * GlassPopupSurface (the original's lines 1703-1716) for the DOM: the surface's share of the glass.
 * Its canvas, hold and shadow become the first children of `content`, the popup's content, which
 * carries data-glass-popup and data-glass-skip. Returns the effect's cleanup, which takes them
 * away again.
 */
export function mountGlassPopupSurface(content, morph) {
  adoptStyles()
  const canvas = glassCanvas()
  const hold = document.createElement('span')
  hold.setAttribute('aria-hidden', 'true')
  hold.setAttribute('data-glass-hold', '')
  const shadow = document.createElement('span')
  shadow.setAttribute('aria-hidden', 'true')
  shadow.setAttribute('data-glass-card-shadow', '')
  content.prepend(canvas, hold, shadow)
  const cleanup = morph.setPanel(canvas, hold, shadow)
  return () => {
    cleanup()
    canvas.remove()
    hold.remove()
    shadow.remove()
  }
}

/**
 * GlassPopupAnchor (the original's lines 1718-1731) for the DOM: the anchor's share of the glass.
 * `control` is the control that opens the popup, positioned and marked data-glass-host; its canvas
 * becomes the control's first child. Returns the effect's cleanup, which takes it away again.
 */
export function mountGlassPopupAnchor(control, popup) {
  adoptStyles()
  const canvas = glassCanvas()
  control.prepend(canvas)
  const cleanup = popup.setTrigger(canvas)
  return () => {
    cleanup()
    canvas.remove()
  }
}

/**
 * GlassPopupText (the original's lines 1733-1750) as an element: the label of a morphing control,
 * coming back letter by letter the moment the surface is back in, with the control's swell.
 * `delay` (seconds) starts it that much later. Read aloud as one string.
 */
export function glassPopupText(children, { delay = 0, className } = {}) {
  const span = document.createElement('span')
  if (className) span.className = className
  const said = document.createElement('span')
  said.className = 'sr-only'
  said.textContent = children
  const letters = document.createElement('span')
  letters.setAttribute('aria-hidden', 'true')
  letters.style.setProperty('--glass-at', `${delay}s`)
  Array.from(children, (char, i) => {
    const letter = document.createElement('span')
    letter.setAttribute('data-glass-char', '')
    letter.style.setProperty('--glass-c', String(i))
    letter.textContent = char
    letters.append(letter)
  })
  span.append(said, letters)
  return span
}

/**
 * spellLabel (the original's line 1753) for the DOM: each plain text inside `element` (its own text
 * nodes, trimmed as JSX trims a line) in a glassPopupText, so its label comes back letter by
 * letter. Returns the function that puts the text back.
 */
export const spellLabel = (element) => {
  const spelled = []
  for (const child of [...element.childNodes]) {
    if (child.nodeType !== Node.TEXT_NODE || !child.data.trim()) continue
    const text = glassPopupText(child.data.trim())
    child.replaceWith(text)
    spelled.push([text, child])
  }
  return () => spelled.forEach(([text, child]) => text.replaceWith(child))
}

/**
 * useGlassPopup (the original's lines 1755-1761): one gooey popup, for its mountGlassPopupAnchor and
 * mountGlassPopupSurface. `matchWidth` keeps the surface as wide as the anchor; `opening` picks the
 * motion (see GlassPopupOpening) and `from` the way a morphing surface comes in (see
 * GlassPopupFrom). `tempo` is its own (`quick` or `default`), else the page's.
 */
export function createGlassPopup({ matchWidth = false, opening = 'stretch', from = 'top', tempo } = {}) {
  const popup = createMorph(matchWidth, opening, from)
  // (Read on every frame: a change takes effect at once, with nothing made again.)
  popup.setTempo(tempo)
  return popup
}
