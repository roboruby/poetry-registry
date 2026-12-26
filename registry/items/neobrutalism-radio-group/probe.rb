# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the pointer
# and the keyboard: an item is a 16px circle with a 2px ink border and no fill,
# a checked one shows an 8px ink dot, a click moves the choice, ArrowUp moves
# it back, Tab shows a 2px ink ring 2px off, a checked choice card takes the
# main blue with black text while the others stay white, a disabled item takes
# no click and an invalid item is red. Every state that follows an event is
# polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const el = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(el);
      const rect = el.getBoundingClientRect();
      const dot = el.querySelector('[data-slot="radio-group-indicator"] > span');
      const dotStyle = dot ? getComputedStyle(dot) : null;
      const dotRect = dot ? dot.getBoundingClientRect() : null;
      return {
        width: rect.width, height: rect.height, radius: style.borderTopLeftRadius,
        border: [style.borderTopWidth, style.borderTopStyle, style.borderTopColor],
        background: style.backgroundColor, color: style.color, opacity: style.opacity,
        cursor: style.cursor, shadow: style.boxShadow, corner: style.borderTopLeftRadius,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor],
        checked: el.getAttribute("aria-checked"),
        dot: dot && dotRect.width > 0 ? [dotRect.width, dotRect.height, dotStyle.backgroundColor] : null
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-radio-group").append(probe);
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
card = lambda do |id|
  js(<<~JS)
    (() => {
      const el = document.getElementById(#{id.to_json}).closest('[data-slot="radio-group-card"]');
      const style = getComputedStyle(el);
      return { background: style.backgroundColor, color: style.color, border: [style.borderTopWidth, style.borderTopColor],
               corner: style.borderTopLeftRadius, shadow: style.boxShadow, padding: style.padding };
    })()
  JS
end
scroll = ->(selector) { js(%(document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)); wait 0.2 }

ink = token.call("color", "var(--foreground)")
blue = "rgb(82, 148, 255)"
black = token.call("color", "oklch(0% 0 0)")
red = token.call("color", "oklch(63.7% 0.237 25.331)")
white = token.call("color", "var(--card)")

comfortable = "#neobrutalism-radio-group-default-comfortable"
compact = "#neobrutalism-radio-group-default-compact"
default = "#neobrutalism-radio-group-default-default"

# Default.
scroll.call(comfortable)
now = look.call(comfortable)
expect("an item is a 16px circle with a 2px solid ink border and no fill") do
  now.values_at("width", "height") == [ 16, 16 ] && now["radius"] != "0px" && now["border"] == [ "2px", "solid", ink ] &&
    now["background"] == "rgba(0, 0, 0, 0)" && now["shadow"] == "none"
end
expect("the checked item shows an 8px dot in the ink") { now["checked"] == "true" && now["dot"] == [ 8, 8, ink ] }
expect("an unchecked item shows no dot") { look.call(compact)["dot"].nil? }

click compact
expect("a click on Compact checks it, shows its dot and clears Comfortable's") do
  poll.call { look.call(compact)["checked"] == "true" && look.call(compact)["dot"] == [ 8, 8, ink ] && look.call(comfortable)["dot"].nil? }
end
focus compact
press "ArrowUp"
expect("ArrowUp moves the choice back to Comfortable") do
  poll.call { look.call(comfortable)["checked"] == "true" && look.call(compact)["checked"] == "false" && look.call(comfortable)["dot"] }
end
js(%((document.activeElement.blur(), true)))

# Keyboard focus ring: an arrow key moves focus by keyboard, so the ring shows.
scroll.call(default)
focus comfortable
press "ArrowDown"
expect("an arrow key moves focus to Compact and draws a 2px ink ring, 2px off") do
  poll.call { attr(":focus", "id") == "neobrutalism-radio-group-default-compact" && look.call(compact)["outline"] == [ "solid", "2px", "2px", ink ] }
end
press "ArrowUp"
expect("the ring follows back to Comfortable") do
  poll.call { look.call(comfortable)["outline"] == [ "solid", "2px", "2px", ink ] && look.call(compact)["outline"][1] != "2px" }
end
js(%((document.activeElement.blur(), true)))

# Choice card.
plus = "#neobrutalism-radio-group-card-plus"
pro = "#neobrutalism-radio-group-card-pro"
scroll.call(pro)
before = card.call("neobrutalism-radio-group-card-plus")
expect("the checked card has the main fill, an ink border, a 5px corner and black text") do
  before["background"] == blue && before["color"] == black && before["border"] == [ "2px", ink ] && before["corner"] == "5px" && before["shadow"] == "none"
end
expect("its dot is black on the main fill") { look.call(plus)["dot"] == [ 8, 8, black ] }
expect("an unchecked card is the white surface with ink text") do
  now = card.call("neobrutalism-radio-group-card-pro")
  now["background"] == white && now["color"] == ink && now["border"] == [ "2px", ink ]
end
click pro
expect("clicking Pro gives it the main fill and returns Plus to the white surface") do
  poll.call { card.call("neobrutalism-radio-group-card-pro")["background"] == blue && card.call("neobrutalism-radio-group-card-plus")["background"] == white }
end
expect("Pro's text is black and Plus's is the ink") do
  card.call("neobrutalism-radio-group-card-pro")["color"] == black && card.call("neobrutalism-radio-group-card-plus")["color"] == ink
end

# Disabled.
off = "#neobrutalism-radio-group-disabled-1"
scroll.call(off)
disabled = look.call(off)
expect("a disabled item is at half strength with a not-allowed cursor") { disabled["opacity"] == "0.5" && disabled["cursor"] == "not-allowed" }
js(%(document.querySelector(#{off.to_json}).click(), true))
wait 0.3
expect("clicking it leaves it unchecked") { look.call(off)["checked"] == "false" }

# Invalid.
scroll.call("#neobrutalism-radio-group-invalid-email")
expect("an invalid item's border and dot are the original's red") do
  poll.call { (now = look.call("#neobrutalism-radio-group-invalid-email")) && now["border"] == [ "2px", "solid", red ] && now["dot"] == [ 8, 8, red ] }
end

# Dark: the ink follows the page; the card keeps its fill and black text.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the dot and border are the page's light ink") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_ink != ink && look.call(default)["border"] == [ "2px", "solid", dark_ink ] && look.call("#neobrutalism-radio-group-default-comfortable")["dot"] == [ 8, 8, dark_ink ]
  end
end
expect("and the checked card keeps the main fill with black text and a black dot") do
  now = card.call("neobrutalism-radio-group-card-pro")
  now["background"] == blue && now["color"] == black && look.call(pro)["dot"] == [ 8, 8, black ]
end
js(%((document.documentElement.classList.remove("dark"), true)))
