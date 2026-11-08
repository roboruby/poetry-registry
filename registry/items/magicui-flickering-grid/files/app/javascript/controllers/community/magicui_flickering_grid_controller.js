// The flickering grid's canvas. Squares fill the box in a grid, each at a
// random opacity up to the maximum; every frame a square takes a new one
// with a chance scaled by the time since the last frame. The canvas is
// the poetry-motion canvas pattern: sized to its box at the pixel ratio,
// paused off screen and in hidden tabs, and one still frame under reduced
// motion. The squares are drawn in the canvas's text color, and a new
// field is made whenever the box changes size.
//
// Adapted from Magic UI's flickering-grid (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { useCanvas } from "@poetry/motion/behaviors/canvas"

export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    squareSize: { type: Number, default: 4 },
    gridGap: { type: Number, default: 6 },
    flickerChance: { type: Number, default: 0.3 },
    maxOpacity: { type: Number, default: 0.3 }
  }

  connect() {
    if (!this.hasCanvasTarget) return

    const canvas = this.canvasTarget
    let field = null

    useCanvas(this, canvas, (context, { width, height, delta }) => {
      if (!field || field.width !== width || field.height !== height) field = this.#field(width, height)

      const seconds = (delta || 0) / 1000
      const squares = field.squares
      for (let i = 0; i < squares.length; i++) {
        if (Math.random() < this.flickerChanceValue * seconds) squares[i] = Math.random() * this.maxOpacityValue
      }

      context.clearRect(0, 0, width, height)
      context.fillStyle = getComputedStyle(canvas).color
      const step = this.squareSizeValue + this.gridGapValue
      for (let column = 0; column < field.columns; column++) {
        for (let row = 0; row < field.rows; row++) {
          context.globalAlpha = squares[column * field.rows + row]
          context.fillRect(column * step, row * step, this.squareSizeValue, this.squareSizeValue)
        }
      }
      context.globalAlpha = 1
    })
  }

  disconnect() {
    teardown(this)
  }

  // A fresh field of squares for a box.
  #field(width, height) {
    const step = this.squareSizeValue + this.gridGapValue
    const columns = Math.ceil(width / step)
    const rows = Math.ceil(height / step)
    const squares = new Float32Array(columns * rows)
    for (let i = 0; i < squares.length; i++) squares[i] = Math.random() * this.maxOpacityValue
    return { width, height, columns, rows, squares }
  }
}
