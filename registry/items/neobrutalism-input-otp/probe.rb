# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by typing: at
# rest a slot is a 40px square on the card's surface with a 2px ink border
# on its top, bottom and right, the first of a group also on its left with a
# 5px outer corner, and the separator draws the dot. A click makes the first
# slot active with a 1px ink ring, typing 123 fills three slots and moves
# the active slot to the fourth, Backspace clears the 3, a disabled row takes
# no typing, and an invalid slot's border is the original's red. Every state
# that follows an event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        width: box.width, height: box.height, text: element.firstChild ? element.firstChild.textContent : "",
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        font: [style.fontSize, style.lineHeight, style.fontWeight], z: style.zIndex, active: element.getAttribute("data-active"),
        opacity: style.opacity
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-input-otp").append(probe);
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
# The nth slot of a row, counted across its groups.
nth = lambda do |id, index|
  js(%(document.getElementById(#{id.to_json}).parentElement.querySelectorAll('[data-slot="input-otp-slot"]')[#{index}].setAttribute("data-probe", "#{id}-#{index}"), true))
  %([data-probe="#{id}-#{index}"])
end

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
red = token.call("color", "oklch(63.7% 0.237 25.331)")
default = "neobrutalism-input-otp-default"

js(%(document.getElementById("#{default}").scrollIntoView({block: "center"}), true))
wait 0.2

first = look.call(nth.call(default, 0))
second = look.call(nth.call(default, 1))
last = look.call(nth.call(default, 5))
expect("a slot is a 40px square on the card's surface in 14px on 20px at weight 500") do
  first.values_at("width", "height") == [ 40, 40 ] && first["background"] == card && first["font"] == [ "14px", "20px", "500" ] && first["shadow"] == "none"
end
expect("the first slot of a group has a 2px border on all four sides in the ink and a 5px left corner") do
  first["widths"] == %w[2px 2px 2px 2px] && first["colors"].uniq == [ ink ] && first["corners"] == %w[5px 0px 0px 5px]
end
expect("a slot inside a group has no left border and square corners") do
  second["widths"] == %w[2px 2px 2px 0px] && second["corners"] == %w[0px 0px 0px 0px]
end
expect("the last slot of the row has a 5px right corner") { last["corners"] == %w[0px 5px 5px 0px] }

dot = js(<<~JS)
  (() => {
    const separator = document.querySelector("##{default}").parentElement.querySelector('[data-slot="input-otp-separator"]');
    const after = getComputedStyle(separator, "::before");
    const child = separator.firstElementChild ? getComputedStyle(separator.firstElementChild).display : "none";
    const box = separator.getBoundingClientRect();
    return { width: box.width, height: box.height, child, mask: after.maskImage || after.webkitMaskImage, color: getComputedStyle(separator).color, fill: after.backgroundColor };
  })()
JS
expect("the separator is a 16px box that hides Poetry's dash and draws the dot in the text colour") do
  dot["width"] == 16 && dot["height"] == 16 && dot["child"] == "none" && dot["mask"].to_s.include?("circle") && dot["fill"] == ink
end

click "##{default}"
expect("a click makes the first slot active with a 1px ink ring") do
  poll.call do
    now = look.call(nth.call(default, 0))
    now["active"] == "true" && now["shadow"].to_s.include?("0px 0px 0px 1px") && now["shadow"].to_s.include?(ink) && now["colors"].uniq == [ ink ] && now["z"] == "10"
  end
end
type "123"
expect("typing 123 fills three slots and the fourth becomes active") do
  poll.call do
    chars = (0..3).map { |i| look.call(nth.call(default, i)) }
    chars.first(3).map { |c| c["text"] } == %w[1 2 3] && chars[3]["active"] == "true" && chars[0]["active"] == "false"
  end
end
press "Backspace"
expect("Backspace clears the 3 and moves the active slot back") do
  poll.call do
    chars = (0..3).map { |i| look.call(nth.call(default, i)) }
    chars[2]["text"] == "" && chars[1]["text"] == "2" && chars[2]["active"] == "true"
  end
end
js(%(document.activeElement.blur(), true))

disabled = "neobrutalism-input-otp-disabled"
js(%(document.getElementById("#{disabled}").scrollIntoView({block: "center"}), true))
wait 0.2
off = js(%(({ opacity: getComputedStyle(document.getElementById("#{disabled}").parentElement).opacity, cursor: getComputedStyle(document.getElementById("#{disabled}")).cursor })))
expect("a disabled row is at half strength with a not-allowed cursor") { off["opacity"] == "0.5" && off["cursor"] == "not-allowed" }
expect("a disabled row keeps its value and takes no typing") do
  click "##{disabled}"
  type "9"
  wait 0.3
  value("##{disabled}") == "123456"
end

invalid = "neobrutalism-input-otp-invalid"
js(%(document.getElementById("#{invalid}").scrollIntoView({block: "center"}), true))
wait 0.2
bad = look.call(nth.call(invalid, 0))
expect("an invalid slot's border is the original's red") { poll.call { look.call(nth.call(invalid, 0))["colors"].uniq == [ red ] } }
expect("the invalid slots keep the 40px size and the joined borders") { bad["widths"] == %w[2px 2px 2px 2px] && bad["width"] == 40 }

js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the ink and the slot's surface follow the page") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_card = token.call("background-color", "var(--card)")
    now = look.call(nth.call(default, 0))
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["background"] == dark_card
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
