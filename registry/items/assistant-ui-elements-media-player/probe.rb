# frozen_string_literal: true

# Three players name the origin of their files and load at once; two do
# not and are held: nothing of theirs is fetched until play is pressed.
# Pressing play on the held video sets its source, shows the native
# controls, takes the button away and puts focus on the video; pressing
# play on the held audio sets its source.
slot = "assistant-ui-elements-media-player"
each = ->(tag, code) { js(%(Array.from(document.querySelectorAll('[data-slot="#{slot}"] #{tag}')).map((m) => #{code}))) }
start = "[data-slot=\"#{slot}-start\"]"

expect("the listed video has its source and controls, the held one neither") { each.call("video", "[m.hasAttribute('src'), m.controls]") == [ [ true, true ], [ false, false ] ] }
expect("the held video draws no poster") { each.call("video", "m.hasAttribute('poster')") == [ false, false ] }
expect("the held audio has no source, and its artwork is not drawn") { each.call("audio", "m.hasAttribute('src')") == [ true, true, false ] && count("[data-slot=\"#{slot}\"] img") == 1 }
expect("one play button, over the held video") { count(start) == 1 }
click start
wait 1
expect("pressing it sets the source and shows the controls") { each.call("video", "[m.hasAttribute('src'), m.controls]").last == [ true, true ] }
expect("the button is gone") { !visible?(start) }
expect("focus is on the video") { js("document.activeElement && document.activeElement.tagName") == "VIDEO" }
click "[data-slot=\"#{slot}-toggle\"]", nth: 2
wait 1
expect("pressing play on the held audio sets its source") { each.call("audio", "m.hasAttribute('src')") == [ true, true, true ] }
