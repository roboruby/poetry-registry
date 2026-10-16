// The island controller: the server renders a shell, and on connect this
// imports the island's module (an importmap specifier) and mounts it in a
// root beside the shell. A cached snapshot keeps the dead root; connect
// clears it, and CSS shows the shell whenever no root is there. A morph
// refresh leaves the island alone and hands it the server's new props.
//
// A module exports mount(element, props), returning { unmount, update? }.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["shell"]
  static values = { src: String, flow: Boolean }

  connect() {
    this.guard = (event) => {
      if (event.target !== this.element) return
      event.preventDefault()
      this.island?.update?.(this.propsFrom(event.detail.newElement))
      window.islandLog?.push(`update ${this.srcValue}`)
    }
    this.element.addEventListener("turbo:before-morph-element", this.guard)
    this.mount()
  }

  disconnect() {
    this.element.removeEventListener("turbo:before-morph-element", this.guard)
    this.unmount()
  }

  propsFrom(element) {
    return JSON.parse(element.querySelector(":scope > script[type='application/json']")?.textContent || "{}")
  }

  async mount() {
    // A preview is a snapshot about to be replaced: the shell is enough.
    if (document.documentElement.hasAttribute("data-turbo-preview")) return
    const token = (this.token = {})
    const started = performance.now()
    let module
    try {
      module = await import(this.srcValue)
    } catch (error) {
      console.error(`island ${this.srcValue} failed to load; the shell stays`, error)
      return
    }
    if (this.token !== token || !this.element.isConnected) return
    this.element.querySelectorAll(":scope > [data-island-root]").forEach((stale) => stale.remove())
    this.root = document.createElement("div")
    this.root.dataset.islandRoot = ""
    // A canvas island fills the shell's box; a flow island takes its place.
    if (!this.flowValue) this.root.style.cssText = "position:absolute;inset:0"
    const focused = this.hasShellTarget && this.shellTarget.contains(document.activeElement)
    this.element.append(this.root)
    try {
      this.island = module.mount(this.root, { ...this.propsFrom(this.element), focus: focused })
    } catch (error) {
      console.error(`island ${this.srcValue} failed to mount; the shell stays`, error)
      this.root.remove()
      return
    }
    this.element.dataset.islandMounted = Math.round(performance.now() - started)
    window.islandLog?.push(`mount ${this.srcValue}`)
  }

  unmount() {
    this.token = null
    if (!this.island) return
    this.island.unmount()
    this.island = null
    this.root?.remove()
    delete this.element.dataset.islandMounted
    window.islandLog?.push(`unmount ${this.srcValue}`)
  }
}
