# frozen_string_literal: true

# Popular's pink has no token of its own: the badge mixes it from the
# theme's destructive and info tokens. In light and in dark, the label's
# colour is a hue between those two tokens' (so this fails when a token is
# renamed or the mix collapses to one of them), its tint and its border
# are the same hue, no other signal in the demo wears it, and the label
# reads on its tint at 4.5:1 or better, at rest and with the pointer on
# the card, whose hover puts the accent under the badge. The colours are
# noted as the browser paints them.
card = %([data-slot="manifest-event-card"][data-variant="horizontal"])
badge = %([data-slot="manifest-event-card-signal"])
popular = "#{card} #{badge}"

# What the browser makes of an element: its text colour, its tint, its
# border and the two tokens as it sees them, each as oklch numbers; then
# the text and the ground under it as painted (every background from the
# page down, laid over one another on a canvas), and the contrast between
# the two.
reader = <<~'JS'
  ((selector, nth) => {
    const element = document.querySelectorAll(selector)[nth];
    const style = getComputedStyle(element);
    const oklch = (colour) => {
      const swatch = document.createElement("span");
      swatch.style.color = `oklch(from ${colour} l c h)`;
      element.append(swatch);
      const parts = (getComputedStyle(swatch).color.match(/-?[\d.]+(?:e-?\d+)?|none/g) || []).map(Number);
      swatch.remove();
      return parts;
    };
    const canvas = Object.assign(document.createElement("canvas"), { width: 1, height: 1 });
    const context = canvas.getContext("2d", { willReadFrequently: true });
    const paint = (colour) => {
      context.fillStyle = "#010203";
      context.fillStyle = colour;
      if (context.fillStyle === "#010203") throw new Error(`the canvas cannot paint ${colour}`);
      context.fillRect(0, 0, 1, 1);
      return Array.from(context.getImageData(0, 0, 1, 1).data).slice(0, 3);
    };
    const hex = (rgb) => `#${rgb.map((value) => value.toString(16).padStart(2, "0")).join("")}`;
    const light = (rgb) => rgb.map((value) => value / 255)
      .map((value) => (value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4))
      .reduce((sum, value, index) => sum + value * [0.2126, 0.7152, 0.0722][index], 0);
    const layers = [];
    for (let node = element; node; node = node.parentElement) layers.unshift(getComputedStyle(node).backgroundColor);
    let ground = paint("#ffffff");
    layers.forEach((layer) => { ground = paint(layer); });
    const text = paint(style.color);
    const [upper, lower] = [light(text), light(ground)].sort((a, b) => b - a);
    return { words: element.innerText.trim(), colour: oklch(style.color), tint: oklch(style.backgroundColor),
             edge: oklch(style.borderTopColor), destructive: oklch("var(--destructive)"), info: oklch("var(--info)"),
             text: hex(text), ground: hex(ground), contrast: Math.floor(((upper + 0.05) / (lower + 0.05)) * 100) / 100 };
  })
JS
read = ->(selector, nth = 0) { js("(#{reader})(#{selector.to_json}, #{nth})") }
# Whether a hue lies on the short way round from one hue to another, clear of both ends.
between = lambda do |hue, from, to|
  next false unless [ hue, from, to ].all?(Numeric)

  span = ((to - from + 540) % 360) - 180
  step = ((hue - from + 540) % 360) - 180
  span.abs > 1 && step.fdiv(span).between?(0.05, 0.95)
end
apart = ->(one, other) { (((one - other + 540) % 360) - 180).abs }
wash = ->(look, part, strength) { look[part][1].to_f > 0.1 && look[part][3].to_f.between?(*strength) && apart.call(look[part][2], look["colour"][2]) < 2 }
dark = lambda do |on|
  js(%((() => { document.documentElement.classList.toggle("dark", #{on}); })()))
  wait 0.5
end
# The pointer in the page's top corner, on no card.
away = lambda do
  @page.mouse.move(x: 2, y: 2)
  wait 0.4
end

expect("the horizontal card's badge is Popular") { count(popular) == 1 && text(popular) == "Popular" }

seen = {}
[ [ "light", false ], [ "dark", true ] ].each do |scheme, on|
  dark.call(on)
  away.call
  look = seen[scheme] = read.call(popular)
  note "Popular in #{scheme}", "oklch(#{look["colour"].join(" ")}), painted #{look["text"]} on #{look["ground"]}, #{look["contrast"]}:1"
  expect("in #{scheme} Popular's label is a colour, a hue between the destructive and info tokens'") do
    look["colour"][1].to_f > 0.1 && between.call(look["colour"][2], look["info"][2], look["destructive"][2])
  end
  expect("its tint and its border are washes of the same hue") { wash.call(look, "tint", [ 0.05, 0.15 ]) && wash.call(look, "edge", [ 0.25, 0.35 ]) }
  expect("it reads on its tint at 4.5:1 or better") { look["contrast"] >= 4.5 }
  expect("no other signal in the demo wears its colour") do
    others = count(badge).times.map { read.call(badge, _1) }.reject { _1["words"] == "Popular" }
    others.size == 4 && others.none? { _1["text"] == look["text"] || _1["ground"] == look["ground"] }
  end

  hover card
  wait 0.4
  under = read.call(popular)
  note "Popular in #{scheme}, pointer on the card", "painted #{under["text"]} on #{under["ground"]}, #{under["contrast"]}:1"
  expect("with the pointer on the card the label still reads at 4.5:1 or better") do
    js(%(document.querySelector(#{card.to_json}).matches(":hover"))) && under["contrast"] >= 4.5
  end
end
away.call
dark.call(false)
expect("the label is darker in light than in dark, as a status token's text is") do
  seen["light"]["colour"][0] < seen["dark"]["colour"][0] && seen["light"]["text"] != seen["dark"]["text"]
end
