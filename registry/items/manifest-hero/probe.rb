# frozen_string_literal: true

# The image logo's pair: url: shows in the light scheme and url_light: in
# the dark, as the original's dark:hidden and hidden dark:block pair does.
light = 'img[src$="/logo-manifest-ui.svg"]'
dark = 'img[src$="/logo-manifest-ui-light.svg"]'

js(%(document.documentElement.classList.remove("dark")))
expect("the light scheme shows the logo") { visible?(light) && !visible?(dark) }
expect("which loaded") { js(%(document.querySelector('#{light}').naturalWidth > 0)) }
js(%(document.documentElement.classList.add("dark")))
expect("the dark scheme shows its light version instead") { visible?(dark) && !visible?(light) }
expect("which loaded too") { js(%(document.querySelector('#{dark}').naturalWidth > 0)) }
js(%(document.documentElement.classList.remove("dark")))
