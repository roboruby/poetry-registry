// The weather card's sky as the original draws it: the original's own scene
// runtime (one WebGL2 canvas: sun or moon, clouds, rain on the glass,
// lightning, snow, then bloom and light rays), mounted by poetry-island
// behind the readings and the glass strip, which stay server-rendered. It is
// driven as the original's weather-widget-container drives it: the time
// resolved and snapped to the nearest of dawn, noon, dusk and midnight, and
// no scene under reduced motion.
//
// The island's shell is the server's still sky. poetry-island hides the
// shell once mount returns, so the module paints a copy of it in its own
// root: alone where the scene does not run (reduced motion, by the visitor's
// setting or Poetry's data-motion on <html>; no WebGL2; a runtime that did
// not load), and under the scene's canvas while the scene loads and until it
// draws (it draws once in view), its drift paused there. Under reduced motion
// nothing more is loaded. Otherwise the module loads the runtime beside it
// (community/islands/tool_ui_weather_widget_runtime, a copy of the original's
// with its own MIT notice) and React 19.3.1 and React DOM 19.3.1 from esm.sh,
// at the pinned URLs below, so a host's importmap needs no pin beyond the
// community/* line poetry:add writes. Two islands on a page that name the
// same URLs share one React. On unmount the canvas's WebGL context is given
// back at once, so leaving and coming back never piles contexts up.
//
// Props (from the component): conditionCode, windSpeed, precipitationLevel,
// visibility, time ({ timeBucket } or { localTimeOfDay }), updatedAt (ISO
// 8601) and effects ({ quality }). mount returns { unmount, update, ready }:
// ready settles once the still sky is painted or the scene's canvas is in.
// The root says which it shows in data-tool-ui-weather-widget-sky: loading,
// scene or still.
//
// Adapted from tool-ui's weather-widget (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.

const REACT = "https://esm.sh/react@19.3.1"
const REACT_DOM = "https://esm.sh/react-dom@19.3.1/client?deps=react@19.3.1,scheduler@0.28.0"
const RUNTIME = "community/islands/tool_ui_weather_widget_runtime"

// Reduced motion as Poetry decides it: data-motion on <html> ("reduce"
// forces it, "full" overrides it), else the visitor's setting.
const REDUCE = "(prefers-reduced-motion: reduce)"
const reduced = (query) => {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && Boolean(query?.matches))
}

// Asked once a page, of a throwaway canvas whose context is given back at once.
let webgl2
const hasWebGL2 = () => {
  if (webgl2 === undefined) {
    const gl = document.createElement("canvas").getContext("webgl2")
    webgl2 = Boolean(gl)
    gl?.getExtension("WEBGL_lose_context")?.loseContext()
  }
  return webgl2
}

// The runtime and React, loaded once a page. A failed load is tried again
// by the next island that mounts.
let loading = null
const load = () => {
  loading ??= Promise.all([import(REACT), import(REACT_DOM), import(RUNTIME)]).then(
    ([react, dom, runtime]) => ({ h: react.createElement, createRoot: dom.createRoot, runtime }),
    (error) => {
      loading = null
      throw error
    }
  )
  return loading
}

// Gives a canvas's WebGL context back now, not at garbage collection. A
// canvas the scene never drew on has no context, and asking it for webgl2
// would make one: a 2D context is refused only where a WebGL one is there.
const release = (canvas) => {
  if (canvas.getContext("2d") !== null) return
  canvas.getContext("webgl2")?.getExtension("WEBGL_lose_context")?.loseContext()
}

const afterFrames = (callback) => requestAnimationFrame(() => requestAnimationFrame(callback))

export function mount(element, props) {
  const query = globalThis.matchMedia?.(REDUCE)
  let current = props
  let still = []
  let scene = null
  let root = null
  let lib = null
  let token = 0
  let settle
  const ready = new Promise((resolve) => (settle = resolve))
  const show = (state) => (element.dataset.toolUiWeatherWidgetSky = state)

  // The copy of the shell, first in the root so the scene paints over it.
  const paintStill = (paused) => {
    if (!still.length) {
      const shell = element.parentElement?.querySelector(':scope > [data-slot="island-shell"]')
      still = shell ? [...shell.cloneNode(true).childNodes] : []
      element.prepend(...still)
    }
    for (const node of still) {
      for (const animation of node.getAnimations?.({ subtree: true }) ?? []) paused ? animation.pause() : animation.play()
    }
  }

  const draw = () => {
    const { h, runtime } = lib
    const { timeOfDay } = runtime.resolveWeatherTime({ time: current.time, updatedAt: current.updatedAt })
    root.render(h(runtime.EffectCompositorRuntime, {
      conditionCode: current.conditionCode,
      windSpeed: current.windSpeed,
      precipitationLevel: current.precipitationLevel,
      visibility: current.visibility,
      timestamp: current.updatedAt,
      timeOfDay: runtime.snapTimeOfDayToNearestCheckpoint(timeOfDay),
      settings: current.effects
    }))
  }

  const teardown = () => {
    if (!root) return
    const canvases = [...scene.querySelectorAll("canvas")]
    root.unmount()
    root = null
    scene.remove()
    scene = null
    canvases.forEach(release)
  }

  const showStill = () => {
    token += 1
    teardown()
    paintStill(false)
    show("still")
    settle()
  }

  const showScene = () => {
    if (root) return draw()
    paintStill(true)
    if (element.dataset.toolUiWeatherWidgetSky === "loading") return
    show("loading")
    const mine = (token += 1)
    load().then(
      (loaded) => {
        if (mine !== token) return
        lib = loaded
        scene = document.createElement("div")
        scene.style.cssText = "position:absolute;inset:0"
        element.append(scene)
        root = lib.createRoot(scene)
        draw()
        show("scene")
        afterFrames(settle)
      },
      (error) => {
        if (mine !== token) return
        console.error("tool-ui-weather-widget: the scene did not load; the still sky stays", error)
        paintStill(false)
        show("still")
        settle()
      }
    )
  }

  const render = () => (reduced(query) || !hasWebGL2() ? showStill() : showScene())

  const motion = new MutationObserver(render)
  motion.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
  query?.addEventListener?.("change", render)
  render()

  return {
    ready,
    update(next) {
      current = next
      if (root) draw()
    },
    unmount() {
      token += 1
      motion.disconnect()
      query?.removeEventListener?.("change", render)
      teardown()
      element.replaceChildren()
      delete element.dataset.toolUiWeatherWidgetSky
    }
  }
}
