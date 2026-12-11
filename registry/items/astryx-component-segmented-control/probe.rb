# frozen_string_literal: true

# A segmented control is a radiogroup of role=radio segments, one of them
# checked, with the track's pill under it. A click selects a segment and
# the pill moves under it; a click on the selected one keeps it. The arrow
# keys, Home and End move focus and select as they go, wrapping and
# skipping a disabled segment, which a click cannot choose either. A
# disabled control blocks every choice, keeps its selected segment as the
# Tab stop, and shows its reason in a tooltip when that segment takes
# focus.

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

segment = ->(group, value) { "#{group} [data-value='#{value}']" }
checked = lambda do |group|
  js(%((() => { const on = document.querySelector(#{group.to_json}).querySelectorAll('[role="radio"][aria-checked="true"]');
    return Array.from(on).map((element) => element.dataset.value).join(","); })()))
end
# The pill is the track's ::after: it rests on a segment when its box is
# that segment's box.
pill_on = lambda do |group, value|
  js(%((() => { const track = document.querySelector(#{group.to_json}); const item = track.querySelector('[data-value="#{value}"]');
    const pill = getComputedStyle(track, "::after"); const near = (a, b) => Math.abs(parseFloat(a) - b) < 1;
    return pill.visibility !== "hidden" && near(pill.left, item.offsetLeft) && near(pill.top, item.offsetTop) &&
      near(pill.width, item.offsetWidth) && near(pill.height, item.offsetHeight); })()))
end
focused = -> { js("document.activeElement && document.activeElement.dataset.value") }

js(%(void (() => { window.astryxSegmentedChanges = [];
  document.addEventListener("poetry:toggle-group:change", (event) => window.astryxSegmentedChanges.push(event.detail.value)); })()))
changes = -> { js("window.astryxSegmentedChanges.join(',')") }

view = "#astryx-component-segmented-control-view"
expect("a radiogroup named by its label, of role=radio segments") do
  attr(view, "role") == "radiogroup" && attr(view, "aria-label") == "View mode" && count("#{view} [role='radio']") == 3
end
expect("Grid starts checked, with the pill under it") { soon.call { checked.(view) == "grid" && pill_on.(view, "grid") } }

click segment.(view, "list")
expect("a click on List checks it and the pill moves under it") { soon.call { checked.(view) == "list" && pill_on.(view, "list") } }
expect("and the group says so") { soon.call { changes.() == "list" } }
click segment.(view, "list")
expect("a second click on the selected segment keeps it") { stays.call { checked.(view) == "list" && pill_on.(view, "list") } }

focus segment.(view, "list")
press "ArrowRight"
expect("ArrowRight moves to Table and selects it") { soon.call { focused.() == "table" && checked.(view) == "table" && pill_on.(view, "table") } }
press "ArrowRight"
expect("past the end it wraps to Grid, selected") { soon.call { focused.() == "grid" && checked.(view) == "grid" } }
press "ArrowLeft"
expect("ArrowLeft wraps back to Table") { soon.call { focused.() == "table" && checked.(view) == "table" } }
press "Home"
expect("Home selects the first segment") { soon.call { focused.() == "grid" && checked.(view) == "grid" } }
press "End"
expect("End selects the last") { soon.call { focused.() == "table" && checked.(view) == "table" } }
press "Space"
expect("Space on the selected segment keeps it") { stays.call { checked.(view) == "table" } }
expect("the selected segment is the one Tab stop") do
  js(%(Array.from(document.querySelectorAll('#{view} [role="radio"]')).map((element) => element.tabIndex).join(","))) == "-1,-1,0"
end
expect("every choice was told, one change each") { soon.call { changes.() == "list,table,grid,table,grid,table" } }

granularity = "#astryx-component-segmented-control-granularity"
expect("a disabled segment is marked aria-disabled and out of the Tab order") do
  attr(segment.(granularity, "weekly"), "aria-disabled") == "true" && attr(segment.(granularity, "weekly"), "tabindex") == "-1"
end
click segment.(granularity, "weekly")
expect("a click on it chooses nothing") { stays.call { checked.(granularity) == "hourly" && pill_on.(granularity, "hourly") } }
click segment.(granularity, "daily")
expect("Daily can be chosen beside it") { soon.call { checked.(granularity) == "daily" && pill_on.(granularity, "daily") } }
press "ArrowRight"
expect("the arrows skip it: right from Daily wraps to Hourly") { soon.call { focused.() == "hourly" && checked.(granularity) == "hourly" } }

icons = "#astryx-component-segmented-control-icons"
expect("icon-only segments are named by their labels and show no text") do
  js(%(Array.from(document.querySelectorAll('#{icons} [role="radio"]')).map((element) => element.getAttribute("aria-label") + ":" + element.innerText.trim()).join(","))) == "Grid:,List:"
end

fill = "#astryx-component-segmented-control-fill"
expect("fill stretches the segments equally across the control") do
  js(%((() => { const track = document.querySelector('#{fill}'); const widths = Array.from(track.querySelectorAll('[role="radio"]')).map((element) => element.offsetWidth);
    return track.offsetWidth >= 300 && widths.every((width) => Math.abs(width - widths[0]) < 1.5); })()))
end

disabled = "[role='radiogroup'][aria-label='Report range']"
expect("a disabled control says so, and keeps its selected segment as the Tab stop") do
  attr(disabled, "aria-disabled") == "true" &&
    js(%(Array.from(document.querySelectorAll("#{disabled} [role='radio']")).map((element) => element.getAttribute("aria-disabled") + element.tabIndex).join(","))) == "true-1,true0,true-1"
end
click segment.(disabled, "week")
expect("a click in a disabled control chooses nothing") { stays.call { checked.(disabled) == "month" && pill_on.(disabled, "month") } }

# The keyboard path to the reason: the page is settled with the control in
# the middle of the window before Tab, since the tooltip closes on a scroll.
js(%(void document.querySelector("#{disabled}").scrollIntoView({ block: "center" })))
@page.mouse.move(x: 1, y: 1)
wait 0.4
focus segment.(granularity, "hourly")
press "Tab"
reason = "[data-slot='tooltip-content']"
expect("Tab lands on the disabled control's selected segment") { soon.call { focused.() == "month" } }
expect("and its reason opens above it") do
  soon.call do
    js(%((() => { const bubble = Array.from(document.querySelectorAll(#{reason.to_json})).find((element) => element.textContent.includes("Ranges unlock"));
      if (!bubble || bubble.hidden) return false; const box = bubble.getBoundingClientRect(); const track = document.querySelector("#{disabled}").getBoundingClientRect();
      return box.width > 0 && box.bottom <= track.top + 1; })()))
  end
end
expect("the reason describes the control while it shows") do
  soon.call do
    js(%((() => { const id = document.querySelector("#{disabled}").getAttribute("aria-describedby"); const bubble = id && document.getElementById(id);
      return !!bubble && bubble.textContent.includes("Ranges unlock"); })()))
  end
end
press "ArrowRight"
expect("the arrows choose nothing in a disabled control") { stays.call { checked.(disabled) == "month" && focused.() == "month" } }
shot "reason"

# Motion: the pill slides on the theme's fast duration and standard ease,
# and does not move at all with motion reduced (the run's default).
pill_timing = -> { js(%((() => { const pill = getComputedStyle(document.querySelector('#{view}'), "::after"); return pill.transitionDuration + " " + pill.transitionTimingFunction; })())) }
expect("with motion reduced the pill jumps") { pill_timing.().start_with?("0s") }
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
expect("with motion on it slides in 175ms on the standard ease") { soon.call { pill_timing.().start_with?("0.175s") && pill_timing.().include?("cubic-bezier(0.24, 1, 0.4, 1)") } }

# A selected segment that is disabled in an enabled control still holds the
# Tab stop; its press is blocked and the arrows leave it for the enabled
# segments beside it.
stop = "#astryx-component-segmented-control-stop"
tab_stops = lambda do |group|
  js(%(Array.from(document.querySelectorAll('#{group} [role="radio"]')).filter((element) => element.tabIndex === 0).map((element) => element.dataset.value).join(",")))
end
expect("a disabled selected segment is the control's one Tab stop") { tab_stops.(stop) == "list" }
js(%(void document.querySelector("#{stop}").scrollIntoView({ block: "center" })))
wait 0.4
focus segment.(disabled, "month")
press "Tab"
expect("Tab lands on it, which stays aria-disabled") do
  soon.call { focused.() == "list" && attr(segment.(stop, "list"), "aria-disabled") == "true" }
end
press "Space"
press "Enter"
expect("Space and Enter change nothing") { stays.call { checked.(stop) == "list" && focused.() == "list" } }
press "ArrowRight"
expect("ArrowRight selects Table and moves focus to it") { soon.call { focused.() == "table" && checked.(stop) == "table" } }
expect("and there is still exactly one Tab stop, on Table") { soon.call { tab_stops.(stop) == "table" } }
left = "#astryx-component-segmented-control-stop-left"
focus segment.(left, "list")
press "ArrowLeft"
expect("ArrowLeft from the disabled selected segment selects Grid and moves focus to it") do
  soon.call { focused.() == "grid" && checked.(left) == "grid" }
end

unmatched = "#astryx-component-segmented-control-unmatched"
expect("with no matching value and the first segment disabled, the first enabled one is the Tab stop") do
  checked.(unmatched) == "" && tab_stops.(unmatched) == "date"
end
