# frozen_string_literal: true

# The link opens its card on hover and on focus and the card closes when the
# pointer leaves. The first sentence's card is open from the server, so the
# checks run on the second sentence's link. Every state that follows an
# event is polled to a deadline.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
link = "#kibo-ui-glimpse-custom a"
card = %(document.querySelector('[data-slot="hover-card-content"].bg-secondary'))
shown = -> { js(%(!#{card}.hidden && #{card}.hasAttribute("data-open"))) }
scroll = lambda do
  js(%((document.querySelector(#{link.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.3
end

expect("the first card is open from the server") do
  js(%(!document.querySelector('[data-slot="hover-card-content"]:not(.bg-secondary)').hidden))
end
expect("the second card is closed at rest") { !shown.call }
expect("its trigger is a real link") { attr(link, "href") == "https://github.com/haydenbleasel/ultracite" }

scroll.call
hover link
expect("hovering the link opens the card") { soon.call { shown.call } }
expect("it shows the image, the title and the description") do
  js(%(#{card}.querySelector("img").complete && #{card}.querySelector("img").naturalWidth > 0)) &&
    js(%(#{card}.querySelector('[data-slot="kibo-ui-glimpse-title"]').textContent)).start_with?("GitHub - haydenbleasel/ultracite") &&
    js(%(#{card}.querySelector('[data-slot="kibo-ui-glimpse-description"]').textContent)).start_with?("The linter and formatter")
end
expect("the card is 320px wide") { (js(%(#{card}.getBoundingClientRect().width)) - 320).abs < 1 }
@page.mouse.move(x: 2, y: 2)
expect("leaving closes it") { soon.call { !shown.call } }

scroll.call
focus link
expect("focusing the link opens the card") { soon.call { shown.call } }
press "Escape"
expect("Escape closes it") { soon.call { !shown.call } }
