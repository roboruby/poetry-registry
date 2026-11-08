// The glyph matrix's canvas. Cells fill the box in a grid, each with a
// random glyph at a low random opacity; every interval a share of them
// take a new glyph and opacity, and rows fade toward the bottom. The
// canvas is the poetry-motion canvas pattern: sized to its box at the
// pixel ratio, paused off screen and in hidden tabs, and one still frame
// under reduced motion. Glyphs are drawn in the canvas's text color
// (any CSS color, alpha included), and a new field is made whenever the
// box changes size.
//
// Adapted from Magic UI's glyph-matrix (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { useCanvas } from "@poetry/motion/behaviors/canvas"

export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    glyphs: { type: String, default: "01·•+*/\\<>=" },
    cellSize: { type: Number, default: 14 },
    mutationRate: { type: Number, default: 0.04 },
    interval: { type: Number, default: 90 },
    fadeBottom: { type: Number, default: 0.6 }
  }

  connect() {
    if (!this.hasCanvasTarget) return

    const canvas = this.canvasTarget
    let field = null
    let elapsed = 0

    useCanvas(this, canvas, (context, { width, height, delta }) => {
      const glyphs = Array.from(this.glyphsValue)
      if (!glyphs.length) return
      if (!field || field.width !== width || field.height !== height) field = this.#field(width, height, glyphs)

      elapsed += delta || 0
      if (elapsed >= this.intervalValue) {
        elapsed = 0
        const total = field.cells.length
        const mutations = Math.max(1, Math.floor(total * this.mutationRateValue))
        for (let n = 0; n < mutations; n++) {
          const i = Math.floor(Math.random() * total)
          field.cells[i] = this.#pick(glyphs)
          field.alphas[i] = 0.05 + Math.random() * 0.45
        }
      }

      const size = this.cellSizeValue
      context.clearRect(0, 0, width, height)
      context.font = `${size - 2}px ui-monospace, SFMono-Regular, Menlo, monospace`
      context.textBaseline = "top"
      context.fillStyle = getComputedStyle(canvas).color
      for (let y = 0; y < field.rows; y++) {
        const fade = this.fadeBottomValue > 0 ? 1 - (y / field.rows) * this.fadeBottomValue : 1
        for (let x = 0; x < field.columns; x++) {
          const i = y * field.columns + x
          context.globalAlpha = field.alphas[i] * fade
          context.fillText(field.cells[i], x * size, y * size)
        }
      }
      context.globalAlpha = 1
    })
  }

  disconnect() {
    teardown(this)
  }

  #pick(glyphs) {
    return glyphs[Math.floor(Math.random() * glyphs.length)]
  }

  // A fresh field of cells for a box.
  #field(width, height, glyphs) {
    const columns = Math.ceil(width / this.cellSizeValue)
    const rows = Math.ceil(height / this.cellSizeValue)
    const total = columns * rows
    const cells = Array.from({ length: total }, () => this.#pick(glyphs))
    const alphas = Array.from({ length: total }, () => 0.05 + Math.random() * 0.35)
    return { width, height, columns, rows, cells, alphas }
  }
}
