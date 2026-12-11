# frozen_string_literal: true

# The search: the placeholder spells in, focus brightens the rim, typing
# shows Clear and (with motion on) quickens the avatar for a moment,
# Clear and emptying the field blur the old text away from its last
# letter while the rim turns warm, then the placeholder returns; under
# reduced motion a clear plays no blur. Enter dispatches search and shows
# the loading line and spinner until the demo's 4.8 s timeout; a
# cancelled search shows nothing. The Frosted fill button flips the
# field's fill and its own aria-pressed.
search = "#halo-search"
slot = ->(name) { "#{search} [data-slot='cult-ui-halo-search-#{name}']" }
field = slot.call("field")
placeholder = slot.call("placeholder")
loading_line = slot.call("loading-line")
clear = "#{slot.call("clear-slot")} button"
ghost_letter = "#{search} [data-slot='cult-ui-halo-search-ghost-letter']"
avatar = "#{search} [data-slot='cult-ui-ai-blob-warp']"
speed = "data-community--cult-ui-ai-blob-warp-speed-value"
toggle = "button[commandfor='halo-search']"
style = ->(selector, property) { js(%{getComputedStyle(document.querySelector(#{selector.to_json})).#{property}}) }
glow = -> { style.call(slot.call("glow"), "opacity").to_f }
letters = -> { js(%{document.querySelectorAll(#{ghost_letter.to_json}).length}) }
searches = -> { js("window.haloSearches") }
clears = -> { js("window.haloClears") }
spelled = ->(selector) { js(%{document.querySelector(#{selector.to_json}).textContent}) }
motion = ->(setting) { js(setting ? "document.documentElement.dataset.motion = '#{setting}'" : "delete document.documentElement.dataset.motion") }
# Polls a delayed state until it holds or the deadline passes.
eventually = lambda do |seconds = 3, &check|
  deadline = Time.now + seconds
  until check.call
    return false if Time.now > deadline

    sleep 0.05
  end
  true
end

js(<<~JS)
  (() => {
    window.haloSearches = [];
    window.haloClears = 0;
    document.addEventListener("community--cult-ui-halo-search:search", (event) => window.haloSearches.push(event.detail.value));
    document.addEventListener("community--cult-ui-halo-search:clear", () => window.haloClears++);
  })()
JS

wait 0.5
expect("the avatar draws: its canvas holds the shader's program") do
  js(<<~JS)
    (() => {
      const canvas = document.querySelector(#{"#{avatar} canvas".to_json});
      const gl = canvas && canvas.getContext("webgl2");
      return !!(gl && gl.getParameter(gl.CURRENT_PROGRAM));
    })()
  JS
end
expect("the avatar wears the search's five colours") do
  JSON.parse(attr(avatar, "data-community--cult-ui-ai-blob-warp-colors-value")) == %w[#fda4af #0070f3 #fb923c #f472b6 #00d4ff]
end
expect("and swirls at the resting speed") { attr(avatar, speed) == "1.15" }

expect("the placeholder shows over the empty field") { visible?(placeholder) }
expect("spelling the demo's words") { spelled.call(placeholder) == "Search docs, APIs, or ask a question…" }
expect("its letters wait for the ones before them, 18 ms apart") do
  js(%{getComputedStyle(document.querySelectorAll("#{placeholder} > span")[3]).animationDelay}) == "0.054s"
end
expect("no Clear while the field is empty") { !visible?(slot.call("trailing")) }

resting = glow.call
note("the rim at rest", resting)
expect("the rim rests at half") { (resting - 0.5).abs < 0.01 }
focus field
expect("focus in the field brightens the rim to 0.78") { eventually.call { (glow.call - 0.78).abs < 0.01 } }

press "Enter"
expect("Enter in the empty field searches nothing") { searches.call.empty? && attr(search, "data-loading") == "false" }

type "turbo"
expect("typing hides the placeholder") { !visible?(placeholder) }
expect("and shows Clear") { visible?(clear) && attr(clear, "aria-label") == "Clear search" }
expect("the root says the field holds text") { attr(search, "data-empty") == "false" }

motion.call("full")
type "s"
expect("with motion on, a keystroke quickens the avatar's shader") { attr(avatar, speed) == "2.65" }
expect("and its breath") { style.call("#{avatar} [data-slot='cult-ui-ai-blob-warp-pulse']", "animationDuration") == "2.65s" }
expect("420 ms after the last keystroke it is back at rest") do
  eventually.call { attr(avatar, speed) == "1.15" && attr(search, "data-typing").nil? }
end

click clear
expect("Clear empties the field and says so") { value(field) == "" && clears.call == 1 }
expect("and puts focus back in the field") { active.start_with?("input cult-ui-halo-search-field") }
expect("the cleared text is drawn letter by letter over the field") { letters.call == 6 }
expect("its last letter goes first") do
  js(%{(() => { const all = document.querySelectorAll(#{ghost_letter.to_json}); return getComputedStyle(all[all.length - 1]).animationDelay === "0s" && parseFloat(getComputedStyle(all[0]).animationDelay) > 0.06; })()})
end
expect("while it blurs away the rim turns warm and quick") do
  attr(search, "data-deleting") == "true" &&
    style.call(slot.call("blob-primary"), "animationName") == "community-cult-ui-halo-search-primary-clear" &&
    style.call(slot.call("blob-primary"), "animationDuration") == "2.35s"
end
expect("and brightens to 0.88") { eventually.call(1) { (glow.call - 0.88).abs < 0.01 } }
expect("the placeholder waits") { !visible?(placeholder) }
expect("then the overlay is gone and the placeholder is back") do
  eventually.call { letters.call.zero? && attr(search, "data-deleting").nil? && visible?(placeholder) }
end
expect("with the rim at rest again") do
  style.call(slot.call("blob-primary"), "animationName") == "community-cult-ui-halo-search-primary"
end

type "query"
js(%{document.querySelector(#{field.to_json}).select()})
press "Backspace"
expect("emptying the field by hand blurs its text away too") { value(field) == "" && letters.call == 5 }
expect("and Clear goes at once") { !visible?(slot.call("trailing")) }
expect("then the placeholder comes back") { eventually.call { letters.call.zero? && visible?(placeholder) } }

motion.call("reduce")
type "abc"
click clear
expect("under reduced motion a clear plays no blur") { letters.call.zero? && attr(search, "data-deleting").nil? }
expect("and the placeholder is back at once") { value(field) == "" && visible?(placeholder) }
motion.call(nil)

focus field
type "turbo streams"
press "Enter"
started = Time.now
expect("Enter dispatches search with the query") { searches.call == [ "turbo streams" ] }
expect("the field is busy at once") { attr(search, "data-loading") == "true" && attr(slot.call("surface"), "aria-busy") == "true" }
expect("read-only, with its text hidden") do
  js(%{document.querySelector(#{field.to_json}).readOnly}) && style.call(field, "color") == "rgba(0, 0, 0, 0)"
end
expect("Searching… is spelled over it") { visible?(loading_line) && spelled.call(loading_line) == "Searching…" }
expect("at the demo's pace, 44 ms apart") do
  js(%{getComputedStyle(document.querySelectorAll("#{loading_line} > span")[2]).animationDelay}) == "0.088s"
end
expect("a spinner holds Clear's place") do
  style.call(slot.call("spinner"), "visibility") == "visible" && style.call(slot.call("clear-slot"), "visibility") == "hidden"
end
expect("the fill frosts and the focused rim rises to 0.92") { eventually.call { (glow.call - 0.92).abs < 0.01 } }
expect("the avatar runs at the loading speed") { attr(avatar, speed) == "3.45" }
expect("and breathes every 1.65 s (the breath itself is held under reduced motion)") do
  js(%{getComputedStyle(document.querySelector(#{avatar.to_json})).getPropertyValue("--community-cult-ui-ai-blob-warp-pulse")}) == "1.65s"
end
press "Enter"
expect("Enter while loading searches nothing more") { searches.call.size == 1 }
expect("the demo's mock search ends after 4.8 s") do
  eventually.call(7) { attr(search, "data-loading") == "false" } && (4.3..6.0).cover?(Time.now - started)
end
expect("giving the field back with Clear") do
  !js(%{document.querySelector(#{field.to_json}).readOnly}) && visible?(clear) && !visible?(loading_line) && attr(avatar, speed) == "1.15"
end

js(%{document.addEventListener("community--cult-ui-halo-search:search", (event) => event.preventDefault(), { once: true })})
focus field
press "Enter"
expect("a cancelled search shows nothing") { searches.call.size == 2 && attr(search, "data-loading") == "false" }
press "Enter"
expect("the next Enter searches again") { searches.call.size == 3 && attr(search, "data-loading") == "true" }
js(%{document.querySelector(#{clear.to_json}).click()})
expect("Clear (a script's click, the spinner covers it) ends the search") do
  attr(search, "data-loading") == "false" && value(field) == ""
end

expect("the Frosted fill button starts unpressed over a solid fill") do
  attr(toggle, "aria-pressed") == "false" && attr(search, "data-translucent") == "false"
end
solid_fill = style.call(slot.call("surface"), "backgroundImage")
click toggle
expect("pressing it frosts the fill") { attr(search, "data-translucent") == "true" && attr(toggle, "aria-pressed") == "true" }
expect("and the rim shows through at 0.72") { eventually.call { (glow.call - 0.72).abs < 0.01 } }
expect("the fill turns frosted: another fill, blurred behind") do
  eventually.call { style.call(slot.call("surface"), "backgroundImage") != solid_fill && style.call(slot.call("surface"), "backdropFilter").include?("blur") }
end
click toggle
expect("pressing it again makes it solid") { attr(search, "data-translucent") == "false" && attr(toggle, "aria-pressed") == "false" }
