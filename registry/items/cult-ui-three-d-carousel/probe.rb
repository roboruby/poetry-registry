# frozen_string_literal: true

# The ring shows fourteen faces, each a button named by its picture, at the
# original's size. A drag to the left turns it, and the drag opens nothing.
# Pressing the face at the front opens its picture in a modal dialog named
# by it; pressing the panel closes it. From the keyboard, ArrowRight moves
# focus to the next face and turns it to the front; Enter opens it and
# Escape closes it with focus back on the face. Then, with motion on, a
# drag coasts on after the release and settles, the panel grows in, and it
# shrinks away before the dialog closes. Every check of a state that takes
# time polls with a deadline.
root = "#three-d-carousel"
cylinder = %(#{root} [data-slot="cult-ui-three-d-carousel-cylinder"])
face = ->(index) { %(#{root} [data-slot="cult-ui-three-d-carousel-face"]:nth-child(#{index + 1})) }
overlay = "#three-d-carousel-overlay"
open = -> { js(%{document.querySelector('#{overlay}').open}) }
turn = -> { js(%{parseFloat(document.querySelector('#{cylinder}').style.getPropertyValue("--cult-ui-three-d-carousel-rotation")) || 0}) }
# Holds when the block answers true within the deadline.
settled = lambda do |seconds = 2.0, &check|
  deadline = Time.now + seconds
  until check.call
    return false if Time.now > deadline

    wait 0.05
  end
  true
end
# The middle of the stage, and the face a press there lands on.
middle = lambda do
  js(%{(() => { const box = document.querySelector('#{root}').getBoundingClientRect(); return [box.x + box.width / 2, box.y + box.height / 2]; })()})
end
front = lambda do
  at = middle.call
  js(%{(() => { const hit = document.elementFromPoint(#{at[0]}, #{at[1]}); const face = hit && hit.closest('[data-slot="cult-ui-three-d-carousel-face"]'); return face ? face.querySelector("img").alt : null; })()})
end
drag = lambda do |by|
  x, y = middle.call
  @page.mouse.move(x: x, y: y)
  @page.mouse.down
  @page.mouse.move(x: x + by, y: y, steps: 10)
  @page.mouse.up
end
focused = -> { js("document.activeElement && document.activeElement.querySelector && document.activeElement.querySelector('img') && document.activeElement.querySelector('img').alt") }

js(%{(() => { document.querySelector('#{root}').scrollIntoView({ block: "center" }); return true; })()})
wait 0.2

expect("the ring holds fourteen faces, each a button named by its picture") do
  names = js(%{Array.from(document.querySelectorAll('#{root} [data-slot="cult-ui-three-d-carousel-face"]')).map((face) => face.tagName + ":" + face.querySelector("img").alt)})
  names.size == 14 && names.first == "BUTTON:night" && names.last == "BUTTON:bridge"
end
expect("the carousel is a region named Photo carousel") do
  attr(root, "role") == "region" && attr(root, "aria-label") == "Photo carousel" && attr(root, "aria-roledescription") == "carousel"
end
expect("every picture has loaded") do
  settled.call(8) { js(%{Array.from(document.querySelectorAll('#{root} img')).every((image) => image.complete && image.naturalWidth > 0)}) }
end
expect("a face is 1800 / 14 px wide and the box is 500 px tall") do
  width = js(%{document.querySelector('#{face.(0)}').getBoundingClientRect().width})
  note("face width at rest, front face", width)
  js(%{document.querySelector('#{root}').offsetHeight}) == 500 &&
    js(%{parseFloat(getComputedStyle(document.querySelector('#{face.(0)}')).width)}).between?(128.5, 128.6)
end
expect("night faces the front at rest") { turn.call.zero? && front.call == "night" }

# A drag to the left turns the ring, and opens nothing.
drag.call(-200)
expect("a drag to the left turns the ring the other way") { settled.call { turn.call < -20 } }
note("turn after a 200 px drag", turn.call)
wait 0.4
expect("the drag opened nothing") { !open.call }

# Pressing the face at the front opens its picture.
name = front.call
x, y = middle.call
@page.mouse.move(x: x, y: y)
wait 0.15
@page.mouse.click(x: x, y: y)
expect("pressing the front face (#{name}) opens the dialog, modal") do
  settled.call { open.call && js(%{document.querySelector('#{overlay}').matches(":modal")}) }
end
expect("the dialog shows that face's picture, loaded, and is named by it") do
  settled.call(5) do
    js(%{(() => { const picture = document.querySelector('#{overlay} img'); return !!picture && picture.alt === #{name.to_json} && picture.complete && picture.naturalWidth > 0; })()}) &&
      attr(overlay, "aria-label") == name
  end
end
expect("the panel is black, rounded, with the window's margin round it") do
  look = js(%{(() => { const s = getComputedStyle(document.querySelector('#{overlay}')); return [s.borderTopLeftRadius, s.marginLeft, s.display]; })()})
  note("panel radius, margin, display", look)
  look[0].to_f >= 16 && look[1] == "304px" && look[2] == "flex"
end
click overlay
expect("pressing the panel closes it") { settled.call { !open.call } }
expect("and the dialog holds no picture once closed") { count("#{overlay} img").zero? }

# The keyboard: arrows move to the next face and turn it to the front.
js(%{(() => { document.querySelector('#{face.(0)}').focus(); return true; })()})
press "ArrowRight"
expect("ArrowRight moves focus to the next face, city") { settled.call { focused.call == "city" } }
expect("and turns city to the front") do
  settled.call { ((turn.call + 360.0 / 14) % 360).round(2).then { _1.zero? || _1 == 360.0 } && front.call == "city" }
end
note("turn with city at the front", turn.call)
press "ArrowLeft"
expect("ArrowLeft goes back to night, at the front") { settled.call { focused.call == "night" && front.call == "night" } }
press "Enter"
expect("Enter on the focused face opens its picture") do
  settled.call { open.call && js(%{(() => { const p = document.querySelector('#{overlay} img'); return !!p && p.alt === "night"; })()}) }
end
expect("focus is inside the dialog, on its close button") { settled.call { active.start_with?("button cult-ui-three-d-carousel-close") } }
press "Escape"
expect("Escape closes it") { settled.call { !open.call } }
expect("and focus is back on the night face") { settled.call { focused.call == "night" } }

# With motion on: a drag coasts on after the release and settles, the
# panel grows in, and it shrinks away before the dialog closes.
js(%(document.documentElement.dataset.motion = "full"))
x, y = middle.call
@page.mouse.move(x: x, y: y)
@page.mouse.down
@page.mouse.move(x: x + 120, y: y, steps: 6)
@page.mouse.up
released = turn.call
wait 0.15
coasting = turn.call
expect("with motion on, the ring coasts on after the release") { (coasting - released).abs > 0.5 }
expect("and comes to rest") do
  settled.call(4) do
    before = turn.call
    wait 0.2
    turn.call == before
  end
end
note("turn released, 150 ms on, at rest", [ released, coasting, turn.call ])

record = lambda do
  js(<<~JS)
    (() => {
      window.carouselFrames = [];
      const dialog = document.querySelector('#{overlay}');
      const until = performance.now() + 1300;
      const frame = () => {
        const style = getComputedStyle(dialog);
        const picture = dialog.querySelector("img");
        window.carouselFrames.push({ open: dialog.open, opacity: +style.opacity, scale: style.scale,
          picture: picture ? getComputedStyle(picture).scale : null });
        if (performance.now() < until) requestAnimationFrame(frame);
      };
      requestAnimationFrame(frame);
      return true;
    })()
  JS
end
frames = -> { js("window.carouselFrames") }
record.call
x, y = middle.call
@page.mouse.click(x: x, y: y)
wait 1.4
opening = frames.call
note("frames opening (opacity, scale, picture scale)", opening.first(8).map { |f| [ f["opacity"].round(2), f["scale"], f["picture"] ] })
expect("the panel grows in through the frames") do
  opening.any? { |f| f["open"] && f["opacity"] > 0.05 && f["opacity"] < 0.95 } && opening.last["opacity"] == 1
end
expect("the picture waits at half its size, then eases up to its own") do
  opening.any? { |f| f["picture"] == "0.5" } && %w[none 1].include?(opening.last["picture"])
end
record.call
click overlay
wait 1.0
closing = frames.call
expect("pressing it shrinks the panel while the dialog stays open") do
  closing.any? { |f| f["open"] && f["opacity"] > 0.05 && f["opacity"] < 0.95 }
end
expect("and the dialog closes once it has shrunk") { settled.call { !open.call } }
js(%(delete document.documentElement.dataset.motion))
