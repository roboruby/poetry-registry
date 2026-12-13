// Glass canvas: registers a canvas with the second glass renderer (runtime.js), the one the
// checkbox, the switch and the slider draw with. It is the original's useGlassCanvas hook as a
// plain function: createGlassCanvas(canvas, getSpec), the canvas passed in and the
// spec read through getSpec on every frame, so a caller keeps its animation state in its own
// variables and returns a new spec each time (GlassViewSpec in runtime.js: width, height,
// unit, step, draw, fgUnderLens, cursorLight). The renderer loads lazily, by a dynamic import
// of its bare specifier: it is fetched only when a control is on the page.
//
// Returns { invalidate, dispose, stats, ready }:
// - invalidate(): repaint once, after anything the spec reads has changed (the original repaints
//   on every render of its control: new props, a theme, a size);
// - dispose(): stop drawing into the canvas;
// - stats(): running totals of GPU passes for this canvas (zero until the renderer is up);
// - ready: a promise of true once the renderer draws into the canvas, false where it cannot
//   (no WebGL2), so a control can keep its server-rendered look until then. (Added here: the
//   original's controls have no look but the canvas.)
//
// Ported from useGlassCanvas.ts of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah
// Gürşen), https://github.com/bilalgursen/liquid-glass.
export function createGlassCanvas(canvas, getSpec) {
  let handle = null
  let disposed = false
  // The renderer loads lazily: it is the control's own chunk, fetched when one is on the page.
  const ready = import('controllers/community/liquid_glass_liquid_glass/runtime')
    .then(({ getGlassRuntime }) => getGlassRuntime())
    .then((runtime) => runtime.createView(canvas, getSpec))
    .then((view) => {
      if (disposed) {
        view.dispose()
        return false
      }
      handle = view
      return true
    })
    .catch((error) => {
      console.warn('Liquid glass renderer unavailable', error)
      return false
    })
  return {
    invalidate: () => handle?.invalidate(),
    dispose: () => {
      disposed = true
      handle?.dispose()
      handle = null
    },
    /** Running totals of GPU passes for this canvas (zero until the renderer is up). */
    stats: () => handle?.stats() ?? { renders: 0, ms: 0 },
    ready,
  }
}
