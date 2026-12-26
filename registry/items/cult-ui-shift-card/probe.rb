# frozen_string_literal: true

# The card at rest; opened by a resting pointer, by keyboard focus inside
# its bottom panel and by a tap; and closed again each time. The probe runs
# with motion reduced, so each change lands at once, at its rest layout;
# each check still polls with a deadline, since a loaded machine is slow to
# restyle.
soon = lambda do |seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
card = '[data-slot="cult-ui-shift-card"]'
top_image = '[data-slot="cult-ui-shift-card-top-animate"] img'
middle_image = '[data-slot="cult-ui-shift-card-middle-content"] img'
# An element's box against the card's, or nil when it is not drawn.
box = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const frame = document.querySelector(#{card.to_json}).getBoundingClientRect();
      const box = element.getBoundingClientRect();
      if (!box.width) return null;
      return { top: box.top - frame.top, right: frame.right - box.right, width: box.width, height: box.height };
    })()
  JS
end
panel = -> { box.call('[data-slot="cult-ui-shift-card-panel"]')["height"] }
at_rest = lambda do
  middle = box.call(middle_image)
  attr(card, "data-state") == "closed" && panel.call.between?(37, 39) && box.call(top_image).nil? &&
    middle && (middle["width"] - 150).abs < 1
end
opened = lambda do
  corner = box.call(top_image)
  attr(card, "data-state") == "open" && panel.call > 150 && box.call(middle_image).nil? &&
    corner && corner["top"] < 30 && corner["right"] < 30 && corner["width"] < 90
end
pointer_away = lambda do
  @page.mouse.move(x: 2, y: 2)
  sleep 0.2
end

expect("at rest the picture sits in the middle at 150 px and the panel peeks in at 38 px") { soon.call(&at_rest) }

# A tap on a touch screen opens it, and a tap beside it closes it. It goes
# first: a mouse moved earlier in the run would be sent back to its place
# after the tap, which no phone does.
@page.command("Emulation.setTouchEmulationEnabled", enabled: true, maxTouchPoints: 5)
tap_at = lambda do |x, y|
  @page.command("Input.dispatchTouchEvent", type: "touchStart", touchPoints: [ { x: x, y: y } ])
  @page.command("Input.dispatchTouchEvent", type: "touchEnd", touchPoints: [])
  sleep 0.3
end
center = js(%{(() => { const box = document.querySelector(#{card.to_json}).getBoundingClientRect(); return [box.x + box.width / 2, box.y + box.height / 2]; })()})
tap_at.call(*center)
expect("a tap opens the card") { soon.call(&opened) }
tap_at.call(center[0] - 250, center[1])
expect("a tap outside closes it") { soon.call(&at_rest) }
@page.command("Emulation.setTouchEmulationEnabled", enabled: false)

# The mouse's part runs on the page loaded again. A browser with no
# pointing device of its own answers no hover media at all once a touch
# screen has come and gone, (hover: hover) among them, until the page
# loads again, and the card's scale under the pointer is a hover: style.
# A visitor with a mouse never had the touch screen. The server renders
# the card at rest, so its state says nothing of whether it listens yet:
# the wait is for its controller.
@page.refresh
expect("loaded again with no touch screen, the page takes a hovering pointer and the card is bound and at rest") do
  soon.call(20) do
    js(<<~JS) && at_rest.call
      (() => {
        const card = document.querySelector(#{card.to_json});
        return !!card && matchMedia("(hover: hover)").matches &&
          card.dataset.controller.split(" ").every((name) => window.Stimulus?.getControllerForElementAndIdentifier(card, name));
      })()
    JS
  end
end

hover card
expect("a resting pointer opens the card: the panel rises past 150 px and the picture moves to the top right corner") do
  soon.call(&opened)
end
expect("and the card scales to 1.02") { soon.call { js(%(getComputedStyle(document.querySelector(#{card.to_json})).scale)) == "1.02" } }
expect("the dashed frame shows round the picture") { soon.call { box.call(".cult-ui-shift-card-reveal")&.fetch("width")&.between?(81, 85) } }
pointer_away.call
expect("the pointer leaving closes it") { soon.call(&at_rest) }

# Keyboard: Tab from the top of the page reaches the panel's link first.
js(%{(() => { document.activeElement?.blur(); document.querySelector(#{card.to_json}).scrollIntoView({ block: "center" }); })()})
wait 0.3
press "Tab"
expect("Tab reaches the panel's link") { soon.call { active.include?("@mrncst") } }
expect("and keyboard focus inside the panel opens the card") { soon.call(&opened) }
press "Tab"
expect("Tab moves on to Post on Twitter") { soon.call { active.include?("Post on Twitter") } }
press "Tab"
expect("and to Open in Loom, the card still open") { soon.call { active.include?("Open in Loom") && opened.call } }
press "Tab"
expect("Tab out of the card closes it") do
  soon.call { !js(%(document.querySelector(#{card.to_json}).contains(document.activeElement))) && at_rest.call }
end

# Reduced motion: the last open landed at once, with no move and no growth.
hover card
expect("under reduced motion the picture lands in the corner with no move, and the panel grows at once") do
  soon.call(&opened) &&
    js(%{document.querySelector(#{top_image.to_json}).getAnimations().length === 0 && getComputedStyle(document.querySelector('[data-slot="cult-ui-shift-card-panel"]')).transitionProperty === "none"})
end
pointer_away.call
expect("and closes at once") { soon.call(&at_rest) }

# With motion on, each change moves the picture from where the other one
# was drawn: 0.3 s into the corner, 0.45 s back. The moves are recorded as
# they start, so a slow machine cannot miss them.
js(%{(() => { document.documentElement.dataset.motion = "full"; window.shiftCardMoves = []; const animate = Element.prototype.animate; Element.prototype.animate = function (frames, options) { if (this.hasAttribute("data-cult-ui-shift-card-layout-id")) window.shiftCardMoves.push({ alt: this.alt, duration: options.duration, translate: frames[0].translate, scale: frames[0].scale }); return animate.call(this, frames, options); }; })()})
hover card
expect("with motion on, the corner picture travels 0.3 s from the middle, where it was drawn larger") do
  soon.call do
    move = js("window.shiftCardMoves[0]")
    x, y = move && move["translate"].split.map(&:to_f)
    move && move["alt"] == "Animated Top " && move["duration"] == 300 && x.negative? && y.positive? &&
      move["scale"].split.map(&:to_f).all? { _1 > 1.5 }
  end
end
expect("and the panel grows over 0.3 s after 0.1 s") do
  js(%{(() => { const style = getComputedStyle(document.querySelector('[data-slot="cult-ui-shift-card-panel"]')); return style.transitionDuration === "0.3s" && style.transitionDelay === "0.1s"; })()})
end
pointer_away.call
expect("leaving sends the middle picture back over 0.45 s from the corner picture as it is drawn, mid-move or landed") do
  soon.call do
    move = js("window.shiftCardMoves[1]")
    x, y = move && move["translate"].split.map(&:to_f)
    move && move["alt"] == "Animated Middle" && move["duration"] == 450 && x.positive? && y.negative? &&
      move["scale"].split.map(&:to_f).all? { _1 < 1 }
  end
end
expect("and it lands in the middle") { soon.call(&at_rest) }
js(%(delete document.documentElement.dataset.motion))
