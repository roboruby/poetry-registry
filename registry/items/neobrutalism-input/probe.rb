# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the keyboard:
# a field is 40px high with a 2px ink border, a 5px corner, the card's surface
# and 8px 12px padding in 14px type at weight 500; Tab reaches it and draws a
# 2px ink ring 2px off; typing shows the text in the page's colour; the
# disabled field is at half strength and takes no typing; the file input's
# button has no border; in dark the ink and text follow the page. Every state
# that follows an event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      const placeholder = getComputedStyle(element, "::placeholder");
      return {
        width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        opacity: style.opacity, cursor: style.cursor, value: element.value,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor],
        placeholder: placeholder.color
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-input").append(probe);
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
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end

field = "#neobrutalism-input-default"
file = "#neobrutalism-input-file"
disabled = "#neobrutalism-input-disabled"
labelled = "#neobrutalism-input-label"
joined = "#neobrutalism-input-button"

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")

expect("a field is 200px by 40px on the card's surface with a 2px ink border and a 5px corner") do
  now = look.call(field)
  now["width"] == 200 && now["height"] == 40 && now["background"] == card && now["widths"] == %w[2px 2px 2px 2px] &&
    now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] && now["shadow"] == "none"
end
expect("it pads 8px 12px and sets 14px on 20px at weight 500 in the page's text colour") do
  now = look.call(field)
  now["padding"] == "8px 12px" && now["font"] == [ "14px", "20px", "500" ] && now["color"] == ink
end
expect("its placeholder is the text colour at half strength") do
  look.call(field)["placeholder"].end_with?("/ 0.5)")
end
expect("the labelled field is 40px high and the joined one fills what the button leaves") do
  look.call(labelled)["height"] == 40 && look.call(joined)["height"] == 40 && look.call(joined)["width"] > 200
end

press "Tab"
expect("Tab reaches the field and draws a 2px ink ring 2px off, with no shadow") do
  poll.call do
    now = look.call(field)
    focused.call(field) && now["outline"] == [ "solid", "2px", "2px", ink ] && now["shadow"] == "none" &&
      now["colors"].uniq == [ ink ]
  end
end
type "hello@example.com"
expect("typing shows the text in the page's colour") do
  poll.call do
    now = look.call(field)
    now["value"] == "hello@example.com" && now["color"] == ink
  end
end
press "Tab"
expect("Tab moves on to the file input, whose ring shows too") do
  poll.call { focused.call(file) && look.call(file)["outline"] == [ "solid", "2px", "2px", ink ] }
end
js(%((document.activeElement.blur(), true)))

expect("the disabled field is at half strength with a not-allowed cursor") do
  now = look.call(disabled)
  now["opacity"] == "0.5" && now["cursor"] == "not-allowed" && now["height"] == 40 && now["colors"].uniq == [ ink ]
end
click disabled
type "nope"
expect("and takes no typing") do
  look.call(disabled)["value"] == "" && !focused.call(disabled)
end

expect("the file input is 40px with the same border and its button has no border, a clear fill and bold 14px type") do
  now = look.call(file)
  button = js(<<~JS)
    (() => {
      const style = getComputedStyle(document.querySelector(#{file.to_json}), "::file-selector-button");
      return [style.borderTopWidth, style.backgroundColor, style.fontSize, style.fontWeight];
    })()
  JS
  now["height"] == 40 && now["widths"] == %w[2px 2px 2px 2px] && button == [ "0px", "rgba(0, 0, 0, 0)", "14px", "700" ]
end

js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border and text are the page's light colour on the dark card") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_card = token.call("background-color", "var(--card)")
    now = look.call(field)
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["color"] == dark_ink && now["background"] == dark_card
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
