# frozen_string_literal: true

# Both grids draw their beams on their canvases, with the dividers for
# their rows and columns; motion reduced, the frame stands still. Pause
# empties both canvases and reads play, and play draws them again; with
# motion on the beams move, and pause fades them out to an empty canvas.
# A palette pill sets both grids' palette and stays pressed, a second
# press keeps it, and the canvas paints in the new palette; breathe flips
# to static. Under .dark the auto theme takes the palette's dark set; a
# new rows value redraws the dividers; a morph keeps the drawing. The
# machine may be loaded: every state is waited for with a deadline.
table = "#grid-beam-table"
metrics = "#grid-beam-metrics"
# The pill's words, their glyph held to text presentation.
pause = "⏸︎ pause"
play = "▶︎ play"
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

# A grid's whole canvas: the summed alpha, the count of painted pixels,
# the red and blue summed over the painted pixels by their alpha, and a
# fingerprint to tell two drawings apart.
reader = <<~JS
  ((selector) => {
    const canvas = document.querySelector(selector + " canvas");
    const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
    let alpha = 0, painted = 0, red = 0, blue = 0, print = 0;
    for (let i = 0; i < data.length; i += 4) {
      const a = data[i + 3];
      if (!a) continue;
      alpha += a; painted++; red += data[i] * a; blue += data[i + 2] * a;
      print = (print * 31 + a + data[i] * 7 + i) % 1000000007;
    }
    return { alpha, painted, red, blue, print, width: canvas.width, box: canvas.clientWidth };
  })
JS
canvas = ->(selector) { js("#{reader}(#{selector.to_json})") }
value = ->(selector, name) { attr(selector, "data-community--cult-ui-grid-beam-#{name}-value") }
lines = ->(selector) { js(%(document.querySelectorAll('#{selector} [data-slot="cult-ui-grid-beam-dividers"] line').length)) }
center = ->(selector) { js(%(void document.querySelector("#{selector}").scrollIntoView({ block: "center" }))) }

expect("the canvas is sized to its box") { settle.call { canvas.call(table)["width"] == canvas.call(table)["box"] } }
expect("the table's canvas draws its beams") { settle.call { canvas.call(table)["painted"] > 50 } }
expect("and the metrics' canvas too") { settle.call { canvas.call(metrics)["painted"] > 30 } }
note "the table's canvas", canvas.call(table).slice("alpha", "painted")
expect("the table's dividers are its four inner rows and three inner columns") { lines.call(table) == 7 }
expect("the metrics' dividers are one row line and two column lines") { lines.call(metrics) == 3 }
still = canvas.call(table)["print"]
wait 0.6
expect("motion reduced, the frame stands still") { canvas.call(table)["print"] == still }

click text: pause
expect("pause turns both grids off") { settle.call { value.call(table, "active") == "false" && value.call(metrics, "active") == "false" } }
expect("and reads play") { settle.call { visible?(text: play) && !visible?(text: pause) } }
expect("and both canvases are empty") do
  settle.call { canvas.call(table)["painted"].zero? && canvas.call(metrics)["painted"].zero? }
end
click text: play
expect("play turns them on and reads pause") { settle.call { value.call(table, "active") == "true" && visible?(text: pause) } }
expect("and the beams are drawn again") { settle.call { canvas.call(table)["painted"] > 50 && canvas.call(metrics)["painted"] > 30 } }

colorful = canvas.call(table)
click text: "sunset"
sunset = '[data-slot="toggle-group-item"][data-value="sunset"]'
expect("the sunset pill sets both grids' palette") do
  settle.call { value.call(table, "color-variant") == "sunset" && value.call(metrics, "color-variant") == "sunset" }
end
expect("and is pressed, alone") { settle.call { attr(sunset, "aria-checked") == "true" && count('[data-slot="toggle-group-item"][data-pressed]') == 1 } }
expect("the table marks its palette for the progress fills") { attr(table, "data-color-variant") == "sunset" }
expect("the canvas paints in sunset's reds and oranges") do
  settle.call do
    drawn = canvas.call(table)
    drawn["print"] != colorful["print"] && drawn["red"] > drawn["blue"] * 1.5
  end
end
note "red and blue, colorful then sunset", [ colorful.values_at("red", "blue"), canvas.call(table).values_at("red", "blue") ]
click text: "sunset"
expect("a second press keeps sunset pressed and the palette sunset") do
  settle.call(2) { attr(sunset, "aria-checked") == "true" } && value.call(table, "color-variant") == "sunset"
end

click text: "~ breathe"
expect("breathe flips to static on both grids") do
  settle.call { value.call(table, "breathe") == "false" && value.call(metrics, "breathe") == "false" && visible?(text: "— static") }
end
click text: "— static"
expect("and static back to breathe") { settle.call { value.call(table, "breathe") == "true" && visible?(text: "~ breathe") } }

light = canvas.call(table)
js(%(document.documentElement.classList.add("dark")))
expect("under .dark the auto theme draws the palette's brighter dark set") do
  settle.call { canvas.call(table)["print"] != light["print"] && canvas.call(table)["alpha"] > light["alpha"] }
end
js(%(document.documentElement.classList.remove("dark")))
expect("and its light set again without it") { settle.call { canvas.call(table)["print"] == light["print"] } }

js(%(document.querySelector("#{table}").setAttribute("data-community--cult-ui-grid-beam-rows-value", "3")))
expect("three rows redraw the dividers as two row lines and three column lines") { settle.call { lines.call(table) == 5 } }
js(%(document.querySelector("#{table}").setAttribute("data-community--cult-ui-grid-beam-rows-value", "5")))
expect("and five rows put them back") { settle.call { lines.call(table) == 7 } }

js(<<~JS)
  (() => {
    const root = document.querySelector("#{table}");
    const canvas = root.querySelector("canvas");
    canvas.removeAttribute("width");
    canvas.removeAttribute("height");
    root.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("after a morph resets the canvas, it is sized and drawn again") do
  settle.call { canvas.call(table)["width"] == canvas.call(table)["box"] && canvas.call(table)["painted"] > 50 }
end

center.call(table)
wait 0.3
js("document.documentElement.dataset.motion = 'full'")
moving = canvas.call(table)["print"]
expect("motion on, the beams move") { settle.call { canvas.call(table)["print"] != moving } }
full = canvas.call(table)["alpha"]
click text: pause
note "the canvas's alpha before pause and just after it, while it fades", [ full, canvas.call(table)["alpha"] ]
center.call(table)
expect("and pause fades them out to an empty canvas") { settle.call { canvas.call(table)["painted"].zero? } }
click text: play
center.call(table)
expect("play brings them back, moving") do
  settle.call do
    first = canvas.call(table)
    sleep 0.15
    first["painted"] > 50 && canvas.call(table)["print"] != first["print"]
  end
end
js("delete document.documentElement.dataset.motion")
