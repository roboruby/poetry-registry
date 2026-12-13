# frozen_string_literal: true

# The default rating: a click, a hover and its leave, the arrows; the
# read-only rating: a click and a hover change nothing; the controlled
# rating: its number field moves the stars and a pick writes the field.
# Every state that follows an event is polled until it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
star = ->(rating, number) { %(#{rating} [data-slot="kibo-ui-rating-star"]:nth-of-type(#{number})) }
filled = ->(rating) { js(%(document.querySelectorAll('#{rating} [data-slot="kibo-ui-rating-star"][data-filled]').length)) }
rated = ->(rating) { attr(rating, "data-community--kibo-ui-rating-value-value").to_i }
# A key with Shift held through the browser's own chord: press("Shift+...")
# sends Shift as a key of its own, which holds no modifier for the next one.
shifted = lambda do |key|
  @page.keyboard.hold(:shift) { @page.keyboard.type(key) }
  sleep 0.2
end
focused = -> { js(%((() => { const star = document.activeElement; return star ? [star.closest('[data-slot="kibo-ui-rating"]')?.id, star.getAttribute("aria-label")] : null; })())) }

field = '[data-kibo-ui-rating-for="kibo-ui-rating-controlled"]'

rating = "#kibo-ui-rating-default"
expect("three stars are filled from the server") { filled.(rating) == 3 }
expect("the third star is the checked radio and holds the Tab stop") do
  attr(star.(rating, 3), "aria-checked") == "true" && attr(star.(rating, 3), "tabindex") == "0" &&
    attr(star.(rating, 1), "tabindex") == "-1" && attr(star.(rating, 3), "aria-label") == "3 stars"
end
js(%((() => { window.kiboRatingChanges = []; document.addEventListener("community--kibo-ui-rating:change", (event) => window.kiboRatingChanges.push([event.target.id, event.detail.value])); return true; })()))

click star.(rating, 4)
expect("a click on the fourth star sets the value to 4") { soon.call { rated.(rating) == 4 } }
expect("and fills four stars") { soon.call { filled.(rating) == 4 } }
expect("and dispatches change with { value: 4 }") { soon.call { js("window.kiboRatingChanges").last == [ "kibo-ui-rating-default", 4 ] } }
expect("the fourth star is now the checked one") { soon.call { attr(star.(rating, 4), "aria-checked") == "true" && attr(star.(rating, 3), "aria-checked") == "false" } }

hover star.(rating, 2)
expect("hovering the second star previews two") { soon.call { filled.(rating) == 2 } }
hover field
expect("leaving the row shows four again") { soon.call { filled.(rating) == 4 } }

focus star.(rating, 4)
press "ArrowLeft"
expect("ArrowLeft takes it to 3") { soon.call { rated.(rating) == 3 && filled.(rating) == 3 } }
expect("and focus moves to the third star") { soon.call { focused.call == [ "kibo-ui-rating-default", "3 stars" ] } }
shifted.call(:right)
expect("Shift+ArrowRight takes it to the last star, 5") { soon.call { rated.(rating) == 5 && filled.(rating) == 5 } }
expect("and focus follows to the fifth star") { soon.call { focused.call == [ "kibo-ui-rating-default", "5 stars" ] } }
press "ArrowRight"
expect("ArrowRight at the last star stays at 5 and says nothing more") do
  sleep 0.3
  rated.(rating) == 5 && js("window.kiboRatingChanges.length") == 3
end

press "ArrowUp"
expect("ArrowUp, a radio group's key, steps back to 4") { soon.call { rated.(rating) == 4 && focused.call == [ "kibo-ui-rating-default", "4 stars" ] } }
press "ArrowDown"
expect("and ArrowDown forward to 5 again") { soon.call { rated.(rating) == 5 && js("window.kiboRatingChanges.length") == 5 } }

read_only = "#kibo-ui-rating-read-only"
expect("the read-only group says so") { attr(read_only, "aria-readonly") == "true" }
click star.(read_only, 2)
hover star.(read_only, 1)
expect("a click and a hover on the read-only rating change nothing") do
  sleep 0.3
  rated.(read_only) == 4 && filled.(read_only) == 4 && js("window.kiboRatingChanges.length") == 5
end

controlled = "#kibo-ui-rating-controlled"
hidden = %(#{controlled} input[type="hidden"])
expect("the hidden input carries 3 for a form") { value(hidden) == "3" }
focus field
js(%(document.querySelector('#{field}').select()))
type "1"
expect("typing 1 in the field moves the stars to one") { soon.call { rated.(controlled) == 1 && filled.(controlled) == 1 } }
expect("and the hidden input to 1") { soon.call { value(hidden) == "1" } }
click star.(controlled, 5)
expect("a click on the fifth star writes 5 in the field") { soon.call { value(field) == "5" } }
expect("and the hidden input") { soon.call { value(hidden) == "5" } }
