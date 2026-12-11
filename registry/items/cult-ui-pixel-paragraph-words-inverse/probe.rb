# frozen_string_literal: true

# The demo starts with a P in the square face whose plain spans are exactly
# "animated" and "shadcn/ui", in sans. Typing other plain words re-splits
# the text ("54+" matches literally), a pixel face button changes the root's
# face, the mono button makes the plain spans mono, the wrapper select makes
# the root a div with the same words, and an empty words field leaves one
# pixel run. Every changed state is waited for with a deadline.
root = "#pixel-paragraph-words-inverse"
words = %(#{root} [data-slot="cult-ui-pixel-paragraph-words-inverse-word"])
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
plain = -> { js(%(Array.from(document.querySelectorAll(#{words.to_json}), (n) => n.textContent))) }
runs = -> { js(%(document.querySelector(#{root.to_json}).children.length)).to_i }
face = -> { attr(root, "data-face") }
tag_name = -> { js(%(document.querySelector(#{root.to_json}).localName)) }
family = -> { js(%(getComputedStyle(document.querySelector(#{root.to_json})).fontFamily)) }
word_family = -> { js(%(getComputedStyle(document.querySelector(#{words.to_json})).fontFamily)) }
field = lambda do |id, value|
  focus id
  js("document.querySelector(#{id.to_json}).select()")
  value.empty? ? press("Backspace") : type(value)
end

expect("at rest the root is a p in the square face and exactly animated and shadcn/ui are plain spans") do
  plain.call == [ "animated", "shadcn/ui" ] && face.call == "square" && tag_name.call == "p" && runs.call == 5
end
expect("the root wears the square pixel face and the plain words are in sans") do
  family.call.include?("GeistPixelSquare") && !word_family.call.include?("GeistPixel") &&
    js(%(document.querySelector(#{words.to_json}).classList.contains("font-sans"))) == true
end
expect("the square and sans buttons are pressed") do
  attr('[command="--pixel-font"][value="square"]', "aria-pressed") == "true" &&
    attr('[command="--plain-font"][value="sans"]', "aria-pressed") == "true"
end

field.call("#pixel-paragraph-words-inverse-plain_words", "54+, open source")
expect("typing other plain words re-splits: 54+ matches literally, so does open source") do
  settle.call { plain.call == [ "54+", "open source" ] }
end
expect("and the paragraph's text is unchanged") do
  js(%(document.querySelector(#{root.to_json}).textContent)).start_with?("54+ animated components")
end

click %([command="--pixel-font"][value="circle"])
expect("a pixel face button changes the root's face and is the one pressed") do
  settle.call do
    face.call == "circle" && family.call.include?("GeistPixelCircle") &&
      attr('[command="--pixel-font"][value="circle"]', "aria-pressed") == "true" &&
      attr('[command="--pixel-font"][value="square"]', "aria-pressed") == "false"
  end
end

click %([command="--plain-font"][value="mono"])
expect("the mono button makes the plain spans mono") do
  settle.call do
    js(%(Array.from(document.querySelectorAll(#{words.to_json}), (n) => n.classList.contains("font-mono") && !n.classList.contains("font-sans")).every(Boolean))) == true &&
      attr('[command="--plain-font"][value="mono"]', "aria-pressed") == "true" &&
      attr('[command="--plain-font"][value="sans"]', "aria-pressed") == "false"
  end
end

field.call("#pixel-paragraph-words-inverse-plain_words", "animated, ani")
expect("the longest phrase wins: animated is one plain span, never ani then mated") do
  settle.call { plain.call == [ "animated" ] }
end

click "#pixel-paragraph-words-inverse-tag"
click '[data-slot="select-item"][data-value="div"]'
expect("Wrapper Element div makes the root itself a div, with the same words and faces") do
  settle.call do
    tag_name.call == "div" && plain.call == [ "animated" ] && attr(root, "data-face") == "circle" &&
      attr('[command="--pixel-font"][value="circle"]', "aria-pressed") == "true" &&
      attr('[command="--plain-font"][value="mono"]', "aria-pressed") == "true" &&
      js(%(document.querySelector(#{root.to_json}).textContent)).start_with?("54+ animated components")
  end
end

field.call("#pixel-paragraph-words-inverse-plain_words", "")
expect("an empty plain-words field leaves one pixel run") do
  settle.call { runs.call == 1 && plain.call == [] }
end
