# frozen_string_literal: true

# The demo starts with "animated" and "shadcn/ui" as pixel words in the
# square face. Typing other words re-splits the text (and "54+" matches
# literally), a face button changes the face and wears aria-pressed, the
# wrapper select makes the paragraph a div with the same words, and an empty
# words field leaves one plain run. Every changed state is waited for with a
# deadline.
root = "#pixel-paragraph-words"
text = root
words = %(#{root} [data-slot="cult-ui-pixel-paragraph-words-word"])
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
pixel = -> { js(%(Array.from(document.querySelectorAll(#{words.to_json}), (n) => n.textContent))) }
runs = -> { js(%(document.querySelector(#{text.to_json}).children.length)).to_i }
face = -> { attr(root, "data-face") }
family = -> { js(%(getComputedStyle(document.querySelector(#{words.to_json})).fontFamily)) }
field = lambda do |id, value|
  focus id
  js("document.querySelector(#{id.to_json}).select()")
  value.empty? ? press("Backspace") : type(value)
end

expect("at rest exactly animated and shadcn/ui are pixel spans, in the square face") do
  pixel.call == [ "animated", "shadcn/ui" ] && face.call == "square" &&
    js(%(document.querySelector(#{text.to_json}).localName)) == "p" && runs.call == 5 &&
    js(%(document.querySelector(#{root.to_json}).querySelector("p, div") === null)) == true
end
expect("the pixel words wear the square face's font, the rest does not") do
  family.call.include?("GeistPixelSquare") &&
    !js(%(getComputedStyle(document.querySelector(#{text.to_json}).firstElementChild).fontFamily)).include?("GeistPixel")
end
expect("the square button is pressed") { attr('[command="--font"][value="square"]', "aria-pressed") == "true" }

field.call("#pixel-paragraph-words-pixel_words", "54+, open source")
expect("typing other words re-splits: 54+ matches literally, so does open source") do
  settle.call { pixel.call == [ "54+", "open source" ] }
end
expect("and the paragraph's text is unchanged") do
  js(%(document.querySelector(#{text.to_json}).textContent)).start_with?("54+ animated components")
end

click %([command="--font"][value="circle"])
expect("a face button changes the face and is the one pressed") do
  settle.call do
    face.call == "circle" && family.call.include?("GeistPixelCircle") &&
      attr('[command="--font"][value="circle"]', "aria-pressed") == "true" &&
      attr('[command="--font"][value="square"]', "aria-pressed") == "false"
  end
end

field.call("#pixel-paragraph-words-pixel_words", "animated, ani")
expect("the longest phrase wins: animated is one pixel span, never ani then mated") do
  settle.call { pixel.call == [ "animated" ] }
end

click "#pixel-paragraph-words-tag"
click '[data-slot="select-item"][data-value="div"]'
expect("Wrapper Element div makes the root itself a div, with the same words and no wrapper") do
  settle.call do
    js(%(document.querySelector(#{text.to_json}).localName)) == "div" && pixel.call == [ "animated" ] &&
      attr(root, "data-face") == "circle" && attr('[command="--font"][value="circle"]', "aria-pressed") == "true" &&
      js(%(document.querySelector(#{text.to_json}).textContent)).start_with?("54+ animated components")
  end
end

field.call("#pixel-paragraph-words-text", "Hello animated world")
expect("the Paragraph Text field changes the words at once, the pixel word kept") do
  settle.call { js(%(document.querySelector(#{text.to_json}).textContent)) == "Hello animated world" && pixel.call == [ "animated" ] }
end

field.call("#pixel-paragraph-words-pixel_words", "")
expect("an empty words field leaves one plain run") do
  settle.call { runs.call == 1 && pixel.call == [] }
end
