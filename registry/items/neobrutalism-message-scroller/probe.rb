# frozen_string_literal: true

# The scroller opens at the newest message with the jump button hidden; scrolled
# up, the button shows as a 32px flat circle with a 2px ink border, does not move
# on hover, and a click brings the viewport back to the end. Every state that
# follows an event is polled to a deadline.
def eventually(what, seconds: 4)
  deadline = Time.now + seconds
  ok = false
  loop do
    ok = yield
    break if ok || Time.now > deadline

    wait(0.15)
  end
  expect(what) { ok }
end

root = '[data-slot="message-scroller"]'
viewport = '[data-slot="message-scroller-viewport"]'
button = '[data-slot="message-scroller-button"]'

look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        width: Math.round(box.width), height: Math.round(box.height),
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        borderWidth: style.borderTopWidth, borderColor: style.borderTopColor, radius: style.borderTopLeftRadius,
        opacity: style.opacity, events: style.pointerEvents
      };
    })()
  JS
end

at_end = lambda do
  js(<<~JS)
    (() => {
      const view = document.querySelector(#{viewport.to_json});
      return view.scrollHeight - view.clientHeight - view.scrollTop < 4;
    })()
  JS
end

js(%(document.querySelector('#{root}').scrollIntoView({ block: "center" })))
wait(0.3)

eventually("rests scrolled to the newest message") { at_end.call == true }
eventually("the jump button is hidden at the end") { attr(button, "data-active") == "false" }
eventually("a hidden jump button is clear and cannot be clicked") do
  now = look.call(button)
  now["opacity"].to_f.zero? && now["events"] == "none"
end

js(%(document.querySelector('#{viewport}').scrollTop = 0))
eventually("the jump button shows once scrolled up") { attr(button, "data-active") == "true" }
eventually("the shown button is opaque") { look.call(button)["opacity"].to_f > 0.99 }

shown = look.call(button)
note("button look", shown.inspect)
expect("the jump button is a 32px circle") { shown["width"] == 32 && shown["height"] == 32 && shown["radius"].to_f >= 16 }
expect("it has a 2px ink border and no shadow") { shown["borderWidth"] == "2px" && shown["shadow"] == "none" }
expect("its fill is opaque") { shown["background"] != "rgba(0, 0, 0, 0)" }
expect("its border is the text colour") { shown["borderColor"] == shown["color"] }

hover button
wait(0.4)
hovered = look.call(button)
expect("hovering changes neither its fill, its shadow nor its place") do
  hovered["background"] == shown["background"] && hovered["shadow"] == "none" && hovered["width"] == 32
end

click button
eventually("the jump returns to the newest message") { at_end.call == true }
eventually("the button hides again at the end") { attr(button, "data-active") == "false" }
