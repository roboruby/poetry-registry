# frozen_string_literal: true

# A toggle button group is a role=group of separate toggles, each with its
# own aria-pressed and its own Tab stop. In single mode pressing a toggle
# releases the others and pressing the pressed one leaves none pressed; in
# multiple mode each press adds or removes only itself. Every change is
# announced with the group's value. A disabled group does nothing.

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

member = ->(group, value) { "##{group} [data-value='#{value}']" }
pressed = lambda do |group|
  js(%((() => Array.from(document.querySelectorAll(#{"##{group} [aria-pressed='true']".to_json})).map((element) => element.dataset.value).join(","))()))
end
marked = lambda do |group|
  js(%((() => Array.from(document.querySelectorAll(#{"##{group} [data-pressed]".to_json})).map((element) => element.dataset.value).join(","))()))
end

# Every change event, as JSON, on the document.
js(%(void (() => { window.astryxToggleGroupEvents = [];
  document.addEventListener("community--astryx-component-toggle-button-group:change", (event) => {
    window.astryxToggleGroupEvents.push({ id: event.target.id, value: event.detail.value }); }); })()))
events = ->(group) { js(%(JSON.stringify(window.astryxToggleGroupEvents.filter((entry) => entry.id === #{group.to_json}).map((entry) => entry.value)))) }

single = "astryx-component-toggle-button-group-single"
expect("a group is a role=group named by its label") do
  attr("##{single}", "role") == "group" && attr("##{single}", "aria-label") == "View mode"
end
expect("its members are buttons with aria-pressed, Grid the pressed one") { pressed.(single) == "grid" && marked.(single) == "grid" }
expect("each member wears the toggle button look: the group carries the scope class") do
  js(%(document.getElementById(#{single.to_json}).classList.contains("astryx-component-toggle-button")))
end

click member.(single, "board")
expect("pressing Board presses it and releases Grid") { soon.call { pressed.(single) == "board" && marked.(single) == "board" } }
expect("and announces the value board") { soon.call { events.(single) == %(["board"]) } }
click member.(single, "board")
expect("pressing Board again leaves none pressed") { soon.call { pressed.(single) == "" && marked.(single) == "" } }
expect("and announces null") { soon.call { events.(single) == %(["board",null]) } }

multiple = "astryx-component-toggle-button-group-multiple"
expect("a multiple group starts with Active pressed") { pressed.(multiple) == "active" }
click member.(multiple, "pending")
expect("pressing Pending adds it to Active") { soon.call { pressed.(multiple) == "active,pending" } }
expect("and announces both values") { soon.call { events.(multiple) == %([["active","pending"]]) } }
click member.(multiple, "active")
expect("pressing Active takes only it out") { soon.call { pressed.(multiple) == "pending" && marked.(multiple) == "pending" } }

# Keyboard: every toggle is its own Tab stop; Space and Enter press it.
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-toggle-button-group-probe-before"; before.textContent = "Before";
  const group = document.getElementById(#{single.to_json}); group.parentElement.insertBefore(before, group); before.focus(); })()))
press "Tab"
expect("Tab reaches the first member") { soon.call { active == member.(single, "list") || js("document.activeElement.dataset.value") == "list" } }
press "Tab"
expect("Tab moves on to the next member, each its own stop") { soon.call { js("document.activeElement.dataset.value") == "grid" } }
press "Space"
expect("Space presses the focused member") { soon.call { pressed.(single) == "grid" } }
press "Tab"
press "Enter"
expect("Enter presses the next member and releases Grid") { soon.call { pressed.(single) == "board" } }
js(%(void document.getElementById("astryx-component-toggle-button-group-probe-before").remove()))

# Sizes flow from the group; a member can disable itself.
expect("a small group makes small members and a large one large") do
  js(%((() => ["sm", "lg"].map((size) => document.querySelector("#astryx-component-toggle-button-group-size-" + size + " button").dataset.size).join())())) == "sm,lg"
end
one = "astryx-component-toggle-button-group-one-disabled"
click member.(one, "grid")
expect("a member that disables itself cannot be pressed") { stays.call { pressed.(one) == "list" } }

# A disabled group: every member disabled, a click does nothing.
off = "astryx-component-toggle-button-group-disabled"
expect("a disabled group disables every member") do
  js(%(Array.from(document.querySelectorAll(#{"##{off} button".to_json})).every((element) => element.disabled)))
end
click member.(off, "board")
js(%(void document.querySelector(#{member.(off, "board").to_json}).click()))
expect("and clicking one does nothing") { stays.call { pressed.(off) == "grid" && events.(off) == "[]" } }

# Vertical stacks the members.
vertical = "astryx-component-toggle-button-group-vertical-single"
expect("a vertical group stacks its members in a column") do
  js(%((() => { const style = getComputedStyle(document.getElementById(#{vertical.to_json})); return style.flexDirection === "column" && style.flexWrap === "nowrap"; })()))
end
expect("a horizontal group keeps 4px between its members") do
  js(%((() => { const [a, b] = document.querySelectorAll(#{"##{single} button".to_json}); return Math.round(b.getBoundingClientRect().left - a.getBoundingClientRect().right); })())) == 4
end

# Members placed inside host markup: each toggle sits in a box of the host's
# row, two levels below the group's root, and is still the group's member.
hosted = "astryx-component-toggle-button-group-hosted"
expect("the hosted group draws its six toggles inside the host's boxes, All pressed") do
  js(%((() => { const group = document.getElementById(#{hosted.to_json}); const toggles = [...group.querySelectorAll("[data-slot='toggle']")];
    return toggles.length === 6 && toggles.every((toggle) => toggle.parentElement.parentElement.parentElement === group &&
      toggle.getAttribute("data-community--astryx-component-toggle-button-group-target") === "member"); })())) &&
    pressed.(hosted) == "All" && marked.(hosted) == "All"
end
click member.(hosted, "Forms")
expect("pressing Forms inside the host markup presses it and releases All") { soon.call { pressed.(hosted) == "Forms" && marked.(hosted) == "Forms" } }
expect("and the group announces the value Forms") { soon.call { events.(hosted) == %(["Forms"]) } }
click member.(hosted, "Forms")
expect("pressing Forms again leaves none pressed and announces null") { soon.call { pressed.(hosted) == "" && events.(hosted) == %(["Forms",null]) } }

# Keyboard through the host markup: Tab moves member to member, arrows move
# nothing (the original has no roving focus), Space and Enter press.
js(%(void document.querySelector(#{member.(hosted, "All").to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus member.(hosted, "All")
press "Tab"
expect("Tab moves from All to Layout across the host's boxes") { soon.call { js("document.activeElement.dataset.value") == "Layout" } }
press "ArrowRight"
expect("ArrowRight leaves focus on Layout, as the original") { stays.call { js("document.activeElement.dataset.value") == "Layout" } }
press "Space"
expect("Space presses Layout and announces it") { soon.call { pressed.(hosted) == "Layout" && events.(hosted) == %(["Forms",null,"Layout"]) } }
press "Enter"
expect("Enter on the pressed Layout clears the value") { soon.call { pressed.(hosted) == "" && events.(hosted) == %(["Forms",null,"Layout",null]) } }
shot "toggle-button-group"
