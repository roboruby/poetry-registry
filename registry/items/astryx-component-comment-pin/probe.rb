# frozen_string_literal: true

# The pins: each is one button named by its label whose size, corners and
# faces follow the original's; a group of more than three people draws three
# circles; hover and focus show the label in a tooltip; a disabled pin shows
# none and runs no action; a highlighted pin draws the 2px ring.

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

pin = ->(name) { %(button[data-pin="#{name}"]) }
shown = lambda do
  js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"][data-open]')).map((b) => b.textContent.trim()).join("|")))
end
open_thread = ->(id) { js(%(document.getElementById(#{id.to_json}).matches(":popover-open"))) }

expect("a pin is one button of type button named by its label") do
  js(%(((b) => [b.tagName, b.type, b.getAttribute("aria-label"), document.querySelectorAll("[data-pin=group] button").length].join("|"))(document.querySelector(#{pin.("single").to_json})))) ==
    "BUTTON|button|Open comment from Nam|0"
end

# Heights 28, 32 and 36px; the faces sit as far from the start edge as from the top.
{ "sm" => 28, "md" => 32, "lg" => 36 }.each do |size, height|
  measured = js(%(((b) => { const r = b.getBoundingClientRect(), f = b.querySelector(".astryx-component-avatar").getBoundingClientRect(), s = getComputedStyle(b);
    return [r.height, Math.round(f.left - r.left), Math.round(f.top - r.top), s.borderEndStartRadius, s.borderStartStartRadius] })(document.querySelector(#{pin.(size).to_json}))))
  expect("the #{size} pin is #{height}px tall, its faces equally inset, with a 2px bottom-start corner and half-height others") do
    measured[0] == height && measured[1] == measured[2] && measured[3] == "2px" && measured[4] == "#{height / 2}px"
  end
end
expect("faces are 20, 24 and 28px circles") do
  js(%(["sm", "md", "lg"].map((s) => { const f = document.querySelector('[data-pin="' + s + '"] .astryx-component-avatar'); const r = f.getBoundingClientRect(); return r.width }).join(","))) == "20,24,28"
end

# A group of four people draws two faces and the ellipsis circle, then the total and the dot.
expect("a group of four people draws two faces and an overflow circle") do
  js(%(((b) => [b.querySelectorAll(".astryx-component-avatar").length, b.querySelectorAll(".astryx-component-avatar-group-overflow").length, b.querySelector(".astryx-component-avatar-group-overflow svg") !== null].join(","))(document.querySelector(#{pin.("group").to_json})))) == "2,1,true"
end
expect("a group of two people draws two faces and no overflow") do
  js(%(((b) => [b.querySelectorAll(".astryx-component-avatar").length, b.querySelectorAll(".astryx-component-avatar-group-overflow").length].join(","))(document.querySelector(#{pin.("md-grouped").to_json})))) == "2,0"
end
expect("a single pin draws one face, no total and no dot") do
  js(%(((b) => [b.querySelectorAll(".astryx-component-avatar").length, b.querySelector(".astryx-component-comment-pin-trailing") === null].join(","))(document.querySelector(#{pin.("md").to_json})))) == "1,true"
end
expect("the total is in tabular numbers and the dot after it, both hidden from assistive tech") do
  js(%(((b) => { const t = b.querySelector(".astryx-component-comment-pin-trailing"), c = t.querySelector(".astryx-component-comment-pin-count");
    return [c.textContent, getComputedStyle(c).fontVariantNumeric, t.getAttribute("aria-hidden"), !!t.querySelector(".astryx-component-status-dot"), t.lastElementChild.classList.contains("astryx-component-status-dot")].join("|") })(document.querySelector(#{pin.("group").to_json})))) ==
    "5|tabular-nums|true|true|true"
end

# The highlighted pin's ring is a 2px shadow in the primary colour.
ring = js(%(((e) => { document.body.append(e); const c = getComputedStyle(e).color; e.remove(); return c })(Object.assign(document.createElement("span"), { style: "color:var(--primary)" }))))
expect("a highlighted pin draws a 2px primary ring beside its shadow") do
  shadow = js(%(getComputedStyle(document.querySelector(#{pin.("highlighted").to_json})).boxShadow))
  shadow.include?("0px 0px 0px 2px") && shadow.start_with?(ring)
end
expect("a pin at rest draws no ring") do
  !js(%(getComputedStyle(document.querySelector(#{pin.("single").to_json})).boxShadow)).include?("0px 0px 0px 2px")
end

# A tooltip names the pin on hover and on focus.
target = pin.("single")
js(%(void document.querySelector(#{target.to_json}).scrollIntoView({ block: "center" })))
wait 0.4
hover target
expect("hovering a pin shows its label in a tooltip") { soon.call { shown.call == "Open comment from Nam" } }
hover "h3"
expect("the tooltip closes when the pointer leaves") { soon.call { shown.call == "" } }
js(%(void document.querySelector(#{pin.("margin").to_json}).scrollIntoView({ block: "center" })))
wait 0.4
focus pin.("margin")
expect("focusing a pin shows its label in a tooltip") { soon.call { shown.call == "Open comment from Maya Chen" } }
expect("a focused pin draws the 2px ring outline") do
  js(%(((s) => [s.outlineWidth, s.outlineOffset].join(","))(getComputedStyle(document.querySelector(#{pin.("margin").to_json}))))) == "2px,3px"
end
js(%(void document.activeElement.blur()))

# Activation opens the host's thread; a disabled pin does neither that nor a tooltip.
click pin.("single")
expect("a click opens the thread the host wired") { soon.call { open_thread.("astryx-component-comment-pin-single-thread") } }
press "Escape"
expect("Escape closes the thread") { soon.call { !open_thread.("astryx-component-comment-pin-single-thread") } }

js(%(void document.querySelector(#{pin.("disabled").to_json}).scrollIntoView({ block: "center" })))
wait 0.4
expect("a disabled pin is aria-disabled, not natively disabled, and keeps its tab stop") do
  js(%(((b) => [b.getAttribute("aria-disabled"), b.disabled, b.tabIndex, getComputedStyle(b).opacity].join("|"))(document.querySelector(#{pin.("disabled").to_json})))) == "true|false|0|0.5"
end
expect("a disabled pin carries none of the host's command") do
  js(%(((b) => [b.hasAttribute("command"), b.hasAttribute("commandfor")].join(","))(document.querySelector(#{pin.("disabled").to_json})))) == "false,false"
end
click pin.("disabled")
expect("a click on a disabled pin opens nothing") { stays.call { !open_thread.("astryx-component-comment-pin-disabled-thread") } }
expect("a disabled pin shows no tooltip") { stays.call { shown.call == "" } }
focus pin.("disabled")
expect("a disabled pin shows no tooltip on focus either") { stays.call { shown.call == "" } }
