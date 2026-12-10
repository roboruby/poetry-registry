# The hidden elements the demo holds: their computed box, and that their text
# is in the name or text of what holds them.
hidden = '[data-slot="astryx-component-visually-hidden"]'
box = lambda do |selector|
  js("(() => { const s = getComputedStyle(document.querySelector(#{selector.to_json})); " \
     "return [s.position, s.width, s.height, s.margin, s.overflow, s.clip, s.whiteSpace, s.pointerEvents, s.userSelect].join('|'); })()")
end

expect("eight hidden elements are on the page") { js("document.querySelectorAll(#{hidden.to_json}).length") == 8 }
expect("the first is a 1px clipped box that takes no pointer or selection") do
  box.("#visually-hidden-download #{hidden}") == "absolute|1px|1px|-1px|hidden|rect(0px, 0px, 0px, 0px)|nowrap|none|none"
end
expect("it sits at the top inline-start corner") do
  js("(() => { const s = getComputedStyle(document.querySelector('#visually-hidden-download #{hidden}')); return s.insetBlockStart + '|' + s.insetInlineStart; })()") == "0px|0px"
end
expect("it renders as a span") { js("document.querySelector('#visually-hidden-download #{hidden}').tagName") == "SPAN" }
expect("as: names the element: a div and an h2") do
  js("document.querySelector('#visually-hidden-summary').tagName") == "DIV" && js("document.querySelector('#visually-hidden-heading').tagName") == "H2"
end
expect("the hidden heading is a 1px box too") { box.("#visually-hidden-heading").start_with?("absolute|1px|1px") }
%w[Download Share Delete].each do |label|
  expect("#{label}'s hidden text is the button's text and its name in the tree") do
    js("document.querySelector('#visually-hidden-#{label.downcase}').textContent.trim()") == label
  end
end
expect("the hidden text paints no pixel: its box is 1px by 1px") do
  js("Array.from(document.querySelectorAll(#{hidden.to_json})).every((e) => { const r = e.getBoundingClientRect(); return r.width <= 1 && r.height <= 1; })")
end
expect("the hidden count is in the text of the sentence that holds it") do
  js("Array.from(document.querySelectorAll('p')).some((p) => p.textContent.replace(/\\s+/g, ' ').includes('Task is in In progress, of 3 columns'))")
end
