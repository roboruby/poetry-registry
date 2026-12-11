# frozen_string_literal: true

# A scroll viewport is a named group (or region) always, and a keyboard
# stop only while a requested axis overflows, even when it holds a control.
# Content that fits is not a stop and clips; growing or shrinking
# the content or the box flips both. The keyboard scrolls a focused area
# along its own axis, the inline rail sideways, the board on both. Overscroll
# containment applies to an axis that scrolls, and a fitting area clips
# unless it keeps sticky containment.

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
prop = ->(selector, code) { js("(() => { const area = document.querySelector(#{selector.to_json}); return #{code}; })()") }
bring = ->(selector) { js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }))) }

default = "#astryx-component-scrollable-area-default"
fits = "#astryx-component-scrollable-area-fits"
rail = "#astryx-component-scrollable-area-rail"
board = "#astryx-component-scrollable-area-board"
control = "#astryx-component-scrollable-area-control"

expect("an overflowing area is a named region and a tab stop") do
  soon.call { attr(default, "role") == "region" && attr(default, "aria-label") == "Workspace files" && attr(default, "tabindex") == "0" }
end
expect("it scrolls on its block axis only") do
  prop.(default, "getComputedStyle(area).overflowY === 'auto' && getComputedStyle(area).overflowX === 'hidden'")
end
expect("a fitting area is a named group, no tab stop, and clips") do
  soon.call { attr(fits, "role") == "group" && attr(fits, "aria-label") == "Pinned files" && attr(fits, "tabindex").nil? && !attr(fits, "data-fits").nil? }
end
expect("and stays so") { stays.call { attr(fits, "tabindex").nil? } }
expect("it clips rather than scrolls") { prop.(fits, "getComputedStyle(area).overflowY") == "clip" }

bring.(fits)
js(%(void (() => { const area = document.querySelector(#{fits.to_json}); window.fitsContent = area.querySelector('[data-slot="astryx-component-scrollable-area-content"]');
  const filler = document.createElement("div"); filler.id = "astryx-component-scrollable-area-filler"; filler.style.height = "800px"; filler.textContent = "More";
  window.fitsContent.appendChild(filler); })()))
expect("content that grows past the box makes the area a tab stop") do
  soon.call { attr(fits, "tabindex") == "0" && attr(fits, "data-fits").nil? && prop.(fits, "getComputedStyle(area).overflowY") == "auto" }
end
js(%(void document.getElementById("astryx-component-scrollable-area-filler").remove()))
expect("and content that fits again takes the stop away") do
  soon.call { attr(fits, "tabindex").nil? && !attr(fits, "data-fits").nil? }
end
js(%(void (document.querySelector(#{fits.to_json}).style.height = "40px")))
expect("a box shrunk under its content makes it a stop") { soon.call { attr(fits, "tabindex") == "0" } }
js(%(void (document.querySelector(#{fits.to_json}).style.height = "")))
expect("and the box restored takes it away") { soon.call { attr(fits, "tabindex").nil? } }

expect("an area holding a focusable control is still a stop while it overflows") do
  soon.call { prop.(control, "area.scrollHeight - area.clientHeight > 1") && attr(control, "tabindex") == "0" }
end
expect("it keeps its name and group role") { attr(control, "role") == "group" && attr(control, "aria-label") == "Files with an action" }

bring.(default)
focus default
press "PageDown"
expect("the keyboard scrolls a focused area") { soon.call { prop.(default, "area.scrollTop") > 50 } }
expect("and not sideways") { prop.(default, "area.scrollLeft").zero? }
press "End"
expect("End reaches the last section") { soon.call { prop.(default, "area.scrollTop + area.clientHeight >= area.scrollHeight - 1") } }

bring.(rail)
expect("the inline rail is a named region and a stop") { soon.call { attr(rail, "role") == "region" && attr(rail, "tabindex") == "0" } }
expect("it scrolls on its inline axis only") { prop.(rail, "getComputedStyle(area).overflowX === 'auto' && getComputedStyle(area).overflowY === 'hidden'") }
expect("its content is wider than it") { prop.(rail, "area.scrollWidth > area.clientWidth + 100") }
focus rail
press "ArrowRight"
expect("the keyboard scrolls the rail sideways") { soon.call { prop.(rail, "area.scrollLeft") > 10 } }
expect("and not down") { prop.(rail, "area.scrollTop").zero? }
expect("the rail reaches the card's edges") do
  js(%((() => { const rail = document.querySelector(#{rail.to_json}).getBoundingClientRect(); const card = document.querySelector("#astryx-component-scrollable-area-rail-card").getBoundingClientRect();
    return Math.abs(rail.left - card.left) < 2 && Math.abs(rail.right - card.right) < 2; })()))
end
expect("its content keeps the inline padding of 4 steps") do
  prop.(rail, "getComputedStyle(area.querySelector('[data-slot=\"astryx-component-scrollable-area-content\"]')).paddingInlineStart") == "16px"
end

bring.(board)
expect("the board scrolls on both axes") do
  soon.call { prop.(board, "area.scrollWidth > area.clientWidth + 100 && area.scrollHeight > area.clientHeight + 10 && getComputedStyle(area).overflowX === 'auto'") }
end
focus board
press "ArrowRight"
press "ArrowDown"
expect("the keyboard moves it along both") { soon.call { prop.(board, "area.scrollLeft > 0 && area.scrollTop > 0") } }

expect("allow lets a gesture at an edge carry on, contain stops it on an axis that scrolls") do
  soon.call do
    prop.("#astryx-component-scrollable-area-allow", "getComputedStyle(area).overscrollBehaviorY") == "auto" &&
      prop.("#astryx-component-scrollable-area-contain", "getComputedStyle(area).overscrollBehaviorY") == "contain" &&
      prop.("#astryx-component-scrollable-area-contain", "getComputedStyle(area).overscrollBehaviorX") == "auto"
  end
end
expect("a fitting area contains nothing") do
  prop.(fits, "getComputedStyle(area).overscrollBehaviorY") == "auto"
end

expect("a fitting area passes sticky ownership out, one that keeps containment stays the boundary") do
  soon.call do
    !attr("#astryx-component-scrollable-area-passes", "data-fits").nil? && attr("#astryx-component-scrollable-area-keeps", "data-fits").nil? &&
      prop.("#astryx-component-scrollable-area-passes", "getComputedStyle(area).overflowY") == "clip" &&
      prop.("#astryx-component-scrollable-area-keeps", "getComputedStyle(area).overflowY") == "auto"
  end
end
expect("a sticky label in the passing area pins to the panel, not the area") do
  bring.("#astryx-component-scrollable-area-passthrough")
  js(%(void (document.querySelector("#astryx-component-scrollable-area-passthrough").scrollTop = 200)))
  soon.call do
    js(%((() => { const label = document.querySelector("#astryx-component-scrollable-area-passes [class*='sticky']"); const panel = document.querySelector("#astryx-component-scrollable-area-passthrough").getBoundingClientRect();
      return Math.abs(label.getBoundingClientRect().top - panel.top) < 2; })()))
  end
end

expect("the default area's sizes come from its own style rule") do
  prop.(default, "getComputedStyle(area).height") == "300px"
end
