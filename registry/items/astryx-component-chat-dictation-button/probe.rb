# frozen_string_literal: true

# The restyled microphone, held by what the browser computes as well as by
# what a person does: it shows where the browser can recognise speech and
# stays hidden where it cannot; it is the 32px ghost button (28px small)
# with a 20px glyph (16px) at a 1.5 stroke, set just before Send; a press
# asks the browser to listen; while pressed the glyph gives way to five bars
# in the accent colour and Poetry's listening tint is gone; keyboard focus
# draws a 2px outline 3px off. Nothing here waits a fixed time: a state
# that arrives late is polled for until it holds or 5 seconds pass.
holds = lambda do |&check|
  deadline = Time.now + 5
  wait(0.1) until check.call || Time.now > deadline
  check.call
end
mic = '#chat-dictation-demo [data-slot="composer-dictate"]'
small_mic = '#chat-dictation-demo-small [data-slot="composer-dictate"]'
status_line = '#chat-dictation-demo [data-slot="composer-dictation-status"]'
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const button = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(button);
      const glyph = button.querySelector('svg[data-slot="icon"]');
      const bars = getComputedStyle(button, "::before");
      const box = button.getBoundingClientRect();
      return {
        width: box.width, height: box.height, left: box.left, right: box.right, middle: box.top + box.height / 2,
        background: style.backgroundColor, image: style.backgroundImage, color: style.color, radius: style.borderTopLeftRadius,
        glyph: [glyph.getBoundingClientRect().width, getComputedStyle(glyph).strokeWidth, getComputedStyle(glyph).visibility],
        bars: { content: bars.content, layers: bars.backgroundSize.split(",").length,
                paint: bars.backgroundImage, animation: bars.animationName },
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor]
      };
    })()
  JS
end
# What a token resolves to on the page, read off a probe element.
token = lambda do |value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.color = #{value.to_json};
      document.querySelector(".astryx-component-chat-dictation-button").append(probe);
      const answer = getComputedStyle(probe).color;
      probe.remove();
      return answer;
    })()
  JS
end

# The bars' columns, read off the computed gradients as offsets from the
# button's middle: [the bar's width, the gap], when every bar has the one
# width, every gap the one gap, and the five sit centred.
columns = lambda do |paint|
  edges = paint.scan(/calc\(50% ([+-]) ([\d.]+)px\)/).map { |sign, number| (sign == "-" ? -1 : 1) * number.to_f }
  bars = edges.each_slice(2).to_a
  widths = bars.map { |from, to| (to - from).round(3) }.uniq
  gaps = bars.each_cons(2).map { |(_, to), (from, _)| (from - to).round(3) }.uniq
  next nil unless bars.size == 5 && widths.size == 1 && gaps.size == 1 && (bars.first[0] + bars.last[1]).abs < 0.001

  [ widths.first, gaps.first ]
end

# Poetry's controller shows the microphone once it connects, and only where
# the browser has a recognizer; it stays hidden elsewhere, as the original's
# default does.
recognizer = js("typeof (window.SpeechRecognition || window.webkitSpeechRecognition) === 'function'")
note("this browser recognises speech", recognizer)
expect("the microphone shows where the browser can recognise speech and stays hidden where it cannot") do
  holds.call { attr(mic, "hidden").nil? == recognizer && attr(small_mic, "hidden").nil? == recognizer }
end

