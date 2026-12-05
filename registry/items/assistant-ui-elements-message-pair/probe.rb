# frozen_string_literal: true

# The finished pair shows copy and regenerate; the streaming pair, given
# the same options, draws neither. A press of regenerate moves focus to
# the reply before the form posts. The post itself is held back here,
# since the demo has no host to answer it.
slot = "assistant-ui-elements-message-pair"
buttons = ->(part) { js(%(document.querySelectorAll('[data-slot="#{slot}-#{part}"]').length)) }
js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))

expect("two pairs, and one of each button: the streaming pair draws none") { buttons.call("assistant") == 2 && buttons.call("copy") == 1 && buttons.call("regenerate") == 1 }
expect("the streaming pair keeps its empty actions row") { buttons.call("actions") == 2 }
click "[data-slot=\"#{slot}-regenerate\"]"
expect("a press of regenerate leaves focus on the reply") { js(%(document.activeElement && document.activeElement.dataset.slot)) == "#{slot}-assistant" }
