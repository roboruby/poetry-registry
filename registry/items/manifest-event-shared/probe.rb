# frozen_string_literal: true

# Popular's pink has no token of its own: the pill mixes it from the
# theme's destructive and info tokens. In light and in dark, the label's
# colour is a hue between those two tokens' (so this fails when a token is
# renamed or the mix collapses to one of them), its tint is the same hue,
# no other signal wears it, and the label reads on its tint at 4.5:1 or
# better. The colours are noted as the browser paints them.
slot = %([data-slot="manifest-event-shared"])
popular = %(#{slot}[data-tone="popular"])

# What the browser makes of an element: its text colour, its tint and the
# two tokens as it sees them, each as oklch numbers; then the text and the
# ground under it as painted (every background from the page down, laid
# over one another on a canvas), and the contrast between the two.
reader = <<~'JS'
  ((selector) => {
    const element = document.querySelector(selector);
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
    return { colour: oklch(style.color), tint: oklch(style.backgroundColor),
             destructive: oklch("var(--destructive)"), info: oklch("var(--info)"),
             text: hex(text), ground: hex(ground), contrast: Math.floor(((upper + 0.05) / (lower + 0.05)) * 100) / 100 };
  })
JS
read = ->(selector) { js("(#{reader})(#{selector.to_json})") }
# Whether a hue lies on the short way round from one hue to another, clear of both ends.
between = lambda do |hue, from, to|
  next false unless [ hue, from, to ].all?(Numeric)

  span = ((to - from + 540) % 360) - 180
  step = ((hue - from + 540) % 360) - 180
  span.abs > 1 && step.fdiv(span).between?(0.05, 0.95)
end
apart = ->(one, other) { (((one - other + 540) % 360) - 180).abs }
dark = lambda do |on|
  js(%((() => { document.documentElement.classList.toggle("dark", #{on}); })()))
  wait 0.5
end

expect("one pill wears the popular tone, and it is Popular") { count(popular) == 1 && text(popular) == "Popular" }
expect("no pill is left on the success tone") { count(%(#{slot}[data-tone="success"])).zero? }

seen = {}
[ [ "light", false ], [ "dark", true ] ].each do |scheme, on|
  dark.call(on)
  look = seen[scheme] = read.call(popular)
  note "Popular in #{scheme}", "oklch(#{look["colour"].join(" ")}), painted #{look["text"]} on #{look["ground"]}, #{look["contrast"]}:1"
  expect("in #{scheme} Popular's label is a colour, a hue between the destructive and info tokens'") do
    look["colour"][1].to_f > 0.1 && between.call(look["colour"][2], look["info"][2], look["destructive"][2])
  end
  expect("its tint is a wash of the same hue") do
    look["tint"][1].to_f > 0.1 && look["tint"][3].to_f.between?(0.1, 0.2) && apart.call(look["tint"][2], look["colour"][2]) < 2
  end
  expect("it reads on its tint at 4.5:1 or better") { look["contrast"] >= 4.5 }
  expect("no other signal wears its colour") do
    %w[going-fast just-added sales-end-soon few-tickets-left canceled ended postponed].none? do |signal|
      other = read.call(%(#{slot}[data-signal="#{signal}"]))
      other["text"] == look["text"] || other["ground"] == look["ground"]
    end
  end
end
dark.call(false)
expect("the label is darker in light than in dark, as a status token's text is") do
  seen["light"]["colour"][0] < seen["dark"]["colour"][0] && seen["light"]["text"] != seen["dark"]["text"]
end
