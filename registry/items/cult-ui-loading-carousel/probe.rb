# frozen_string_literal: true

# The first carousel opens on tip 1. A press on a bar goes to that tip:
# its picture comes to the start of the carousel, its words show under
# it, the bars before it are complete and the change event carries its
# index. Under reduced motion the timer leaves it there; with motion on it
# moves to the next tip a little after its 4.5 s and fills that tip's bar,
# and a focused link hands its focus to the next tip's.
# The navigation carousel's Next and Previous move one tip and wrap round
# past either end, and so do the arrow keys on the carousel. The count of
# the carousel with words over its pictures follows a press on a bar. The
# machine may be loaded: every change is waited for with a deadline.
first = "#loading-carousel-default"
paged = "#loading-carousel-navigation"
counted = "#loading-carousel-background"
bar = ->(root, number) { %(#{root} [data-slot="cult-ui-loading-carousel-indicator"]:nth-child(#{number})) }
words = lambda do |root|
  js(<<~JS)
    Array.from(document.querySelectorAll('#{root} [data-slot="cult-ui-loading-carousel-link"], #{root} [data-slot="cult-ui-loading-carousel-count"]'))
      .findIndex((words) => !words.hidden) + 1
  JS
end
current = lambda do |root|
  js(%{Array.from(document.querySelectorAll('#{root} [data-slot="cult-ui-loading-carousel-indicator"]')).findIndex((bar) => bar.getAttribute("aria-current") === "true") + 1})
end
states = lambda do |root|
  js(%{Array.from(document.querySelectorAll('#{root} [data-slot="cult-ui-loading-carousel-indicator"]')).map((bar) => bar.dataset.state)})
end
# The picture at the start of the carousel, once it has come to rest there.
picture = lambda do |root|
  js(<<~JS)
    (() => {
      const viewport = document.querySelector('#{root} [data-slot="carousel-content"]');
      const left = viewport.getBoundingClientRect().left;
      const pictures = viewport.querySelectorAll('[data-slot="cult-ui-loading-carousel-slide"]');
      const gaps = Array.from(pictures).map((slide) => Math.abs(slide.getBoundingClientRect().left - left));
      const nearest = gaps.indexOf(Math.min(...gaps));
      return gaps[nearest] < 2 ? nearest + 1 : 0;
    })()
  JS
end
tip = ->(root) { [ words.(root), current.(root), picture.(root) ] }
now = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }
hold = lambda do |what, seconds = 3, &check|
  deadline = now.call + seconds
  sleep 0.05 until check.call || now.call > deadline
  expect(what) { check.call }
end

js(<<~JS)
  (() => {
    window.loadingCarouselChanges = [];
    document.querySelector("#{first}").addEventListener("community--cult-ui-loading-carousel:change", (event) => {
      window.loadingCarouselChanges.push(event.detail.index);
    });
    return true;
  })()
JS

expect("the first carousel opens on tip 1: its words, its bar and its picture") { tip.(first) == [ 1, 1, 1 ] }
expect("its bar is current and the others to come") { states.(first) == %w[current upcoming upcoming upcoming upcoming] }
expect("each bar is a button named for its tip") { attr(bar.(first, 3), "aria-label") == "Go to tip 3" }

click bar.(first, 3)
hold.("a press on the third bar brings tip 3's picture and words") { tip.(first) == [ 3, 3, 3 ] }
expect("and marks the bars before it complete") { states.(first) == %w[complete complete current upcoming upcoming] }
expect("its words are the third tip's, a link to its page") do
  visible?(text: "Cult landing page template. Framer motion, shadcn, and tailwind.") &&
    attr(%(#{first} [data-slot="cult-ui-loading-carousel-link"]:not([hidden])), "href") == "https://www.newcult.co/templates/cult-landing-page"
end
expect("the change event carries the index 2") { js("window.loadingCarouselChanges") == [ 2 ] }
expect("the words a press brings in are read out") do
  attr(%(#{first} [data-slot="cult-ui-loading-carousel-caption"]), "aria-live") == "polite"
end

wait 5.0
expect("under reduced motion the timer leaves it on tip 3") { tip.(first) == [ 3, 3, 3 ] && js("window.loadingCarouselChanges") == [ 2 ] }

js(%{(document.querySelector("#{first}").scrollIntoView({ block: "center" }), true)})
focus %(#{first} [data-slot="cult-ui-loading-carousel-link"]:not([hidden]))
js(%{(document.documentElement.dataset.motion = "full", true)})
hold.("with motion on the bar fills: tip 3's fill is animating") do
  js(%{document.querySelector('#{bar.(first, 3)} [data-slot="cult-ui-loading-carousel-fill"]').getAnimations().some((animation) => animation.playState === "running")})
end
hold.("and a little after 4.5 s the timer glides to tip 4", 7) { tip.(first) == [ 4, 4, 4 ] }
expect("marking tip 3 complete, and the change event carries 3") do
  states.(first) == %w[complete complete complete current upcoming] && js("window.loadingCarouselChanges") == [ 2, 3 ]
end
expect("the words the timer brings in are not read out") do
  attr(%(#{first} [data-slot="cult-ui-loading-carousel-caption"]), "aria-live") == "off"
end
expect("focus on tip 3's link moved to tip 4's as tip 3's hid") do
  active.start_with?("a cult-ui-loading-carousel-link Vector embeddings")
end
js(%{(delete document.documentElement.dataset.motion, true)})

next_button = %(#{paged} [data-slot="cult-ui-loading-carousel-next"])
previous_button = %(#{paged} [data-slot="cult-ui-loading-carousel-previous"])
expect("the navigation carousel's buttons are named Next slide and Previous slide") do
  attr(next_button, "aria-label") == "Next slide" && attr(previous_button, "aria-label") == "Previous slide"
end
click next_button
hold.("Next moves to tip 2") { tip.(paged) == [ 2, 2, 2 ] }
click bar.(paged, 5)
hold.("the fifth bar goes to the last tip") { tip.(paged) == [ 5, 5, 5 ] }
click next_button
hold.("Next on the last tip wraps round to the first") { tip.(paged) == [ 1, 1, 1 ] }
expect("with no bar complete") { states.(paged) == %w[current upcoming upcoming upcoming upcoming] }
click previous_button
hold.("Previous on the first tip wraps round to the last") { tip.(paged) == [ 5, 5, 5 ] }

focus %(#{paged} [data-slot="carousel-content"])
press "ArrowRight"
hold.("the right arrow on the last tip wraps round to the first") { tip.(paged) == [ 1, 1, 1 ] }
press "ArrowLeft"
hold.("the left arrow on the first tip wraps round to the last") { tip.(paged) == [ 5, 5, 5 ] }
press "ArrowLeft"
hold.("and the left arrow pages back to tip 4, the bars and words following the picture") { tip.(paged) == [ 4, 4, 4 ] }

expect("the carousel with words over its pictures counts Tip 1/5") { words.(counted) == 1 && visible?(text: "Tip 1/5") }
click bar.(counted, 2)
hold.("a press on its second bar counts Tip 2/5") { words.(counted) == 2 && visible?(text: "Tip 2/5") && picture.(counted) == 2 }