if recognizer
  rest = look.call(mic)
  expect("at rest it is a 32px square ghost button: no fill, the 8px corner, the foreground colour") do
    rest["width"] == 32 && rest["height"] == 32 && rest["background"] == "rgba(0, 0, 0, 0)" &&
      rest["radius"] == "8px" && rest["color"] == token.call("var(--foreground)")
  end
  expect("its microphone glyph is 20px at a 1.5 stroke") { rest["glyph"] == [ 20, "1.5px", "visible" ] }
  expect("it sits just before Send, on Send's line") do
    send = look.call('#chat-dictation-demo [data-slot="composer-send"]')
    send["left"] - rest["right"] >= 0 && send["left"] - rest["right"] <= 8 && (send["middle"] - rest["middle"]).abs < 1
  end
  small = look.call(small_mic)
  expect("the small size is a 28px square with a 16px glyph") { small["width"] == 28 && small["height"] == 28 && small["glyph"][0] == 16 }

  hover mic
  expect("hover lays the 5% tint over the clear fill, not the theme's accent fill") do
    hovered = look.call(mic)
    hovered["image"].start_with?("linear-gradient") && hovered["background"] == "rgba(0, 0, 0, 0)"
  end

  # The keyboard reaches it from the field and draws the ring; a pointer
  # press keeps focus in the field, where the caret says where words go.
  click "#chat-dictation-demo-input"
  press "Tab"
  expect("Tab moves from the field to the microphone") { attr(":focus", "data-slot") == "composer-dictate" }
  expect("keyboard focus draws a 2px solid outline 3px off, in the ring colour") do
    look.call(mic)["outline"] == [ "solid", "2px", "3px", token.call("var(--ring)") ]
  end

  # A press asks the browser to listen. A browser that refuses the
  # microphone (headless Chrome does) leaves it unpressed, and Poetry's
  # alert under the field says why; one that listens presses it and draws
  # the bars, and a second press stops.
  click mic
  expect("a press either listens or says why it cannot") do
    holds.call { attr(mic, "aria-pressed") == "true" || attr(status_line, "hidden").nil? }
  end
  if attr(mic, "aria-pressed") == "true"
    expect("listening, the bars take the glyph's place") { look.call(mic)["bars"]["layers"] == 5 && look.call(mic)["glyph"][2] == "hidden" }
    click mic
    expect("a second press stops") { holds.call { attr(mic, "aria-pressed") == "false" } }
  else
    note("the browser refused", text(status_line))
    expect("refused, it stays unpressed with its glyph and no bars") do
      now = look.call(mic)
      now["glyph"][2] == "visible" && now["bars"]["content"] == "none"
    end
  end

  # While Poetry's controller listens it presses the button; here the
  # attribute is set as the controller sets it, on the composer's own
  # microphone, to hold the look against the real markup.
  js(%(document.querySelector(#{mic.to_json}).setAttribute("aria-pressed", "true"), true))
  listening = look.call(mic)
  expect("pressed, the glyph is hidden and five bars 2.5px wide and 2px apart are centred over it") do
    listening["glyph"][2] == "hidden" && listening["bars"]["layers"] == 5 && columns.call(listening["bars"]["paint"]) == [ 2.5, 2.0 ]
  end
  expect("the bars are the accent colour, and only it") do
    colours = listening["bars"]["paint"].scan(/(?:oklch|rgba?)\([^)]*\)/).uniq
    colours.sort == [ token.call("var(--primary)"), "rgba(0, 0, 0, 0)" ].sort
  end
  expect("Poetry's red listening tint gives way to the clear ghost fill") do
    listening["background"] == "rgba(0, 0, 0, 0)" && listening["color"] == token.call("var(--foreground)")
  end
  js(%(document.querySelector(#{mic.to_json}).setAttribute("aria-pressed", "false"), true))
end

# The still picture of the two looks at both sizes.
small_listening = look.call("#chat-dictation-demo-sm-listening")
expect("small and listening: bars 2px wide and 1.5px apart over a 28px button") do
  small_listening["width"] == 28 && columns.call(small_listening["bars"]["paint"]) == [ 2.0, 1.5 ]
end
expect("at rest neither size draws bars") do
  %w[sm md].all? { look.call("#chat-dictation-demo-#{_1}-idle")["bars"]["content"] == "none" }
end
bar_heights = lambda do |size|
  sizes = js(%(getComputedStyle(document.getElementById("chat-dictation-demo-#{size}-listening"), "::before").backgroundSize))
  sizes.split(",").map { _1.split.last.to_f }
end
moving = look.call("#chat-dictation-demo-md-listening")["bars"]["animation"]
if js("matchMedia('(prefers-reduced-motion: reduce)').matches")
  # The original's listening example, boosted: 0.662 of the tallest for the
  # first band, falling to 0.286 for the last; the tallest is 18px, 14px small.
  expect("with motion reduced the bars hold still at the original's quiet levels, falling from the first to the last") do
    md = bar_heights.call("md")
    sm = bar_heights.call("sm")
    moving == "none" && md.each_cons(2).all? { |a, b| a > b } &&
      (md.first - (18 * 0.662)).abs < 0.01 && (md.last - (18 * 0.286)).abs < 0.01 && (sm.first - (14 * 0.662)).abs < 0.01
  end
else
  first = bar_heights.call("md")
  expect("with motion on each bar rises and falls on its own loop") do
    moving.split(", ").size == 5 && holds.call { bar_heights.call("md") != first }
  end
end
