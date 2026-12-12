# frozen_string_literal: true

# The thumbnails: a 64px square group named by its label and alt text; the
# silhouette, the skeleton and the upload scrim; a hover-reveal close button
# shown by keyboard focus and by hover; the label in a tooltip on hover and
# on focus; the gallery's picture opening the lightbox and its close button
# dispatching remove once and taking the thumbnail away; a disabled
# thumbnail's Open and close button doing nothing; and a picture that fails
# to load giving way to the silhouette.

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

thumb = ->(name) { %(.astryx-component-thumbnail[data-demo="#{name}"]) }
part = ->(name, slot) { %(#{thumb.(name)} [data-slot="astryx-component-thumbnail-#{slot}"]) }
close = ->(name) { "#{thumb.(name)} [data-astryx-component-thumbnail-remove]" }
style = lambda do |selector, property, pseudo = nil|
  js(%(getComputedStyle(document.querySelector(#{selector.to_json}), #{pseudo.to_json}).getPropertyValue(#{property.to_json})))
end
# The value a declaration resolves to on the page, read off a scratch element.
resolved = lambda do |property, value|
  js(%(((e) => { document.body.append(e); const v = getComputedStyle(e).getPropertyValue(#{property.to_json}); e.remove(); return v })(Object.assign(document.createElement("div"), { style: #{"#{property}: #{value}".to_json} }))))
end
center = lambda do |selector|
  js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" })))
  wait 0.4
end
shown = -> { js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"][data-open]')).map((b) => b.textContent.trim()).join("|"))) }
focused = -> { js("document.activeElement?.getAttribute('aria-label') || ''") }
events = -> { js("window.thumbnailEvents.join('|')") }
clicks = -> { js("window.thumbnailClicks") }
# Clicks seen on their way down, before any control could stop them.
made = -> { js("window.thumbnailMade") }

js(%[(() => { window.thumbnailEvents = []; window.thumbnailClicks = 0; window.thumbnailMade = 0;
  for (const name of ["open", "remove"]) document.addEventListener("community--astryx-component-thumbnail:" + name, (event) => window.thumbnailEvents.push(name + ":" + event.detail.label));
  document.addEventListener("click", () => { window.thumbnailClicks += 1 });
  document.addEventListener("click", () => { window.thumbnailMade += 1 }, true) })()])

# The showcase: the group, its name, its square and the picture in it.
expect("a thumbnail is a 64px square group named by its file name and alt text") do
  js(%(((t) => { const b = t.querySelector('[data-slot="astryx-component-thumbnail-box"]').getBoundingClientRect();
    return [t.getAttribute("role"), t.getAttribute("aria-label"), b.width, b.height].join("|") })(document.querySelector(#{thumb.("showcase").to_json})))) ==
    "group|snowy-peaks.jpg — Snowy mountain peaks|64|64"
end
expect("its picture keeps its alt, covers the square in the element corner and wears a 1px inset edge") do
  image = part.("showcase", "image")
  attr(image, "alt") == "Snowy mountain peaks" && attr(image, "role").nil? && style.(image, "object-fit") == "cover" &&
    style.(part.("showcase", "box"), "border-radius") == resolved.("border-radius", "var(--radius-md)") &&
    style.(part.("showcase", "border"), "box-shadow").end_with?("0px 0px 0px 1px inset")
end

# The lifecycle: the silhouette, the skeleton and the upload scrim.
expect("with no picture the silhouette shows, 24px in the muted colour") do
  svg = "#{part.("placeholder", "placeholder")} svg"
  count("#{thumb.("placeholder")} img").zero? && js(%(document.querySelector(#{svg.to_json}).getBoundingClientRect().width)) == 24 &&
    style.(part.("placeholder", "placeholder"), "color") == resolved.("color", "var(--muted-foreground)")
end
expect("loading with no picture shows the skeleton, hidden from assistive tech, filling the square") do
  skeleton = %(#{thumb.("skeleton")} [data-slot="skeleton"])
  attr(skeleton, "aria-hidden") == "true" && js(%(document.querySelector(#{skeleton.to_json}).getBoundingClientRect().width)) == 64
end
expect("loading with a picture lays the scrim and a small white spinner over it, hidden from assistive tech") do
  overlay = part.("uploading", "overlay")
  attr(overlay, "aria-hidden") == "true" && count(%(#{overlay} [data-slot="astryx-component-spinner"][data-shade="on-media"][data-size="sm"])) == 1 &&
    visible?(part.("uploading", "image"))
end
expect("an upload in flight is announced politely as Loading") do
  soon.call { text(part.("uploading", "announcement")) == "Loading" && attr(part.("uploading", "announcement"), "role") == "status" }
end

# The gallery's close button and picture button.
expect("the close button is 20px square, 4px in from the top end corner, with a 12px glyph") do
  js(%(((t) => { const b = t.querySelector('[data-slot="astryx-component-thumbnail-box"]').getBoundingClientRect(), r = t.querySelector("[data-astryx-component-thumbnail-remove]").getBoundingClientRect(), s = t.querySelector("[data-astryx-component-thumbnail-remove] svg").getBoundingClientRect();
    return [r.width, r.height, Math.round(r.top - b.top), Math.round(b.right - r.right), s.width].join(",") })(document.querySelector(#{thumb.("gallery-0").to_json})))) == "20,20,4,4,12"
end
expect("the close button sits on the scrim with a white glyph") do
  style.(close.("gallery-0"), "background-color") == "rgba(1, 18, 40, 0.4)" && style.(close.("gallery-0"), "color") == "rgb(255, 255, 255)"
end
expect("the close button and the picture's button are named from the thumbnail") do
  attr(close.("gallery-0"), "aria-label") == "Remove forest-night.jpg — Forest at night under a crescent moon" &&
    attr(part.("gallery-0", "open"), "aria-label") == "Open forest-night.jpg — Forest at night under a crescent moon" &&
    attr(part.("gallery-0", "open"), "type") == "button"
end

# The hover reveal, three times from the keyboard.
expect("a hover-reveal close button is hidden at rest and keeps its place") do
  style.(part.("reveal-1", "remove"), "opacity") == "0" && js(%(document.querySelector(#{close.("reveal-1").to_json}).getBoundingClientRect().width)) == 20
end
3.times do |round|
  js("void document.activeElement?.blur()")
  center.(thumb.("reveal-1"))
  focus close.("reveal-0")
  press "Tab"
  expect("Tab reaches the hidden close button and shows it (#{round + 1} of 3)") do
    soon.call { focused.call.start_with?("Remove misty-valley.jpg") && style.(part.("reveal-1", "remove"), "opacity") == "1" }
  end
  expect("the square draws a 2px ring 3px out round the focused close button (#{round + 1} of 3)") do
    soon.call { style.(part.("reveal-1", "box"), "outline-width") == "2px" && style.(part.("reveal-1", "box"), "outline-offset") == "3px" }
  end
  expect("keyboard focus inside shows the label in a tooltip (#{round + 1} of 3)") { soon.call { shown.call == "misty-valley.jpg" } }
end
js("void document.activeElement?.blur()")
expect("the close button hides again when focus leaves") { soon.call { style.(part.("reveal-1", "remove"), "opacity") == "0" } }
expect("and the tooltip closes") { soon.call { shown.call == "" } }

center.(thumb.("reveal-2"))
hover part.("reveal-2", "box")
expect("hovering the square shows its close button") { soon.call { style.(part.("reveal-2", "remove"), "opacity") == "1" } }
expect("hovering shows the label in a tooltip") { soon.call { shown.call == "golden-sunset.jpg" } }
hover "#astryx-component-thumbnail-demo p"
expect("leaving hides the close button and closes the tooltip") do
  soon.call { style.(part.("reveal-2", "remove"), "opacity") == "0" && shown.call == "" }
end

# The picture's button: a tint on hover, and a click opens the lightbox.
center.(thumb.("gallery-1"))
hover part.("gallery-1", "box")
expect("hovering a picture that opens tints it with the foreground at 5%") do
  tint = resolved.("background-color", "color-mix(in oklab, var(--foreground) 5%, transparent)")
  soon.call { style.(part.("gallery-1", "box"), "background-color", "::after") == tint }
end
expect("a picture that does not open takes no tint") do
  !js(%(getComputedStyle(document.querySelector(#{part.("reveal-1", "box").to_json}), "::after").content)).include?('"')
end
center.(thumb.("gallery-0"))
click part.("gallery-0", "open")
expect("a click on the picture dispatches open once") { soon.call { events.call == "open:forest-night.jpg" } }
expect("and opens the lightbox at that picture") do
  soon.call { js(%(document.querySelector("#astryx-component-thumbnail-gallery dialog")?.open === true)) }
end
press "Escape"
expect("Escape closes the lightbox and gives focus back to the picture") do
  soon.call { !js(%(document.querySelector("#astryx-component-thumbnail-gallery dialog").open)) && focused.call.start_with?("Open forest-night.jpg") }
end

# The close button: one remove event, the thumbnail goes, focus moves on.
center.(thumb.("gallery-3"))
js("window.thumbnailEvents = []")
tooltips = -> { js(%(document.querySelectorAll("#astryx-component-thumbnail-gallery [data-slot='tooltip']").length)) }
before = tooltips.call
click close.("gallery-3")
expect("a click on the close button dispatches remove once") { soon.call { events.call == "remove:snowy-peaks.jpg" } }
expect("and takes the thumbnail and its tooltip away") do
  soon.call { count(thumb.("gallery-3")).zero? && tooltips.call == before - 1 }
end
expect("focus goes to the previous thumbnail's close button") { soon.call { focused.call.start_with?("Remove golden-sunset.jpg") } }
expect("the remove event fired only once") { stays.call { events.call == "remove:snowy-peaks.jpg" } }

# A disabled thumbnail: dimmed, no tooltip, and its controls do nothing.
center.(thumb.("disabled-picture"))
expect("a disabled thumbnail is at half opacity, takes no pointer and has no tooltip") do
  style.(thumb.("disabled-picture"), "opacity") == "0.5" && style.(thumb.("disabled-picture"), "pointer-events") == "none" &&
    attr(thumb.("disabled-picture"), "data-slot") == "astryx-component-thumbnail"
end
expect("its picture's button and close button say they are disabled and keep their tab stops") do
  attr(part.("disabled-picture", "open"), "aria-disabled") == "true" && attr(close.("disabled-picture"), "aria-disabled") == "true" &&
    js(%([#{part.("disabled-picture", "open").to_json}, #{close.("disabled-picture").to_json}].map((s) => document.querySelector(s).tabIndex).join(","))) == "0,0"
end
js("window.thumbnailEvents = []")
# A pointer passes through the dimmed thumbnail to the row under it.
click part.("disabled-picture", "open")
click close.("disabled-picture")
expect("a pointer's click on a disabled thumbnail dispatches nothing") { stays.call { events.call == "" && count(thumb.("disabled-picture")) == 1 } }
# A click that still reaches the controls (assistive tech dispatching one) stops there.
js("window.thumbnailClicks = 0")
js(%(document.querySelector(#{part.("disabled-picture", "open").to_json}).click()))
js(%(document.querySelector(#{close.("disabled-picture").to_json}).click()))
expect("clicks on a disabled thumbnail's picture and close button do nothing and reach nothing around them") do
  stays.call { events.call == "" && clicks.call.zero? && count(thumb.("disabled-picture")) == 1 }
end
js("window.thumbnailMade = 0")
focus part.("disabled-picture", "open")
press "Enter"
press " "
expect("Enter and Space on its picture's button make no click") { stays.call { events.call == "" && made.call.zero? } }
focus close.("disabled-picture")
expect("keyboard focus still shows its close button") { soon.call { style.(part.("disabled-picture", "remove"), "opacity") == "1" } }
press "Enter"
press " "
expect("Enter and Space on its close button make no click, and the thumbnail stays") do
  stays.call { events.call == "" && made.call.zero? && count(thumb.("disabled-picture")) == 1 }
end
expect("a disabled thumbnail shows no tooltip on focus") { stays.call { shown.call == "" } }
js("void document.activeElement?.blur()")

# A picture that fails to load gives way to the silhouette.
js(%(void (document.querySelector(#{part.("loaded", "image").to_json}).src = "data:image/png;base64,AAAA")))
expect("a picture that fails to load is hidden, the silhouette shows and the edge goes") do
  soon.call do
    attr(part.("loaded", "image"), "hidden") && style.(%(#{part.("loaded", "placeholder")}[data-fallback]), "display") == "flex" &&
      style.(part.("loaded", "border"), "display") == "none"
  end
end
