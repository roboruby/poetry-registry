# frozen_string_literal: true

# The toggle is held by what a person does and what the browser computes: a
# click flips aria-pressed and shows the other icon, Space and Enter flip it
# from the keyboard, the semibold label never changes the toggle's width, a
# disabled toggle takes no click, and a toggle that is a tooltip's trigger
# keeps the ghost look (a transparent fill at rest) and still toggles.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end
pressed = ->(id) { attr(id.start_with?(".") || id.include?("[") ? id : "##{id}", "aria-pressed") }
# Which of a toggle's two icons shows: the outline one, the pressed one, or both.
shown = lambda do |id|
  js(<<~JS)
    (() => {
      const toggle = document.querySelector(#{(id.start_with?(".") || id.include?("[") ? id : "##{id}").to_json});
      const visible = (cls) => [...toggle.querySelectorAll(`svg.astryx-component-toggle-button-${cls}`)].some((svg) => getComputedStyle(svg).display !== "none");
      return [visible("icon") ? "outline" : null, visible("pressed-icon") ? "solid" : null].filter(Boolean).join("+");
    })()
  JS
end
look = lambda do |id|
  js(<<~JS)
    (() => {
      const toggle = document.querySelector(#{(id.start_with?(".") || id.include?("[") ? id : "##{id}").to_json});
      const style = getComputedStyle(toggle);
      const box = toggle.getBoundingClientRect();
      return { background: style.backgroundColor, width: box.width, height: box.height, opacity: style.opacity, cursor: style.cursor };
    })()
  JS
end
tip = 'button[data-slot="tooltip-trigger"][aria-label="Favorite"]'
scoped = '.astryx-component-button button[data-slot="tooltip-trigger"]'

expect("a toggle starts unpressed with its outline icon") do
  pressed.call("astryx-component-toggle-button-favorite") == "false" && shown.call("astryx-component-toggle-button-favorite") == "outline"
end
expect("a pressed bookmark starts with its solid icon") do
  pressed.call("astryx-component-toggle-button-bookmark") == "true" && shown.call("astryx-component-toggle-button-bookmark") == "solid"
end
click "#astryx-component-toggle-button-favorite"
expect("a click presses it and shows the solid icon") do
  soon.call { pressed.call("astryx-component-toggle-button-favorite") == "true" && shown.call("astryx-component-toggle-button-favorite") == "solid" }
end
click "#astryx-component-toggle-button-favorite"
expect("a second click returns it to the outline icon") do
  soon.call { pressed.call("astryx-component-toggle-button-favorite") == "false" && shown.call("astryx-component-toggle-button-favorite") == "outline" }
end

# Space and Enter on the focused toggle.
js(%(void document.getElementById("astryx-component-toggle-button-bookmark").scrollIntoView({ block: "center" })))
wait 0.3
focus "#astryx-component-toggle-button-bookmark"
press "Space"
expect("Space unpresses the bookmark") { soon.call { pressed.call("astryx-component-toggle-button-bookmark") == "false" } }
press "Enter"
expect("Enter presses it again") { soon.call { pressed.call("astryx-component-toggle-button-bookmark") == "true" } }

# The semibold label keeps the toggle's width, the pressed fill is the 10% overlay.
notifications = "astryx-component-toggle-button-notifications"
before = look.call(notifications)
click "##{notifications}"
expect("pressing the labelled toggle flips it and swaps its icon") do
  soon.call { pressed.call(notifications) == "true" && shown.call(notifications) == "solid" }
end
after = soon.call { look.call(notifications) if pressed.call(notifications) == "true" }
weight = js(%(getComputedStyle(document.querySelector("##{notifications} .astryx-component-toggle-button-label")).fontWeight))
expect("the pressed label is semibold") { weight.to_i == 600 }
expect("the toggle keeps its width and height when pressed") { after["width"] == before["width"] && after["height"] == before["height"] }
expect("the pressed fill is not transparent, and rest is") do
  before["background"] == "rgba(0, 0, 0, 0)" && after["background"] != "rgba(0, 0, 0, 0)"
end
note "labelled toggle width unpressed and pressed", [ before["width"], after["width"] ]

# The three heights, and square icon-only toggles.
expect("sm, md and lg are 28, 32 and 36px tall") do
  %w[sm default lg].map { look.call("astryx-component-toggle-button-size-#{_1}")["height"] } == [ 28, 32, 36 ]
end
expect("an icon-only toggle is square at its height") do
  %w[sm default lg].all? do |size|
    box = look.call("astryx-component-toggle-button-size-#{size}-icon")
    box["width"] == box["height"]
  end
end

# A disabled toggle takes no click and sits at half strength.
disabled = "astryx-component-toggle-button-disabled-text"
click "##{disabled}"
expect("a click on a disabled toggle does nothing") do
  stays.call { pressed.call(disabled) == "false" }
end
expect("a disabled toggle is half strength with the default cursor") do
  box = look.call(disabled)
  box["opacity"] == "0.5" && box["cursor"] == "default"
end

# The toggle that is a tooltip's trigger keeps the ghost look, in both scopes.
expect("a tooltip's toggle trigger is transparent at rest") do
  look.call(tip)["background"] == "rgba(0, 0, 0, 0)"
end
expect("the same under the button restyle's scope") do
  look.call(scoped)["background"] == "rgba(0, 0, 0, 0)"
end
expect("the tooltip trigger keeps its tooltip slot and its pressed state") do
  attr(tip, "data-slot") == "tooltip-trigger" && pressed.call(tip) == "false"
end
click tip
expect("a click on a tooltip's toggle presses it") { soon.call { pressed.call(tip) == "true" && shown.call(tip) == "solid" } }
expect("and it is filled with the pressed overlay") { soon.call { look.call(tip)["background"] != "rgba(0, 0, 0, 0)" } }
js(%(void document.querySelector(#{scoped.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus scoped
expect("the tooltip opens on focus") { soon.call { visible?('[role="tooltip"]') } }
press "Space"
expect("Space presses the scoped toggle") { soon.call { pressed.call(scoped) == "true" } }
expect("it is still filled and the label is semibold under the button scope") do
  soon.call do
    look.call(scoped)["background"] != "rgba(0, 0, 0, 0)" &&
      js(%(getComputedStyle(document.querySelector(#{scoped.to_json} + " .astryx-component-toggle-button-label")).fontWeight)).to_i == 600
  end
end
