# frozen_string_literal: true

# The one photo: its button opens the modal viewer named by the alt and
# described by the caption, with focus on Close; Escape, Close and a click
# beside the photo close it and give focus back to the button, and each
# open and close is heard. The gallery: a thumbnail opens it at its item;
# Next, ArrowRight, Previous and ArrowLeft move it, the position, the name
# and the description following, and it stops at both ends with the end
# button disabled; a move is heard and said. A caption two lines cut short
# shows "more", which opens it whole, and "less". Zoom: a double-click
# zooms the photo 2x and back, Enter and Space on the photo and + and -
# zoom it about the centre, a zoomed photo pans with the arrow keys and a
# drag, and Escape closes the viewer even zoomed.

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

one = "#astryx-component-lightbox-demo"
gallery = "#astryx-component-lightbox-gallery"
zoomable = "#astryx-component-lightbox-zoom"
dialog = ->(root) { %(document.querySelector('#{root} [data-slot="astryx-component-lightbox-dialog"]')) }
open = ->(root) { js(%((() => { const d = #{dialog.(root)}; return d.open && d.matches(":modal"); })())) }
named = ->(root) { js("#{dialog.(root)}.getAttribute('aria-label')") }
described = ->(root) { js(%((() => { const id = #{dialog.(root)}.getAttribute("aria-describedby"); const e = id && document.getElementById(id); return e ? e.innerText.replace(/\\s+/g, " ").trim() : null; })())) }
on_close = ->(root) { js(%(!!document.activeElement.closest('#{root} [data-slot="astryx-component-lightbox-close"]'))) }
counter = -> { js(%(document.querySelector('#{gallery} [data-slot="astryx-component-lightbox-counter"]').textContent.trim())) }
ended = ->(side) { js(%(document.querySelector('#{gallery} [data-slot="astryx-component-lightbox-#{side}"] button').getAttribute("aria-disabled"))) == "true" }
said = ->(root) { js(%(document.querySelector('#{root} [data-slot="astryx-component-lightbox-status"]').textContent)) }
heard = -> { js("window.astryxLightboxHeard.join(' ')") }
center = lambda do |selector|
  js(%((() => { const b = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [b.left + b.width / 2, b.top + b.height / 2]; })()))
end
reveal = lambda do |selector|
  js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" })))
  wait 0.3
end
js(%(void (() => { window.astryxLightboxHeard = []; for (const name of ["open-change", "index-change"]) document.addEventListener(`community--astryx-component-lightbox:${name}`, (event) => window.astryxLightboxHeard.push(`${event.target.id}:${name}:${JSON.stringify(event.detail)}`)); })()))

# The one photo.
expect("the viewers start closed") { [ one, gallery, zoomable ].none? { open.(_1) } }
reveal.("#{one} [data-slot=\"button\"]")
click text: "View image"
expect("the button opens a modal viewer") { soon.call { open.(one) } }
expect("it is named by the photo's alt") { named.(one) == "Coastal shoreline with ocean waves" }
expect("it is described by the caption") { described.(one) == "A scenic coastline with waves rolling onto a sandy beach beneath a clear sky." }
expect("focus lands on Close") { soon.call { on_close.(one) } }
expect("the viewer fills the viewport") do
  js(%((() => { const b = #{dialog.(one)}.getBoundingClientRect(); return b.left === 0 && b.top === 0 && b.width === window.innerWidth && b.height === window.innerHeight; })()))
end
expect("the page behind it blurs 2px") { js(%(getComputedStyle(#{dialog.(one)}, "::backdrop").backdropFilter)).include?("blur(2px)") }
expect("a caption that fits two lines shows no more link") do
  !js(%(document.querySelector('#{one} [data-slot="astryx-component-lightbox-toggle"]').checkVisibility()))
end
expect("a section with no padding of its own inside the open viewer, inside a padded section, pads the default 16px, not the outer section's 40px") do
  js(%((() => { const open = #{dialog.(one)}; open.parentElement.style.setProperty("--astryx-component-section-propagated", "40px"); open.insertAdjacentHTML("beforeend", '<div id="astryx-overlay-reset-probe" data-slot="astryx-component-section"><div data-slot="astryx-component-section-container">Nested</div></div>'); return true; })()))
  held = soon.call { js(%((() => { const box = document.querySelector("#astryx-overlay-reset-probe > [data-slot='astryx-component-section-container']"); return box ? getComputedStyle(box).paddingLeft : null; })())) == "16px" }
  js(%((() => { document.getElementById("astryx-overlay-reset-probe")?.remove(); #{dialog.(one)}.parentElement.style.removeProperty("--astryx-component-section-propagated"); return true; })()))
  held
end
press "Escape"
expect("Escape closes it") { soon.call { !open.(one) } }
expect("focus goes back to the button") { soon.call { active.include?("View image") } }
click text: "View image"
expect("the button opens it again") { soon.call { open.(one) && on_close.(one) } }
click "#{one} [data-slot=\"astryx-component-lightbox-close\"] button"
expect("Close closes it") { soon.call { !open.(one) } }
expect("focus goes back to the button again") { soon.call { active.include?("View image") } }
click text: "View image"
expect("it opens a third time") { soon.call { open.(one) } }
photo = js(%((() => { const b = document.querySelector('#{one} [data-current] img').getBoundingClientRect(); return [b.left, b.top, b.right, b.bottom]; })()))
@page.mouse.move(x: (photo[0] / 2).round, y: ((photo[1] + photo[3]) / 2).round)
@page.mouse.click(x: (photo[0] / 2).round, y: ((photo[1] + photo[3]) / 2).round)
expect("a click beside the photo closes it") { soon.call { !open.(one) } }
expect("each open and close is heard") do
  soon.call { heard.call == %w[true false true false true false].map { "astryx-component-lightbox-demo:open-change:{\"open\":#{_1}}" }.join(" ") }
end

# The gallery.
js("window.astryxLightboxHeard = []")
reveal.("[aria-label^=\"Open Backpack\"]")
click "[aria-label^=\"Open Illustrated lakeside\"]"
expect("a thumbnail opens the gallery at its item") { soon.call { open.(gallery) && counter.call == "4 / 4" } }
expect("the last item disables Next") { ended.("next") && !ended.("previous") }
press "Escape"
expect("Escape closes the gallery") { soon.call { !open.(gallery) } }
expect("focus goes back to the thumbnail") { soon.call { active.include?("Open Illustrated lakeside") } }
click "[aria-label^=\"Open Backpack\"]"
expect("the first thumbnail opens it at the first item") { soon.call { open.(gallery) && counter.call == "1 / 4" } }
expect("the first item names the viewer and disables Previous") { named.(gallery) == "Backpack" && ended.("previous") && !ended.("next") }
press "ArrowRight"
expect("ArrowRight moves to the next item") { soon.call { counter.call == "2 / 4" } }
expect("the name and the description follow") do
  named.(gallery) == "Modern building" && described.(gallery) == "A modern building with a contemporary architectural design."
end
expect("the move is said") { soon.call { said.(gallery) == "Modern building, 2 of 4" } }
expect("only the current item shows") { count("#{gallery} [data-slot=\"astryx-component-lightbox-page\"]") == 1 }
click "#{gallery} [data-slot=\"astryx-component-lightbox-next\"] button"
expect("Next moves to the third") { soon.call { counter.call == "3 / 4" } }
click "#{gallery} [data-slot=\"astryx-component-lightbox-next\"] button"
expect("Next moves to the last, and disables itself") { soon.call { counter.call == "4 / 4" && ended.("next") } }
expect("focus stays on Next") { active.include?("Next") }
click "#{gallery} [data-slot=\"astryx-component-lightbox-next\"] button"
press "ArrowRight"
expect("it stops at the last item, never wrapping") { stays.call { counter.call == "4 / 4" } }
click "#{gallery} [data-slot=\"astryx-component-lightbox-previous\"] button"
expect("Previous moves back") { soon.call { counter.call == "3 / 4" && !ended.("next") } }
press "ArrowLeft"
press "ArrowLeft"
expect("ArrowLeft moves back to the first item, which disables Previous") { soon.call { counter.call == "1 / 4" && ended.("previous") } }
press "ArrowLeft"
expect("it stops at the first item") { stays.call { counter.call == "1 / 4" } }
expect("each move is heard with its index, and the open") do
  soon.call do
    heard.call == [ "open-change:{\"open\":true}", "open-change:{\"open\":false}", "open-change:{\"open\":true}",
                    *[ 1, 2, 3, 2, 1, 0 ].map { "index-change:{\"index\":#{_1}}" } ].map { "astryx-component-lightbox-gallery:#{_1}" }.join(" ")
  end
end

# A caption two lines cut short: the host's words, longer than the band.
long = "A stylized landscape illustration featuring pink clouds reflected over a calm lake at sunset, " * 8
js(%(void document.querySelector('#{gallery} [data-index="0"] [data-slot="astryx-component-lightbox-caption-text"]').append(#{long.to_json})))
press "ArrowRight"
press "ArrowLeft"
toggle = "#{gallery} [data-current] [data-slot=\"astryx-component-lightbox-toggle\"]"
expect("a caption two lines cut short shows more") { soon.call { visible?(toggle) && text(toggle) == "more" } }
expect("the band holds two lines") do
  js(%(document.querySelector('#{gallery} [data-current] [data-slot="astryx-component-lightbox-caption-text"]').getBoundingClientRect().height)) == 48
end
click toggle
expect("more opens the caption whole, over the photo") do
  soon.call { text(toggle) == "less" && attr(toggle, "aria-expanded") == "true" && js(%(getComputedStyle(document.querySelector('#{gallery} [data-current] [data-slot="astryx-component-lightbox-caption"]')).position)) == "absolute" }
end
click toggle
expect("less shuts it") { soon.call { text(toggle) == "more" && attr(toggle, "aria-expanded") == "false" } }
press "Escape"
expect("Escape closes the gallery again") { soon.call { !open.(gallery) } }

# Zoom.
media = "#{zoomable} [data-current] [data-slot=\"astryx-component-lightbox-media\"]"
pressed = -> { attr(media, "aria-pressed") == "true" }
scale = -> { js(%(document.querySelector('#{zoomable} [data-current] img').style.scale)) }
shift = -> { js(%(document.querySelector('#{zoomable} [data-current] img').style.translate)) }
reveal.("#{zoomable} [aria-label^=\"Open Coastal\"]")
click "#{zoomable} [aria-label^=\"Open Coastal\"]"
expect("the zoom example opens") { soon.call { open.(zoomable) } }
expect("its photo is a zoom toggle button, not pressed") { attr(media, "role") == "button" && attr(media, "aria-label") == "Zoom" && !pressed.call }
x, y = center.("#{zoomable} [data-current] img")
@page.mouse.move(x: x, y: y)
@page.mouse.click(x: x, y: y)
@page.mouse.click(x: x, y: y, count: 2)
expect("a double-click zooms the photo 2x") { soon.call { pressed.call && scale.call == "2" } }
expect("the zoom is said") { soon.call { said.(zoomable) == "Zoomed in, use arrow keys to pan" } }
expect("a double-click does not close it") { open.(zoomable) }
before = shift.call
@page.mouse.down
@page.mouse.move(x: x + 120, y: y + 40, steps: 6)
@page.mouse.up
expect("a drag pans the zoomed photo, and keeps it open") { soon.call { shift.call != before && open.(zoomable) } }
@page.mouse.click(x: x + 120, y: y + 40)
@page.mouse.click(x: x + 120, y: y + 40, count: 2)
expect("a second double-click zooms back") { soon.call { !pressed.call && [ "", "1" ].include?(scale.call.to_s) } }
focus media
press "Enter"
expect("Enter on the photo zooms it") { soon.call { pressed.call } }
before = shift.call
press "ArrowLeft"
expect("an arrow pans the zoomed photo") { soon.call { shift.call != before } }
press " "
expect("Space zooms it back") { soon.call { !pressed.call } }
press "="
expect("= (the + key) zooms in") { soon.call { pressed.call } }
press "-"
expect("- zooms out") { soon.call { !pressed.call && said.(zoomable) == "Zoomed out" } }
press "Enter"
expect("zoomed again") { soon.call { pressed.call } }
press "Escape"
expect("Escape closes the viewer even zoomed") { soon.call { !open.(zoomable) } }
expect("focus goes back to its thumbnail") { soon.call { active.include?("Open Coastal shoreline") } }
click "#{zoomable} [aria-label^=\"Open Coastal\"]"
expect("it opens again fitted") { soon.call { open.(zoomable) && !pressed.call } }
press "Escape"
expect("and closes") { soon.call { !open.(zoomable) } }
expect("the page scrolls again") { js("document.body.style.overflow") != "hidden" }
