# frozen_string_literal: true

# With motion reduced the line is the base text and the first text and
# stays so; with motion on it types the base text, then the loop's texts.
line = '[data-slot="cult-ui-typewriter-display"]'
expect("reduced motion shows the base text and the first text") { text(line) == "Yo Testing 124" }
expect("a screen reader reads the same line once") { text('[data-slot="cult-ui-typewriter-reader"]') == "Yo Testing 124" }
expect("the visible copy is hidden from screen readers") { attr(line, "aria-hidden") == "true" }
wait 2.5
expect("nothing types while motion is reduced") { text(line) == "Yo Testing 124" }

js(%(document.documentElement.dataset.motion = "full"))
seen = []
poll = lambda do |what, seconds = 12, &check|
  deadline = Time.now + seconds
  value = nil
  loop do
    value = text(line)
    seen << value unless seen.last == value
    break if check.call(value) || Time.now > deadline
    wait 0.05
  end
  expect(what) { check.call(value) }
end
poll.call("motion on types the base text up to the first loop") { |t| t.start_with?("Yo") && t.length >= 2 && t.length <= 3 }
poll.call("then the first text types after it") { |t| t.start_with?("Yo T") && t.length > 4 }
poll.call("the first text is deleted again") { |t| t.strip == "Yo" }
poll.call("then the second text types", 14) { |t| t.start_with?("Yo L") }
note("texts seen", seen.first(12).inspect)
