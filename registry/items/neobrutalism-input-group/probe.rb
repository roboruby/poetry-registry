# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# keyboard and the pointer: every group is a 2px ink border with a 5px
# corner and no shadow, keyboard focus in the field rings the group, a
# solid button fills the addon edge to edge and stays put when hovered,
# and an invalid field turns the border red. Every state that follows an
# event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, translate: style.translate,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor],
        resize: style.resize
      };
    })()
  JS
end
# What a value resolves to in the demo's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-input-group").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
# Asks until the answer holds or three seconds pass.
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
scroll_to = lambda do |selector|
  js(%((document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
end
# The group around a control, found by a marker attribute.
mark = lambda do |control, name|
  js(%((document.querySelector(#{control.to_json}).closest('[data-slot="input-group"]').setAttribute("data-probe", #{name.to_json}), true)))
  "[data-probe=#{name}]"
end

search = "#neobrutalism-input-group-search"
docs = "#neobrutalism-input-group-docs"
address = "#neobrutalism-input-group-address"
ask = "#neobrutalism-input-group-ask"
first_name = "#neobrutalism-input-group-first-name"
submit = "#neobrutalism-input-group-submit"
copy = "#neobrutalism-input-group-copy"
send = "#neobrutalism-input-group-send"

search_group = mark.call(search, "search")
docs_group = mark.call(docs, "docs")
address_group = mark.call(address, "address")
ask_group = mark.call(ask, "ask")
first_group = mark.call(first_name, "first")
groups = [ search_group, docs_group, address_group, ask_group, first_group ]

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
line = [ "2px", ink ]

expect("every group is a 2px ink border with a 5px corner on the card's surface, with no shadow") do
  groups.all? do |group|
    now = look.call(group)
    now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] &&
      now["background"] == card && now["color"] == ink && now["shadow"] == "none"
  end
end
expect("the single-row groups are 40px high and the others grow") do
  [ search_group, docs_group, address_group ].all? { look.call(_1)["height"] == 40 } &&
    look.call(ask_group)["height"] > 100 && look.call(first_group)["height"] > 60
end
expect("the field is borderless, flat and square, 14px on 20px at weight 500, padded 8px 6px between two addons") do
  now = look.call(search)
  now["widths"] == %w[0px 0px 0px 0px] && now["shadow"] == "none" && now["corners"].uniq == [ "0px" ] &&
    now["background"] == "rgba(0, 0, 0, 0)" && now["font"] == [ "14px", "20px", "500" ] && now["padding"] == "8px 6px"
end
expect("the textarea is borderless, 80px at least, 8px by 12px and does not resize") do
  now = look.call(ask)
  now["widths"] == %w[0px 0px 0px 0px] && now["height"] >= 80 && now["padding"] == "8px 12px" && now["resize"] == "none"
end
expect("the block-start field sits 12px above its bottom edge's padding") do
  look.call(first_name)["padding"] == "8px 12px 12px"
end
expect("the search addon is 14px at weight 500 in the ink, 8px in on its outer side") do
  now = look.call("#{search_group} [data-slot=input-group-addon][data-align=inline-start]")
  now["color"] == ink && now["font"] == [ "14px", "20px", "500" ] && now["padding"] == "6px 0px 6px 8px"
end
expect("the block-end addon is ruled by a 2px ink line on top, 10px at the sides") do
  now = look.call("#{ask_group} [data-slot=input-group-addon]")
  now["widths"] == %w[2px 0px 0px 0px] && now["colors"][0] == ink && now["padding"] == "8px 10px"
end

expect("the solid Search button fills the addon edge to edge, square inside with a 2px rule, rounded outside") do
  now = look.call(submit)
  group = look.call(docs_group)
  now["height"] == 36 && now["corners"] == %w[0px 5px 5px 0px] && now["widths"] == %w[0px 0px 0px 2px] &&
    now["colors"][3] == ink && now["padding"].end_with?("12px") && now["shadow"] == "none" &&
    (now["x"] + now["width"] - (group["x"] + group["width"] - 2)).abs < 0.5
end
expect("the main blue fills it with black words") do
  now = look.call(submit)
  now["background"] != card && now["color"] == token.call("color", "oklch(0% 0 0)")
end
expect("the neutral copy button is 32px wide and 36px high on the card, ruled on its inner side") do
  now = look.call(copy)
  now["width"] == 32 && now["height"] == 36 && now["background"] == card && now["widths"] == %w[0px 0px 0px 2px] &&
    now["corners"] == %w[0px 5px 5px 0px] && now["shadow"] == "none"
end
expect("the send button in the block addon is a 32px square with its own 2px border and 5px corner") do
  now = look.call(send)
  now["width"] == 32 && now["height"] == 32 && now["widths"] == %w[2px 2px 2px 2px] && now["corners"].uniq == [ "5px" ] &&
    now["colors"].uniq == [ ink ] && now["shadow"] == "none"
end

# Hover: a button of a group neither slides nor takes a shadow.
scroll_to.call(submit)
before = look.call(submit)
hover submit
wait 0.3
expect("hovering the solid button moves nothing and draws no shadow") do
  now = look.call(submit)
  js(%(document.querySelector(#{submit.to_json}).matches(":hover"))) &&
  now["shadow"] == "none" && (now["x"] - before["x"]).abs < 0.01 && (now["y"] - before["y"]).abs < 0.01
end
scroll_to.call(send)
before = look.call(send)
hover send
wait 0.3
expect("hovering the send button moves nothing and draws no shadow") do
  now = look.call(send)
  now["shadow"] == "none" && (now["x"] - before["x"]).abs < 0.01 && (now["y"] - before["y"]).abs < 0.01
end

# Keyboard focus in the field rings the group.
scroll_to.call(search)
before = look.call(search_group)
focus search
expect("keyboard focus in the field draws a 2px ink ring 2px off the group, and the border stays put") do
  poll.call do
    now = look.call(search_group)
    focused.call(search) && now["outline"] == [ "solid", "2px", "2px", ink ] && now["widths"] == %w[2px 2px 2px 2px] &&
      now["colors"].uniq == [ ink ] && now["shadow"] == "none" && now["x"] == before["x"]
  end
end
expect("the field itself draws no ring of its own") do
  now = look.call(search)
  now["outline"][0] == "none" || now["outline"][1] == "0px"
end
# A click on the group's icon leaves the field alone; blur takes the ring away.
js(%((document.activeElement.blur(), true)))
expect("blurring takes the ring away") do
  poll.call { look.call(search_group)["outline"][1] == "0px" || look.call(search_group)["outline"][0] == "none" }
end

# The invalid state turns the border red, never the field.
js(%((document.querySelector(#{search.to_json}).setAttribute("aria-invalid", "true"), true)))
expect("an invalid field turns the group's border red and keeps the field flat") do
  poll.call do
    now = look.call(search_group)
    red = token.call("color", "oklch(63.7% 0.237 25.331)")
    now["colors"].uniq == [ red ] && now["shadow"] == "none" && look.call(search)["widths"] == %w[0px 0px 0px 0px]
  end
end
js(%((document.querySelector(#{search.to_json}).removeAttribute("aria-invalid"), true)))

# Tab reaches the button's ring: a flat or solid button draws a 2px ink outline.
scroll_to.call(docs)
focus docs
press "Tab"
expect("Tab from the field reaches the Search button with a 2px ink outline") do
  poll.call do
    now = look.call(submit)
    focused.call(submit) && now["outline"] == [ "solid", "2px", "2px", ink ]
  end
end
js(%((document.activeElement.blur(), true)))

# A disabled field dims the group to half.
js(%((document.querySelector(#{first_name.to_json}).disabled = true, true)))
expect("a disabled field dims its group to half") do
  poll.call { js(%(getComputedStyle(document.querySelector(#{first_group.to_json})).opacity)) == "0.5" }
end
js(%((document.querySelector(#{first_name.to_json}).disabled = false, true)))

# In dark the ink follows the page's text and the surface is the dark card.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border, the rule and the ring are the light text colour on the dark card") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_card = token.call("background-color", "var(--card)")
    now = look.call(docs_group)
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["background"] == dark_card && now["color"] == dark_ink &&
      look.call(submit)["colors"][3] == dark_ink
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
