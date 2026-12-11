# frozen_string_literal: true

# One call renders its row with no header. Several share a header button:
# a click, Enter or Space opens and closes the list, the header showing the
# latest call and the count while closed and the wrench and the label while
# open. A call with result detail is a button that shows its detail under
# it. The statuses are read out, a failed call's message on its icon.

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

group = ->(name) { "#astryx-component-chat-tool-calls-#{name}" }
header = ->(name) { "#{group.(name)} .astryx-component-chat-tool-calls-header" }
el = ->(selector) { %(document.querySelector(#{selector.to_json})) }
shown = ->(selector) { js(%(((node) => !!node && node.checkVisibility() && node.getBoundingClientRect().height > 0)(#{el.(selector)}))) }
expanded = ->(selector) { js(%(#{el.(selector)}.getAttribute("aria-expanded"))) == "true" }
panel = ->(selector) { %(document.getElementById(#{el.(selector)}.getAttribute("aria-controls"))) }
open = ->(selector) { expanded.(selector) && js(%(!#{panel.(selector)}.hidden && #{panel.(selector)}.getBoundingClientRect().height > 0)) }
closed = ->(selector) { !expanded.(selector) && js(%(#{panel.(selector)}.hidden)) }
turn = lambda do |selector|
  js(%(((matrix) => Math.round(Math.atan2(matrix.b, matrix.a) * 180 / Math.PI))(new DOMMatrix(getComputedStyle(#{el.("#{selector} > .astryx-component-chat-tool-calls-chevron > svg")}).transform))))
end
style = ->(selector, property) { js(%(getComputedStyle(#{el.(selector)})[#{property.to_json}])) }
toggle = ->(name, index) { "#{group.(name)} .astryx-component-chat-tool-calls-list > :nth-child(#{index}) > .astryx-component-chat-tool-calls-toggle" }

# One call: its row inline, no header and no button.
single = group.("single")
expect("a single call renders its row with no header") do
  js(%(#{el.(single)}.querySelectorAll(".astryx-component-chat-tool-calls-row").length)) == 1 &&
    js(%(#{el.(single)}.querySelectorAll("button, [aria-expanded]").length)).zero?
end
expect("its status is read out as Complete") do
  text("#{single} [data-slot='astryx-component-visually-hidden']") == "Complete"
end

# A closed group: the latest call and the count; a click opens the list.
closed_header = header.("closed")
expect("a closed group's header shows the latest call, its target and the count") do
  closed.(closed_header) && shown.("#{closed_header} > .astryx-component-chat-tool-calls-name") &&
    text("#{closed_header} > .astryx-component-chat-tool-calls-name") == "web_search" &&
    shown.("#{closed_header} > .astryx-component-chat-tool-calls-target") &&
    text("#{closed_header} .astryx-component-chat-tool-calls-count").strip == "3" &&
    !shown.("#{closed_header} > .astryx-component-chat-tool-calls-label")
end
expect("the latest call is running: a spinner hidden from assistive tech, read out as Running") do
  js(%(#{el.("#{closed_header} [data-slot='astryx-component-spinner']")}.getAttribute("aria-hidden"))) == "true" &&
    text("#{closed_header} [data-slot='astryx-component-visually-hidden']") == "Running"
end
expect("the header is a button whose chevron points down") do
  js(%(#{el.(closed_header)}.tagName)) == "BUTTON" && turn.(closed_header).zero?
end

click closed_header
expect("a click on the header opens the list") { soon.call { open.(closed_header) } }
expect("every call's row shows") do
  soon.call { js(%([...#{el.(group.("closed"))}.querySelectorAll(".astryx-component-chat-tool-calls-list > *")].filter((row) => row.getBoundingClientRect().height > 0).length)) == 3 }
end
expect("the open header shows the wrench and the label, not the latest call or the count") do
  shown.("#{closed_header} > .astryx-component-chat-tool-calls-group-icon") &&
    text("#{closed_header} > .astryx-component-chat-tool-calls-label") == "Explored the repository" &&
    shown.("#{closed_header} > .astryx-component-chat-tool-calls-label") &&
    !shown.("#{closed_header} > .astryx-component-chat-tool-calls-name") &&
    !shown.("#{closed_header} .astryx-component-chat-tool-calls-count > svg")
end
expect("and its chevron turns a half turn") { soon.call { turn.(closed_header).abs == 180 } }
click closed_header
expect("a second click closes it") { soon.call { closed.(closed_header) } }
expect("and shows the latest call again") { soon.call { shown.("#{closed_header} > .astryx-component-chat-tool-calls-name") } }

# The keyboard: Enter and Space on the focused header.
js(%(void #{el.(closed_header)}.scrollIntoView({ block: "center" })))
sleep 0.1
focus closed_header
press "Enter"
expect("Enter on the focused header opens the list") { soon.call { open.(closed_header) } }
press " "
expect("Space closes it") { soon.call { closed.(closed_header) } }
expect("the keyboard's focus draws a 2px ring in the ring colour 3px off the header") do
  js(%(document.activeElement === #{el.(closed_header)} && document.activeElement.matches(":focus-visible"))) &&
    style.(closed_header, "outlineStyle") == "solid" && style.(closed_header, "outlineWidth") == "2px" &&
    style.(closed_header, "outlineOffset") == "3px"
end

# Open groups: the label at rest, and a click closes them.
%w[edits statuses].each do |name|
  expect("the open #{name} group's header reads its count of tool calls") do
    open.(header.(name)) && text("#{header.(name)} > .astryx-component-chat-tool-calls-label") ==
      (name == "edits" ? "3 tool calls" : "4 tool calls")
  end
end
expect("the header paints no fill on hover") do
  hover header.("edits")
  stays.call { style.(header.("edits"), "backgroundImage") == "none" && style.(header.("edits"), "backgroundColor") == "rgba(0, 0, 0, 0)" }
end
expect("added counts are green and removed red") do
  js(%(getComputedStyle(#{el.("#{group.("edits")} .astryx-component-chat-tool-calls-additions")}).color)) !=
    js(%(getComputedStyle(#{el.("#{group.("edits")} .astryx-component-chat-tool-calls-deletions")}).color)) &&
    text("#{group.("edits")} .astryx-component-chat-tool-calls-additions") == "+24" &&
    text("#{group.("edits")} .astryx-component-chat-tool-calls-deletions") == "-8"
end

statuses = group.("statuses")
error = "#{statuses} .astryx-component-chat-tool-calls-list [data-status='error']"
expect("a failed call's icon carries its message as its title, read out as Error: and the message") do
  attr(error, "title") == "3 lint errors found" &&
    text("#{error} [data-slot='astryx-component-visually-hidden']") == "Error: 3 lint errors found"
end
expect("a failed call shows no duration; only a complete one does") do
  js(%(#{el.(statuses)}.querySelectorAll(".astryx-component-chat-tool-calls-duration").length)) == 1
end
expect("pending and running calls spin; complete and failed ones show a check and a cross") do
  js(%(#{el.(statuses)}.querySelectorAll(".astryx-component-chat-tool-calls-list [data-slot='astryx-component-spinner']").length)) == 2 &&
    js(%(#{el.(statuses)}.querySelectorAll(".astryx-component-chat-tool-calls-list svg[data-slot='icon']").length)) == 2 &&
    js(%(Array.from(#{el.(statuses)}.querySelectorAll(".astryx-component-chat-tool-calls-list [data-slot='astryx-component-visually-hidden']")).map((node) => node.textContent).join("|"))) ==
      "Pending|Running|Complete|Error: 3 lint errors found"
end
%w[edits statuses].each do |name|
  click header.(name)
  expect("a click on the open #{name} group's header closes it") { soon.call { closed.(header.(name)) } }
end

# A call with result detail is a disclosure under its row.
edit = toggle.("detail", 1)
bash = toggle.("detail", 2)
expect("a call with detail is a button with its chevron at the row's end, its detail closed") do
  js(%(#{el.(edit)}.tagName)) == "BUTTON" && closed.(edit) && turn.(edit).zero? &&
    js(%((() => { const row = #{el.(edit)}.getBoundingClientRect(); const chevron = #{el.("#{edit} > .astryx-component-chat-tool-calls-chevron")}.getBoundingClientRect();
      return Math.abs(row.right - 4 - chevron.right) < 1; })()))
end
expect("a call without detail is a plain row") do
  js(%(#{el.("#{group.("detail")} .astryx-component-chat-tool-calls-list > :nth-child(3)")}.tagName)) == "DIV" &&
    js(%(#{el.("#{group.("detail")} .astryx-component-chat-tool-calls-list > :nth-child(3)")}.querySelector("button"))).nil?
end
expect("the node is a badge with its name as the title") do
  js(%(#{el.("#{edit} [data-slot='badge']")}.getAttribute("title"))) == "cli:remote-server" &&
    text("#{edit} [data-slot='badge']") == "cli:remote-server"
end
expect("a row with detail paints the hover fill") do
  hover edit
  soon.call { style.(edit, "backgroundImage") != "none" }
end
click edit
expect("a click on the row opens its detail") { soon.call { open.(edit) } }
expect("the detail holds the diff") do
  soon.call { shown.("#{group.("detail")} .astryx-component-chat-tool-calls-list > :nth-child(1) [data-slot='code-block']") }
end
expect("and the row's chevron turns a half turn") { soon.call { turn.(edit).abs == 180 } }
click "#{group.("detail")} .astryx-component-chat-tool-calls-list > :nth-child(1) [data-slot='code-block'] button"
expect("its code block's copy button stays inside the open detail") { stays.call { open.(edit) } }
click edit
expect("a second click closes the detail") { soon.call { closed.(edit) } }

js(%(void #{el.(bash)}.scrollIntoView({ block: "center" })))
sleep 0.1
focus bash
press "Enter"
expect("Enter on a focused row opens its detail") { soon.call { open.(bash) } }
expect("the output shows") do
  soon.call { text("#{group.("detail")} .astryx-component-chat-tool-calls-list > :nth-child(2) [data-slot='collapsible-content']").include?("Test Suites: 2 passed") }
end
press " "
expect("Space closes it") { soon.call { closed.(bash) } }
expect("inside the clipping list the row's ring is drawn inside it") do
  js(%(document.activeElement === #{el.(bash)} && document.activeElement.matches(":focus-visible"))) &&
    style.(bash, "outlineStyle") == "solid" && style.(bash, "outlineWidth") == "2px" && style.(bash, "outlineOffset") == "-2px"
end
click bash
expect("a click on that row opens its detail too") { soon.call { open.(bash) } }
click "#{group.("detail")} .astryx-component-chat-tool-calls-list > :nth-child(2) [data-slot='code-block'] button"
expect("its copy button leaves the detail open") { stays.call { open.(bash) } }

click header.("detail")
expect("a click on the detail group's header closes it") { soon.call { closed.(header.("detail")) } }
