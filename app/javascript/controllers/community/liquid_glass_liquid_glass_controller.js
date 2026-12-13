// Liquid glass: makes its element, the glass's host, liquid glass. The server renders the host
// with its own CSS look (for clear glass a translucent fill, a hairline and a backdrop blur)
// and, inside it, the canvas the glass is drawn in (the canvas target). This loads the glass
// layer and mounts it on that canvas. Once the first frame is drawn the layer sets
// data-liquid-glass-ready on the host and the item's stylesheet drops the host's background,
// border, shadow and backdrop filter: the glass draws them. Clear glass also sets
// data-liquid-glass-tone ("light" or "dark", the colour the glass ends up), which the host's
// text follows.
//
// Every glass on the page is drawn from one WebGL2 context (engine.js) and copied into its own
// canvas. Hover swells it, a press grows it, and a pointer that holds it and drags away pulls it
// after itself (pull); the loop stops when nothing moves. Reduced motion draws the glass with
// every spring at rest. Without WebGL2, or with disabled, nothing is drawn and the host keeps
// its CSS look: the glass layer is not even fetched then, as it is imported only once a host
// that is not disabled connects in a browser with WebGL2. (A host's importmap preloads every
// module it pins by default: the item's docs give the pin that keeps these off other pages.)
//
// The values are the original's GlassLayer props (glass_layer.js says what each does). A
// change of tint, blur, optics, rest-height, droplet or pulse-hold redraws the glass; any other
// builds it again. The pulse action makes the glass answer once, as if hovered and pressed for
// a moment. The glass reads its host as its canvas's parent, so a canvas rendered deeper (inside
// a button's label) is made the host's first child. A Turbo morph puts the server's attributes
// back: the glass is mounted again, and draws and marks the host again on its next frame.
//
// Ported from glass-layer.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: GlassLayer's props are this controller's values.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const LAYER = "controllers/community/liquid_glass_liquid_glass/glass_layer"

export default class extends Controller {
  static targets = ["canvas"]

  static values = {
    // clear (bends the page behind it) or tinted (painted in the host's own CSS background).
    material: { type: String, default: "clear" },
    // Clear glass: how much tint covers what it shows, 0 to 1.
    tint: { type: Number, default: 0.6 },
    // Clear glass: a frost of this many px over what it shows.
    blur: { type: Number, default: 0 },
    // Clear glass: a selector of the ancestor whose content it bends (the page when empty).
    backdrop: String,
    // Clear glass: paint what lies behind it again on every frame.
    live: Boolean,
    // Clear glass that travels over a still page: px of room in its picture of the page, or
    // JSON such as {"y": 256} or {"x": 64, "fixedWidth": true}.
    slack: String,
    // Clear glass: a selector of elements left out of what it bends.
    except: String,
    // A selector of the ancestor that takes the hover and the press (the host when empty).
    trigger: String,
    // Keeps the host's CSS look.
    disabled: Boolean,
    // Swells on hover and grows when pressed.
    swell: { type: Boolean, default: true },
    // A pointer that holds it and drags away pulls it after itself.
    pull: { type: Boolean, default: true },
    // Shades it as if it were this many px tall (its own height when unset).
    restHeight: Number,
    // none, apart or merged: the host's data-liquid-glass-drop child as a gooey droplet.
    droplet: { type: String, default: "none" },
    // Fine tuning (GlassOptics in glass_layer.js): tintColor, borderAlpha, refraction, shadow...
    optics: Object,
    // How long a pulse stays swollen, in seconds (0.16 when unset).
    pulseHold: Number
  }

  #layer = null
  #mounting = 0
  #connected = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#remount())
    scope.defer(() => this.#unmount())
    // A page Turbo kept in its cache still carries the ready mark of a glass that is gone: the
    // CSS look shows until the glass draws again.
    if (this.element.hasAttribute("data-liquid-glass-ready")) this.element.removeAttribute("data-liquid-glass-ready")
    this.#connected = true
    this.#mount()
  }

  disconnect() {
    this.#connected = false
    teardown(this)
  }

  /** The glass answers once, as if hovered and pressed for a moment. */
  pulse() {
    this.#layer?.pulse()
  }

  materialValueChanged() { this.#update() }
  tintValueChanged() { this.#update() }
  blurValueChanged() { this.#update() }
  backdropValueChanged() { this.#update() }
  liveValueChanged() { this.#update() }
  slackValueChanged() { this.#update() }
  exceptValueChanged() { this.#update() }
  triggerValueChanged() { this.#update() }
  disabledValueChanged() { this.#update() }
  swellValueChanged() { this.#update() }
  pullValueChanged() { this.#update() }
  restHeightValueChanged() { this.#update() }
  dropletValueChanged() { this.#update() }
  opticsValueChanged() { this.#update() }
  pulseHoldValueChanged() { this.#update() }

  /** GlassLayer's props from the values: an unset one is left to the layer's default. */
  #options() {
    return {
      material: this.materialValue,
      droplet: this.dropletValue,
      tint: this.tintValue,
      blur: this.blurValue,
      backdrop: this.backdropValue || undefined,
      live: this.liveValue,
      slack: this.#slack(),
      except: this.exceptValue || undefined,
      trigger: this.triggerValue || undefined,
      disabled: this.disabledValue,
      swell: this.swellValue,
      pulseHold: this.hasPulseHoldValue ? this.pulseHoldValue : undefined,
      pull: this.pullValue,
      restHeight: this.hasRestHeightValue && this.restHeightValue > 0 ? this.restHeightValue : undefined,
      optics: this.hasOpticsValue && Object.keys(this.opticsValue).length ? this.opticsValue : undefined
    }
  }

  /** The slack value: a number of px, or the JSON of { x, y, fixedWidth }. */
  #slack() {
    const given = this.slackValue.trim()
    if (!given) return 0
    try {
      const read = JSON.parse(given)
      return typeof read === "number" || (read && typeof read === "object") ? read : 0
    } catch {
      return 0
    }
  }

  // Disabled glass, or a browser without WebGL2, never fetches the glass layer.
  #mount() {
    if (!this.hasCanvasTarget || this.disabledValue || typeof WebGL2RenderingContext === "undefined") return
    const canvas = this.canvasTarget
    if (canvas.parentElement !== this.element) this.element.prepend(canvas)
    const ticket = ++this.#mounting
    import(LAYER)
      .then(({ mountGlassLayer }) => {
        if (ticket !== this.#mounting || !this.element.isConnected) return
        this.#layer = mountGlassLayer(canvas, this.#options())
      })
      .catch((error) => console.warn("Liquid glass unavailable", error))
  }

  #unmount() {
    this.#mounting++
    this.#layer?.dispose()
    this.#layer = null
  }

  #remount() {
    this.#unmount()
    this.#mount()
  }

  // A layer takes the new values (disabled ones keep the CSS look); glass that was disabled
  // when it connected is mounted once it is enabled.
  #update() {
    if (this.#layer) this.#layer.update(this.#options())
    else if (this.#connected && !this.disabledValue) this.#mount()
  }
}
