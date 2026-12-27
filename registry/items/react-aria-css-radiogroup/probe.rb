# frozen_string_literal: true

# Shipping options is the original's own example: each radio carries a
# description. Poetry renders it as a line of its own after the label, named
# by the radio's aria-describedby, and the restyle draws it as the original
# does: 26px in, under the label's first letter, 4px under the label's row,
# in the small type and the text colour. A press on it chooses nothing, the
# arrows still move the choice, a disabled radio pales it as far as its
# label, and an invalid group hides it.
radio = ->(value) { %([data-slot="radio-group-item"][data-value="#{value}"]) }
label = ->(value) { %(#{radio.(value)} ~ label[data-slot="label"]) }
line = ->(value) { %(#{radio.(value)} ~ [data-slot="radio-group-item-description"]) }
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }
# What a token, or any colour written with tokens, paints in the scheme the page is in.
paint = lambda do |colour|
  js(<<~JS)
    (() => {
      const swatch = document.createElement("span");
      swatch.style.color = #{(colour.start_with?("--") ? "var(#{colour})" : colour).to_json};
      document.body.append(swatch);
      const colour = getComputedStyle(swatch).color;
      swatch.remove();
      return colour;
    })()
  JS
end
# Where a row's parts sit, from the row's own left edge: the radio's box,
# the first letter of the label, and the description: where it starts,
# how far under the label's row (the lower of the radio and the label)
# and how tall it is.
place = lambda do |value|
  js(<<~JS)
    (() => {
      const dot = document.querySelector(#{radio.(value).to_json});
      const row = dot.parentElement;
      const name = row.querySelector('label[data-slot="label"]');
      const words = document.createRange();
      words.selectNodeContents(name);
      const line = row.querySelector('[data-slot="radio-group-item-description"]');
      const [outer, circle, box, letters] = [row, dot, name, words].map((part) => part.getBoundingClientRect());
      const under = line && getComputedStyle(line).display !== "none" && line.getBoundingClientRect();
      const round = (number) => Math.round(number * 10) / 10;
      return {
        dot: [round(circle.left - outer.left), round(circle.width), round(circle.height)],
        label: round(letters.left - outer.left),
        line: under ? [round(under.left - outer.left), round(under.top - Math.max(circle.bottom, box.bottom)), round(under.height)] : null,
        height: round(outer.height),
      };
    })()
  JS
end
# The description a radio names, when it names one and it is not inside the label.
described = lambda do |value|
  js(<<~JS)
    (() => {
      const dot = document.querySelector(#{radio.(value).to_json});
      const named = (dot.getAttribute("aria-describedby") || "").split(" ").filter(Boolean).map((id) => document.getElementById(id));
      const line = dot.parentElement.querySelector('[data-slot="radio-group-item-description"]');
      if (named.length !== 1 || named[0] !== line || line.closest("label")) return null;
      return line.textContent.trim();
    })()
  JS
end
checked = ->(value) { attr(radio.(value), "aria-checked") == "true" }
posted = -> { js(%((document.querySelector('input[type="radio"][name="pet[shipping]"]:checked') || {}).value || null)) }
focused = -> { js(%(document.activeElement && document.activeElement.getAttribute("data-value"))) }
group = %([data-slot="radio-group"]:has(#{radio.("standard")}))

expect("each shipping radio names its own description, a line outside its label") do
  described.("standard") == "Delivers in 5–7 business days" && described.("expedited") == "Delivers in 2–3 business days" &&
    described.("overnight") == "Next-day delivery"
end
expect("and is still named by its label alone") { text(label.("standard")) == "Standard Shipping (Free)" }
expect("a radio with no description names none") { attr(radio.("dogs"), "aria-describedby").nil? }

standard = place.("standard")
note("the described row", standard)
expect("the description starts under the label's first letter, 26px in: the 18px radio and the 8px gap") do
  standard["dot"] == [ 0, 18, 18 ] && standard["label"] == 26 && standard["line"][0] == 26
end
expect("4px under the label's 18px row, and the row ends where the line does") do
  standard["line"][1] == 4 && standard["line"][2] > 0 && standard["height"] == (18 + 4 + standard["line"][2]).round(1)
end
expect("a row with no description is as it was: the same radio, the same 26px, 18px tall") do
  plain = place.("dogs")
  plain["dot"] == standard["dot"] && plain["label"] == 26 && plain["line"].nil? && plain["height"] == 18
end
expect("the description reads in the original's small type") do
  style.(line.("standard"), "fontSize") == "12px" && style.(line.("standard"), "lineHeight") == "normal"
end
expect("and in the text colour, as its label does") do
  style.(line.("standard"), "color") == paint.("--foreground") && style.(label.("standard"), "color") == paint.("--foreground")
end
js(%((document.documentElement.classList.add("dark"), true)))
expect("in the dark scheme too") do
  style.(line.("standard"), "color") == paint.("--foreground") && style.(label.("standard"), "color") == paint.("--foreground")
end
js(%((document.documentElement.classList.remove("dark"), true)))

expect("Standard is the choice the page loads with") { checked.("standard") && posted.() == "standard" }
click line.("expedited")
expect("a press on a description chooses nothing") { checked.("standard") && !checked.("expedited") && posted.() == "standard" }
click label.("expedited")
expect("a press on the label chooses its radio") { checked.("expedited") && !checked.("standard") && posted.() == "expedited" }
focus radio.("expedited")
press "ArrowUp"
expect("ArrowUp moves the choice, and focus with it, to Standard") do
  checked.("standard") && !checked.("expedited") && posted.() == "standard" && focused.() == "standard"
end
press "ArrowDown"
expect("ArrowDown moves it back to Expedited") { checked.("expedited") && posted.() == "expedited" && focused.() == "expedited" }
press "ArrowDown"
expect("and once more passes the disabled Overnight round to Standard") do
  checked.("standard") && !checked.("overnight") && posted.() == "standard" && focused.() == "standard"
end

click radio.("overnight")
click label.("overnight")
expect("a press on the disabled radio or its label chooses nothing") { checked.("standard") && !checked.("overnight") && posted.() == "standard" }
expect("a disabled radio pales its description as far as its label, and no other radio's") do
  style.(line.("overnight"), "opacity") == "0.5" && style.(label.("overnight"), "opacity") == "0.5" &&
    style.(line.("standard"), "opacity") == "1"
end

# An invalid group, as Poetry marks one a model's error reaches: its root says aria-invalid.
js(%((document.querySelector(#{group.to_json}).setAttribute("aria-invalid", "true"), true)))
expect("an invalid group hides its radios' descriptions, and each row closes to its radio's 18px") do
  style.(line.("standard"), "display") == "none" && place.("standard")["height"] == 18
end
js(%((document.querySelector(#{group.to_json}).removeAttribute("aria-invalid"), true)))
expect("valid again, the descriptions are back where they were") { place.("standard") == standard }
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [
  '.react-aria-css-radiogroup [data-slot="radio-group-item"]',
  '.react-aria-css-radiogroup [data-slot="radio-group-indicator"] > span'
]
lengths = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      if (#{setting.to_json}) root.dataset.motion = #{setting.to_json};
      const read = #{parts_that_move.to_json}.map((part) => getComputedStyle(document.querySelector(part)).transitionDuration);
      delete root.dataset.motion;
      return read;
    })()
  JS
end
expect("with motion reduced a radio fills and its dot lands at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] * 2 && lengths.call("full") == [ "0.2s", "0.2s" ]
end
