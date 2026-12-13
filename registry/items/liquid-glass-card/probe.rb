# frozen_string_literal: true

# Every card draws its glass: the clear cards are marked ready with a tone, their
# canvas is the card's first child and holds the glass's pixels, and the CSS look
# gives way. The tinted card is drawn too and keeps its own background colour as
# the tint. The card does not swell under the pointer (motion on). The live
# weather card keeps drawing while the rows slide behind it: its canvas's pixels
# change over time, and the still card's canvas does not. The card's corners are
# 28 px, a given tint: and blur: read back as custom properties, and in the dark
# scheme the clear card turns dark-toned.
weather = "#glass-card-weather"
still = "#glass-card-still"
clear = "#glass-card-clear"
tinted = "#glass-card-tinted"
host = ->(id) { %{document.querySelector("#{id}")} }
canvas = ->(id) { %{#{host.call(id)}.querySelector('[data-slot="liquid-glass-liquid-glass-canvas"]')} }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
ready = ->(id) { js(%{#{host.call(id)}.hasAttribute("data-liquid-glass-ready")}) }
# How many of the canvas's pixels are not transparent, and a checksum of all of them.
pixels = lambda do |id|
  js(<<~JS)
    (() => {
      const canvas = #{canvas.call(id)};
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let shown = 0, sum = 0;
      for (let index = 0; index < data.length; index += 4) {
        if (data[index + 3] > 0) shown++;
        sum = (sum * 31 + data[index] + data[index + 1] * 3 + data[index + 2] * 7) % 1000000007;
      }
      return { shown, sum };
    })()
  JS
end
transparent = ->(colour) { colour.match?(/\Argba\(0, 0, 0, 0\)\z|\Atransparent\z/) }
background = ->(id) { js(%{getComputedStyle(#{host.call(id)}).backgroundColor}) }

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])

[ [ weather, "weather" ], [ still, "frosted" ], [ clear, "clearer" ], [ tinted, "tinted" ] ].each do |id, name|
  expect("the #{name} card's glass draws: marked ready, its canvas the first child and holding pixels") do
    within.call(8) { ready.call(id) && pixels.call(id)["shown"] > 1000 } &&
      js(%{#{host.call(id)}.firstElementChild === #{canvas.call(id)}})
  end
end
expect("a ready card's CSS look gives way: a transparent background and no backdrop blur") do
  note("weather background", background.call(weather))
  transparent.call(background.call(weather)) && js(%{getComputedStyle(#{host.call(weather)}).backdropFilter}) == "none"
end
expect("clear glass is toned for its text, which follows the foreground colour on light glass") do
  within.call(4) { %w[light dark].include?(attr(still, "data-liquid-glass-tone")) } && attr(tinted, "data-liquid-glass-tone").nil?
end
expect("the card's corners are 28 px") do
  js(%{getComputedStyle(#{host.call(weather)}).borderTopLeftRadius}) == "28px"
end
shadow = js(<<~JS)
  (() => {
    const style = getComputedStyle(#{host.call(weather)}.querySelector('[data-slot="liquid-glass-card-shadow"]'));
    return [style.zIndex, style.boxShadow];
  })()
JS
note("shadow", shadow)
expect("the drop shadow sits under the glass: z-index -2, two layers") do
  shadow[0] == "-2" && shadow[1].scan(/ 0px (?:16\.5|26\.4)px /).length == 2
end
expect("a tint: and a blur: ride on the card as the custom properties of its CSS look") do
  look = js(%{getComputedStyle(#{host.call(clear)}).getPropertyValue("--liquid-glass-card-tint") + "|" + getComputedStyle(#{host.call(clear)}).getPropertyValue("--liquid-glass-card-blur")}).to_s
  note("clearer look", look)
  look.strip == "30.0%|0.0px" && js(%{getComputedStyle(#{host.call(still)}).getPropertyValue("--liquid-glass-card-tint").trim()}) == "85%"
end

# A card holds content: it does not swell under the pointer.
scale = -> { js(%{#{host.call(still)}.style.scale}).to_s }
hover still
sleep 0.6
expect("with motion on, a hover does not swell the card: its scale stays at 1") do
  note("hovered scale", scale.call)
  scale.call.empty? || scale.call.split.first.to_f < 1.005
end
@page.mouse.move(x: 2, y: 2)

# A live card keeps drawing while the rows slide behind it.
first = pixels.call(weather)["sum"]
expect("the live card keeps drawing: its canvas's pixels change over time") do
  within.call(6) { pixels.call(weather)["sum"] != first }
end
before = pixels.call(still)["sum"]
sleep 1.2
expect("and a card over a still backdrop does not: its pixels hold") do
  pixels.call(still)["sum"] == before
end
shot("light-#{js("innerWidth")}")

js(%{void document.documentElement.classList.add("dark")})
expect("in the dark scheme the clear card turns dark-toned and is drawn again") do
  within.call(6) { attr(still, "data-liquid-glass-tone") == "dark" && pixels.call(still)["shown"] > 1000 }
end
sleep 0.6
shot("dark-#{js("innerWidth")}")
js(%{void document.documentElement.classList.remove("dark")})
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
