# frozen_string_literal: true

# The thumb takes the page background: white in the light scheme and the
# dark background, not white, in the dark scheme, inside the same ring.
thumb = '#creative-tim-slider-single [data-slot="slider-thumb"]'
background = %(getComputedStyle(document.querySelector('#{thumb}')).backgroundColor)
page = %(getComputedStyle(document.body).backgroundColor)

js(%(document.documentElement.classList.remove("dark")))
expect("light thumb is the page background") { js(background) == js(page) }
js(%(document.documentElement.classList.add("dark")))
note("dark thumb", js(background))
expect("dark thumb is the page background") { js(background) == js(page) }
expect("dark thumb is not white") { js(background) != "rgb(255, 255, 255)" }
shot("dark")
js(%(document.documentElement.classList.remove("dark")))
