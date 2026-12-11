# frozen_string_literal: true

# Typing in Text changes the preview's words at once; choosing GIF 2
# swaps the preview's background image; choosing xxl grows its type; and
# once the image has loaded the words are clipped to it over a transparent
# fill. Every state is waited for with a deadline.
preview = "#text-gif-preview"
words = "[data-slot='cult-ui-text-gif-text']"
settle = lambda do |limit = 8, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
style = ->(name) { js("getComputedStyle(document.querySelector(\"#{preview} #{words}\"))['#{name}']").to_s }

expect("the preview starts as TextGif") { text("#{preview} #{words}") == "TextGif" }
expect("the image loads and is clipped to the words over a transparent fill") do
  settle.call { attr("#{preview} #{words}", "data-loaded") == "true" && style.call("backgroundClip") == "text" && style.call("webkitTextFillColor").match?(/rgba\(0, 0, 0, 0\)|transparent/) }
end
expect("the first GIF is the background") { style.call("backgroundImage").include?("3zvbrvbRe7wxBofOBI") }

focus "#text-gif-text"
js(%(document.querySelector("#text-gif-text").select()))
type "Hello"
expect("typing changes the preview's text at once") { settle.call { text("#{preview} #{words}") == "Hello" } }

click "#text-gif-gif_url"
click '[data-slot="select-item"][data-value="https://media.giphy.com/media/fnglNFjBGiyAFtm6ke/giphy.gif"]'
expect("choosing GIF 2 changes the background image") do
  settle.call { style.call("backgroundImage").include?("fnglNFjBGiyAFtm6ke") }
end
expect("and the words stay clipped to it") { settle.call { attr("#{preview} #{words}", "data-loaded") == "true" } }

before = style.call("fontSize").to_f
click "#text-gif-size"
click '[data-slot="select-item"][data-value="xxl"]'
expect("choosing xxl grows the font size") { settle.call { style.call("fontSize").to_f > before } }
note "font size", style.call("fontSize")

click "#text-gif-weight"
click '[data-slot="select-item"][data-value="semi"]'
expect("choosing semi sets the weight to 600") { settle.call { style.call("fontWeight") == "600" } }

js(%(document.querySelector("#{preview}").setAttribute("data-community--cult-ui-text-gif-gif-url-value", "https://example.invalid/missing.gif")))
expect("an image that cannot load leaves the words in the fallback colour") do
  settle.call { attr("#{preview} #{words}", "data-loaded").nil? && style.call("color") != "rgba(0, 0, 0, 0)" && style.call("backgroundImage") == "none" }
end
