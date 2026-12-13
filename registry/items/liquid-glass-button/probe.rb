# frozen_string_literal: true

# Every glass button is Poetry's button and draws its glass: the clear Play
# button and the tinted Save button are marked ready, their canvas (rendered
# in Poetry's label span) is the button's first child and holds the glass's
# pixels, and the CSS look gives way. Clear glass on the light stage is
# light-toned with foreground text. The four sizes are 32, 40, 48 and 64 px
# tall with the original's type, and the icons sit on their side. Tab moves
# focus to the next button, which wears an outline in the ring colour, and
# Enter clicks it; a disabled button takes no click and does not swell.
# With motion on, a hover swells the glass and a press grows it further;
# a press and a drag pulls the Hold and drag button after the pointer and it
# swings back when let go, while Stays put (pull: false) keeps its place.
# A label the page changes comes in letter by letter, read from one hidden
# copy; the same label put back plays nothing; a changed icon rises in.
play = "#glass-button-play"
clear = "#glass-button-clear"
save = "#glass-button-save"
following = "#glass-button-next"
hold = "#glass-button-hold"
stays = "#glass-button-stays"
host = ->(id) { %{document.querySelector("#{id}")} }
canvas = ->(id) { %{#{host.call(id)}.querySelector('[data-slot="liquid-glass-liquid-glass-canvas"]')} }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
# How many of the canvas's pixels are not transparent.
shown = lambda do |id|
  js(<<~JS)
    (() => {
      const canvas = #{canvas.call(id)};
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let count = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 0) count++;
      return count;
    })()
  JS
end
ready = ->(id) { js(%{#{host.call(id)}.hasAttribute("data-liquid-glass-ready")}) }
style = ->(id, property) { js(%{getComputedStyle(#{host.call(id)}).#{property}}) }
transparent = ->(colour) { colour.match?(/\Argba\(0, 0, 0, 0\)\z|\Atransparent\z/) }

expect("every glass button is Poetry's button, under the item's slot") do
  js(%{Array.from(document.querySelectorAll('[data-slot="liquid-glass-button"]')).every((el) => el.classList.contains("cn-button") && el.hasAttribute("data-liquid-glass-host"))}) &&
    count('[data-slot="liquid-glass-button"]') == 19
end
expect("both controllers sit on the button: the core's glass and the item's own") do
  attr(play, "data-controller").split == %w[community--liquid-glass-liquid-glass community--liquid-glass-button]
end
[ [ play, "the clear Play button" ], [ save, "the tinted Save button" ] ].each do |id, what|
  expect("#{what} draws its glass: marked ready, its canvas first in the button and holding pixels") do
    within.call(8) { ready.call(id) } &&
      js(%{#{host.call(id)}.firstElementChild === #{canvas.call(id)}}) && within.call(3) { shown.call(id) > 1000 }
  end
  expect("once ready, #{what}'s CSS look gives way: its background is transparent") do
    transparent.call(style.call(id, "backgroundColor"))
  end
end
note("Play's canvas pixels", shown.call(play))
expect("clear glass on the light stage is light-toned, its text in the foreground colour") do
  attr(play, "data-liquid-glass-tone") == "light" &&
    js(%{getComputedStyle(#{host.call(play)}).color === getComputedStyle(document.body).color})
end

sizes = js(<<~JS)
  Array.from(document.querySelectorAll('[data-slot="liquid-glass-button"]'))
    .filter((el) => ["sm", "md", "lg", "xl"].includes(el.textContent.trim()))
    .map((el) => [el.offsetHeight, getComputedStyle(el).fontSize, getComputedStyle(el).fontWeight, getComputedStyle(el).borderRadius])
JS
note("sizes", sizes)
expect("the four sizes are 32, 40, 48 and 64 px tall, at 13, 14, 15 and 18 px, semibold pills") do
  sizes.map(&:first) == [ 32, 40, 48, 64 ] && sizes.map { _1[1] } == %w[13px 14px 15px 18px] &&
    sizes.all? { _1[2] == "600" && _1[3].to_f > 100 }
end
expect("Play's icon is a 20 px play before its label; Next's 18 px arrow comes after its label") do
  js(<<~JS)
    (() => {
      const order = (id) => Array.from(document.querySelector(id).querySelectorAll('[data-slot="liquid-glass-button-icon"], [data-slot="liquid-glass-button-text"]')).map((el) => el.dataset.slot.replace("liquid-glass-button-", ""));
      const size = (id) => document.querySelector(`${id} [data-slot="liquid-glass-button-icon"] svg`).getBoundingClientRect().width;
      return order("#{play}").join() === "icon,text" && order("#{following}").join() === "text,icon" && size("#{play}") === 20 && size("#{following}") === 18;
    })()
  JS
end
expect("the icon-only Add button is named by its label") { count('[data-slot="liquid-glass-button"][aria-label="Add"]') == 1 }

# Counts the clicks each glass button receives.
js(<<~JS)
  (() => {
    window.glassClicks = {};
    document.addEventListener("click", (event) => {
      const button = event.target.closest('[data-slot="liquid-glass-button"]');
      if (button) window.glassClicks[button.id || button.textContent.trim()] = (window.glassClicks[button.id || button.textContent.trim()] || 0) + 1;
    }, true);
    return true;
  })()
JS
clicks = ->(id) { js(%{window.glassClicks[#{id.delete_prefix("#").to_json}] || 0}) }
js(%{void #{host.call(clear)}.scrollIntoView({ block: "center" })})
sleep 0.2
focus play
press "Tab"
expect("Tab moves focus from Play to the next glass button, Clear") { js(%{document.activeElement === #{host.call(clear)}}) }
expect("the focused button wears a 2 px outline in the ring colour") do
  within.call(1) { style.call(clear, "outlineStyle") == "solid" && style.call(clear, "outlineWidth") == "2px" }
end
press "Enter"
expect("Enter clicks it") { within.call(1) { clicks.call(clear) == 1 } }

js(%{void #{host.call(clear)}.setAttribute("disabled", "")})
click clear
expect("a disabled button takes no click") { clicks.call(clear) == 1 }
expect("and it fades to 0.4 and shows it will not act") do
  style.call(clear, "opacity") == "0.4" && style.call(clear, "cursor") == "not-allowed"
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
scale = ->(id) { js(%{#{host.call(id)}.style.scale}).to_s.split.first.to_f.then { _1.zero? ? 1.0 : _1 } }
away = -> { @page.mouse.move(x: 2, y: 2) }
away.call
hover clear
wait 0.6
expect("with motion on, the disabled button keeps still under the pointer") { scale.call(clear) == 1.0 }
js(%{void #{host.call(clear)}.removeAttribute("disabled")})
away.call

hover play
expect("a hover swells the glass: the engine scales the button past 1.03") { within.call(3) { scale.call(play) > 1.03 } }
hovered = scale.call(play)
note("hovered scale", hovered)
@page.mouse.down
expect("a press grows it further, past 1.06") { within.call(3) { scale.call(play) > 1.06 } }
note("pressed scale", scale.call(play))
@page.mouse.up
away.call
expect("let go and left, it settles back to its size") { within.call(4) { scale.call(play) == 1.0 } }

moved = ->(id) { js(%{#{host.call(id)}.style.translate}).to_s }
# How far right the pull has moved it: the translate's first number (the engine may write a calc()).
reach = ->(id) { moved.call(id)[/-?\d+(\.\d+)?/].to_f }
# Holds the button at its centre and drags the pointer 140 px to the right, from rest: the
# pointer comes from outside, once the button has settled. Answers where its left edge was.
drag = lambda do |id|
  away.call
  js(%{void #{host.call(id)}.scrollIntoView({ block: "center" })})
  within.call(3) { scale.call(id) == 1.0 && moved.call(id).empty? }
  x, y = js(%{(() => { const box = #{host.call(id)}.getBoundingClientRect(); return [box.x + box.width / 2, box.y + box.height / 2]; })()})
  left = js(%{#{host.call(id)}.getBoundingClientRect().left})
  @page.mouse.move(x: x, y: y)
  sleep 0.2
  @page.mouse.down
  @page.mouse.move(x: x + 140, y: y, steps: 10)
  left
end
drag.call(hold)
expect("a press and a drag pulls Hold and drag after the pointer: the engine moves it to the right") do
  within.call(2) { reach.call(hold) > 1 }
end
note("pulled by", moved.call(hold))
@page.mouse.up
expect("let go, it swings back to its place") { within.call(4) { moved.call(hold).empty? && scale.call(hold) == 1.0 } }
start = drag.call(stays)
wait 0.3
note("Stays put's translate, shift and scale", [ moved.call(stays), js(%{#{host.call(stays)}.getBoundingClientRect().left}) - start, scale.call(stays) ])
expect("Stays put (pull: false) keeps its place under the same drag") do
  moved.call(stays).empty? && within.call(2) { (js(%{#{host.call(stays)}.getBoundingClientRect().left}) - start).abs < 0.5 }
end
@page.mouse.up
away.call
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])

# A label the page changes, as a morph would: Save becomes Saved.
text = ->(id) { %{#{host.call(id)}.querySelector('[data-slot="liquid-glass-button-text"]')} }
letters = ->(id) { js(%{#{text.call(id)}.querySelectorAll("[data-liquid-glass-letter]").length}) }
js(%{void (#{text.call(save)}.textContent = "Saved")})
expect("a changed label comes in letter by letter: five letters for Saved") { within.call(2) { letters.call(save) == 5 } }
expect("the letters are hidden from a screen reader, which reads Saved once from a hidden copy") do
  js(%{(() => { const label = #{text.call(save)}; const letters = label.firstElementChild; const copy = label.querySelector(".sr-only");
        return letters.getAttribute("aria-hidden") === "true" && copy.textContent === "Saved" && letters.textContent === "Saved"; })()})
end
js(%{void (#{text.call(save)}.textContent = "Saved")})
wait 0.3
expect("the same label put back plays nothing") { letters.call(save).zero? && text(save) == "Saved" }
js(%{void (#{text.call(save)}.textContent = "Save")})
expect("and Save again comes in letter by letter") { within.call(2) { letters.call(save) == 4 } }

js(<<~JS)
  (() => {
    const back = document.querySelector('[data-slot="liquid-glass-button-icon"][data-position="start"] svg:not(#{play} svg)');
    const icon = document.querySelector('#{following} [data-slot="liquid-glass-button-icon"]');
    icon.replaceChildren(back.cloneNode(true));
    return true;
  })()
JS
expect("a changed icon rises in as one piece") do
  within.call(2) { js(%{!!document.querySelector('#{following} [data-slot="liquid-glass-button-icon"] > [data-liquid-glass-in] > svg')}) }
end
