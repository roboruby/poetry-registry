# frozen_string_literal: true

# The message box keeps the original's four rows: it has no resize handle
# and does not grow as lines are typed into it, scrolling inside instead.
box = 'textarea[name="contact[message]"]'
measure = lambda do
  js(%{(() => {
    const box = document.querySelector('#{box}');
    const style = getComputedStyle(box);
    const frame = parseFloat(style.paddingTop) + parseFloat(style.paddingBottom) +
      parseFloat(style.borderTopWidth) + parseFloat(style.borderBottomWidth);
    return { height: box.getBoundingClientRect().height, rows: (box.getBoundingClientRect().height - frame) / parseFloat(style.lineHeight),
             resize: style.resize, sizing: style.fieldSizing, overflowing: box.scrollHeight > box.clientHeight };
  })()})
end

empty = measure.call
note("the empty message box", empty)
expect("the empty message box is four rows tall") { (empty["rows"] - 4).abs < 0.1 }
expect("it has no resize handle") { empty["resize"] == "none" }
expect("it does not size to its content") { empty["sizing"] == "fixed" }

focus box
%w[One Two Three Four Five Six Seven].each do |line|
  type line
  press "Enter"
end
full = measure.call
expect("seven typed lines leave it four rows tall") { (full["height"] - empty["height"]).abs < 0.5 }
expect("and the lines past the fourth scroll inside it") { full["overflowing"] }
