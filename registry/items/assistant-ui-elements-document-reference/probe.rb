# frozen_string_literal: true

# One anchor is current. A click makes the clicked anchor the current one,
# also when another anchor before it cites the same page, and writes its
# index into the form's anchor field. The form's own submit is held back
# here, since the demo has no host to answer it.
anchor = '[data-slot="assistant-ui-elements-document-reference-anchor"]'
marks = lambda do |code|
  js(%(Array.from(document.querySelectorAll('#{anchor}')).map((a) => (#{code}) ? "1" : "0").join("")))
end
current = -> { marks.call('a.getAttribute("aria-current") === "true"') }
js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))

expect("at rest the first of page 17's two anchors is current, and the first of the read-only card") { current.call == "010010" }
expect("the highlight is on the current anchors alone") { marks.call('a.dataset.current === "true"') == "010010" }
click anchor, nth: 2
expect("a click on the second anchor of page 17 makes it the current one") { current.call == "001010" }
expect("the highlight follows it") { marks.call('a.dataset.current === "true"') == "001010" }
expect("both anchors of page 17 are still marked as on the page") { marks.call('a.dataset.onPage === "true"') == "011010" }
expect("the form's anchor field holds the clicked anchor's index") { value('input[name="anchor"]') == "2" }
click anchor, nth: 3
expect("a click on another page's anchor moves the current one there") { current.call == "000110" }
expect("and the field follows") { value('input[name="anchor"]') == "3" }
