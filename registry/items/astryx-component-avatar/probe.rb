# frozen_string_literal: true

# The avatar is named by its name and its status ("Ana Thomas, Online"),
# shows the name above it on hover and at once on keyboard focus, shows a
# host's text instead, and none with tooltip: false. Initials take the
# first and last words; each size and shape draws its box; the status dot
# sits at four o'clock on a circle and on the corner otherwise, at its
# tier's size. A first photo that fails shows the second. A link avatar
# is an <a> named for the person, a button avatar a button whose command
# runs, and both take the focus ring.
# Polls until the block holds or about five seconds pass: a tooltip opens
# and closes after a delay, which a loaded machine stretches.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
style = ->(target, property, nth = 0) { js(%(getComputedStyle(document.querySelectorAll(#{target.to_json})[#{nth}])[#{property.to_json}])) }
box = lambda do |target, nth = 0|
  js(%((() => { const b = document.querySelectorAll(#{target.to_json})[#{nth}].getBoundingClientRect();
    return [b.left, b.top, b.width, b.height].map((n) => Math.round(n * 100) / 100) })()))
end
bubble = lambda do |trigger, nth = 0|
  js(%((() => { const element = document.querySelectorAll(#{trigger.to_json})[#{nth}];
    const tip = document.getElementById(element.id.replace(/-trigger$/, "-content"));
    return tip && tip.hasAttribute("data-open") ? tip.textContent.trim() : null })()))
end
open_tips = -> { js(%(document.querySelectorAll('[role="tooltip"][data-open]').length)) }

showcase = "#astryx-component-avatar-showcase .astryx-component-avatar-face"
expect("a named avatar is Poetry's avatar, an image named for the person") do
  attr(showcase, "role") == "img" && attr(showcase, "data-component") == "avatar"
end
expect("the status label joins the name") { attr(showcase, "aria-label") == "Ana Thomas, Online" }
expect("an avatar with no status is named by its name alone") { attr(showcase, "aria-label", nth: 1) == "Drew Young" }
expect("the dot is hidden itself, its meaning being in the name") do
  attr("#astryx-component-avatar-showcase .astryx-component-avatar-status", "aria-hidden") == "true"
end

tips = "#astryx-component-avatar-tooltips .astryx-component-avatar-face"
hover tips
expect("hovering an avatar shows its name above it") { soon.call { bubble.(tips) == "Ana Thomas" } }
expect("in the tooltip restyle, above the avatar") do
  js(%((() => { const tip = document.querySelector('[role="tooltip"][data-open]'); const face = document.querySelectorAll(#{tips.to_json})[0];
    return tip.classList.contains("astryx-component-tooltip") && tip.getBoundingClientRect().bottom <= face.getBoundingClientRect().top })()))
end
hover "#astryx-component-avatar-tooltips span"
expect("leaving it closes the tooltip") { soon.call { bubble.(tips).nil? } }

js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-avatar-probe-before"; before.textContent = "Before";
  const row = document.querySelectorAll(#{tips.to_json})[1].closest(".astryx-component-avatar"); row.parentElement.insertBefore(before, row); before.focus(); })()))
press "Tab"
expect("Tab reaches an avatar that has a tooltip") { soon.call { active.start_with?("span tooltip-trigger Drew Young") } }
expect("and keyboard focus shows its name at once") { soon.call { bubble.(tips, 1) == "Drew Young" } }
expect("with the 2px ring 3px out") do
  %w[outlineStyle outlineWidth outlineOffset].map { style.(tips, _1, 1) } == %w[solid 2px 3px]
end
press "Escape"
# Hold a moment after the tooltip closes: a hover straight after it does not open the next one.
wait 0.3
expect("Escape closes it") { soon.call { bubble.(tips, 1).nil? } }
js(%(void document.getElementById("astryx-component-avatar-probe-before").remove()))

custom = "#astryx-component-avatar-tooltips .astryx-component-avatar-face"
hover custom, nth: 3
expect("a tooltip string shows that text in place of the name") { soon.call { bubble.(custom, 3) == "Itai Jordaan · Engineering Lead" } }
expect("while the avatar keeps the name") { attr(custom, "aria-label", nth: 3) == "Itai Jordaan" }

untipped = "#astryx-component-avatar-untipped"
hover "#{untipped} .astryx-component-avatar-face"
wait 1
expect("tooltip: false shows no tooltip") { open_tips.().zero? && js(%(document.querySelector('#{untipped} [data-slot="tooltip"]') === null)) }
expect("and takes no tab stop") { attr("#{untipped} .astryx-component-avatar-face", "tabindex").nil? }
expect("but is still named") { attr("#{untipped} .astryx-component-avatar-face", "aria-label") == "Margot Schroder" }
hover "#astryx-component-avatar-tooltips span"
wait 0.6

initials = js(%(Array.from(document.querySelectorAll("#astryx-component-avatar-initials .astryx-component-avatar-initials")).map((e) => e.textContent).join(" ")))
expect("initials take the first and last words, skipping punctuation") { initials == "JD A BJ DC" }
expect("they are 40% of the avatar, in the medium weight") do
  style.("#astryx-component-avatar-initials .astryx-component-avatar-initials", "fontSize") == "19.2px" &&
    style.("#astryx-component-avatar-initials .astryx-component-avatar-initials", "fontWeight") == "500"
end
anonymous = "#astryx-component-avatar-anonymous"
expect("with no name the silhouette shows, 60% of the avatar") do
  box.("#{anonymous} .astryx-component-avatar-icon")[2] == 28.8 && attr("#{anonymous} .astryx-component-avatar-face", "aria-hidden") == "true"
end

sizes = (0..3).map { |n| box.("#astryx-component-avatar-photos .astryx-component-avatar", n)[2] }
expect("xsm, md, lg and xl are 20, 36, 48 and 128px") { sizes == [ 20, 36, 48, 128 ] }
expect("a pixel size is that many pixels") { box.('#astryx-component-avatar-status [data-size="64"]')[2..] == [ 64, 64 ] }

faces = "#astryx-component-avatar-shapes .astryx-component-avatar-face"
radius = js(%(getComputedStyle(document.documentElement).getPropertyValue("--radius-md")))
note("the theme's --radius-md", radius)
expect("circle, rounded and square clip the photo to their shape") do
  [ style.(faces, "borderTopLeftRadius", 0) == "9999px", style.(faces, "borderTopLeftRadius", 1) == "8px",
   style.(faces, "borderTopLeftRadius", 2) == "0px",
   style.("#astryx-component-avatar-shapes [data-slot='avatar-image']", "borderTopLeftRadius", 1) == "8px" ].all?
end

dot = lambda do |avatar|
  a = box.(avatar)
  d = box.("#{avatar} .astryx-component-avatar-status")
  [ d[2], (a[0] + a[2]) - (d[0] + (d[2] / 2)), (a[1] + a[3]) - (d[1] + (d[3] / 2)) ].map { _1.round(1) }
end
circle = dot.("#astryx-component-avatar-showcase .astryx-component-avatar")
note("an xl circle's dot: its size, and its middle in from the right and the bottom", circle)
expect("on an xl circle the 32px dot's middle sits on the edge at four o'clock") { circle == [ 32, 18.7, 18.7 ] }
corner = dot.('#astryx-component-avatar-shapes .astryx-component-avatar[data-shape="square"]')
note("a lg square's dot", corner)
expect("on a square the 20px dot overhangs the corner by a quarter") { corner == [ 20, 5, 5 ] }
tiers = js(%(Array.from(document.querySelectorAll("#astryx-component-avatar-status .astryx-component-avatar-status")).map((e) => e.getBoundingClientRect().width).join(" ")))
expect("the dot is 10px up to a 36px avatar, 20px to 72px and 32px above") { tiers == "32 32 32 10 10 20 32" }
expect("each status pairs its colour with a shape") do
  js(%(Array.from(document.querySelectorAll("#astryx-component-avatar-status .astryx-component-avatar-status")).slice(0, 3)
    .map((e) => e.querySelector("svg") ? e.querySelector("svg").dataset.shape : "dot").join(" "))) == "dot ring minus"
end
expect("an icon replaces the shape in a dot that has room") do
  js(%(document.querySelectorAll("#astryx-component-avatar-status .astryx-component-avatar-status")[6].querySelector(".astryx-component-avatar-status-icon svg") !== null))
end

chain = "#astryx-component-avatar-chain"
painted = lambda do
  js(%((() => { const shown = (e) => e && !e.hidden && getComputedStyle(e).display !== "none";
    const first = document.querySelector('#{chain} [data-slot="avatar-image"]');
    const second = document.querySelector("#{chain} .astryx-component-avatar-fallback-image");
    return [shown(first), shown(second)] })()))
end
expect("an avatar with a photo is wired to hide one that fails") do
  attr(chain, "data-controller").to_s.split.include?("community--astryx-component-avatar")
end
expect("both photos show while they load") { painted.() == [ true, true ] }
js(%(void (document.querySelector('#{chain} [data-slot="avatar-image"]').src = "data:image/png;base64,AAAA")))
wait 0.5
expect("a first photo that fails is hidden, and the second shows") { painted.() == [ false, true ] }
js(%(void document.querySelector('#{chain}').scrollIntoView({ block: "center" })))
shot "fallback-second-photo"
js(%(void (document.querySelector("#{chain} .astryx-component-avatar-fallback-image").src = "data:image/png;base64,AAAA")))
wait 0.5
expect("when the second fails too, the initials show") do
  painted.() == [ false, false ] && visible?("#{chain} .astryx-component-avatar-initials")
end
shot "fallback-initials"

# The initials are drawn only where no photo stands: a see-through photo
# shows no letters through it, and a photo that fails shows them.
plate = "#astryx-component-avatar-showcase .astryx-component-avatar:nth-child(3)"
letters = -> { js(%(getComputedStyle(document.querySelector("#{plate} .astryx-component-avatar-initials")).visibility)) }
see_through = "data:image/svg+xml;utf8,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 4 4'%3E%3Crect width='4' height='4' fill='transparent'/%3E%3C/svg%3E"
js(%(void (document.querySelector('#{plate} [data-slot="avatar-image"]').src = #{see_through.to_json})))
expect("a see-through photo shows no initials through it") { soon.call { letters.() == "hidden" } }
js(%(void document.querySelector('#{plate}').scrollIntoView({ block: "center" })))
shot "see-through-photo"
js(%(void (document.querySelector('#{plate} [data-slot="avatar-image"]').src = "data:image/png;base64,AAAA")))
expect("a photo that fails shows the initials") { soon.call { letters.() == "visible" } }

link = "#astryx-component-avatar-interactive a.astryx-component-avatar"
expect("a link avatar is an <a> named for the person") { attr(link, "aria-label") == "Itai Jordaan" && attr(link, "href") == "https://example.com/people/itai-jordaan" }
expect("its picture inside is hidden, the link carrying the name") { attr("#{link} .astryx-component-avatar-face", "aria-hidden") == "true" }
expect("it carries the hook a group finds") { !attr(link, "data-astryx-component-avatar-item").nil? }
# A tooltip closes on any scroll, so the link is scrolled into place and the
# scroll has settled before Tab reaches it: Tab's own scroll would race the
# focus-open.
js(%(void document.querySelector(#{link.to_json}).scrollIntoView({ block: "center" })))
wait 0.4
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-avatar-probe-link"; before.textContent = "Before";
  const link = document.querySelector(#{link.to_json}); link.closest(".flex-col").prepend(before); before.focus(); })()))
press "Tab"
expect("Tab reaches the link") { soon.call { js("document.activeElement.matches(#{link.to_json})") } }
expect("and shows the name above it") { soon.call { bubble.(link) == "Itai Jordaan" } }
expect("with the 2px ring 3px out") { %w[outlineStyle outlineWidth outlineOffset].map { style.(link, _1) } == %w[solid 2px 3px] }
press "Escape"
js(%(void document.getElementById("astryx-component-avatar-probe-link").remove()))

button = "#astryx-component-avatar-interactive button.astryx-component-avatar"
expect("a button avatar is a button named for the person") { attr(button, "type") == "button" && attr(button, "aria-label") == "Margot Schroder" }
click button
expect("its click runs: here its command opens the profile") { js(%(document.getElementById("astryx-component-avatar-profile").matches(":popover-open"))) }
press "Escape"
