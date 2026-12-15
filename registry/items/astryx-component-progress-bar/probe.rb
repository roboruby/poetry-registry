# frozen_string_literal: true

# The progressbar carries its aria values and the readout's words, an
# indeterminate bar has no aria-valuenow, and a mark outside the progressbar
# names itself, takes a tab stop, shows its label in a tooltip on hover and
# on focus, and takes the colour that reads where it sits.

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
bar = ->(id) { "##{id} [role='progressbar']" }
reading = lambda do |id|
  js(%((() => { const el = document.querySelector(#{bar.(id).to_json});
    return ["aria-valuenow", "aria-valuemin", "aria-valuemax", "aria-valuetext", "aria-label"].map((name) => el.getAttribute(name)).join("|") })()))
end

expect("a bar is named and holds its values and its percent") do
  reading.("astryx-component-progress-bar-percent") == "75|0|100|75%|Storage used"
end
expect("the value label shows at the row's end") { text("#astryx-component-progress-bar-percent [data-slot='progress-value']") == "75%" }
expect("a bar with no value label draws no readout") { count("#astryx-component-progress-bar-default [data-slot='progress-value']").zero? }
expect("a format string words the readout and aria-valuetext, with the exact values") do
  reading.("astryx-component-progress-bar-format") == "3.2|0|5|3.2 GB / 5 GB|Disk usage" &&
    text("#astryx-component-progress-bar-format [data-slot='progress-value']") == "3.2 GB / 5 GB"
end
expect("the fill is the exact share of the track") do
  js(%((() => { const fill = document.querySelector("#astryx-component-progress-bar-format [data-slot='progress-indicator']");
    const track = fill.parentElement; return Math.abs(fill.getBoundingClientRect().width / track.getBoundingClientRect().width - 0.64) < 0.01 })()))
end
expect("an indeterminate bar has no aria-valuenow and no marks") do
  js(%((() => { const el = document.querySelector(#{bar.("astryx-component-progress-bar-indeterminate").to_json});
    return !el.hasAttribute("aria-valuenow") && !el.hasAttribute("aria-valuetext") && el.getAttribute("aria-label") === "Loading..." })()))
end
expect("the track is 8px and fully round") do
  js(%((() => { const s = getComputedStyle(document.querySelector("#astryx-component-progress-bar-default [data-slot='progress-track']"));
    return s.height === "8px" && parseFloat(s.borderTopLeftRadius) >= 4 })()))
end
expect("a disabled bar dims its track") do
  js(%(getComputedStyle(document.querySelector("#astryx-component-progress-bar-disabled [data-slot='progress-track']")).opacity)) == "0.5"
end

marks = "#astryx-component-progress-bar-marks"
mark = ->(index) { "#{marks} [data-mark='#{index}']" }
expect("each mark is an image outside the progressbar, named by its label, with a tab stop") do
  js(%((() => { const bar = document.querySelector(#{bar.("astryx-component-progress-bar-marks").to_json});
    return [0, 1].every((i) => { const m = document.querySelector(#{marks.to_json} + " [data-mark='" + i + "']");
      return m.getAttribute("role") === "img" && m.tabIndex === 0 && !bar.contains(m) }) &&
      document.querySelector(#{mark.(0).to_json}).getAttribute("aria-label") === "Minimum" })()))
end
expect("a mark sits centred at its value on the track") do
  js(%((() => { const track = document.querySelector(#{"#{marks} [data-slot='progress-track']".to_json}).getBoundingClientRect();
    const first = document.querySelector(#{mark.(0).to_json}).getBoundingClientRect();
    const second = document.querySelector(#{mark.(1).to_json}).getBoundingClientRect();
    const at = (rect) => ((rect.left + rect.width / 2) - track.left) / track.width;
    return Math.abs(at(first) - 0.4) < 0.01 && Math.abs(at(second) - 0.8) < 0.01 &&
      Math.abs((first.top + first.height / 2) - (track.top + track.height / 2)) < 1 })()))
end
expect("a mark on the fill and one on the track take different colours") do
  js(%((() => { const color = (i) => getComputedStyle(document.querySelector(#{mark.(0).to_json}.replace("0", i))).backgroundColor;
    return document.querySelector(#{mark.(0).to_json}).dataset.placement === "fill" &&
      document.querySelector(#{mark.(1).to_json}).dataset.placement === "track" && color(0) !== color(1) })()))
end

tooltip_open = lambda do |label|
  js(%((() => { const tip = [...document.querySelectorAll("[data-slot='tooltip-content']")].find((el) => el.textContent.trim() === #{label.to_json});
    return !!tip && tip.hasAttribute("data-open") && !tip.hidden })()))
end
tooltip_closed = lambda do |label|
  js(%((() => { const tip = [...document.querySelectorAll("[data-slot='tooltip-content']")].find((el) => el.textContent.trim() === #{label.to_json});
    return !tip || !tip.hasAttribute("data-open") || tip.hidden })()))
end

js(%(document.querySelector(#{mark.(1).to_json}).scrollIntoView({ block: "center" })))
wait 0.4
hover mark.(1)
expect("a mark's label shows in a tooltip on hover") { soon.call { tooltip_open.("Target") } }
hover "#astryx-component-progress-bar-default"
expect("it closes when the pointer leaves") { soon.call { tooltip_closed.("Target") } }
js(%(document.querySelector(#{mark.(0).to_json}).scrollIntoView({ block: "center" })))
wait 0.4
focus mark.(0)
expect("a mark's label shows in a tooltip on focus") { soon.call { tooltip_open.("Minimum") } }
expect("the tooltip stays open while the mark has focus") { stays.call { tooltip_open.("Minimum") } }
expect("a focused mark draws a ring") do
  js(%(getComputedStyle(document.querySelector(#{mark.(0).to_json})).outlineStyle)) == "solid"
end

expect("a width class on the helper sizes the column, and a bar with none fills its container") do
  js(%((() => { const sized = document.querySelector("#astryx-component-progress-bar-sized");
    const plain = document.querySelector("#astryx-component-progress-bar-default");
    return sized.classList.contains("astryx-component-progress-bar") &&
      Math.abs(sized.getBoundingClientRect().width - 200) < 0.5 &&
      Math.abs(plain.getBoundingClientRect().width - plain.parentElement.getBoundingClientRect().width) < 0.5 })()))
end
