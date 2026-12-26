# frozen_string_literal: true

# Every badge draws its glass: it is marked ready and its canvas holds
# pixels. With motion reduced the word is still and centred and the canvas
# holds still; with motion on the word flows, so what the canvas holds
# changes, and hovering the card speeds it up (about 3.5 times) and lets it
# ease back when the pointer leaves. Poetry's data-motion="reduce" stills it
# too. In a browser without WebGL2 no glass is drawn and the CSS marquee
# runs, giving way to the still word under reduced motion; with WebGL2 back
# the glass draws again, and after a morph as well.
badge = "#badge-new"
ids = %w[badge-new badge-notes badge-radio badge-studio badge-popular]

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

host = ->(id) { %{document.getElementById("#{id.delete("#")}")} }
ready = ->(id) { js(%{#{host.call(id)}.hasAttribute("data-liquid-glass-ready")}) }
# Where the word is, how fast it goes, whether it is still: the controller's reading.
flow = lambda do |id = badge|
  js(%{window.Stimulus.getControllerForElementAndIdentifier(#{host.call(id)}, "community--liquid-glass-badge")?.flow() ?? null})
end
# How many of the canvas's pixels are painted, and a sum that changes when any of them does.
canvas = lambda do |id = badge|
  js(<<~JS)
    (() => {
      const canvas = #{host.call(id)}.querySelector('[data-slot="liquid-glass-badge-canvas"]');
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let painted = 0;
      let sum = 0;
      for (let index = 0; index < data.length; index += 4) {
        if (data[index + 3] > 0) painted++;
        sum = (sum + data[index] * 3 + data[index + 1] * 5 + data[index + 2] * 7 + (index % 997)) % 1000000007;
      }
      return { painted, sum };
    })()
  JS
end
shown = ->(id, slot) { js(%{getComputedStyle(#{host.call(id)}.querySelector('[data-slot="liquid-glass-badge-#{slot}"]')).display}) }
moved = lambda do |seconds, id = badge|
  before = flow.call(id)["offset"]
  sleep seconds
  flow.call(id)["offset"] - before
end
away = -> { @page.mouse.move(x: 4, y: 4) }
motion = ->(value) { @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: value } ]) }

expect("every badge draws its glass and is marked ready") { within.call(10) { ids.all? { ready.call(_1) } } }
expect("the canvas holds the glass's pixels") do
  drawn = canvas.call
  note("New's canvas", drawn)
  drawn["painted"] > 1000
end
expect("a screen reader hears the word once: the canvas and the marquee are hidden from it") do
  js(%{#{host.call(badge)}.querySelectorAll('[aria-hidden="true"]').length}) == 3 &&
    text(%(#{badge} [data-slot="liquid-glass-badge-text"])) == "New"
end

# Motion reduced (the screenshot's state): the word is still and centred.
expect("with motion reduced the word is still, and the canvas holds still") do
  first = canvas.call["sum"]
  within.call(3) { flow.call&.dig("still") } && moved.call(0.5).zero? && canvas.call["sum"] == first
end
expect("with motion reduced the still word stands in for the marquee") do
  shown.call(badge, "still") == "block" && shown.call(badge, "flow") == "none"
end

motion.call("no-preference")
away.call
expect("with motion on the word flows") do
  within.call(3) { flow.call["still"] == false } && within.call(2) { moved.call(0.3) > 0.03 }
end
expect("with motion on what the canvas holds changes from moment to moment") do
  first = canvas.call["sum"]
  within.call(2) { canvas.call["sum"] != first }
end
expect("with motion on the marquee is the look before the glass, and hidden once it draws") do
  shown.call(badge, "flow") == "flex" && shown.call(badge, "still") == "none" &&
    js(%{getComputedStyle(#{host.call(badge)}.querySelector('[data-slot="liquid-glass-badge-flow"]')).visibility}) == "hidden"
end
expect("at rest it flows at its own pace, about 0.4 of a word a second") { within.call(4) { flow.call["rate"] < 1.05 } }
rest = moved.call(0.8)
note("at rest, in 0.8 s", rest)

hover "#badge-card"
expect("hovering the card speeds the flow up, towards 3.5 times") do
  within.call(4) { flow.call["hovered"] && flow.call["rate"] > 2.5 }
end
fast = moved.call(0.8)
note("hovered, in 0.8 s", fast)
expect("hovered, the word travels more than twice as far in the same time") { fast > rest * 2 }
expect("another badge's card is not hovered: Notes flows at its own pace") { flow.call("badge-notes")["rate"] < 1.05 }
away.call
expect("when the pointer leaves, the flow eases back to its pace") { within.call(8) { !flow.call["hovered"] && flow.call["rate"] < 1.2 } }

js(%(document.documentElement.dataset.motion = "reduce"))
expect("Poetry's data-motion=\"reduce\" stills the word, motion setting or not") do
  within.call(3) { flow.call["still"] } && moved.call(0.4).zero?
end
js("delete document.documentElement.dataset.motion")
expect("without data-motion the word flows again") { within.call(3) { flow.call["still"] == false } }

# A browser without WebGL2: the Studio badge connects again with no WebGL2 to find.
js(<<~JS)
  (() => {
    const badge = #{host.call("badge-studio")};
    window.liquidGlassBadgeWebGL = window.WebGL2RenderingContext;
    badge.dataset.probeController = badge.dataset.controller;
    badge.removeAttribute("data-controller");
    return true;
  })()
JS
expect("taken down, the badge is no longer marked ready") { within.call(2) { !ready.call("badge-studio") } }
js(<<~JS)
  (() => {
    const badge = #{host.call("badge-studio")};
    delete window.WebGL2RenderingContext;
    badge.dataset.controller = badge.dataset.probeController;
    return true;
  })()
JS
expect("without WebGL2 no glass is drawn, and the CSS marquee runs in the badge's colour") do
  marquee = %{#{host.call("badge-studio")}.querySelector("[data-liquid-glass-marquee]")}
  sleep 1
  !ready.call("badge-studio") &&
    js(%{getComputedStyle(#{host.call("badge-studio")}.querySelector('[data-slot="liquid-glass-badge-flow"]')).visibility}) == "visible" &&
    js(%{#{marquee}.getAnimations().some((animation) => animation.playState === "running")}) &&
    js(%{getComputedStyle(#{host.call("badge-studio")}).backgroundColor}) != "rgba(0, 0, 0, 0)"
end
motion.call("reduce")
expect("without WebGL2 and with motion reduced, the still word shows and the marquee stops") do
  within.call(2) { shown.call("badge-studio", "still") == "block" && shown.call("badge-studio", "flow") == "none" }
end
js(<<~JS)
  (() => {
    const badge = #{host.call("badge-studio")};
    badge.removeAttribute("data-controller");
    window.WebGL2RenderingContext = window.liquidGlassBadgeWebGL;
    setTimeout(() => (badge.dataset.controller = badge.dataset.probeController), 50);
    return true;
  })()
JS
expect("with WebGL2 back, the glass draws again") { within.call(5) { ready.call("badge-studio") && canvas.call("badge-studio")["painted"] > 1000 } }

js(%{#{host.call(badge)}.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }))})
expect("after a morph the glass is mounted again and draws") { within.call(5) { ready.call(badge) && canvas.call["painted"] > 1000 } }
