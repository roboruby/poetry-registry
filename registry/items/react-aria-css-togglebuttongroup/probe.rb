# frozen_string_literal: true

# While an item is pressed, its label shrinks to 0.9 and the item keeps
# its size, as the original's does; on release the label is whole again
# and the press has toggled the item. A disabled item's label never
# shrinks.
item = %([data-slot="toggle-group-item"][data-value="left"])
label = "#{item} > span"
scale = ->(target) { js(%(getComputedStyle(document.querySelector(#{target.to_json})).scale)) }
hold = lambda do |target|
  box = js(%((() => { const box = document.querySelector(#{target.to_json}).getBoundingClientRect(); return [box.x + box.width / 2, box.y + box.height / 2]; })()))
  @page.mouse.move(x: box[0], y: box[1])
  sleep 0.15
  @page.mouse.down
  sleep 0.3
end

expect("Left's label rests at full size") { [ "none", "1" ].include?(scale.call(label)) }
hold.call(item)
expect("held down, Left's label shrinks to 0.9") { scale.call(label) == "0.9" }
expect("and the item keeps its size") { [ "none", "1" ].include?(scale.call(item)) }
@page.mouse.up
sleep 0.3
expect("released, the label is whole again") { [ "none", "1" ].include?(scale.call(label)) }
expect("and the press chose Left") { attr(item, "aria-checked") == "true" }

push = %([data-slot="toggle-group-item"][data-value="push"])
hold.call(push)
expect("a disabled item's label does not shrink") { [ "none", "1" ].include?(scale.call("#{push} > span")) }
@page.mouse.up
sleep 0.2
