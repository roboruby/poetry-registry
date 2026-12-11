# frozen_string_literal: true

# A group coordinates its collapsibles. In a single group opening one
# closes the others, closing the open one leaves none, and Enter and Space
# act as a click. In a multiple group two stay open. A disabled collapsible
# does not open. Dividers rule every row but the first, and density sets
# the trigger's padding.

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

trigger = ->(group, label) { %(Array.from(document.querySelectorAll(#{"##{group} [data-slot='collapsible-trigger']".to_json})).find((element) => element.textContent.trim() === #{label.to_json})) }
panel = ->(group, label) { %(document.getElementById(#{trigger.call(group, label)}.getAttribute("aria-controls"))) }
open = ->(group, label) { js(%(#{trigger.call(group, label)}.getAttribute("aria-expanded") === "true" && !#{panel.call(group, label)}.hidden)) }
closed = ->(group, label) { js(%(#{trigger.call(group, label)}.getAttribute("aria-expanded") === "false" && #{panel.call(group, label)}.hidden)) }
open_now = ->(group, label) { soon.call { open.call(group, label) } }
closed_now = ->(group, label) { soon.call { closed.call(group, label) } }
open_count = ->(group) { js(%(document.querySelectorAll(#{"##{group} [data-slot='collapsible-trigger'][aria-expanded='true']".to_json}).length)) }
scroll_to = ->(group, label) { js(%(void #{trigger.call(group, label)}.scrollIntoView({ block: "center" }))) }

single = "astryx-component-collapsible-group-single"
expect("a single group opens only the collapsible its value names") do
  open.call(single, "Shipping") && closed.call(single, "Returns") && closed.call(single, "Payment")
end
expect("the group's root draws no box of its own") do
  js(%(getComputedStyle(document.getElementById(#{single.to_json}).parentElement).display)) == "contents"
end

scroll_to.call(single, "Returns")
click text: "Returns"
expect("opening Returns opens it") { open_now.call(single, "Returns") }
expect("and closes Shipping, panel hidden too") { closed_now.call(single, "Shipping") }
expect("only one stays open") { stays.call { open_count.call(single) == 1 } }

click text: "Returns"
expect("a click on the open one closes it") { closed_now.call(single, "Returns") }
expect("and leaves none open") { stays.call { open_count.call(single).zero? } }

js(%(#{trigger.call(single, "Payment")}.focus()))
press "Enter"
expect("Enter on a focused trigger opens it") { open_now.call(single, "Payment") }
press " "
expect("Space closes it") { closed_now.call(single, "Payment") }
press " "
expect("Space opens it") { open_now.call(single, "Payment") }
js(%(#{trigger.call(single, "Shipping")}.focus()))
press "Enter"
expect("Enter on another trigger moves the open one") { open_now.call(single, "Shipping") && closed_now.call(single, "Payment") }

multiple = "astryx-component-collapsible-group-multiple"
expect("a multiple group opens each value in its list") do
  open.call(multiple, "Features") && open.call(multiple, "Pricing") && closed.call(multiple, "Integrations")
end
scroll_to.call(multiple, "Integrations")
click text: "Integrations"
expect("a third opens beside the two") { soon.call { open_count.call(multiple) == 3 } }
click text: "Features"
expect("one closes without touching the others") { closed_now.call(multiple, "Features") && open.call(multiple, "Pricing") && open.call(multiple, "Integrations") }

scroll_to.call(multiple, "Audit log")
click text: "Audit log"
expect("a disabled collapsible does not open") { stays.call { closed.call(multiple, "Audit log") } }
js(%(void #{trigger.call(multiple, "Audit log")}.click()))
expect("not even from a script's click") { stays.call { closed.call(multiple, "Audit log") } }

# A group's change event names what is open.
js(%(void (() => { window.astryxGroupChange = null;
  document.addEventListener("community--astryx-component-collapsible-group:change", (event) => { window.astryxGroupChange = event.detail.value }) })()))
scroll_to.call(single, "Returns")
click text: "Returns"
expect("the change event names the open values") { soon.call { js("JSON.stringify(window.astryxGroupChange)") == '["returns"]' } }

# Dividers and density.
row = ->(group, label) { %(#{trigger.call(group, label)}.closest("[data-astryx-component-collapsible-group-item]")) }
padding = ->(group, label) { js(%(((style) => style.paddingTop + "|" + style.paddingBottom)(getComputedStyle(#{trigger.call(group, label)})))) }
%w[compact balanced spacious].zip(%w[4px 8px 12px]).each do |density, px|
  group = "astryx-component-collapsible-group-#{density}"
  expect("#{density} pads the trigger #{px} above and below") { padding.call(group, "Retention") == "#{px}|#{px}" }
  expect("#{density} draws no hairline above the first row but one above the second") do
    js(%(getComputedStyle(#{row.call(group, "Region")}).borderTopWidth)) == "0px" &&
      js(%(getComputedStyle(#{row.call(group, "Retention")}).borderTopWidth)) == "1px"
  end
end
group = "astryx-component-collapsible-group-balanced"
expect("the root of a divided group is a column") { js(%(getComputedStyle(document.getElementById(#{group.to_json})).display)) == "flex" }
expect("an open row pads its panel's end by the density") do
  js(%(getComputedStyle(document.getElementById(#{trigger.call(group, "Region")}.getAttribute("aria-controls"))).paddingBottom)) == "8px"
end
expect("rows in a card have no hairline") { js(%(getComputedStyle(#{row.call(single, "Returns")}).borderTopWidth)) == "0px" }

# The chevron's side.
start = "astryx-component-collapsible-group-start"
turn = lambda do |group, label|
  js(%(((matrix) => Math.round(Math.atan2(matrix.b, matrix.a) * 180 / Math.PI))(new DOMMatrix(getComputedStyle(#{trigger.call(group, label)}.querySelector("svg")).transform))))
end
expect("a start chevron comes before the label") { js(%(#{trigger.call(start, "Logs")}.querySelector("[data-slot='label']").firstElementChild.tagName)) == "svg" }
scroll_to.call(start, "Logs")
click text: "Logs"
expect("and turns a quarter turn when open") { soon.call { turn.call(start, "Logs") == 90 } }
expect("an end chevron turns a half turn") { turn.call(single, "Returns").abs == 180 }
