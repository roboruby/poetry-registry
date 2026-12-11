# frozen_string_literal: true

# The globe's arcs and pulses run on SVG animation elements: under reduced
# motion (how a probe runs) its timeline is paused on its still moment, and
# with motion on, the badge's replay button sets it back to the start. The
# Status pills change the badge's word, and error drops the arcs and draws
# the pulses in the destructive colour; the Icons pills redraw the nodes'
# icons; a Color swatch recolours the arcs and pulses. Every pill pressed is
# the one pressed in its row. Every delayed state is waited for.
globe = "#globe-vercel"
slot = "cult-ui-illustration-globe-vercel"
svg = %(#{globe} [data-slot="#{slot}-svg"])
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
paused = -> { js(%(document.querySelector('#{svg}').animationsPaused())) }
moment = -> { js(%(document.querySelector('#{svg}').getCurrentTime())) }
word = -> { text(%(#{globe} [data-slot="#{slot}-word"])) }
arcs = -> { count(%(#{globe} [data-slot="#{slot}-path"] > path)) }
pressed = ->(option) { js(%(Array.from(document.querySelectorAll('[data-#{slot}-option="#{option}"][aria-pressed="true"]')).map((button) => button.getAttribute("aria-label") || button.textContent.trim()))) }
# The colour a CSS colour resolves to on the page, as the browser writes it.
resolved = ->(color) { js(%((() => { const probe = document.createElement("i"); probe.style.color = #{color.to_json}; document.body.append(probe); const value = getComputedStyle(probe).color; probe.remove(); return value; })())) }
pulse_stroke = -> { js(%(getComputedStyle(document.querySelector('#{globe} [data-slot="#{slot}-pulse"]')).stroke)) }
stop_color = -> { js(%(getComputedStyle(document.querySelector('#{globe} stop')).stopColor)) }
icons = -> { js(%(Array.from(document.querySelectorAll('#{globe} [data-slot="#{slot}-icon"] > *')).map((mark) => mark.localName === "path" ? mark.getAttribute("d").slice(0, 12) : "dot"))) }

expect("the globe draws six arcs and six nodes on the wireframe") do
  arcs.call == 6 && count(%(#{globe} [data-slot="#{slot}-node-marker"])) == 6 &&
    js(%(document.querySelectorAll('#{svg} animate').length)) == 36
end
expect("its figure is named and its badge reads deployed") do
  attr(svg, "aria-label") == "Deployment globe" && word.call == "deployed"
end
expect("each node shows the Vercel triangle") { icons.call == [ "M8 1L15 14H1" ] * 6 }
expect("the arcs and pulses draw in the blue the demo passes") do
  stop_color.call == "rgb(59, 130, 246)" && pulse_stroke.call == "rgb(59, 130, 246)"
end

expect("reduced motion pauses the globe") { settle.call { paused.call == true } }
expect("on its still moment, 2.6 s into the run") { (moment.call - 2.6).abs < 0.01 }
wait 0.3
expect("and the moment does not move on") { (moment.call - 2.6).abs < 0.01 }
click %(#{globe} [data-slot="#{slot}-replay"])
expect("replay while motion is reduced keeps the still moment") { paused.call == true && (moment.call - 2.6).abs < 0.01 }

js(%((() => { window.globeReplays = 0; document.addEventListener("community--#{slot}:replay", () => { window.globeReplays += 1 }); return true })()))
js(%(document.documentElement.dataset.motion = "full"))
expect("data-motion full runs the globe") { settle.call { paused.call == false } }
expect("and its timeline moves on") { settle.call { moment.call > 3.4 } }
before = moment.call
click %(#{globe} [data-slot="#{slot}-replay"])
after = moment.call
note "the timeline before and after replay", [ before, after ]
expect("replay sets the timeline back to its start") { after < before - 0.5 && after < 1.2 }
expect("and dispatches replay") { js("window.globeReplays") == 1 }
focus %(#{globe} [data-slot="#{slot}-replay"])
expect("the replay button takes focus by its name") { active.include?("Replay globe animation") }
press "Enter"
expect("Enter on it replays too") { settle.call { js("window.globeReplays") == 2 } }
js(%(document.documentElement.dataset.motion = "reduce"))
expect("data-motion reduce pauses it again") { settle.call { paused.call == true } }

click text: "error"
expect("error reads failed") { settle.call { word.call == "failed" } }
expect("and drops the arcs") { settle.call { arcs.call.zero? } }
expect("and draws the pulses in the destructive colour") { settle.call { pulse_stroke.call == resolved.call("var(--destructive)") } }
expect("error is the pressed status") { pressed.call("status") == [ "error" ] }
click text: "deploying"
expect("deploying reads deploying… with its ellipsis") { settle.call { word.call == "deploying…" } }
expect("and the arcs run again in the accent") do
  settle.call { arcs.call == 6 && pulse_stroke.call == "rgb(59, 130, 246)" }
end
expect("deploying is the pressed status") { pressed.call("status") == [ "deploying" ] }

click text: "Dots"
expect("Dots draws a dot on every node") { settle.call { icons.call == [ "dot" ] * 6 } }
click text: "Infra"
served = js(%(JSON.parse(document.querySelector('#{globe}').getAttribute("data-community--#{slot}-icon-paths-value"))))
expect("Infra draws the six infrastructure icons the server holds") do
  settle.call { icons.call == %w[server database cloud shield globe zap].map { |name| served.fetch(name)[0, 12] } }
end
expect("each one fitted into 16 px on its node") do
  js(%(Array.from(document.querySelectorAll('#{globe} [data-slot="#{slot}-icon"] > path')).every((mark) => mark.getAttribute("transform").endsWith("scale(1.0000)"))))
end
click text: "Custom"
expect("Custom draws its own paths, a 24 px box scaled to 16") do
  settle.call do
    js(%(Array.from(document.querySelectorAll('#{globe} [data-slot="#{slot}-icon"] > path')).map((mark) => mark.getAttribute("transform").split("scale")[1]))) ==
      [ "(0.6667)" ] * 6
  end
end
expect("Custom is the pressed icon set") { pressed.call("icons") == [ "Custom" ] }

click '[aria-label="Purple"]'
expect("the purple swatch recolours the arcs and pulses") do
  settle.call { stop_color.call == "rgb(168, 85, 247)" && pulse_stroke.call == "rgb(168, 85, 247)" }
end
expect("Purple is the pressed colour") { pressed.call("accent_color") == [ "Purple" ] }
expect("the globe stays paused through it all") { paused.call == true }
