# frozen_string_literal: true

# The original's whole row is its hit target, and a press anywhere on it
# shrinks the box to 90% until the pointer lets go. Here the row is the
# box, Poetry's hit area round it (across the gap to the label) and the
# label, whose press reaches the box it names.
box = "#ra-cb-unchecked"
label = 'label[for="ra-cb-unchecked"]'
rect = ->(selector) { js(%(((box) => [box.left, box.top, box.right, box.bottom])(document.querySelector(#{selector.to_json}).getBoundingClientRect()))) }
checked = ->(selector) { attr(selector, "aria-checked") }
scale = ->(selector) { js(%(getComputedStyle(document.querySelector(#{selector.to_json})).scale)) }
press_at = lambda do |x, y|
  @page.mouse.move(x: x, y: y)
  sleep 0.15
  @page.mouse.down
  sleep 0.15
  held = scale.call(box)
  @page.mouse.up
  sleep 0.2
  held
end

left, top, right, bottom = rect.call(box)
label_left = rect.call(label).first
expect("the label starts beside the box, past a gap") { label_left - right >= 6 }

held = press_at.call(right + ((label_left - right) / 2), (top + bottom) / 2)
expect("pressing the gap between box and label shrinks the box to 90%") { held == "0.9" }
expect("and its release checks the box") { checked.call(box) == "true" }
expect("the box is full size again once let go") { scale.call(box) != "0.9" }

label_box = rect.call(label)
held = press_at.call((label_box[0] + label_box[2]) / 2, (label_box[1] + label_box[3]) / 2)
expect("pressing the label shrinks the box too") { held == "0.9" }
expect("and its release unchecks it") { checked.call(box) == "false" }

disabled = "#ra-cb-disabled"
d_left, d_top, d_right, d_bottom = rect.call(disabled)
@page.mouse.move(x: (d_left + d_right) / 2, y: (d_top + d_bottom) / 2)
@page.mouse.down
sleep 0.15
expect("a disabled box does not shrink when pressed") { scale.call(disabled) != "0.9" }
@page.mouse.up
sleep 0.2
expect("and stays checked") { checked.call(disabled) == "true" }
