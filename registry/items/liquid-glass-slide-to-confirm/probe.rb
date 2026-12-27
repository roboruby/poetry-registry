# frozen_string_literal: true

# Both slides are role="slider", named by their instruction, at 0. With motion
# reduced (the screenshot's state) the thumb is the plain white disc and the
# label is plain; with motion on the glass draws the thumb and the band of
# light crosses the label. A short drag springs back; a drag carried to the
# end confirms with the finger still down: the track draws in, the success
# label shows beside the check and is announced, the glass takes the fill's
# colour, and reset_after: opens it again and the thumb flies home. End
# confirms from the keyboard, the arrows move the thumb in tenths, Home
# returns it, and ten ArrowRights confirm. A promise given to waitUntil keeps
# it pending with a spinner; a rejected one springs it back with :error.
# Without WebGL2 the white disc still drags, confirms and shows the success
# in the fill's colour. After a morph the slide is bound again. The third
# slide pulls the page (pull_page:): pulled part of the way the page leans
# in around its box, let go early it goes back, a slide without the option
# leaves the page as it is, and carried to the end the sweep plays (the
# sweep item's play standing in for a page's :confirm listener) and Page
# two is there behind it.
alarm = "#slide-alarm"
send = "#slide-send"
slot = "liquid-glass-slide-to-confirm"
identifier = "community--liquid-glass-slide-to-confirm"
host = ->(id) { %{document.querySelector("#{id}")} }
part = ->(id, name) { %{#{host.call(id)}.querySelector('[data-slot="#{slot}-#{name}"]')} }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
controller = ->(id) { %{window.Stimulus.getControllerForElementAndIdentifier(#{host.call(id)}, "#{identifier}")} }
# The slide's springs: where the thumb is (px), its travel, the glass and the lens.
reading = ->(id) { js(%{#{controller.call(id)}?.reading() ?? null}) }
state = ->(id) { attr(id, "data-state") }
# How far along its travel the thumb is. (fdiv: a thumb at rest sits on a
# whole pixel, the page answers two whole numbers, and those divide to 0.)
way = ->(id) { reading.call(id).then { _1["x"].fdiv(_1["travel"]) } }
opacity = ->(id, name) { js(%{Number(getComputedStyle(#{part.call(id, name)}).opacity)}) }
motion = lambda do |value|
  @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                          { name: "prefers-reduced-motion", value: value } ])
end
away = -> { @page.mouse.move(x: 2, y: 2) }
# The thumb's centre on screen, and the travel, once the slide is in the middle of the window.
thumb_at = lambda do |id|
  js(%{void #{host.call(id)}.scrollIntoView({ block: "center" })})
  sleep 0.3
  js(<<~JS)
    (() => {
      const box = #{part.call(id, "thumb")}.getBoundingClientRect();
      const root = #{host.call(id)}.getBoundingClientRect();
      return [box.x + box.width / 2, box.y + box.height / 2, root.width - root.height];
    })()
  JS
end
# Presses the thumb and drags it a share of its travel to the right, in steps.
drag = lambda do |id, share|
  x, y, travel = thumb_at.call(id)
  @page.mouse.move(x: x, y: y)
  sleep 0.1
  @page.mouse.down
  @page.mouse.move(x: x + travel * share, y: y, steps: 16)
end
# Counts the confirm events each slide dispatches.
js(<<~JS)
  (() => {
    window.slideConfirms = {};
    document.addEventListener("#{identifier}:confirm", (event) => {
      window.slideConfirms[event.target.id] = (window.slideConfirms[event.target.id] ?? 0) + 1;
      window.slideWait?.(event);
    });
    document.addEventListener("#{identifier}:error", (event) => (window.slideError = String(event.detail.error)));
    return true;
  })()
JS
confirms = ->(id) { js(%(window.slideConfirms["#{id.delete("#")}"] ?? 0)) }

expect("both slides are sliders named by their instruction, at 0 and in the tab order") do
  attr(alarm, "role") == "slider" && attr(alarm, "aria-label") == "Slide to stop" &&
    attr(send, "aria-label") == "Send" && attr(send, "aria-valuenow") == "0" && attr(send, "tabindex") == "0"
end
expect("the controller binds the slide once the engine's springs have loaded") do
  within.call(8) { reading.call(alarm) && reading.call(send) }
end
expect("with motion reduced the thumb is the plain white disc, and the label plain") do
  reading.call(send)["lens"] == false && opacity.call(send, "disc") == 1 &&
    js(%{getComputedStyle(#{part.call(send, "band")}).display}) == "none"
end
expect("the bare track's icon is the page's own, and the fill's colour is the one passed in") do
  js(%{!!#{part.call(alarm, "glyph")}.querySelector("span.bg-current") && !#{part.call(alarm, "ink")}}) &&
    js(%{getComputedStyle(#{part.call(send, "fill")}).backgroundColor}) == "rgb(50, 145, 255)"
end

motion.call("no-preference")
expect("with motion on the glass draws each thumb") do
  within.call(8) { js(%{#{host.call(send)}.hasAttribute("data-liquid-glass-moving") && #{host.call(alarm)}.hasAttribute("data-liquid-glass-moving")}) }
end
expect("with motion on the band of light crosses the label") do
  within.call(4) { reading.call(send)["shimmering"] } &&
    js(%{getComputedStyle(#{part.call(send, "band")}).display}) == "block"
end
note("send at rest", reading.call(send))

drag.call(send, 0.3)
expect("a drag takes the thumb with the finger, its glass clear and the fill shown") do
  within.call(2) { way.call(send) > 0.2 } && within.call(2) { attr(send, "data-liquid-glass-traveling") } &&
    within.call(2) { opacity.call(send, "fill") > 0.9 }
end
note("held at 30 %", reading.call(send))
@page.mouse.up
expect("let go short of the threshold, it springs back to the start") do
  within.call(3) { way.call(send).abs < 0.01 && attr(send, "aria-valuenow") == "0" } && state.call(send) == "idle" &&
    confirms.call(send).zero?
end

# A longer wait before it opens again, so the success is read before the reset comes.
js(%{void #{host.call(send)}.setAttribute("data-#{identifier}-reset-after-value", "8000")})
drag.call(send, 1.15)
expect("carried to the end it confirms with the finger still down") { within.call(3) { state.call(send) == "success" } }
expect("the confirm event is dispatched once") { confirms.call(send) == 1 }
@page.mouse.up
expect("the track draws in round the thumb and Sent shows beside the check") do
  within.call(3) { reading.call(send)["collapse"] > 0.99 } && within.call(2) { opacity.call(send, "status") > 0.99 } &&
    text(%(#{send} [data-slot="#{slot}-status"])) == "Sent"
end
expect("the slider says Sent, is no longer usable, and the status region announces it") do
  attr(send, "aria-valuetext") == "Sent" && attr(send, "aria-disabled") == "true" &&
    attr(send, "aria-valuenow") == "100" && text(%(#{send} [role="status"])) == "Sent"
end
expect("the glass takes the fill's colour and the chevron bends into the check") do
  within.call(4) do
    reading.call(send).then { _1["dissolve"] > 0.99 && _1["morph"] > 0.99 } &&
      attr(%(#{send} [data-slot="#{slot}-ink"]), "d") == "M4.5 12.75L10.5 18.75L19.5 5.25"
  end
end
expect("reset_after: opens it again and the thumb flies home") do
  within.call(10) { state.call(send) == "idle" } && within.call(3) { way.call(send).abs < 0.01 } &&
    attr(send, "aria-valuetext").nil? && attr(send, "aria-disabled").nil?
end
js(%{void #{host.call(send)}.setAttribute("data-#{identifier}-reset-after-value", "2600")})
expect("back home, the chevron is a chevron again and the instruction shows") do
  within.call(2) { attr(%(#{send} [data-slot="#{slot}-ink"]), "d") == "M9.5 5.5L16 12L9.5 18.5" } &&
    within.call(2) { opacity.call(send, "label") > 0.99 }
end

thumb_at.call(alarm)
focus alarm
press "End"
expect("End confirms from the keyboard: the bare track says Stopped") do
  within.call(3) { state.call(alarm) == "success" } && within.call(3) { opacity.call(alarm, "status") > 0.99 } &&
    attr(alarm, "aria-valuetext") == "Stopped"
end
expect("an icon of the page's own swaps with the check") do
  within.call(3) { opacity.call(alarm, "check") > 0.99 && opacity.call(alarm, "mark") < 0.01 }
end
expect("and the alarm's slide opens again after 2.6 s") { within.call(6) { state.call(alarm) == "idle" } && within.call(3) { way.call(alarm).abs < 0.01 } }

focus send
3.times { press "ArrowRight" }
expect("three ArrowRights move the thumb three tenths of the way") do
  within.call(3) { (way.call(send) - 0.3).abs < 0.01 && attr(send, "aria-valuenow") == "30" }
end
press "Home"
expect("Home returns it") { within.call(3) { way.call(send).abs < 0.01 && attr(send, "aria-valuenow") == "0" } }
10.times { press "ArrowRight" }
expect("ten ArrowRights reach the end, which confirms") { within.call(3) { state.call(send) == "success" } }
expect("and it opens again") { within.call(6) { state.call(send) == "idle" } && within.call(3) { way.call(send).abs < 0.01 } }

# A page that gives the slide a promise: it stays pending until the promise settles.
js(%{void (window.slideWait = (event) => event.detail.waitUntil(new Promise((resolve) => setTimeout(resolve, 1500))))})
focus send
press "End"
expect("a promise given to waitUntil keeps it pending: busy, Sending and the spinner") do
  within.call(3) { state.call(send) == "pending" } && attr(send, "aria-busy") == "true" &&
    within.call(3) { attr(send, "aria-valuetext") == "Sending" && opacity.call(send, "spinner") > 0.9 }
end
expect("once the promise is fulfilled it succeeds") { within.call(4) { state.call(send) == "success" && attr(send, "aria-valuetext") == "Sent" } }
expect("and opens again") { within.call(6) { state.call(send) == "idle" } && within.call(3) { way.call(send).abs < 0.01 } }
js(%{void (window.slideWait = (event) => event.detail.waitUntil(Promise.reject(new Error("offline"))))})
press "End"
expect("a rejected promise springs it back and dispatches :error with the reason") do
  within.call(4) { state.call(send) == "idle" && js("window.slideError") == "Error: offline" } &&
    within.call(3) { way.call(send).abs < 0.01 } && attr(%(#{send} [data-slot="#{slot}-label"]), "data-failed") == ""
end
expect("after a failure the label is plain: no band crosses it") do
  within.call(2) { reading.call(send)["shimmering"] == false } && js(%{getComputedStyle(#{part.call(send, "band")}).display}) == "none"
end
js("void (window.slideWait = null)")
10.times { press "ArrowRight" }
expect("the next slide clears the failure") do
  within.call(3) { state.call(send) == "success" } && attr(%(#{send} [data-slot="#{slot}-label"]), "data-failed").nil?
end
expect("and opens again") { within.call(6) { state.call(send) == "idle" } && within.call(3) { way.call(send).abs < 0.01 } }

# A browser without WebGL2: the slide is bound again with no WebGL2 to find.
js(<<~JS)
  (() => {
    const slide = #{host.call(send)};
    window.slideWebGL = window.WebGL2RenderingContext;
    slide.dataset.probeController = slide.dataset.controller;
    slide.removeAttribute("data-controller");
    setTimeout(() => {
      delete window.WebGL2RenderingContext;
      slide.dataset.controller = slide.dataset.probeController;
    }, 50);
    return true;
  })()
JS
expect("without WebGL2 the slide is bound with no glass, the white disc showing") do
  within.call(4) { reading.call(send)&.dig("glass") == false } && !js(%{#{host.call(send)}.hasAttribute("data-liquid-glass-moving")}) &&
    opacity.call(send, "disc") == 1
end
drag.call(send, 0.3)
expect("without WebGL2 the disc follows the finger") { within.call(2) { way.call(send) > 0.2 } }
@page.mouse.up
expect("and springs back") { within.call(3) { way.call(send).abs < 0.01 } }
drag.call(send, 1.15)
@page.mouse.up
expect("without WebGL2 the end confirms and the success shows in the fill's colour") do
  within.call(3) { state.call(send) == "success" } && within.call(3) { opacity.call(send, "done") > 0.99 && opacity.call(send, "check") > 0.99 }
end
expect("and it opens again") { within.call(6) { state.call(send) == "idle" } && within.call(3) { way.call(send).abs < 0.01 } }
js("void (window.WebGL2RenderingContext = window.slideWebGL)")
away.call

js(%{#{host.call(alarm)}.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }))})
expect("after a morph the slide is bound again and its glass draws") do
  within.call(5) { reading.call(alarm)&.dig("glass") && js(%{#{host.call(alarm)}.hasAttribute("data-liquid-glass-moving")}) }
end

# After a slide (pull_page:): the page leans in with the pull. The lean is the canvas the core's
# leanPage puts on the page while it lasts; the sweep marks <html> while it turns the page.
open = "#slide-open"
leaning = -> { js(%{!!document.querySelector("canvas[data-liquid-glass-gather]")}) }
js(<<~JS)
  (() => {
    window.slideSwept = 0;
    new MutationObserver(() => {
      if (document.documentElement.hasAttribute("data-liquid-glass-sweep")) window.slideSwept++;
    }).observe(document.documentElement, { attributes: true, attributeFilter: ["data-liquid-glass-sweep"] });
    return true;
  })()
JS
# Nobody has touched this slide yet, so its thumb is nudged every 4.2 s.
js(<<~JS)
  (() => {
    const slide = #{host.call(open)};
    window.slideNudge = { most: 0, values: [] };
    new MutationObserver(() => window.slideNudge.values.push(slide.getAttribute("aria-valuenow")))
      .observe(slide, { attributes: true, attributeFilter: ["aria-valuenow"] });
    const began = performance.now();
    const look = () => {
      window.slideNudge.most = Math.max(window.slideNudge.most, #{controller.call(open)}?.reading()?.x ?? 0);
      if (performance.now() - began < 20000) requestAnimationFrame(look);
    };
    look();
    return true;
  })()
JS
expect("an idle thumb is nudged a little way, and the slider's value stays 0") do
  within.call(15) { js("window.slideNudge.most") > 1 } && within.call(3) { way.call(open).abs < 0.001 } &&
    js("window.slideNudge.values.every((value) => value === '0')") && attr(open, "aria-valuenow") == "0"
end
note("the nudge, in pixels, and what the value became", js("window.slideNudge"))
expect("the slide that pulls the page is bound, and sits in the box the page leans in around") do
  within.call(8) { reading.call(open)&.dig("glass") } &&
    js(%{!!#{host.call(open)}.closest("[data-liquid-glass-sweep-keep]")}) && attr(open, "aria-valuenow") == "0"
end
# A slide without pull_page: the alarm's, which is bound with its glass.
# (The send slide was last bound where there was no WebGL2, and no slide
# bound there pulls a page, whatever it was given.) The thumb trails the
# finger on a spring, a frame at a time, and a frame is as long as the
# machine makes it: the wait is for the thumb, four tenths along, and not
# for a stretch of time. A slide that pulls the page makes its lean on the
# first frame its thumb has moved, so by then a lean would be there to see.
drag.call(alarm, 0.6)
expect("a slide without pull_page: leaves the page as it is") do
  within.call(8) { way.call(alarm) > 0.4 } && !leaning.call
end
@page.mouse.up
within.call(3) { way.call(alarm).abs < 0.01 }
drag.call(open, 0.6)
expect("pulled part of the way, the page leans in around the slide") { within.call(4) { leaning.call } }
note("the finger at 60 % (the thumb trails it)", { "valuenow" => attr(open, "aria-valuenow"), "leaning" => leaning.call })
@page.mouse.up
expect("let go early, the thumb springs back and the page with it") do
  within.call(4) { way.call(open).abs < 0.01 && attr(open, "aria-valuenow") == "0" } && within.call(3) { !leaning.call } &&
    state.call(open) == "idle"
end
drag.call(open, 1.15)
expect("carried to the end it confirms, and the sweep plays from where the slide left the page") do
  within.call(3) { %w[pending success].include?(state.call(open)) } && within.call(15) { js("window.slideSwept") > 0 }
end
@page.mouse.up
expect("Page two is there behind the wave") { within.call(30) { visible?("#slide-page-two") && !visible?("#slide-page-one") } }
expect("the turn ends: the mark and the lean go, and the slide opens again") do
  within.call(60) { !js("document.documentElement.hasAttribute('data-liquid-glass-sweep')") } && within.call(5) { !leaning.call } &&
    within.call(8) { state.call(open) == "idle" && way.call(open).abs < 0.01 }
end
motion.call("reduce")
