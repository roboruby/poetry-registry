# frozen_string_literal: true

# The boards draw their lights; under reduced motion nothing scrolls, and
# drawing still works: Draw Color cycles 3, 0, 1, 2 on both drawable
# boards, a drag paints a line of lights in the draw colour on the first
# board and on the sketchpad, and a drag on a board with drawing off
# paints nothing. With motion on the words scroll at the original's 60 Hz
# rate, the painted lights move with them, the mouse over an uncontrolled
# board holds it, Toggle Scroll holds and releases the first board and
# flips its words, and the mouse over the first board does not hold it.
# The machine may be loaded: every state is waited for with a deadline.
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

# A fingerprint of everything a board's canvas holds.
print = lambda do |board|
  js(<<~JS)
    (() => {
      const canvas = document.querySelector("##{board} canvas");
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let print = 0, painted = 0;
      for (let i = 0; i < data.length; i += 4) {
        if (data[i + 3] > 0) painted++;
        print = (print * 31 + data[i] + data[i + 1] * 7 + data[i + 2] * 13 + data[i + 3]) % 1000000007;
      }
      return { print, painted, width: canvas.width, height: canvas.height };
    })()
  JS
end
fingerprint = ->(board) { print.call(board)["print"] }

# The colour at the middle of the light in a column and a row, as hex.
light = lambda do |board, column, row|
  js(<<~JS)
    (() => {
      const root = document.querySelector("##{board}");
      const pitch = Number(root.getAttribute("data-community--cult-ui-lightboard-light-size-value")) + Number(root.getAttribute("data-community--cult-ui-lightboard-gap-value"));
      const half = Number(root.getAttribute("data-community--cult-ui-lightboard-light-size-value")) / 2;
      const canvas = root.querySelector("canvas");
      const ratio = canvas.width / canvas.clientWidth;
      const x = Math.floor((#{column} * pitch + half) * ratio), y = Math.floor((#{row} * pitch + half) * ratio);
      const [r, g, b] = canvas.getContext("2d").getImageData(x, y, 1, 1).data;
      return "#" + [r, g, b].map((n) => n.toString(16).padStart(2, "0")).join("");
    })()
  JS
end

# Presses on a board at a light, drags to another light, and lets go, with
# the real mouse in steps of a few pixels, as a hand moves it: the first
# move after a press paints only its own light, as in the original.
drag = lambda do |board, from, to, steps: 40|
  root = js(<<~JS)
    (() => {
      const root = document.querySelector("##{board}");
      root.scrollIntoView({ block: "center" });
      const box = root.querySelector("canvas").getBoundingClientRect();
      const pitch = Number(root.getAttribute("data-community--cult-ui-lightboard-light-size-value")) + Number(root.getAttribute("data-community--cult-ui-lightboard-gap-value"));
      const half = Number(root.getAttribute("data-community--cult-ui-lightboard-light-size-value")) / 2;
      return { x: box.x, y: box.y, pitch, half };
    })()
  JS
  sleep 0.2
  at = ->(cell) { [ root["x"] + cell[0] * root["pitch"] + root["half"], root["y"] + cell[1] * root["pitch"] + root["half"] ] }
  x0, y0 = at.call(from)
  x1, y1 = at.call(to)
  @page.mouse.move(x: x0, y: y0)
  sleep 0.1
  @page.mouse.down
  (1..steps).each { |step| @page.mouse.move(x: x0 + (x1 - x0) * step / steps, y: y0 + (y1 - y0) * step / steps) }
  @page.mouse.up
  sleep 0.2
end

# The columns each light's middle moves by, sampled every frame for a
# second on one board and read from the change between frames.
measure = lambda do |board|
  js(<<~JS)
    (() => {
      window.lightboardSpeed = null;
      const root = document.querySelector("##{board}");
      const pitch = Number(root.getAttribute("data-community--cult-ui-lightboard-light-size-value")) + Number(root.getAttribute("data-community--cult-ui-lightboard-gap-value"));
      const half = Number(root.getAttribute("data-community--cult-ui-lightboard-light-size-value")) / 2;
      const canvas = root.querySelector("canvas");
      const ratio = canvas.width / canvas.clientWidth;
      const context = canvas.getContext("2d");
      const columns = Math.round(canvas.clientWidth / pitch), rows = Math.round(canvas.clientHeight / pitch);
      const read = () => {
        const data = context.getImageData(0, 0, canvas.width, canvas.height).data;
        return Array.from({ length: columns }, (_, column) => {
          let word = "";
          for (let row = 0; row < rows; row++) {
            const at = (Math.floor((row * pitch + half) * ratio) * canvas.width + Math.floor((column * pitch + half) * ratio)) * 4;
            word += data[at] > 128 ? "b" : "d";
          }
          return word;
        });
      };
      const shift = (before, after) => {
        for (let step = 0; step < columns - 20; step++) {
          let same = true;
          for (let column = 0; column + step < columns && same; column++) same = after[column] === before[column + step];
          if (same) return step;
        }
        return null;
      };
      let last = read(), start = performance.now(), total = 0, frames = 0, lost = 0;
      const sample = (now) => {
        const next = read();
        const step = shift(last, next);
        if (step === null) lost++; else total += step;
        last = next;
        frames++;
        if (now - start < 1000) requestAnimationFrame(sample);
        else window.lightboardSpeed = { total, seconds: (now - start) / 1000, frames, lost };
      };
      requestAnimationFrame(sample);
      return true;
    })()
  JS
  settle.call(5) { js("window.lightboardSpeed") }
  js("window.lightboardSpeed")
end

moving = lambda do |board|
  settle.call(3) do
    before = fingerprint.call(board)
    sleep 0.15
    fingerprint.call(board) != before
  end
end
still = lambda do |board|
  before = fingerprint.call(board)
  sleep 0.4
  fingerprint.call(board) == before
end

first = "lightboard-controlled"
hello = "lightboard-hello"
sketchpad = "lightboard-sketchpad"
state = ->(board) { attr("##{board}", "data-community--cult-ui-lightboard-draw-state-value") }

expect("every board's canvas is sized and drawn") do
  settle.call do
    %w[lightboard-controlled lightboard-hello lightboard-danger lightboard-rainbow lightboard-matrix lightboard-neon
       lightboard-sketchpad].all? { |board| print.call(board)["painted"] > 1000 }
  end
end
note "the first board's canvas", print.call(first).slice("width", "height", "painted")
expect("the first board shows the original's white band with its dim letters") do
  light.call(first, 0, 5) == "#ffffff" && settle.call { (0...40).any? { |column| light.call(first, column, 5) == "#555555" } }
end
expect("the canvas is an image named by the board's text") do
  attr("##{hello} canvas", "role") == "img" && attr("##{hello} canvas", "aria-label") == "Hello World"
end
expect("the sketchpad is named and says how to draw on it") do
  described = attr("##{sketchpad} canvas", "aria-describedby")
  attr("##{sketchpad} canvas", "aria-label") == "Sketchpad" && text("##{described}").include?("drag")
end

expect("motion reduced, nothing scrolls") { still.call(hello) && still.call(first) }

[ 3, 0, 1, 2 ].each do |next_state|
  click '[data-cult-ui-lightboard-command="draw-state"]'
  expect("Draw Color reads #{next_state}, and both drawable boards take it") do
    settle.call do
      text('[data-cult-ui-lightboard-command="draw-state"]') == "Draw Color: #{next_state}" &&
        state.call(first) == next_state.to_s && state.call(sketchpad) == next_state.to_s
    end
  end
end

# The columns of row 5 on the first board whose light is the draw colour.
marks = lambda do
  js(<<~JS)
    (() => {
      const canvas = document.querySelector("##{first} canvas");
      const ratio = canvas.width / canvas.clientWidth;
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      const found = [];
      for (let column = 0; column < Math.round(canvas.clientWidth / 8); column++) {
        const at = (Math.floor((5 * 8 + 3) * ratio) * canvas.width + Math.floor((column * 8 + 3) * ratio)) * 4;
        if (data[at] === 0xe7 && data[at + 1] === 0x8a && data[at + 2] === 0xea) found.push(column);
      }
      return found;
    })()
  JS
end

drag.call(first, [ 10, 5 ], [ 30, 5 ])
expect("a drag across the first board paints its lights in the draw colour, #E78AEA, from press to release") do
  settle.call { marks.call == (10..30).to_a }
end
expect("and the lights beside the line are left alone") { light.call(first, 20, 7) != "#e78aea" }

drag.call(sketchpad, [ 5, 3 ], [ 25, 15 ])
expect("a drag across the sketchpad paints a slanting line in its draw colour, #6CF2E8") do
  settle.call { [ [ 5, 3 ], [ 15, 9 ], [ 25, 15 ] ].all? { |column, row| light.call(sketchpad, column, row) == "#6cf2e8" } }
end

js("void window.scrollTo(0, 0)")
untouched = fingerprint.call(hello)
drag.call(hello, [ 5, 3 ], [ 40, 3 ])
expect("a drag across a board with drawing off paints nothing") { settle.call { fingerprint.call(hello) == untouched } }

js("void window.scrollTo(0, 0)")
hover "h1"
js("document.documentElement.dataset.motion = 'full'")
expect("motion on, the words scroll") { moving.call(hello) && moving.call(first) }

speed = measure.call(hello)
rate = speed["total"] / speed["seconds"]
note "Hello World's scroll (update_interval 150)", speed.merge("columns a second" => rate.round(1))
expect("it scrolls about 66.7 columns a second, the original's rate at 60 Hz") { rate.between?(55, 80) }

expect("the painted lights scroll with the words, the line whole") do
  settle.call(5) do
    columns = marks.call
    columns.size == 21 && columns.first != 10 && columns.last - columns.first == 20
  end
end

hover "##{hello} canvas"
expect("the mouse over a board holds it") { settle.call { still.call(hello) } }
hover "h1"
expect("and taking it away lets it run again") { moving.call(hello) }

toggle = '[data-cult-ui-lightboard-command="scroll"]'
click toggle
expect("Toggle Scroll holds the first board and reads On") do
  settle.call { text(toggle) == "Toggle Scroll: On" && attr("##{first}", "data-community--cult-ui-lightboard-paused-value") == "true" } &&
    settle.call { still.call(first) }
end
click toggle
expect("pressed again it reads Off and the board runs") { settle.call { text(toggle) == "Toggle Scroll: Off" } && moving.call(first) }

hover "##{first} canvas"
expect("the mouse over the first board does not hold it: its scroll is the button's") { moving.call(first) }
hover "h1"

js("document.documentElement.dataset.motion = 'reduce'")
expect("motion reduced again, the boards hold where they are") { settle.call { still.call(hello) && still.call(first) } }
js("delete document.documentElement.dataset.motion")
