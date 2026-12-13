# frozen_string_literal: true

# The read-only ratings: their names, the decimal star's clip, and a click
# that changes nothing. The editable rating: a hover previews and its
# leave restores, a click sets the value and says so once, the arrows move
# it by one with focus following, and the hidden input follows. Every
# state that follows an event is polled until it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
star = ->(rating, number) { %(#{rating} [data-slot="reui-rating-star"]:nth-child(#{number})) }
fill = ->(rating, number) { %(#{star.(rating, number)} [data-slot="reui-rating-star-fill"]) }
filled = ->(rating) { count(%(#{rating} [data-slot="reui-rating-star"][data-filled])) }
readout = ->(rating) { text(%(#{rating} [data-slot="reui-rating-value"])) }
rated = ->(rating) { attr(rating, "data-community--reui-rating-value-value").to_f }
# The clip's drawn width as a share of its star's, from the boxes.
drawn = lambda do |rating, number|
  js(%((() => { const star = document.querySelector('#{star.(rating, number)}');
    const clip = star.querySelector('[data-slot="reui-rating-star-fill"]');
    return Math.round(clip.getBoundingClientRect().width / star.getBoundingClientRect().width * 100); })()))
end
focused = -> { js(%((() => { const el = document.activeElement; return el ? [el.closest('[data-slot="reui-rating"]')?.id, el.getAttribute("aria-label")] : null; })())) }

default = "#reui-rating-default"
expect("the default rating is one picture named \"4 out of 5 stars\"") do
  attr(default, "role") == "img" && attr(default, "aria-label") == "4 out of 5 stars"
end
expect("four of its stars are filled") { filled.(default) == 4 }
expect("a read-only rating carries no controller and no radios") do
  attr(default, "data-controller").nil? && count(%(#{default} [role="radio"])).zero?
end

decimal = "#reui-rating-decimal"
expect("the decimal rating is named \"3.5 out of 5 stars\"") { attr(decimal, "aria-label") == "3.5 out of 5 stars" }
expect("its fourth star's clip is half the star") { attr(fill.(decimal, 4), "width") == "50%" && drawn.(decimal, 4) == 50 }
expect("its third star's clip is the whole star and its fifth's is none") do
  attr(fill.(decimal, 3), "width") == "100%" && drawn.(decimal, 3) == 100 && attr(fill.(decimal, 5), "width") == "0%" && drawn.(decimal, 5).zero?
end
expect("the filled star is the original's yellow") do
  js(%(getComputedStyle(document.querySelector('#{fill.(decimal, 1)} [data-slot="reui-rating-star-filled"]')).fill)) ==
    "oklch(0.852 0.199 91.936)"
end

shown = "#reui-rating-show-value"
expect("show_value prints 4.5") { readout.(shown) == "4.5" }

editable = "#reui-rating-editable"
expect("the editable rating is a radiogroup with five named radios") do
  attr(editable, "role") == "radiogroup" && count(%(#{editable} [role="radio"])) == 5 &&
    attr(star.(editable, 3), "aria-label") == "3 stars"
end
expect("it starts at none: 0.0 printed, nothing checked, the first star the Tab stop") do
  readout.(editable) == "0.0" && count(%(#{editable} [aria-checked="true"])).zero? &&
    attr(star.(editable, 1), "tabindex") == "0" && attr(star.(editable, 2), "tabindex") == "-1"
end
js(%((() => { window.reuiRatingChanges = []; document.addEventListener("community--reui-rating:change", (event) => window.reuiRatingChanges.push([event.target.id, event.detail.value])); return true; })()))

hover star.(editable, 3)
expect("hovering the third star previews three") { soon.call { filled.(editable) == 3 && drawn.(editable, 3) == 100 && drawn.(editable, 4).zero? } }
expect("and the printed value reads 3.0") { soon.call { readout.(editable) == "3.0" } }
hover "p"
expect("leaving it restores none and 0.0") { soon.call { filled.(editable).zero? && readout.(editable) == "0.0" } }
expect("a hover sets nothing and says nothing") { rated.(editable).zero? && js("window.reuiRatingChanges.length").zero? }

click star.(editable, 4)
expect("a click on the fourth star sets the value to 4") { soon.call { rated.(editable) == 4 && filled.(editable) == 4 } }
expect("and dispatches change once, with { value: 4 }") { soon.call { js("window.reuiRatingChanges") == [ [ "reui-rating-editable", 4 ] ] } }
expect("the fourth star is the checked radio and the Tab stop") do
  soon.call { attr(star.(editable, 4), "aria-checked") == "true" && attr(star.(editable, 4), "tabindex") == "0" && attr(star.(editable, 1), "tabindex") == "-1" }
end
expect("the hidden input carries 4") { soon.call { value(%(#{editable} input[type="hidden"])) == "4" } }
click star.(editable, 4)
expect("a second click on the same star says nothing more") do
  sleep 0.3
  js("window.reuiRatingChanges.length") == 1
end
hover "p"
expect("leaving after the click shows 4 and 4.0") { soon.call { filled.(editable) == 4 && readout.(editable) == "4.0" } }

focus star.(editable, 4)
press "ArrowRight"
expect("ArrowRight moves it by one to 5") { soon.call { rated.(editable) == 5 && filled.(editable) == 5 && readout.(editable) == "5.0" } }
expect("and focus follows to the fifth star") { soon.call { focused.call == [ "reui-rating-editable", "5 stars" ] } }
press "ArrowRight"
expect("ArrowRight at the last star stays at 5 and says nothing more") do
  sleep 0.3
  rated.(editable) == 5 && js("window.reuiRatingChanges.length") == 2
end
press "ArrowLeft"
expect("ArrowLeft takes it back to 4, with focus") { soon.call { rated.(editable) == 4 && focused.call == [ "reui-rating-editable", "4 stars" ] } }
press "ArrowUp"
expect("ArrowUp, a radio group's key, steps back to 3") { soon.call { rated.(editable) == 3 && js("window.reuiRatingChanges.length") == 4 } }
expect("the hidden input follows to 3") { soon.call { value(%(#{editable} input[type="hidden"])) == "3" } }

js(%(document.querySelector('#{editable}').setAttribute("data-community--reui-rating-value-value", "1.5")))
expect("a value a script writes repaints the stars and says nothing") do
  soon.call { readout.(editable) == "1.5" && attr(fill.(editable, 2), "width") == "50%" && js("window.reuiRatingChanges.length") == 4 }
end

click star.(default, 2)
hover star.(default, 1)
expect("a click and a hover on a read-only rating change nothing") do
  sleep 0.3
  filled.(default) == 4 && attr(default, "role") == "img" && js("window.reuiRatingChanges.length") == 4
end

expect("the sizes draw 16, 20 and 24px stars") do
  %w[#reui-rating-sm #reui-rating-size-default #reui-rating-lg].map do |rating|
    js(%(Math.round(document.querySelector('#{star.(rating, 1)}').getBoundingClientRect().width)))
  end == [ 16, 20, 24 ]
end
