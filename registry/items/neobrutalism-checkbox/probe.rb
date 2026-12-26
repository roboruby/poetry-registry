# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the pointer
# and the keyboard: an unchecked box is a 16px square with a 2px ink outline
# and no fill; a click fills it with the main blue and shows a black check, a
# second click clears it, and Space toggles it; a disabled box takes no click;
# an invalid box has a red outline; keyboard focus draws a 2px ink ring, 2px
# off; and in dark the ink follows the page's text while the fill stays.
# Every state that follows an event is polled to a deadline.
look = lambda do |id|
  js(<<~JS)
    (() => {
      const box = document.getElementById(#{id.to_json});
      const style = getComputedStyle(box);
      const rect = box.getBoundingClientRect();
      const svg = box.querySelector("svg");
      return {
        width: rect.width, height: rect.height, radius: style.borderTopLeftRadius,
        border: style.borderTopWidth, background: style.backgroundColor, opacity: style.opacity,
        cursor: style.cursor, shadow: style.boxShadow,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor],
        checked: box.getAttribute("aria-checked"),
        check: svg ? [svg.getBoundingClientRect().width, getComputedStyle(svg).color, getComputedStyle(svg).visibility] : null
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-checkbox").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
poll = lambda do |&check|
  deadline = Time.now + 2
  until check.call
    return false if Time.now > deadline

    sleep 0.05
  end
  true
end

ink = token.call("color", "var(--foreground)")
blue = "rgb(82, 148, 255)"
black = token.call("color", "oklch(0% 0 0)")
red = token.call("color", "oklch(63.7% 0.237 25.331)")

plain = look.call("neobrutalism-checkbox-plain")
expect("an unchecked box is 16px square, square cornered, with no fill and no border") do
  plain.values_at("width", "height") == [ 16, 16 ] && plain["radius"] == "0px" && plain["border"] == "0px" &&
    plain["background"] == "rgba(0, 0, 0, 0)" && plain["shadow"] == "none"
end
expect("its outline is 2px solid in the ink, on the box's edge") do
  plain["outline"] == [ "solid", "2px", "0px", ink ]
end

# Keyboard focus: Tab from the top of the page reaches the first box.
press "Tab"
expect("Tab reaches the first box") { poll.call { attr(":focus", "id") == "neobrutalism-checkbox-plain" } }
expect("its focus ring is 2px solid in the ink, 2px off the box") do
  poll.call { look.call("neobrutalism-checkbox-plain")["outline"] == [ "solid", "2px", "2px", ink ] && look.call("neobrutalism-checkbox-plain")["shadow"] == "none" }
end
js(%((document.activeElement.blur(), true)))

# A click fills it, a second clears it.
click "#neobrutalism-checkbox-plain"
expect("a click fills the box with the main blue and shows a black 16px check") do
  poll.call do
    now = look.call("neobrutalism-checkbox-plain")
    now["checked"] == "true" && now["background"] == blue && now["check"] && now["check"][0] == 16 &&
      now["check"][1] == black && now["check"][2] == "visible" && now["width"] == 16
  end
end
click "#neobrutalism-checkbox-plain"
expect("a second click clears it") do
  poll.call { (now = look.call("neobrutalism-checkbox-plain")) && now["checked"] == "false" && now["background"] == "rgba(0, 0, 0, 0)" }
end

# Space on the focused box toggles it.
focus "#neobrutalism-checkbox-plain"
press "Space"
expect("Space toggles the focused box on") { poll.call { look.call("neobrutalism-checkbox-plain")["checked"] == "true" } }
press "Space"
expect("and off again") { poll.call { look.call("neobrutalism-checkbox-plain")["checked"] == "false" } }
js(%((document.activeElement.blur(), true)))

# Disabled.
disabled = look.call("neobrutalism-checkbox-disabled")
expect("a disabled box is at half strength with a not-allowed cursor") do
  disabled["opacity"] == "0.5" && disabled["cursor"] == "not-allowed"
end
click "#neobrutalism-checkbox-disabled"
wait 0.3
expect("clicking it changes nothing") do
  now = look.call("neobrutalism-checkbox-disabled")
  now["checked"] == disabled["checked"] && now["background"] == disabled["background"]
end

# Invalid.
expect("the invalid box's outline is the original's red") do
  poll.call { look.call("neobrutalism-checkbox-invalid")["outline"] == [ "solid", "2px", "0px", red ] }
end

# Checked at load.
checked = look.call("neobrutalism-checkbox-description")
expect("a box checked on load has the blue fill, the black check and the ink outline") do
  checked["background"] == blue && checked["check"][1] == black && checked["outline"] == [ "solid", "2px", "0px", ink ]
end

# Dark: the ink follows the page's text; the fill and its black check stay.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the unchecked outline is the page's light text colour") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_ink != ink && look.call("neobrutalism-checkbox-plain")["outline"] == [ "solid", "2px", "0px", dark_ink ]
  end
end
expect("and the checked fill and its black check are unchanged") do
  dark = look.call("neobrutalism-checkbox-description")
  dark["background"] == blue && dark["check"][1] == black
end
js(%((document.documentElement.classList.remove("dark"), true)))
