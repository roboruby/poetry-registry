# frozen_string_literal: true

# The controls are held by what the browser computes (32px squares in the
# main fill, a 2px ink border, a 5px corner, no shadow, dimmed when they
# cannot page) and by what they do: next moves the strip and enables
# previous, ArrowRight on the viewport does the same, and hovering a
# control moves nothing. In dark the ink follows the page's text.
# Every state that follows an event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, opacity: style.opacity,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        disabled: element.disabled, rotate: style.rotate
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-carousel").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
scroll_of = lambda do |root, axis = "Left"|
  js("document.querySelector(#{(root + ' [data-slot="carousel-content"]').to_json}).scroll#{axis}")
end
to_view = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.3
end

root = "#neobrutalism-carousel-default"
previous = "#{root} [data-slot=\"carousel-previous\"]"
following = "#{root} [data-slot=\"carousel-next\"]"
viewport = "#{root} [data-slot=\"carousel-content\"]"
to_view.call(root)

ink = token.call("color", "var(--foreground)")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")

expect("each control is a 32px square in the main fill with black on it, a 2px ink border, a 5px corner and no shadow") do
  [ previous, following ].all? do |selector|
    now = look.call(selector)
    now["width"] == 32 && now["height"] == 32 && now["background"] == main && now["color"] == black &&
      now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] && now["shadow"] == "none"
  end
end
expect("the controls sit 48px outside the strip, centred on its height") do
  strip = js("(() => { const b = document.querySelector(#{viewport.to_json}).getBoundingClientRect(); return { x: b.left, right: b.right, mid: b.top + b.height / 2 }; })()")
  back = look.call(previous)
  forward = look.call(following)
  (back["x"] - (strip["x"] - 48)).abs < 1 && (forward["x"] + 32 - (strip["right"] + 48)).abs < 1 &&
    (back["y"] + 16 - strip["mid"]).abs < 1 && (forward["y"] + 16 - strip["mid"]).abs < 1
end
expect("at rest the previous is disabled at half opacity and the next is enabled at full") do
  back = look.call(previous)
  forward = look.call(following)
  back["disabled"] == true && back["opacity"] == "0.5" && forward["disabled"] == false && forward["opacity"] == "1"
end
expect("an arrow is drawn on each control") do
  js(<<~JS)
    [#{previous.to_json}, #{following.to_json}].every((selector) => {
      const after = getComputedStyle(document.querySelector(selector), "::after");
      return after.width === "16px" && after.height === "16px" && after.maskImage !== "none";
    })
  JS
end

# Hover moves nothing.
before = look.call(following)
hover following
wait 0.3
expect("hovering the next moves nothing and draws no shadow") do
  now = look.call(following)
  js(%(document.querySelector(#{following.to_json}).matches(":hover"))) && now["x"] == before["x"] &&
    now["y"] == before["y"] && now["shadow"] == "none" && now["background"] == main
end

# Clicking next moves the strip and enables previous.
start = scroll_of.call(root)
click following
expect("clicking next moves the strip and enables the previous") do
  poll.call { scroll_of.call(root) > start + 100 && look.call(previous)["disabled"] == false && look.call(previous)["opacity"] == "1" }
end
click previous
expect("clicking previous brings the strip back and disables it again") do
  poll.call { scroll_of.call(root) < 5 && look.call(previous)["disabled"] == true }
end

# ArrowRight on the focused viewport does the same.
focus viewport
press "ArrowRight"
expect("ArrowRight on the viewport pages forward and enables the previous") do
  poll.call { scroll_of.call(root) > 100 && look.call(previous)["disabled"] == false }
end
press "ArrowLeft"
expect("ArrowLeft pages back") { poll.call { scroll_of.call(root) < 5 } }

# The vertical strip's controls sit above and below, turned.
vertical = "#neobrutalism-carousel-vertical"
down = "#{vertical} [data-slot=\"carousel-next\"]"
up = "#{vertical} [data-slot=\"carousel-previous\"]"
to_view.call(vertical)
expect("vertical, the previous sits above the strip and the next below, both 32px and turned 90 degrees") do
  strip = js("(() => { const b = document.querySelector(#{(vertical + ' [data-slot="carousel-content"]').to_json}).getBoundingClientRect(); return { top: b.top, bottom: b.bottom }; })()")
  top = look.call(up)
  bottom = look.call(down)
  top["y"] < strip["top"] && bottom["y"] > strip["bottom"] - 1 && top["width"] == 32 && bottom["height"] == 32 &&
    top["rotate"] == "90deg" && bottom["rotate"] == "90deg"
end
start = scroll_of.call(vertical, "Top")
click down
expect("clicking the lower control moves the vertical strip") do
  poll.call { scroll_of.call(vertical, "Top") > start + 50 && look.call(up)["disabled"] == false }
end

# In dark the border follows the page's text and the fill stays.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border is the page's light text colour and the fill and arrow keep their colours") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    now = look.call(following)
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["background"] == main && now["color"] == black
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
