// The template build_modules.rb assembles glass_counter.js from (run it from the repository root:
// bundle exec ruby script/port_tools/liquid-glass/build_modules.rb). Everything above the HEADER
// marker is left out. The marker takes the module's header comment, %%SPEC%% the modules' import
// path, %%LINES a-b%% the original glass-counter.tsx's lines a to b as they are, and %%COMMENT a-b%%
// the same lines commented out; every other line is written here.
%%HEADER%%
//
// GlassCounter's component is mountGlassCounter(element, options) below: the element is the
// counter as the server renders it (the formatted number, in an aria-hidden reel and in a
// visually hidden copy that is read out), and the body of the component's effect, line for line
// (the original's lines 274-326), turns the reel's digits into drums and rolls them. Everything
// above it (REEL, the column building, step, rest, look, place, the landing) is the original's,
// line for line. Its stylesheet (CSS, below, commented out) is the core item's css. The original's
// reel classes take the core's prefix (community-liquid-glass-liquid-glass-reel, with -col,
// -sizer, -digit and -sep), and its reel-cell custom property is --liquid-glass-reel-cell. Reduced
// motion is Poetry's data-motion over the visitor's setting (motionPolicy, at the end).
//
// The original's own words, from here (its lines 5-59):
//
%%LINES 5-59%%

// The original's stylesheet (its lines 60-67), which the core item's css carries under its names.
//
%%COMMENT 60-67%%

%%LINES 68-252%%

// The options, as the original types them (its lines 254-262). mountGlassCounter takes them as a
// plain object; className is the element's own class.
//
%%COMMENT 254-262%%

/**
 * GlassCounter (the original's lines 264-342) as a function of its element: the counter the server
 * rendered, which holds the reel (the number as text, aria-hidden) and its visually hidden copy.
 * `options` are { value, follow, locales, format }. The reel's text becomes drums at rest at once,
 * as the component's first effect makes them. Returns the counter's handle:
 * - set(value, options): a new value (and, if given, follow, locales or format). The digits that
 *   change roll to it, the copy that is read out says it; the same number again changes nothing;
 * - dispose(): stops a roll that is still going (the component's cleanup).
 */
export function mountGlassCounter(element, options = {}) {
  const reel = { current: element.querySelector('.t-reel') }
  const said = element.querySelector('.sr-only')
  let props = { value: 0, follow: false, locales: undefined, format: undefined, ...options }
  const formatted = (p) => new Intl.NumberFormat(p.locales, p.format).format(p.value)
  const state = { current: { text: formatted(props), value: props.value, cols: null, raf: 0 } }

  const effect = ({ value, follow, locales, format }) => {
    const text = new Intl.NumberFormat(locales, format).format(value)
    // What the component renders on every change: the copy that is read out (the original's line 339).
    if (said && said.textContent !== text) said.textContent = text
    const el = reel.current
    if (!el) return
%%LINES 274-326%%
  }

  const set = (value, next = {}) => {
    props = { ...props, ...next, value }
    effect(props)
  }

  set(props.value)
  return {
    set,
    dispose: () => cancelAnimationFrame(state.current.raf),
  }
}

// Whether motion is reduced, where the original reads matchMedia('(prefers-reduced-motion:
// reduce)').matches: Poetry's data-motion on <html> ("reduce" or "full") decides, else the
// visitor's setting. (engine.js's motionPolicy, copied so the counter never loads the engine.)
function motionPolicy() {
  const media = window.matchMedia('(prefers-reduced-motion: reduce)')
  return {
    get matches() {
      const setting = document.documentElement.dataset.motion
      return setting === 'reduce' || (setting !== 'full' && media.matches)
    },
  }
}
