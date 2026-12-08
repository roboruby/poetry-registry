# frozen_string_literal: true

# A Turbo Stream replace with one more word: the words the paragraph with
# that id showed stay still, only the new word fades in, and the word that
# stopped being one of the newest two settles from the fresh colour into
# ink, as the original does between renders. The probe runs with reduced
# motion, so a style here gives the fade and the colour change time to watch.
paragraph = "#streaming-answer"
word = '[data-slot="assistant-ui-elements-streaming-text-word"]'
inner = '[data-slot="assistant-ui-elements-streaming-text-word-inner"]'
opacity = ->(index) { js(%(Number(getComputedStyle(document.querySelectorAll('#{paragraph} #{word}')[#{index}]).opacity))) }

js(%(void document.head.insertAdjacentHTML("beforeend", `<style>#{paragraph} #{word} { animation: community-assistant-ui-elements-streaming-text-fade 2s linear both !important } #{paragraph} #{inner} { transition: color 2s linear !important }</style>`)))
expect("seven words show, the last two fresh") do
  js(%([...document.querySelectorAll('#{paragraph} #{inner}')].map((element) => element.hasAttribute("data-fresh")).join())) ==
    "false,false,false,false,false,true,true"
end

# The next render, as the server writes it: the eighth word, time,, fresh,
# and the sixth no longer.
js(<<~JS)
  (() => {
    const old = document.querySelector('#{paragraph}')
    const next = old.cloneNode(true)
    const words = next.querySelectorAll('#{word}')
    const added = words[6].cloneNode(true)
    added.querySelector('#{inner}').textContent = "time,"
    words[6].after(added)
    words[5].querySelector('#{inner}').removeAttribute("data-fresh")
    window.ink = getComputedStyle(old.querySelector('#{inner}')).color
    window.fresh = getComputedStyle(old.querySelectorAll('#{inner}')[6]).color
    old.replaceWith(next)
  })()
JS
wait 0.4
expect("after a replace the words shown before stay still") { (0..6).all? { |index| (opacity.call(index) - 1).abs < 0.001 } }
expect("and only the new word fades in") { opacity.call(7) < 0.5 }
expect("the word that is no longer fresh settles into ink from the fresh colour") do
  js(<<~JS)
    (() => {
      const element = document.querySelectorAll('#{paragraph} #{inner}')[5]
      const color = getComputedStyle(element).color
      return window.ink !== window.fresh && color !== window.ink && color !== window.fresh && element.getAnimations().length === 1
    })()
  JS
end
expect("while the one still fresh keeps its colour") { js(%(getComputedStyle(document.querySelectorAll('#{paragraph} #{inner}')[6]).color === window.fresh)) }
