# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# keyboard: a field is 80px high with a 2px ink border, a 5px corner, the
# card's surface and 8px 12px padding in 14px type at weight 500; Tab reaches
# it and draws a 2px ink ring 2px off; typing shows the text in the page's
# colour and the field does not grow; the invalid field's border is red where
# the plain one's is the ink; the disabled field is at half strength and
# takes no typing; in dark the ink and text follow the page. Every state that
# follows an event is polled to a deadline.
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
        opacity: style.opacity, cursor: style.cursor, value: element.value, resize: style.resize,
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
      document.querySelector(".neobrutalism-textarea").append(probe);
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

field = "#neobrutalism-textarea-default"
disabled = "#neobrutalism-textarea-disabled"
described = "#neobrutalism-textarea-message"
invalid = "#neobrutalism-textarea-invalid"
joined = "#neobrutalism-textarea-button"

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
red = token.call("color", "oklch(63.7% 0.237 25.331)")

expect("a field is 80px high on the card's surface with a 2px ink border and a 5px corner") do
  now = look.call(field)
  now["height"] == 80 && now["background"] == card && now["widths"] == %w[2px 2px 2px 2px] &&
    now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] && now["shadow"] == "none"
end
expect("it pads 8px 12px and sets 14px on 20px at weight 500 in the page's text colour") do
  now = look.call(field)
  now["padding"] == "8px 12px" && now["font"] == [ "14px", "20px", "500" ] && now["color"] == ink
end
expect("its placeholder is the text colour at half strength and the reader can resize it") do
  now = look.call(field)
  now["placeholder"].end_with?("/ 0.5)") && now["resize"] == "vertical"
end
expect("the described and the joined fields are 80px high too") do
  look.call(described)["height"] == 80 && look.call(joined)["height"] == 80
end
expect("the invalid field's border is red where the plain one's is the ink") do
  now = look.call(invalid)
  now["colors"].uniq == [ red ] && now["colors"].uniq != look.call(field)["colors"].uniq &&
    now["widths"] == %w[2px 2px 2px 2px] && now["shadow"] == "none"
end

js(%(document.querySelector(#{field.to_json}).scrollIntoView({block: "center"})))
wait 0.2
js(%(document.querySelector(#{field.to_json}).focus(), true))
press "Tab"
js(%(document.querySelector(#{field.to_json}).scrollIntoView({block: "center"})))
wait 0.2
js(%(document.body.focus(), document.activeElement.blur(), true))
press "Tab"
expect("Tab reaches a field and draws a 2px ink ring 2px off, with no shadow") do
  poll.call do
    target = js("document.activeElement.matches('textarea[data-slot=textarea]') ? '#' + document.activeElement.id : ''")
    next false if target.to_s.empty?
    now = look.call(target)
    now["outline"] == [ "solid", "2px", "2px", ink ] && now["shadow"] == "none"
  end
end
js(%(document.activeElement.blur(), true))
js(%(document.querySelector(#{field.to_json}).focus(), true))
type "hello there"
expect("typing shows the text in the page's colour and the field keeps its height") do
  poll.call do
    now = look.call(field)
    now["value"] == "hello there" && now["color"] == ink && now["height"] == 80
  end
end
js(%(document.activeElement.blur(), true))

expect("the disabled field is at half strength with a not-allowed cursor") do
  now = look.call(disabled)
  now["opacity"] == "0.5" && now["cursor"] == "not-allowed" && now["height"] == 80 && now["colors"].uniq == [ ink ]
end
expect("the label of the disabled field's wrapper is at half strength too") do
  js(%(getComputedStyle(document.querySelector("label[for='neobrutalism-textarea-disabled']")).opacity)) == "0.5"
end
click disabled
type "nope"
expect("and takes no typing") do
  look.call(disabled)["value"] == "" && !focused.call(disabled)
end

js(%(document.documentElement.classList.add("dark"), true))
expect("in dark the border and text are the page's light colour on the dark card") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_card = token.call("background-color", "var(--card)")
    now = look.call(field)
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["color"] == dark_ink && now["background"] == dark_card
  end
end
js(%(document.documentElement.classList.remove("dark"), true))
