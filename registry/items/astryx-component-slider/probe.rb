# frozen_string_literal: true

# A thumb is a slider named by the field's label; arrows, Home and End move
# it and its bubble follows; the bubble shows on hover and on keyboard focus,
# not after a press, and hides on blur. A range's thumbs are named apart,
# sit in a group named by the label, and keep their order and gap. The text
# value and aria-valuetext follow the format, the ticks take the fill's
# colour as it reaches them, a press on a tick's label sets the nearest
# thumb, and the hidden input posts the value. A disabled slider keeps its
# tab stop, moves on no key, posts nothing and says why in a tooltip.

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
thumb = ->(id) { "##{id} [data-slot='slider-thumb']" }
nth_thumb = ->(id, index) { js(%(document.querySelectorAll("##{id} [data-slot='slider-thumb']")[#{index}].id)) }
center = ->(selector) { js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }))) }
# The bubble's words while it shows, else nil: the thumb's ::after, which
# a slider with no bubble does not draw at all.
bubble = lambda do |selector|
  js(%((() => { const s = getComputedStyle(document.querySelector(#{selector.to_json}), "::after");
    const drawn = s.content !== "none" && s.content !== "normal";
    return drawn && s.opacity === "1" ? s.content.replace(/^"|"$/g, "") : null })()))
end
now = ->(selector) { attr(selector, "aria-valuenow") }
away = lambda do
  @page.mouse.move(x: 2, y: 2)
  js("void document.activeElement?.blur()")
end

volume = thumb.("astryx-component-slider-volume")
expect("the thumb is a slider named by the field's label") do
  js(%((() => { const t = document.querySelector(#{volume.to_json}); const label = document.getElementById(t.getAttribute("aria-labelledby"));
    return [t.getAttribute("role"), label && label.textContent.trim(), t.getAttribute("aria-valuenow"), t.tabIndex].join("|") })())) == "slider|Volume|50|0"
end
expect("the track is 4px and the thumb 20px round, in two colours") do
  js(%((() => { const root = document.querySelector("#astryx-component-slider-volume");
    const track = getComputedStyle(root.querySelector("[data-slot='slider-track']")); const t = getComputedStyle(root.querySelector("[data-slot='slider-thumb']"));
    const fill = getComputedStyle(root.querySelector("[data-slot='slider-range']"));
    return track.height === "4px" && t.width === "20px" && t.height === "20px" && parseFloat(t.borderTopLeftRadius) >= 10 &&
      track.backgroundColor !== fill.backgroundColor })()))
end

center.(volume)
wait 0.3
expect("the bubble is hidden at rest") { bubble.(volume).nil? }
hover volume
expect("hovering the thumb shows its value in the bubble") { soon.call { bubble.(volume) == "50" } }
away.call
expect("it hides when the pointer leaves") { soon.call { bubble.(volume).nil? } }

click volume
@page.mouse.move(x: 2, y: 2)
expect("a press focuses the thumb") { active == "div slider-thumb" }
expect("focus a press gave draws no ring and no bubble") do
  stays.call { bubble.(volume).nil? && js(%(getComputedStyle(document.querySelector(#{volume.to_json})).outlineStyle)) == "none" }
end
press "ArrowRight"
expect("a key brings the ring and the bubble, which follows the value") do
  soon.call { now.(volume) == "51" && bubble.(volume) == "51" } &&
    js(%(getComputedStyle(document.querySelector(#{volume.to_json})).outlineStyle)) == "solid"
end
press "End"
expect("End goes to the maximum") { soon.call { now.(volume) == "100" && bubble.(volume) == "100" } }
press "Home"
expect("Home goes to the minimum") { soon.call { now.(volume) == "0" && bubble.(volume) == "0" } }
press "ArrowUp"
expect("the hidden input posts the value") { value("#astryx-component-slider-volume input[name='volume']") == "1" }
js("void document.activeElement?.blur()")
expect("blur hides the bubble") { stays.call { bubble.(volume).nil? } }

# Keyboard focus by Tab, from the start of the field.
center.(volume)
wait 0.3
js(%(void document.getElementById("astryx-component-slider-volume-label").setAttribute("tabindex", "-1")))
focus "#astryx-component-slider-volume-label"
press "Tab"
expect("Tab reaches the thumb and its bubble shows") { soon.call { active == "div slider-thumb" && bubble.(volume) == "1" } }
js("void document.activeElement?.blur()")

price = "astryx-component-slider-price"
low = "##{nth_thumb.(price, 0)}"
high = "##{nth_thumb.(price, 1)}"
expect("a range is a group named by the label, its thumbs named apart") do
  js(%((() => { const group = document.querySelector("##{price} [role='group']"); const label = document.getElementById(group.getAttribute("aria-labelledby"));
    return [label.textContent.trim(), document.querySelector(#{low.to_json}).getAttribute("aria-label"), document.querySelector(#{high.to_json}).getAttribute("aria-label")].join("|") })())) ==
    "Price range|Minimum value|Maximum value"
end
center.(low)
wait 0.3
focus low
press "End"
expect("the low thumb stops at the high one") { soon.call { now.(low) == "80" && now.(high) == "80" && bubble.(low) == "80" } }
press "Tab"
expect("Tab moves to the high thumb, whose bubble shows alone") { soon.call { bubble.(high) == "80" && bubble.(low).nil? } }
press "Home"
expect("the high thumb stops at the low one") { soon.call { now.(high) == "80" } }
press "ArrowRight"
expect("the range posts both values") do
  js(%([...document.querySelectorAll("##{price} input[name='price[]']")].map((input) => input.value).join(","))) == "80,81"
end
js("void document.activeElement?.blur()")

temperature = "astryx-component-slider-temperature"
words = "##{temperature} [data-slot='astryx-component-slider-value']"
expect("the text value is formatted and no bubble is drawn") do
  text(words) == "72°F" && js(%(getComputedStyle(document.querySelector(#{thumb.(temperature).to_json}), "::after").content)) == "none"
end
center.(thumb.(temperature))
focus thumb.(temperature)
press "ArrowRight"
expect("the text and aria-valuetext follow the move") { soon.call { text(words) == "73°F" && attr(thumb.(temperature), "aria-valuetext") == "73°F" } }
track_width = -> { js(%(document.querySelector("##{temperature} [data-slot='slider-track']").getBoundingClientRect().width)) }
before = track_width.call
press "Home"
expect("the track keeps its length as the text changes") { soon.call { text(words) == "60°F" && track_width.call == before } }
js("void document.activeElement?.blur()")

budget = "astryx-component-slider-budget"
expect("a range shown as text reads start – end") { text("##{budget} [data-slot='astryx-component-slider-value']") == "$200 – $800" }

marks = "astryx-component-slider-marks"
filled = -> { js(%([...document.querySelectorAll("##{marks} [data-slot='astryx-component-slider-mark']")].map((m) => m.hasAttribute("data-filled") ? 1 : 0).join(""))) }
expect("ticks at or behind the thumb take the fill's colour") do
  filled.call == "11100" &&
    js(%((() => { const ticks = document.querySelectorAll("##{marks} [data-slot='astryx-component-slider-mark']");
      return getComputedStyle(ticks[0]).backgroundColor !== getComputedStyle(ticks[4]).backgroundColor })()))
end
label = "##{marks} [data-slot='astryx-component-slider-mark-label'][data-mark='3']"
center.(label)
wait 0.3
click label
expect("a press on a tick's label sets the thumb there and colours the tick") { soon.call { now.(thumb.(marks)) == "75" && filled.call == "11110" } }
expect("the press's focus draws no bubble") { stays.call { bubble.(thumb.(marks)).nil? } }
js("void document.activeElement?.blur()")

level = thumb.("astryx-component-slider-level")
center.(level)
wait 0.3
focus level
press "ArrowUp"
expect("a vertical thumb rises with ArrowUp and its bubble follows") { soon.call { now.(level) == "41" && bubble.(level) == "41" } }
js("void document.activeElement?.blur()")

locked = thumb.("astryx-component-slider-locked")
expect("a disabled thumb keeps its tab stop, aria-disabled, and posts nothing") do
  soon.call do
    attr(locked, "tabindex") == "0" && attr(locked, "aria-disabled") == "true" &&
      js(%(document.querySelector("#astryx-component-slider-locked input[name='locked']").disabled))
  end
end
center.(locked)
wait 0.3
focus locked
press "ArrowRight"
expect("a key moves no disabled thumb") { stays.call { now.(locked) == "50" } }
expect("keyboard focus shows why, and no bubble") do
  soon.call do
    js(%((() => { const tip = document.querySelector("[data-slot='tooltip-content'].astryx-component-tooltip:not([hidden])");
      return !!tip && tip.textContent.includes("Volume is locked while sharing your screen") })())) && bubble.(locked).nil?
  end
end
expect("the reason describes the thumb") do
  js(%((() => { const ids = (document.querySelector(#{locked.to_json}).getAttribute("aria-describedby") || "").split(" ");
    return ids.some((id) => (document.getElementById(id)?.textContent || "").includes("Volume is locked")) })()))
end
js("void document.activeElement?.blur()")
click locked
expect("a press moves no disabled thumb") { stays.call { now.(locked) == "50" } }

brightness = thumb.("astryx-component-slider-brightness")
expect("a required slider's thumb is described by its description and Required") do
  js(%((() => { const ids = document.querySelector(#{brightness.to_json}).getAttribute("aria-describedby").split(" ");
    return ids.map((id) => document.getElementById(id).textContent.trim()).join("|") })())) == "Applies to every connected display|Required"
end
expect("an error status marks the thumb invalid") { attr(thumb.("astryx-component-slider-cpu"), "aria-invalid") == "true" }
