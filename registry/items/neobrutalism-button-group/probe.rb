# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard: inside a group every member rests flat, each
# join is one 2px line, only the run's outer corners are rounded, and
# hovering a member moves nothing. The dropdown menu's trigger, which sits
# inside the menu's own wrapper, is joined like a button, opens its menu on
# a click and takes focus back on Escape. A member with keyboard focus
# rises over its neighbours. In dark the ink follows the page's text.
# Every state that follows an event is polled to a deadline.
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
        position: style.position, z: style.zIndex,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineColor]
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
      document.querySelector(".neobrutalism-button-group").append(probe);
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
# Whether a member sits where it was, to a hundredth of a pixel.
still = lambda do |now, before|
  (now["x"] - before["x"]).abs < 0.01 && (now["y"] - before["y"]).abs < 0.01
end
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end

archive = "#neobrutalism-button-group-archive"
report = "#neobrutalism-button-group-report"
snooze = "#neobrutalism-button-group-snooze"
text_member = "#neobrutalism-button-group-text-member"
another = "#neobrutalism-button-group-another"
update = "#neobrutalism-button-group-update"
trigger = '#neobrutalism-button-group-dropdown [data-slot="dropdown-menu-trigger"]'
zoom_in = "#neobrutalism-button-group-zoom-in"
zoom_out = "#neobrutalism-button-group-zoom-out"
members = [ archive, report, snooze, text_member, another, update, trigger, zoom_in, zoom_out ]

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
line = [ "2px", ink ]

# At rest.
expect("every member rests flat: no shadow on any of them, the dropdown's trigger included") do
  members.all? { look.call(_1)["shadow"] == "none" }
end
expect("the neutral members are 40px high on the card's surface in the page's text, 14px on 20px at weight 500") do
  [ archive, report, snooze, another, update ].all? do |member|
    now = look.call(member)
    now["height"] == 40 && now["background"] == card && now["color"] == ink && now["font"] == [ "14px", "20px", "500" ] &&
      now["padding"] == "8px 16px"
  end
end
expect("the first keeps its left corners and squares its right, with all four borders") do
  first = look.call(archive)
  first["corners"] == %w[5px 0px 0px 5px] && first["widths"] == %w[2px 2px 2px 2px] && first["colors"].uniq == [ ink ]
end
expect("the middle is square and has no left border, so its join is the first's line alone") do
  middle = look.call(report)
  middle["corners"] == %w[0px 0px 0px 0px] && middle["widths"] == %w[2px 2px 2px 0px]
end
expect("the last keeps its right corners and has no left border") do
  last = look.call(snooze)
  last["corners"] == %w[0px 5px 5px 0px] && last["widths"] == %w[2px 2px 2px 0px]
end
expect("the members butt edge to edge") do
  first = look.call(archive)
  middle = look.call(report)
  last = look.call(snooze)
  (middle["x"] - (first["x"] + first["width"])).abs < 0.01 && (last["x"] - (middle["x"] + middle["width"])).abs < 0.01
end

expect("the text member is bold 14px on the card in the page's text, 10px across, 40px high, with a 2px ink border") do
  text = look.call(text_member)
  text["background"] == card && text["color"] == ink && text["font"] == [ "14px", "20px", "700" ] &&
    text["padding"] == "0px 10px" && text["height"] == 40 && text["widths"] == %w[2px 2px 2px 2px] &&
    text["colors"].uniq == [ ink ] && text["corners"] == %w[5px 0px 0px 5px]
end
expect("the button after it squares its left corners and drops its left border") do
  after = look.call(another)
  after["corners"] == %w[0px 5px 5px 0px] && after["widths"] == %w[2px 2px 2px 0px]
end

expect("the dropdown's trigger is a 40px neutral square joined to Update: no left border, square left corners, 5px right") do
  button = look.call(trigger)
  button["width"] == 40 && button["height"] == 40 && button["background"] == card &&
    button["widths"] == %w[2px 2px 2px 0px] && button["colors"][0..2].uniq == [ ink ] &&
    button["corners"] == %w[0px 5px 5px 0px]
end
expect("and Update squares its right corners against it") do
  look.call(update)["corners"] == %w[5px 0px 0px 5px]
end

expect("the vertical group keeps the first's top corners and squares its bottom") do
  top = look.call(zoom_in)
  top["corners"] == %w[5px 5px 0px 0px] && top["widths"] == %w[2px 2px 2px 2px] && [ top["width"], top["height"] ] == [ 40, 40 ]
end
expect("the second has no top border and keeps its bottom corners") do
  bottom = look.call(zoom_out)
  bottom["corners"] == %w[0px 0px 5px 5px] && bottom["widths"] == %w[0px 2px 2px 2px]
end

# Keyboard: nothing has focus yet, so Tab starts from the top of the page.
press "Tab"
expect("Tab reaches the first member") { poll.call { focused.call(archive) } }
press "Tab"
expect("the next Tab reaches the middle, which rises over its neighbours with its outline drawn") do
  poll.call do
    now = look.call(report)
    focused.call(report) && now["position"] == "relative" && now["z"] == "10" && now["outline"] == [ "solid", *line ]
  end
end
4.times { press "Tab" }
expect("Tab reaches the dropdown's trigger inside its wrapper, and it rises too") do
  poll.call do
    now = look.call(trigger)
    focused.call(trigger) && now["position"] == "relative" && now["z"] == "10" && now["outline"] == [ "solid", *line ]
  end
end
js(%((document.activeElement.blur(), true)))

# Hover: a member of a group neither slides nor takes a shadow.
before = look.call(report)
hover report
wait 0.3
expect("hovering the middle member moves nothing and draws no shadow") do
  now = look.call(report)
  js(%(document.querySelector(#{report.to_json}).matches(":hover"))) && still.call(now, before) && now["shadow"] == "none"
end
js(%((document.querySelector(#{trigger.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.3
before = look.call(trigger)
hover trigger
wait 0.3
expect("hovering the dropdown's trigger moves nothing and draws no shadow") do
  now = look.call(trigger)
  js(%(document.querySelector(#{trigger.to_json}).matches(":hover"))) && still.call(now, before) && now["shadow"] == "none"
end

# The composed trigger opens its menu and takes focus back on Escape.
click trigger
expect("a click on the trigger opens the menu") do
  poll.call { attr(trigger, "aria-expanded") == "true" && visible?(text: "Disable") && visible?(text: "Uninstall") }
end
expect("the open trigger keeps its place in the run") do
  now = look.call(trigger)
  still.call(now, before) && now["shadow"] == "none" && now["widths"] == %w[2px 2px 2px 0px]
end
press "Escape"
expect("Escape closes the menu and gives focus back to the trigger") do
  poll.call { attr(trigger, "aria-expanded") == "false" && !visible?(text: "Disable") && focused.call(trigger) }
end
js(%((document.activeElement.blur(), true)))

# In dark the ink follows the page's text and the surfaces turn to the dark card.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark a member's border, the text member's and the trigger's are the page's light text colour") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_ink != ink && [ archive, text_member ].all? { look.call(_1)["colors"].uniq == [ dark_ink ] } &&
      look.call(trigger)["colors"][0..2].uniq == [ dark_ink ]
  end
end
expect("and the neutral and text surfaces are the dark card with the light text") do
  dark_card = token.call("background-color", "var(--card)")
  dark_ink = token.call("color", "var(--foreground)")
  [ archive, text_member ].all? { (now = look.call(_1)) && now["background"] == dark_card && now["color"] == dark_ink }
end
js(%((document.documentElement.classList.remove("dark"), true)))
