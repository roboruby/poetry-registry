# frozen_string_literal: true

# The fixed timers read the original's English text and datetime; a live
# timer cloned into the page writes its words from the browser's clock on
# connect and then moves on with it, a clock one by the second, and one
# whose start is in the future reads 0s until then.

soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 6
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

times = ->(scope) { js(%(Array.from(document.querySelectorAll("#{scope} time")).map((time) => [time.textContent, time.getAttribute("datetime")]))) }

expect("the showcase reads 1h 02m and 1:02:33, the elapsed one floored to the minute") do
  times.("#demo > div > div:first-child") == [ [ "1h 02m", "PT3720S" ], [ "1:02:33", "PT3753S" ] ]
end
expect("the formats read the same instant both ways") do
  times.("#astryx-component-timer-formats") == [ [ "1h 02m", "PT3720S" ], [ "1:02:33", "PT3753S" ] ]
end
expect("the typography example reads 2m 08s in both looks") do
  times.("#astryx-component-timer-typography") == [ [ "2m 08s", "PT128S" ], [ "2m 08s", "PT128S" ] ]
end
expect("an inline timer with no time yet reads 0s") { times.("#astryx-component-timer-inline") == [ [ "0s", "PT0S" ] ] }
expect("the timer is a time element in the Text item's look: supporting, secondary, tabular figures") do
  js(%(((time) => time.matches(".astryx-component-text[data-type=supporting][data-color=secondary][data-tabular-numbers]") &&
    getComputedStyle(time).fontVariantNumeric.includes("tabular-nums"))(document.querySelector("#astryx-component-timer-typography time"))))
end
expect("an inline timer takes its sentence's colour") do
  js(%(((time) => getComputedStyle(time).color === getComputedStyle(time.parentElement).color)(document.querySelector("#astryx-component-timer-inline time"))))
end

js(%(void (() => {
  const copy = document.getElementById("astryx-component-timer-live").content.cloneNode(true);
  const [elapsed, clock, future] = copy.querySelectorAll("time");
  const name = "data-community--astryx-component-timer-start-value";
  elapsed.setAttribute(name, String(Date.now() - 30000));
  clock.setAttribute(name, String(Date.now() - 30000));
  future.setAttribute(name, String(Date.now() + 3000));
  document.getElementById("demo").append(copy);
})()))
live = ->(index) { %(document.querySelectorAll("#astryx-component-timer-live-copy time")[#{index}]) }

first = soon.call { (text = js(%(#{live.(0)}.textContent))) =~ /\A3\ds\z/ && text }
note("the live elapsed time after connect", first)
expect("a live elapsed timer writes its seconds from the browser's clock on connect") { first }
expect("and moves on with the clock") { soon.call { js(%(#{live.(0)}.textContent)) != first } }
expect("its datetime follows its words") do
  js(%(((time) => time.getAttribute("datetime") === "PT" + time.textContent.replace("s", "") + "S")(#{live.(0)})))
end

clock_first = soon.call { (text = js(%(#{live.(1)}.textContent))) =~ /\A0:3\d\z/ && text }
note("the live clock after connect", clock_first)
expect("a live clock timer writes m:ss on connect") { clock_first }
expect("and moves by the second") { soon.call { js(%(#{live.(1)}.textContent)) != clock_first } }

expect("a start in the future reads 0s") { soon.call { js(%(#{live.(2)}.textContent)) == "0s" } }
expect("and begins counting once the start passes") { soon.call { js(%(#{live.(2)}.textContent)) =~ /\A[1-9]s\z/ } }

# A changed start is picked up and the clock keeps running from it.
js(%(void #{live.(1)}.setAttribute("data-community--astryx-component-timer-start-value", String(Date.now() - 125000))))
expect("a changed start rewrites the text at once") { soon.call { js(%(#{live.(1)}.textContent)) =~ /\A2:0\d\z/ } }

# Removing the element stops its clock: nothing writes to it afterwards.
js(%(void (() => { window.__timerGone = #{live.(0)}; window.__timerGone.remove(); window.__timerGone.textContent = "gone" })()))
sleep 2.2
expect("a removed timer's clock is cleared") { js(%(window.__timerGone.textContent)) == "gone" }
